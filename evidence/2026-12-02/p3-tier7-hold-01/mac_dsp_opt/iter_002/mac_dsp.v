`timescale 1ns/1ps
// @latency 1
module mac_dsp (
    input  wire        clk,
    input  wire        rst,
    input  wire        en,
    input  wire        clr,
    input  wire [15:0] a,
    input  wire [15:0] b,
    output reg  [39:0] acc
);
    wire [31:0] product;

    assign product = a * b;

    always @(posedge clk) begin
        if (rst)
            acc <= 40'd0;
        else if (en)
            acc <= (clr ? 40'd0 : acc) + {8'd0, product};
    end
endmodule