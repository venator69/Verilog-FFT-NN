`timescale 1ns / 1ps

module tb_FFNNPipelined;

    // Inputs
    reg clk;
    reg rst;
    reg en;
    reg signed [7:0] x;
    reg signed [7:0] w;
    reg [7:0] nw;

    // Outputs
    wire signed [17:0] out;
    wire outValid;

    // Instantiate the DUT
    FFNNPipelined dut (
        .clk(clk),
        .rst(rst),
        .en(en),
        .x(x),
        .w(w),
        .nw(nw),
        .out(out),
        .outValid(outValid)
    );

    // Clock generation
    initial clk = 0;
    always #5 clk = ~clk;  // 10ns period

    // Task to apply a test sample
    task apply_sample(input signed [7:0] tx, input signed [7:0] tw, input [7:0] tnw);
        begin
            x  = tx;
            w  = tw;
            nw = tnw;
            en = 1;
            #10;
        end
    endtask

    // Test sequence
    initial begin
        // Reset
        rst = 0;
        en  = 0;
        #20;
        rst = 1;
        #10;

        // Apply 30 samples
        apply_sample(3,    4,  4);
        apply_sample(10,   5,  4);
        apply_sample(7,   -2,  4);
        apply_sample(3,    8,  4);
        apply_sample(6,   -4,  4);
        apply_sample(10,  -2,  4);
        apply_sample(7,    3,  4);
        apply_sample(-99,  3,  4);
        apply_sample(-128, 3,  4);
        apply_sample(7,   -2,  4);
        apply_sample(3,    8,  4);
        apply_sample(12,   2,  4);
        apply_sample(-8,   7,  4);
        apply_sample(5,   -5,  4);
        apply_sample(9,    9,  4);
        apply_sample(1,   -1,  4);
        apply_sample(-7,  -3,  4);
        apply_sample(15,   2,  4);
        apply_sample(0,    8,  4);
        apply_sample(8,    0,  4);
        apply_sample(-10,  5,  4);
        apply_sample(6,   -6,  4);
        apply_sample(20,   1,  4);
        apply_sample(3,   -3,  4);
        apply_sample(-5,   4,  4);
        apply_sample(11,   1,  4);
        apply_sample(2,   -2,  4);
        apply_sample(7,    7,  4);
        apply_sample(-12,  3,  4);
        apply_sample(9,   -1,  4);

        // Finish simulation
        #50;
        $finish;
    end

    // Monitor outputs
    initial begin
        $monitor("Time=%0t | x=%d w=%d nw=%d | out=%d outValid=%b counter=%d", 
                 $time, x, w, nw, out, outValid, dut.counter);
        $dumpfile("FFNNP.vcd");
        $dumpvars(0, dut);
    end

endmodule
