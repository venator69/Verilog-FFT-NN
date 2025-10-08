module top_perceptron (
    input  wire signed [7:0] x1, x2, x3, x4,    // 4 input neuron
    input  wire signed [31:0] y,                // target
    input  wire [7:0] epoch,                    // trigger update
    output wire signed [17:0] a_out,            // hasil ReLU
    output wire signed [31:0] cost_out,         // nilai cost
    output wire signed [7:0]  w1_new, w2_new, w3_new, w4_new, // weight update
    output wire signed [7:0]  b_new             // bias update
);

    // parameter dan konstanta
    reg signed [7:0] w1, w2, w3, w4;
    reg signed [7:0] bias;
    reg [7:0] prev_epoch;  // simpan epoch sebelumnya
    localparam signed [31:0] LR = 32'sd6553;    // 0.1 Q16.16

    initial begin
        w1   = $random % 16 - 8;
        w2   = $random % 16 - 8;
        w3   = $random % 16 - 8;
        w4   = $random % 16 - 8;
        bias = $random % 16 - 8;
        prev_epoch = 0;
        $display("Initial weights: w1=%0d w2=%0d w3=%0d w4=%0d bias=%0d", w1, w2, w3, w4, bias);
    end

    // Forward pass
    wire signed [15:0] xw1, xw2, xw3, xw4;
    wire signed [17:0] z;

    multiplier m1 (.x(x1), .w(w1), .xw(xw1));
    multiplier m2 (.x(x2), .w(w2), .xw(xw2));
    multiplier m3 (.x(x3), .w(w3), .xw(xw3));
    multiplier m4 (.x(x4), .w(w4), .xw(xw4));

    summer s1 (.a(xw1), .b(xw2), .c(xw3), .d(xw4), .bias(bias), .z(z));

    wire signed [17:0] a;
    relu r1 (.z(z), .a(a));
    assign a_out = a;

    // Cost function
    cost c1 (.y(y), .a({{14{a[17]}}, a}), .cost(cost_out));

    // Gradients
    wire signed [63:0] grad_w1, grad_w2, grad_w3, grad_w4;
    wire signed [31:0] grad_b;

    gradient_w gw1 (.y(y), .a({{14{a[17]}},a}), .z({{14{z[17]}},z}), .x({{24{x1[7]}},x1}), .grad(grad_w1));
    gradient_w gw2 (.y(y), .a({{14{a[17]}},a}), .z({{14{z[17]}},z}), .x({{24{x2[7]}},x2}), .grad(grad_w2));
    gradient_w gw3 (.y(y), .a({{14{a[17]}},a}), .z({{14{z[17]}},z}), .x({{24{x3[7]}},x3}), .grad(grad_w3));
    gradient_w gw4 (.y(y), .a({{14{a[17]}},a}), .z({{14{z[17]}},z}), .x({{24{x4[7]}},x4}), .grad(grad_w4));

    gradient_b gb1 (.y(y), .a({{14{a[17]}},a}), .z({{14{z[17]}},z}), .grad(grad_b));

    // Weight update calculation
    update_weight uw1 (.w(w1), .grad(grad_w1[31:0]), .lr(LR), .w_new(w1_new));
    update_weight uw2 (.w(w2), .grad(grad_w2[31:0]), .lr(LR), .w_new(w2_new));
    update_weight uw3 (.w(w3), .grad(grad_w3[31:0]), .lr(LR), .w_new(w3_new));
    update_weight uw4 (.w(w4), .grad(grad_w4[31:0]), .lr(LR), .w_new(w4_new));

    update_bias ub1 (.b(bias), .grad(grad_b), .lr(LR), .b_new(b_new));

    // Update saat epoch berubah
    always @(*) begin
        if (epoch != prev_epoch) begin
            w1 <= w1_new;
            w2 <= w2_new;
            w3 <= w3_new;
            w4 <= w4_new;
            bias <= b_new;
            prev_epoch <= epoch;
            $display("Epoch %0d: update weights -> w1=%0d w2=%0d w3=%0d w4=%0d bias=%0d", epoch, w1_new, w2_new, w3_new, w4_new, b_new);
        end
    end

endmodule
