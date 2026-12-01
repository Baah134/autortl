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

    wire signed [31:0] p0, p1, p2, p3, p4, p5, p6, p7;
    assign p0 = d[0] * C0;
    assign p1 = d[1] * C1;
    assign p2 = d[2] * C2;
    assign p3 = d[3] * C3;
    assign p4 = d[4] * C4;
    assign p5 = d[5] * C5;
    assign p6 = d[6] * C6;
    assign p7 = d[7] * C7;

    function [63:0] compress3;
        input [31:0] a, b, c;
        reg [31:0] majority;
        begin
            majority = (a & b) | (a & c) | (b & c);
            compress3 = {a ^ b ^ c, majority[30:0], 1'b0};
        end
    endfunction

    wire [31:0] sum10, carry10, sum11, carry11;
    wire [31:0] sum20, carry20, sum21, carry21;
    wire [31:0] sum30, carry30;
    wire [31:0] sum40, carry40;
    (* use_dsp = "no" *) wire [31:0] total;

    // 8 to 6, with p6 and p7 passed through.
    assign {sum10, carry10} = compress3(p0, p1, p2);
    assign {sum11, carry11} = compress3(p3, p4, p5);

    // 6 to 4.
    assign {sum20, carry20} = compress3(sum10, sum11, p6);
    assign {sum21, carry21} = compress3(carry10, carry11, p7);

    // 4 to 3, with carry21 passed through, then 3 to 2.
    assign {sum30, carry30} = compress3(sum20, carry20, sum21);
    assign {sum40, carry40} = compress3(sum30, carry30, carry21);

    // Compute byte carries in parallel with the local sums.
    wire [2:0] byte_generate;
    wire [2:1] byte_propagate;
    wire [3:1] byte_carry;

    assign byte_carry[1] = byte_generate[0];
    assign byte_carry[2] = byte_generate[1]
                         | (byte_propagate[1] & byte_generate[0]);
    assign byte_carry[3] = byte_generate[2]
                         | (byte_propagate[2] & byte_generate[1])
                         | (byte_propagate[2] & byte_propagate[1]
                                              & byte_generate[0]);

    genvar byte_idx;
    generate
        for (byte_idx = 0; byte_idx < 4; byte_idx = byte_idx + 1) begin : byte_add
            wire [7:0] a, b;
            (* use_dsp = "no" *) wire [8:0] sum_without_carry;

            assign a = sum40[8*byte_idx +: 8];
            assign b = carry40[8*byte_idx +: 8];
            assign sum_without_carry = {1'b0, a} + {1'b0, b};

            if (byte_idx < 3) begin : generate_carry
                assign byte_generate[byte_idx] = sum_without_carry[8];
            end

            if (byte_idx > 0 && byte_idx < 3) begin : propagate_carry
                assign byte_propagate[byte_idx] = &(a ^ b);
            end

            if (byte_idx == 0) begin : low_byte
                assign total[7:0] = sum_without_carry[7:0];
            end else begin : upper_byte
                (* use_dsp = "no" *) wire [7:0] sum_with_carry;

                // Complemented operands give a + b + 1 modulo 256.
                assign sum_with_carry = ~((~a) + (~b));
                assign total[8*byte_idx +: 8] = byte_carry[byte_idx]
                                             ? sum_with_carry
                                             : sum_without_carry[7:0];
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
            y_reg <= total;
        end
    end
endmodule