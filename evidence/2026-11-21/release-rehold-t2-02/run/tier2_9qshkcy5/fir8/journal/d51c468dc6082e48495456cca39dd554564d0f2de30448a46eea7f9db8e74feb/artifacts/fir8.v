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
    wire [31:0] sum_10   = p0 ^ p1 ^ p2;
    wire [31:0] carry_10 = carry_row(p0, p1, p2);
    wire [31:0] sum_11   = p3 ^ p4 ^ p5;
    wire [31:0] carry_11 = carry_row(p3, p4, p5);

    wire [31:0] sum_20   = sum_10 ^ carry_10 ^ p6;
    wire [31:0] carry_20 = carry_row(sum_10, carry_10, p6);
    wire [31:0] sum_21   = sum_11 ^ carry_11 ^ p7;
    wire [31:0] carry_21 = carry_row(sum_11, carry_11, p7);

    wire [31:0] sum_30   = sum_20 ^ carry_20 ^ sum_21;
    wire [31:0] carry_30 = carry_row(sum_20, carry_20, sum_21);

    wire [31:0] sum_40   = sum_30 ^ carry_30 ^ carry_21;
    wire [31:0] carry_40 = carry_row(sum_30, carry_30, carry_21);

    // Compute byte sums in parallel and select them with group carry lookahead.
    wire [31:0] fir_sum;
    wire [2:0] group_generate;
    wire [2:1] group_propagate;
    wire [3:0] group_carry;

    assign group_carry[0] = 1'b0;
    assign group_carry[1] = group_generate[0];
    assign group_carry[2] = group_generate[1]
                          | (group_propagate[1] & group_generate[0]);
    assign group_carry[3] = group_generate[2]
                          | (group_propagate[2] & group_generate[1])
                          | (group_propagate[2] & group_propagate[1]
                             & group_generate[0]);

    genvar byte_index;
    generate
        for (byte_index = 0; byte_index < 4; byte_index = byte_index + 1) begin : final_add
            wire [7:0] a = sum_40[8*byte_index +: 8];
            wire [7:0] b = carry_40[8*byte_index +: 8];
            (* use_dsp = "no" *) wire [8:0] sum_zero = {1'b0, a} + {1'b0, b};
            (* use_dsp = "no" *) wire [7:0] sum_one = a + b + 8'd1;

            if (byte_index < 3) begin : gen_carry
                assign group_generate[byte_index] = sum_zero[8];
            end
            if (byte_index > 0 && byte_index < 3) begin : gen_propagate
                assign group_propagate[byte_index] = &(a | b);
            end

            assign fir_sum[8*byte_index +: 8] =
                group_carry[byte_index] ? sum_one : sum_zero[7:0];
        end
    endgenerate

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

    // Candidate simulation and routed setup and hold timing remain unverified.
endmodule