`timescale 1ns/1ps
// @latency 1
// Unsigned 16x16 multiply-accumulate into a 40-bit accumulator.
// en=1: acc <= (clr ? 0 : acc) + a*b. rst (synchronous) clears acc.
// First design: the product is built from shifted partial products in fabric.
module mac_dsp (
    input  wire        clk,
    input  wire        rst,
    input  wire        en,
    input  wire        clr,
    input  wire [15:0] a,
    input  wire [15:0] b,
    output reg  [39:0] acc
);
    reg [31:0] product;
    integer i;

    always @(*) begin
        product = 32'd0;
        for (i = 0; i < 16; i = i + 1)
            if (b[i]) product = product + ({16'd0, a} << i);
    end

    always @(posedge clk) begin
        if (rst)
            acc <= 40'd0;
        else if (en)
            acc <= (clr ? 40'd0 : acc) + {8'd0, product};
    end
endmodule
