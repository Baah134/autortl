`timescale 1ns/1ps
// @latency 1
module fir8 (
    input  wire               clk,
    input  wire               rst,
    input  wire signed [15:0] x_in,
    output wire signed [31:0] y_out
);
    parameter signed [15:0] C0 = 16'd3,  C1 = 16'd7,
                            C2 = 16'd12, C3 = 16'd18,
                            C4 = 16'd18, C5 = 16'd12,
                            C6 = 16'd7,  C7 = 16'd3;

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

    function [31:0] carry_row;
        input [31:0] a;
        input [31:0] b;
        input [31:0] c;
        begin
            carry_row = ((a & b) | (a & c) | (b & c)) << 1;
        end
    endfunction

    // Each compressor preserves the sum modulo 2^32.
    // Eight rows to six, with p6 and p7 passed through.
    wire [31:0] sum_10   = p0 ^ p1 ^ p2;
    wire [31:0] carry_10 = carry_row(p0, p1, p2);
    wire [31:0] sum_11   = p3 ^ p4 ^ p5;
    wire [31:0] carry_11 = carry_row(p3, p4, p5);

    // Six rows to four.
    wire [31:0] sum_20   = sum_10 ^ carry_10 ^ p6;
    wire [31:0] carry_20 = carry_row(sum_10, carry_10, p6);
    wire [31:0] sum_21   = sum_11 ^ carry_11 ^ p7;
    wire [31:0] carry_21 = carry_row(sum_11, carry_11, p7);

    // Four rows to three, with carry_21 passed through.
    wire [31:0] sum_30   = sum_20 ^ carry_20 ^ sum_21;
    wire [31:0] carry_30 = carry_row(sum_20, carry_20, sum_21);

    // Three rows to two.
    wire [31:0] sum_40   = sum_30 ^ carry_30 ^ carry_21;
    wire [31:0] carry_40 = carry_row(sum_30, carry_30, carry_21);

    (* use_dsp = "no" *) wire [31:0] fir_sum = sum_40 + carry_40;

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

    // Candidate simulation and routed timing remain unverified.
endmodule