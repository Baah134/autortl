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
    genvar tap, group_index;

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

            (* use_dsp = "no" *) wire [8:0] low_sum_zero;
            (* use_dsp = "no" *) wire [8:0] middle_sum_zero;
            (* use_dsp = "no" *) wire [8:0] middle_sum;
            (* use_dsp = "no" *) wire [7:0] upper_sum;
            wire low_generate, middle_generate;
            wire low_propagate, middle_propagate;
            wire middle_carry_in, upper_carry_in;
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

            assign low_sum_zero =
                {1'b0, sum_row[7:0]} + {1'b0, carry[7:0]};
            assign middle_sum_zero =
                {1'b0, sum_row[15:8]} + {1'b0, carry[15:8]};

            assign low_generate = low_sum_zero[8];
            assign middle_generate = middle_sum_zero[8];
            assign low_propagate = &(sum_row[7:0] ^ carry[7:0]);
            assign middle_propagate = &(sum_row[15:8] ^ carry[15:8]);

            // The first block has a constant zero carry-in.
            assign middle_carry_in = low_generate | (low_propagate & 1'b0);
            assign upper_carry_in = middle_generate |
                                    (middle_propagate & low_generate);

            // The appended low bits inject carry-in using one addition per block.
            assign middle_sum =
                {sum_row[15:8], middle_carry_in} + {carry[15:8], 1'b1};
            assign upper_sum =
                {sum_row[22:16], upper_carry_in} + {carry[22:16], 1'b1};

            // The coefficient sum of 80 bounds the result to signed 23 bits.
            assign exact_sum = {upper_sum[7:1], middle_sum[8:1], low_sum_zero[7:0]};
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