`timescale 1ns / 1ps

module UnifiedButterflyCombinational(
    input  wire s1, s2, s3, s4,   // control signals
    input  wire [7:0] a, b, w,    // 8-bit inputs
    output wire [15:0] outa, outb // 16-bit outputs (after mult)

);
    // signal Intermediate
    wire [7:0]  ka1, kb1, ka2, kb2;
    wire [15:0] kbw, kbaw1, kbaw2;

    // Stage 1: Penambahan dan pengurangan
    assign ka1 = a + b;
    assign kb1 = a - b;

    // Stage 2: Seleksi 1
    assign ka2 = (s1) ? a   : ka1;
    assign kb2 = (s2) ? kb1 : b;

    // Stage 3: Perkalian fungsi twiddle
    assign kbw = w * kb2;

    // Stage 4: Jumlahkan Hasil
    assign kbaw1 = ka2 + kbw;
    assign kbaw2 = ka2 - kbw;

    // Stage 5: Seleksi Output
    assign outa = (s3) ? ka2   : kbaw1;  // FFT/IDFT
    assign outb = (s4) ? kbaw2 : kbaw1;  // alternate butterfly output

endmodule

module PipelinedUB(
    input  wire s1, s2, s3, s4,   // signal kontrol
    input  wire [7:0] a, b, w,    // 8-bit inputs
    output wire [15:0] outa, outb, // 16-bit outputs
    output wire outValid,
    input wire clk,
    input wire rst,
    input wire en
);
    
    // --- Intermediate signals ---
    wire [7:0]  ka1, kb1, ka2, kb2;
    wire [15:0] kbw, kbaw1, kbaw2;

    // --- Pipeline registers ---
    reg [7:0] pipe1;   // ka2
    reg [7:0] pipe2;   // kb2
    reg [7:0] pipe3;   // ka2 delay
    reg [15:0] pipe4;  // kbw
    reg [15:0] pipe5;  // outa
    reg [15:0] pipe6;  // outb
    reg [7:0] prev_a;

    reg val12, val34, val56;

    // --- Output valid signal ---
    assign outValid = val56;

    // --- Stage 1: Addition/Subtraction ---
    assign ka1 = a + b;
    assign kb1 = a - b;

    // --- Stage 2: Select input for FFT/IDFT ---
    assign ka2 = (s1) ? a   : ka1;
    assign kb2 = (s2) ? kb1 : b;

    // --- Stage 3: Twiddle multiplication ---
    assign kbw = w * pipe2;

    // --- Stage 4: Butterfly addition/subtraction ---
    assign kbaw1 = pipe3 + pipe4;
    assign kbaw2 = pipe3 - pipe4;

    // --- Output assignments ---
    assign outa = pipe5;
    assign outb = pipe6;

    // --- Pipeline registers ---
    // Stage 1 → Stage 2
    always @(posedge clk or negedge rst) begin
        if(!rst) begin
            pipe1 <= 8'd0;
            val12 <= 1'b0;
        end else begin
            pipe1 <= ka2;
            val12 <= en;
        end
    end

    always @(posedge clk or negedge rst) begin
        if(!rst)
            pipe2 <= 8'd0;
        else
            pipe2 <= kb2;
    end

    // Stage 2 → Stage 3
    always @(posedge clk or negedge rst) begin
        if(!rst) begin
            pipe3 <= 8'd0;
            val34 <= 1'b0;
        end else begin
            pipe3 <= pipe1;
            val34 <= val12;
        end
    end

    always @(posedge clk or negedge rst) begin
        if(!rst)
            pipe4 <= 16'd0;
        else
            pipe4 <= kbw;
    end

    // Stage 4 → Stage 5 (output)
    always @(posedge clk or negedge rst) begin
        if(!rst) begin
            pipe5 <= 16'd0;
            pipe6 <= 16'd0;
            val56 <= 1'b0;
        end else begin
            pipe5 <= kbaw1;
            pipe6 <= kbaw2;
            val56 <= val34;
        end
    end

endmodule

module pub(
    input wire clk,
    input wire rst,
    input wire en,
    input wire s,
    input wire [7:0] a, b, w,
    output wire [15:0] outa, outb,
    output wire outValid
);

wire s1;
assign s1 = s; // 1 = CT, 0 = GS

wire [7:0] ka;
wire [7:0] kd;
wire [15:0] kdw;
wire [15:0] kiw;
wire [15:0] kwb;
wire [15:0] kawb;
wire [15:0] kdwb;

reg [15:0] pipe1; //kwbp
reg [7:0] pipe2; //kap
reg [7:0] pipe3; //kdp
reg [15:0] pipe4; //kdwp

reg val12;
reg val23;
reg val34;

wire [15:0] kwbp; // pipeline cooley tukey (at b weighted)
wire [7:0] kap; // pipeline gentlemand sande (add)
wire [7:0] kdp; // pipeline gentlemand sande (difference)
wire [15:0] kdwp; // pipeline gentlemand sande (difference weighted)
reg [7:0] prev_a;

//Sequential version
assign ka = a + b; // k added
assign kd = a - b; // k difference
assign kdw = w * kd; // k difference weighted
assign kwb = w * b; // k b weighted

//wire from pipeline
assign kwbp = pipe1;
assign kap = pipe2;
assign kdp = pipe3;
assign kdwp = pipe4;

assign outValid = val23;

always @(posedge clk or negedge rst) begin
  if(rst) begin
      pipe1 <= 16'd0; val12 <= 0;
      pipe2 <= 8'd0; 
      pipe3 <= 8'd0; val23 <= 0;
      pipe4 <= 16'd0; val34 <= 0;
  end else begin
          // reset valid flags jika a berubah
          if (a != prev_a) begin
              val12 <= en; val23 <= 0; val34 <= 0;
          end else begin
              // update pipeline valid
              val12 <= en;
              val23 <= val12;
              val34 <= val23;
          end
          // update pipeline data
          pipe1 <= kwb;
          pipe2 <= ka;
          pipe3 <= kd;
          pipe4 <= pipe3 * w;

          prev_a <= a; // simpan nilai a sekarang
      end
  end

assign outa = s1 ? a + pipe1: pipe2; 
assign outb = s1 ? a - pipe1 : w - pipe4;
assign outValid = val34;

endmodule


