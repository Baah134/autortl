`timescale 1ns/1ps
// @latency 1
// Reference: the same accumulator written with the * operator, so Vivado maps
// the multiply-add into one DSP48E1.
module mac_dsp (
    input  wire        clk,
    input  wire        rst,
    input  wire        en,
    input  wire        clr,
    input  wire [15:0] a,
    input  wire [15:0] b,
    output reg  [39:0] acc
);
    always @(posedge clk) begin
        if (rst)
            acc <= 40'd0;
        else if (en)
            acc <= (clr ? 40'd0 : acc) + a * b;
    end
endmodule
