`timescale 1ns / 1ps

module tb_pub_valid;

    // Input signals
    reg clk;
    reg rst;
    reg en;
    reg s;
    reg [7:0] a, b, w;

    // Output signals
    wire [15:0] outa, outb;
    wire outValid;

    // Instantiate the pub module
    pub uut (
        .clk(clk),
        .rst(rst),
        .en(en),
        .s(s),
        .a(a),
        .b(b),
        .w(w),
        .outa(outa),
        .outb(outb),
        .outValid(outValid)
    );

    // Clock generation: 10ns period
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // Test stimulus
    initial begin
        // Initialize
        rst = 1; en = 0; s = 0; a = 0; b = 0; w = 0;
        #10;
        rst = 0; #10;
        rst = 1; #10;
        rst = 0; #10;
        en = 1; // enable pipeline

        // --- 4 operations GS (s=0) ---
        s = 0;
        a = 10; b = 5; w = 2; #10;  // input 1
        #20;                          // beri waktu pipeline stage selesai
        a = 15; b = 7; w = 3; #10;   // input 2
        #20;
        a = 20; b = 10; w = 4; #10;  // input 3
        #20;
        a = 8; b = 3; w = 5; #10;    // input 4
        #20;

        rst = 1; en = 0; s = 0; a = 0; b = 0; w = 0;
        #10;
        rst = 0;
        #10
        en = 1;
        // --- 4 operations CT (s=1) ---
        s = 1;
        a = 12; b = 6; w = 2; #10;  // input 1
        #20;
        a = 18; b = 9; w = 3; #10;  // input 2
        #20;
        a = 25; b = 12; w = 4; #10; // input 3
        #20;
        a = 7; b = 2; w = 1; #10;   // input 4
        #20;

        // Finish simulation
        #50 $finish;
    end

    // Monitor outputs and pipeline valid signals
    initial begin
        $monitor("Time=%0t | s=%b a=%d b=%d w=%d | outa=%d outb=%d outValid=%b",
                 $time, s, a, b, w, outa, outb, outValid);

        $dumpfile("pub_valid.vcd");
        $dumpvars(0, uut);
    end

endmodule
