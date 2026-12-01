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
    wire signed [31:0] fir_sum;
    integer i;
    genvar tap, group_index, add_block;

    function [45:0] compress23;
        input [22:0] a;
        input [22:0] b;
        input [22:0] c;
        reg [22:0] carry;
        begin
            carry = ((a & b) | (a & c) | (b & c)) << 1;
            compress23 = {a ^ b ^ c, carry};
        end
    endfunction

    function [31:0] carry_row;
        input [31:0] a;
        input [31:0] b;
        input [31:0] c;
        begin
            carry_row = ((a & b) | (a & c) | (b & c)) << 1;
        end
    endfunction

    generate
        if ((C0 == 16'd3)  && (C1 == 16'd7)  &&
            (C2 == 16'd12) && (C3 == 16'd18) &&
            (C4 == 16'd18) && (C5 == 16'd12) &&
            (C6 == 16'd7)  && (C7 == 16'd3)) begin : default_coefficients
            wire signed [22:0] sample [0:7];
            wire [22:0] row [0:15];
            wire [22:0] level1 [0:10];
            wire [22:0] level2 [0:7];
            wire [22:0] level3 [0:5];
            wire [22:0] level4 [0:3];
            wire [22:0] level5 [0:2];
            wire [22:0] sum_row;
            wire [22:0] carry;
            wire [4:0] block_generate;
            wire [4:1] block_propagate;
            wire [5:0] block_carry;
            wire signed [22:0] exact_sum;

            for (tap = 0; tap < 8; tap = tap + 1) begin : extend_tap
                assign sample[tap] = {{7{d[tap][15]}}, d[tap]};
            end

            assign row[0]  = sample[0] << 1;
            assign row[1]  = sample[0];
            assign row[2]  = sample[1] << 3;
            assign row[3]  = ~sample[1];
            // Both complemented rows need +1. Their combined correction
            // fits in the zero low bits of this shifted row.
            assign row[4]  = (sample[2] << 3) | 23'd2;
            assign row[5]  = sample[2] << 2;
            assign row[6]  = sample[3] << 4;
            assign row[7]  = sample[3] << 1;
            assign row[8]  = sample[4] << 4;
            assign row[9]  = sample[4] << 1;
            assign row[10] = sample[5] << 3;
            assign row[11] = sample[5] << 2;
            assign row[12] = sample[6] << 3;
            assign row[13] = ~sample[6];
            assign row[14] = sample[7] << 1;
            assign row[15] = sample[7];

            for (group_index = 0; group_index < 5;
                 group_index = group_index + 1) begin : reduce_to_eleven
                assign {level1[2*group_index], level1[2*group_index+1]} =
                    compress23(row[3*group_index], row[3*group_index+1],
                               row[3*group_index+2]);
            end
            assign level1[10] = row[15];

            for (group_index = 0; group_index < 3;
                 group_index = group_index + 1) begin : reduce_to_eight
                assign {level2[2*group_index], level2[2*group_index+1]} =
                    compress23(level1[3*group_index], level1[3*group_index+1],
                               level1[3*group_index+2]);
            end
            assign level2[6] = level1[9];
            assign level2[7] = level1[10];

            assign {level3[0], level3[1]} =
                compress23(level2[0], level2[1], level2[6]);
            assign {level3[2], level3[3]} =
                compress23(level2[2], level2[3], level2[7]);
            assign level3[4] = level2[4];
            assign level3[5] = level2[5];

            assign {level4[0], level4[1]} =
                compress23(level3[0], level3[1], level3[4]);
            assign {level4[2], level4[3]} =
                compress23(level3[2], level3[3], level3[5]);

            assign {level5[0], level5[1]} =
                compress23(level4[0], level4[1], level4[2]);
            assign level5[2] = level4[3];

            assign {sum_row, carry} =
                compress23(level5[0], level5[1], level5[2]);

            // Compute local sums for both carry inputs in parallel with lookahead.
            assign block_carry[0] = 1'b0;
            for (add_block = 0; add_block < 5;
                 add_block = add_block + 1) begin : add_four_bits
                localparam LOW_BIT = 4 * add_block;
                wire [3:0] a;
                wire [3:0] b;
                (* use_dsp = "no" *) wire [4:0] sum_zero;

                assign a = sum_row[LOW_BIT +: 4];
                assign b = carry[LOW_BIT +: 4];
                assign sum_zero = {1'b0, a} + {1'b0, b};
                assign block_generate[add_block] = sum_zero[4];

                if (add_block == 0) begin : first_block
                    assign exact_sum[LOW_BIT +: 4] = sum_zero[3:0];
                end else begin : select_carry
                    (* use_dsp = "no" *) wire [4:0] sum_one;
                    assign sum_one = {a, 1'b1} + {b, 1'b1};
                    assign block_propagate[add_block] = &(a ^ b);
                    assign exact_sum[LOW_BIT +: 4] =
                        block_carry[add_block] ? sum_one[4:1] : sum_zero[3:0];
                end
            end

            assign block_carry[1] = block_generate[0];
            assign block_carry[2] = block_generate[1] |
                (block_propagate[1] & block_generate[0]);
            assign block_carry[3] = block_generate[2] |
                (block_propagate[2] & block_generate[1]) |
                ((&block_propagate[2:1]) & block_generate[0]);
            assign block_carry[4] = block_generate[3] |
                (block_propagate[3] & block_generate[2]) |
                ((&block_propagate[3:2]) & block_generate[1]) |
                ((&block_propagate[3:1]) & block_generate[0]);
            assign block_carry[5] = block_generate[4] |
                (block_propagate[4] & block_generate[3]) |
                ((&block_propagate[4:3]) & block_generate[2]) |
                ((&block_propagate[4:2]) & block_generate[1]) |
                ((&block_propagate[4:1]) & block_generate[0]);

            (* use_dsp = "no" *) wire [2:0] upper_sum_zero;
            (* use_dsp = "no" *) wire [3:0] upper_sum_one;
            assign upper_sum_zero = sum_row[22:20] + carry[22:20];
            assign upper_sum_one = {sum_row[22:20], 1'b1} + {carry[22:20], 1'b1};
            assign exact_sum[22:20] =
                block_carry[5] ? upper_sum_one[3:1] : upper_sum_zero;

            // The coefficient sum of 80 bounds the result to signed 23 bits.
            assign fir_sum = {{9{exact_sum[22]}}, exact_sum};
        end else begin : overridden_coefficients
            wire signed [31:0] p0 = d[0] * C0;
            wire signed [31:0] p1 = d[1] * C1;
            wire signed [31:0] p2 = d[2] * C2;
            wire signed [31:0] p3 = d[3] * C3;
            wire signed [31:0] p4 = d[4] * C4;
            wire signed [31:0] p5 = d[5] * C5;
            wire signed [31:0] p6 = d[6] * C6;
            wire signed [31:0] p7 = d[7] * C7;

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

            (* use_dsp = "no" *) wire [31:0] reduced_sum = sum_40 + carry_40;
            assign fir_sum = reduced_sum;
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

    // Independent reference checks, carry-chain mapping, and routed timing remain unverified.
endmodule