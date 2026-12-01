`timescale 1ns/1ps
// @latency 1
module fir8 #(
    parameter signed [15:0] C0 = 16'd3,
    parameter signed [15:0] C1 = 16'd7,
    parameter signed [15:0] C2 = 16'd12,
    parameter signed [15:0] C3 = 16'd18,
    parameter signed [15:0] C4 = 16'd18,
    parameter signed [15:0] C5 = 16'd12,
    parameter signed [15:0] C6 = 16'd7,
    parameter signed [15:0] C7 = 16'd3
) (
    input  wire               clk,
    input  wire               rst,
    input  wire signed [15:0] x_in,
    output wire signed [31:0] y_out
);
    reg signed [15:0] d [0:7];
    reg signed [31:0] y_reg;
    integer i;

    wire signed [31:0] p0 = d[0] * C0;
    wire signed [31:0] p1 = d[1] * C1;
    wire signed [31:0] p2 = d[2] * C2;
    wire signed [31:0] p3 = d[3] * C3;
    wire signed [31:0] p4 = d[4] * C4;
    wire signed [31:0] p5 = d[5] * C5;
    wire signed [31:0] p6 = d[6] * C6;
    wire signed [31:0] p7 = d[7] * C7;

    function [31:0] compressor_carry;
        input [31:0] a;
        input [31:0] b;
        input [31:0] c;
        begin
            compressor_carry = ((a & b) | (a & c) | (b & c)) << 1;
        end
    endfunction

    // 8 to 6, with p6 and p7 carried directly to the next level.
    wire [31:0] sum_1a = p0 ^ p1 ^ p2;
    wire [31:0] carry_1a = compressor_carry(p0, p1, p2);
    wire [31:0] sum_1b = p3 ^ p4 ^ p5;
    wire [31:0] carry_1b = compressor_carry(p3, p4, p5);

    // 6 to 4.
    wire [31:0] sum_2a = sum_1a ^ carry_1a ^ p6;
    wire [31:0] carry_2a = compressor_carry(sum_1a, carry_1a, p6);
    wire [31:0] sum_2b = sum_1b ^ carry_1b ^ p7;
    wire [31:0] carry_2b = compressor_carry(sum_1b, carry_1b, p7);

    // 4 to 3, with carry_2b carried directly to the next level.
    wire [31:0] sum_3 = sum_2a ^ carry_2a ^ sum_2b;
    wire [31:0] carry_3 = compressor_carry(sum_2a, carry_2a, sum_2b);

    // 3 to 2, followed by one addition modulo 2^32.
    wire [31:0] sum_4 = sum_3 ^ carry_3 ^ carry_2b;
    wire [31:0] carry_4 = compressor_carry(sum_3, carry_3, carry_2b);
    wire [31:0] fir_sum = sum_4 + carry_4;

    assign y_out = y_reg;

    always @(posedge clk) begin
        if (rst) begin
            for (i = 0; i < 8; i = i + 1)
                d[i] <= 16'sd0;
            y_reg <= 32'sd0;
        end else begin
            d[0] <= x_in;
            for (i = 1; i < 8; i = i + 1)
                d[i] <= d[i-1];
            y_reg <= fir_sum;
        end
    end
endmodule