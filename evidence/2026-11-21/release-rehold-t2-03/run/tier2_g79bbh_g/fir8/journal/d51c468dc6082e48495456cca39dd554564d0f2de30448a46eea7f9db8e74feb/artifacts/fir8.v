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

    wire signed [31:0] p0, p1, p2, p3, p4, p5, p6, p7;
    assign p0 = d[0] * C0;
    assign p1 = d[1] * C1;
    assign p2 = d[2] * C2;
    assign p3 = d[3] * C3;
    assign p4 = d[4] * C4;
    assign p5 = d[5] * C5;
    assign p6 = d[6] * C6;
    assign p7 = d[7] * C7;

    // Return the sum bits and shifted carry bits modulo 2^32.
    function [63:0] compress3;
        input [31:0] a, b, c;
        reg [31:0] carry;
        begin
            carry = (a & b) | (a & c) | (b & c);
            compress3 = {a ^ b ^ c, carry[30:0], 1'b0};
        end
    endfunction

    wire [31:0] sum1a, carry1a, sum1b, carry1b;
    wire [31:0] sum2a, carry2a, sum2b, carry2b;
    wire [31:0] sum3, carry3;
    wire [31:0] sum4, carry4;
    (* use_dsp = "no" *) wire [31:0] fir_sum;

    // 8 to 6, with p6 and p7 forwarded.
    assign {sum1a, carry1a} = compress3(p0, p1, p2);
    assign {sum1b, carry1b} = compress3(p3, p4, p5);

    // 6 to 4.
    assign {sum2a, carry2a} = compress3(sum1a, carry1a, p6);
    assign {sum2b, carry2b} = compress3(sum1b, carry1b, p7);

    // 4 to 3, with carry2b forwarded, then 3 to 2.
    assign {sum3, carry3} = compress3(sum2a, carry2a, sum2b);
    assign {sum4, carry4} = compress3(sum3, carry3, carry2b);

    // Compute byte sums in parallel and select using group carry lookahead.
    wire [2:0] group_generate;
    wire [2:1] group_propagate;
    wire [3:1] byte_carry;
    (* use_dsp = "no" *) wire [8:0] low_sum;

    assign low_sum = {1'b0, sum4[7:0]} + {1'b0, carry4[7:0]};
    assign fir_sum[7:0] = low_sum[7:0];
    assign group_generate[0] = low_sum[8];

    assign byte_carry[1] = group_generate[0];
    assign byte_carry[2] = group_generate[1]
                         | (group_propagate[1] & group_generate[0]);
    assign byte_carry[3] = group_generate[2]
                         | (group_propagate[2] & group_generate[1])
                         | (group_propagate[2] & group_propagate[1]
                            & group_generate[0]);

    genvar byte_index;
    generate
        for (byte_index = 1; byte_index < 4; byte_index = byte_index + 1) begin : add_byte
            wire [7:0] a, b;
            (* use_dsp = "no" *) wire [8:0] sum_zero;
            (* use_dsp = "no" *) wire [7:0] sum_one;

            assign a = sum4[8*byte_index +: 8];
            assign b = carry4[8*byte_index +: 8];
            assign sum_zero = {1'b0, a} + {1'b0, b};
            assign sum_one = a + b + 8'd1;
            assign fir_sum[8*byte_index +: 8] =
                byte_carry[byte_index] ? sum_one : sum_zero[7:0];

            if (byte_index < 3) begin : carry_terms
                assign group_generate[byte_index] = sum_zero[8];
                assign group_propagate[byte_index] = &(a ^ b);
            end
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
endmodule