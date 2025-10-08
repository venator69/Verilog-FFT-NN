`timescale 1ns / 1ps

module FFNNPipelined(
    input  wire       clk,
    input  wire       rst, 
    input  wire       en,
    input  wire signed [7:0] x,      // input data
    input  wire signed [7:0] w,      // weight
    input  wire signed [7:0] nw,     // Jumlah iterasi
    output reg signed [17:0] out,
    output reg        outValid
);

    reg [7:0] counter;         
    reg signed [17:0] reg_out;   
    reg signed [17:0] reg_out_latched; // latch agar hasil final tidak rancu
    wire signed [15:0] xw;

    assign xw = x * w;  // input * weight

    always @(posedge clk or negedge rst) begin
        if (!rst) begin
            reg_out          <= 18'sd0;
            reg_out_latched  <= 18'sd0;
            counter          <= 8'd0;
            out              <= 18'sd0;
            outValid         <= 1'b0;
        end else if (en) begin
            if (counter < nw) begin // looping
                reg_out <= reg_out + xw; 
                counter <= counter + 1;
                outValid <= 1'b0;
            end else begin
                reg_out_latched <= reg_out;                     // latch output
                out <= (reg_out_latched > 0) ? reg_out_latched : 18'sd0; // Fungsi Relu
                outValid <= 1'b1;
                counter <= 8'd0;
                reg_out <= 18'sd0;                              // reset accumulator
            end
        end else begin
            outValid <= 1'b0;
        end
    end

endmodule
