`timescale 1ns/1ps
// @latency 1
module fir8 (
    input  wire               clk,
    input  wire               rst,
    input  wire signed [15:0] x_in,
    output wire signed [31:0] y_out
);
    parameter signed [15:0] C0 = 16'd3,
                            C1 = 16'd7,
                            C2 = 16'd12,
                            C3 = 16'd18,
                            C4 = 16'd18,
                            C5 = 16'd12,
                            C6 = 16'd7,
                            C7 = 16'd3;

    reg signed [15:0] d [0:7];
    reg signed [31:0] y_out_reg;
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

    // Return the sum row and shifted carry row modulo 2^32.
    function [63:0] compress3;
        input [31:0] a, b, c;
        reg   [31:0] carry;
        begin
            carry = (a & b) | (a & c) | (b & c);
            compress3 = {a ^ b ^ c, carry[30:0], 1'b0};
        end
    endfunction

    wire [31:0] sum1a, carry1a, sum1b, carry1b;
    wire [31:0] sum2a, carry2a, sum2b, carry2b;
    wire [31:0] sum3, carry3;
    wire [31:0] sum4, carry4;

    // Layer 1 leaves p6 and p7 for layer 2.
    assign {sum1a, carry1a} = compress3(p0, p1, p2);
    assign {sum1b, carry1b} = compress3(p3, p4, p5);

    // Layer 2 reduces six rows to four.
    assign {sum2a, carry2a} = compress3(sum1a, carry1a, p6);
    assign {sum2b, carry2b} = compress3(sum1b, carry1b, p7);

    // Layer 3 passes carry2b through to layer 4.
    assign {sum3, carry3} = compress3(sum2a, carry2a, sum2b);
    assign {sum4, carry4} = compress3(sum3, carry3, carry2b);

    // Form byte sums in parallel and look ahead across the byte boundaries.
    wire [8:0] byte0_sum, byte1_sum, byte2_sum;
    wire [7:0] byte3_sum;
    wire [7:0] byte1_sum_cin, byte2_sum_cin, byte3_sum_cin;
    wire propagate1, propagate2;
    wire carry8, carry16, carry24;
    wire [31:0] final_sum;

    assign byte0_sum = {1'b0, sum4[7:0]}   + {1'b0, carry4[7:0]};
    assign byte1_sum = {1'b0, sum4[15:8]}  + {1'b0, carry4[15:8]};
    assign byte2_sum = {1'b0, sum4[23:16]} + {1'b0, carry4[23:16]};
    assign byte3_sum = sum4[31:24] + carry4[31:24];

    assign byte1_sum_cin = sum4[15:8]  + carry4[15:8]  + 8'd1;
    assign byte2_sum_cin = sum4[23:16] + carry4[23:16] + 8'd1;
    assign byte3_sum_cin = sum4[31:24] + carry4[31:24] + 8'd1;

    assign propagate1 = &(sum4[15:8]  | carry4[15:8]);
    assign propagate2 = &(sum4[23:16] | carry4[23:16]);

    assign carry8  = byte0_sum[8];
    assign carry16 = byte1_sum[8] | (propagate1 & byte0_sum[8]);
    assign carry24 = byte2_sum[8] | (propagate2 & byte1_sum[8])
                   | (propagate2 & propagate1 & byte0_sum[8]);

    assign final_sum[7:0]   = byte0_sum[7:0];
    assign final_sum[15:8]  = carry8  ? byte1_sum_cin : byte1_sum[7:0];
    assign final_sum[23:16] = carry16 ? byte2_sum_cin : byte2_sum[7:0];
    assign final_sum[31:24] = carry24 ? byte3_sum_cin : byte3_sum;

    assign y_out = y_out_reg;

    always @(posedge clk) begin
        if (rst) begin
            for (i = 0; i < 8; i = i + 1)
                d[i] <= 16'sd0;
            y_out_reg <= 32'sd0;
        end else begin
            d[0] <= x_in;
            for (i = 1; i < 8; i = i + 1)
                d[i] <= d[i-1];
            y_out_reg <= final_sum;
        end
    end
endmodule