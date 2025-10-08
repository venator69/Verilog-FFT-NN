`timescale 1ns/1ps

module tb_perceptron;
    reg signed [7:0] x1, x2, x3, x4;
    reg signed [31:0] y;
    reg [7:0] epoch;

    wire signed [17:0] a_out;
    wire signed [31:0] cost_out;
    wire signed [7:0] w1_new, w2_new, w3_new, w4_new, b_new;

    // Instansiasi DUT
    top_perceptron dut (
        .x1(x1), .x2(x2), .x3(x3), .x4(x4),
        .y(y),
        .epoch(epoch),
        .a_out(a_out),
        .cost_out(cost_out),
        .w1_new(w1_new), .w2_new(w2_new), .w3_new(w3_new), .w4_new(w4_new),
        .b_new(b_new)
    );

    integer i;
    initial begin
        $dumpfile("perceptron.vcd"); 
        $dumpvars(0, tb_perceptron);

        epoch = 0;
        x1 = $random % 16 - 8;
        x2 = $random % 16 - 8;
        x3 = $random % 16 - 8;
        x4 = $random % 16 - 8;
        y  = $random % 50;

        #10; // Tunggu reset awal

        for (i = 0; i < 10; i = i + 1) begin

            #5;
            $display("Epoch %0d: Input x=[%0d,%0d,%0d,%0d], Target y=%0d, Cost=%0d",
                        i, x1, x2, x3, x4, y, cost_out);

            epoch = epoch + 1;  // Trigger update weight
            #20; // beri waktu untuk propagasi sinyal
        end

        $display("Simulasi selesai. Lihat w1_new=%0d w2_new=%0d w3_new=%0d w4_new=%0d bias=%0d",
                    w1_new, w2_new, w3_new, w4_new, b_new);

        $finish;
    end
endmodule
