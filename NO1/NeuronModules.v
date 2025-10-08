module multiplier(
    input  wire signed [7:0] x,
    input  wire signed [7:0] w,
    output wire signed [15:0] xw
);
    assign xw = x * w;

endmodule

module summer(
    input  wire signed [15:0] a,
    input  wire signed [15:0] b,
    input  wire signed [15:0] c,
    input  wire signed [15:0] d,
    input  wire signed [15:0] bias,
    output wire signed [17:0] z
);
    assign z = a + b + c + d + bias;

endmodule

module relu (
    input  wire signed [17:0] z,
    output wire signed [17:0] a
);
    assign a = (z < 0) ? 0 : z;
endmodule


module cost (
    input  wire signed [31:0] y,
    input  wire signed [31:0] a,
    output wire signed [31:0] cost
);

    wire signed [31:0] diff;
    assign diff = y - a;

    wire signed [63:0] diff_sq;
    assign diff_sq = diff * diff;

    assign cost = diff_sq >>> 1;

endmodule


module gradient_w(
    input  wire signed [31:0] y,
    input  wire signed [31:0] a,
    input  wire signed [31:0] z,
    input  wire signed [31:0] x,
    output wire signed [63:0] grad 
);

    assign grad = (y - a) * (z > 0) * x;
endmodule

module gradient_b(
    input  wire signed [31:0] y,
    input  wire signed [31:0] a,
    input  wire signed [31:0] z,
    output wire signed [31:0] grad 
);

    assign grad = (y - a) * (z > 0);
endmodule

module update_weight(
    input  wire signed [7:0] w,
    input  wire signed [31:0] grad,
    input  wire signed [31:0] lr,
    output wire signed [7:0] w_new
);
    assign w_new = w - lr * grad;
endmodule

module update_bias(
    input  wire signed [7:0] b,
    input  wire signed [31:0] grad,
    input  wire signed [31:0] lr,
    output wire signed [7:0] b_new
);
    assign b_new = b - lr * grad;
endmodule