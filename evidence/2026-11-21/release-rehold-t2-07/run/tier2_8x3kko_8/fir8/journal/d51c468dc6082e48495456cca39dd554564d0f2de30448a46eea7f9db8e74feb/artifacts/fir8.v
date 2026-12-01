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
    reg signed [31:0] y_reg;
    integer i;

    (* use_dsp = "yes" *) wire signed [31:0] p0, p1, p2, p3, p4, p5, p6, p7;
    assign p0 = d[0] * C0;
    assign p1 = d[1] * C1;
    assign p2 = d[2] * C2;
    assign p3 = d[3] * C3;
    assign p4 = d[4] * C4;
    assign p5 = d[5] * C5;
    assign p6 = d[6] * C6;
    assign p7 = d[7] * C7;

    // Each compressor emits an XOR sum and a shifted majority carry.
    // The two words preserve the input sum modulo 2^32.
    function [63:0] compress;
        input [31:0] a, b, c;
        reg [31:0] sum_bits, carry_bits;
        begin
            sum_bits   = a ^ b ^ c;
            carry_bits = (a & b) | (a & c) | (b & c);
            compress   = {sum_bits, carry_bits[30:0], 1'b0};
        end
    endfunction

    wire [31:0] sum_10, carry_10, sum_11, carry_11;
    wire [31:0] sum_20, carry_20, sum_21, carry_21;
    wire [31:0] sum_3, carry_3;
    wire [31:0] sum_4, carry_4;
    wire [31:0] result;

    // 8 to 6, with p6 and p7 passed through.
    assign {sum_10, carry_10} = compress(p0, p1, p2);
    assign {sum_11, carry_11} = compress(p3, p4, p5);

    // 6 to 4.
    assign {sum_20, carry_20} = compress(sum_10, carry_10, p6);
    assign {sum_21, carry_21} = compress(sum_11, carry_11, p7);

    // 4 to 3, with carry_21 passed through, then 3 to 2.
    assign {sum_3, carry_3} = compress(sum_20, carry_20, sum_21);
    assign {sum_4, carry_4} = compress(sum_3, carry_3, carry_21);

    // Compute local sums in parallel and select them with byte carry lookahead.
    wire [2:0] byte_generate;
    wire [2:1] byte_propagate;
    wire [3:1] byte_cin;

    assign byte_cin[1] = byte_generate[0];
    assign byte_cin[2] = byte_generate[1]
                       | (byte_propagate[1] & byte_generate[0]);
    assign byte_cin[3] = byte_generate[2]
                       | (byte_propagate[2] & byte_generate[1])
                       | (byte_propagate[2] & byte_propagate[1] & byte_generate[0]);

    genvar byte_index;
    generate
        for (byte_index = 0; byte_index < 4; byte_index = byte_index + 1) begin : add_byte
            wire [7:0] a, b;
            wire [7:0] sum_zero;

            assign a = sum_4[8*byte_index +: 8];
            assign b = carry_4[8*byte_index +: 8];

            if (byte_index < 3) begin : generate_carry
                (* use_dsp = "no" *) wire [8:0] local_sum;
                assign local_sum = {1'b0, a} + {1'b0, b};
                assign {byte_generate[byte_index], sum_zero} = local_sum;
            end else begin : discard_carry
                (* use_dsp = "no" *) wire [7:0] local_sum;
                assign local_sum = a + b;
                assign sum_zero = local_sum;
            end

            if (byte_index > 0 && byte_index < 3) begin : propagate_carry
                assign byte_propagate[byte_index] = &(a | b);
            end

            if (byte_index == 0) begin : low_byte
                assign result[7:0] = sum_zero;
            end else begin : select_sum
                (* use_dsp = "no" *) wire [8:0] sum_with_carry;
                assign sum_with_carry = {a, 1'b1} + {b, 1'b1};
                assign result[8*byte_index +: 8] =
                    byte_cin[byte_index] ? sum_with_carry[8:1] : sum_zero;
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
            y_reg <= result;
        end
    end

    // Hand-derived signed convolution checks, with no simulator run.
    // Use coefficients (-32768, -32767, -32766, -32765, -32764, -3, 7, -1).
    // Apply reset, five -32768 samples, +32767, reset, +32767, then zero.
    // Expected outputs after each rising edge, in hex:
    // 00000000 00000000 40000000 7fff8000 bffe8000
    // fffd0000 3ffb0000 00000000 00000000 c0008000
    // The sixth non-reset edge wraps the full sum 0x13ffb0000.
    // Swapping taps 0 and 1 gives 3fff8000 in place of 40000000.
    // Clearing bit 31 changes bffe8000, and a one-edge delay gives
    // 00000000 at the first edge expecting 40000000.
endmodule