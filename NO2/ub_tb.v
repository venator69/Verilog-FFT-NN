`timescale 1ns/1ps

module test_unified;
    // Inputs
    reg s1, s2, s3, s4;
    reg [7:0] a, b, w;

    // Outputs
    wire [15:0] outa, outb;

    // Instantiate the DUT (Device Under Test)
    UnifiedButterflyCombinational uut (
        .s1(s1), .s2(s2), .s3(s3), .s4(s4),
        .a(a), .b(b), .w(w),
        .outa(outa), .outb(outb)
    );

    initial begin
        // Create a VCD file for GTKWave
        $dumpfile("unified.vcd");
        $dumpvars(0, test_unified);

        // Initialize
        s1 = 0; s2 = 0; s3 = 0; s4 = 0;
        a = 8'd10; b = 8'd3; w = 8'd2;
        #10;

        // Change control signals
        s1 = 1; #10;
        s2 = 1; #10;
        s3 = 1; #10;
        s4 = 1; #10;

        // Try other data
        a = 8'd5; b = 8'd1; w = 8'd4;
        s1 = 0; s2 = 1; s3 = 0; s4 = 1;
        #20;

        $finish;
    end
endmodule
