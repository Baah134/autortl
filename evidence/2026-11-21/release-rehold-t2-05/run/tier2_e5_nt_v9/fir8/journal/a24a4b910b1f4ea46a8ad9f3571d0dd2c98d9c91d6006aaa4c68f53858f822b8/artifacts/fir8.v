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
    reg signed [31:0] product [0:7];
    reg        [31:0] tap_sum [1:7];
    reg        [31:0] tap_carry [1:7];
    reg signed [31:0] y_reg;

    wire [31:0] compressed_sum [0:6];
    wire [31:0] compressed_carry [0:6];
    wire [31:0] resolved_sum;
    wire [3:0] section_generate;
    wire [3:0] section_propagate;
    wire [3:0] section_cin;

    assign y_out = y_reg;

    always @(posedge clk) begin
        if (rst) begin
            product[0] <= 32'sd0;
            product[1] <= 32'sd0;
            product[2] <= 32'sd0;
            product[3] <= 32'sd0;
            product[4] <= 32'sd0;
            product[5] <= 32'sd0;
            product[6] <= 32'sd0;
            product[7] <= 32'sd0;
            tap_sum[7] <= 32'd0;
            tap_carry[7] <= 32'd0;
            y_reg <= 32'sd0;
        end else begin
            product[0] <= x_in * C0;
            product[1] <= x_in * C1;
            product[2] <= x_in * C2;
            product[3] <= x_in * C3;
            product[4] <= x_in * C4;
            product[5] <= x_in * C5;
            product[6] <= x_in * C6;
            product[7] <= x_in * C7;
            tap_sum[7] <= product[7];
            tap_carry[7] <= 32'd0;
            y_reg <= resolved_sum;
        end
    end

    genvar tap;
    generate
        for (tap = 0; tap < 7; tap = tap + 1) begin : compress_tap
            wire [31:0] majority;

            assign compressed_sum[tap] =
                product[tap] ^ tap_sum[tap+1] ^ tap_carry[tap+1];
            assign majority =
                (product[tap]    & tap_sum[tap+1]) |
                (product[tap]    & tap_carry[tap+1]) |
                (tap_sum[tap+1]  & tap_carry[tap+1]);
            assign compressed_carry[tap] = {majority[30:0], 1'b0};

            if (tap != 0) begin : register_pair
                always @(posedge clk) begin
                    if (rst) begin
                        tap_sum[tap] <= 32'd0;
                        tap_carry[tap] <= 32'd0;
                    end else begin
                        tap_sum[tap] <= compressed_sum[tap];
                        tap_carry[tap] <= compressed_carry[tap];
                    end
                end
            end
        end
    endgenerate

    assign section_cin[0] = 1'b0;
    assign section_cin[1] = section_generate[0];
    assign section_cin[2] = section_generate[1] |
                            (section_propagate[1] & section_generate[0]);
    assign section_cin[3] = section_generate[2] |
                            (section_propagate[2] & section_generate[1]) |
                            (section_propagate[2] & section_propagate[1] &
                             section_generate[0]);

    genvar section;
    generate
        for (section = 0; section < 4; section = section + 1) begin : select_byte
            wire [7:0] a;
            wire [7:0] b;
            wire [8:0] sum_cin_zero;
            wire [7:0] sum_cin_one;

            assign a = compressed_sum[0][8*section +: 8];
            assign b = compressed_carry[0][8*section +: 8];
            assign sum_cin_zero = {1'b0, a} + {1'b0, b};
            assign sum_cin_one = a + b + 8'd1;
            assign section_generate[section] = sum_cin_zero[8];
            assign section_propagate[section] = &(a ^ b);
            assign resolved_sum[8*section +: 8] =
                section_cin[section] ? sum_cin_one : sum_cin_zero[7:0];
        end
    endgenerate

    // Convolution reference, analytical verdict: equivalent modulo 2^32.
    // For each non-reset edge n, the output is sum(Ck*x[n-1-k], k=0..7).
    // A reset edge clears the output and invalidates all samples through that
    // edge. Such samples contribute zero to every later reference sum.
    // Each registered pair preserves its three-operand sum modulo 2^32, and
    // tap 7 starts the recurrence with its captured signed product.
    // With coefficients (-32768,-32768,-32768,-32768,32767,-1,0,1),
    // four consecutive -32768 samples sum to 2^32 on the following edge
    // after a zero history. A reset on the next edge clears all pending taps.
    // The separate reference simulation and frozen testbench were not run.
endmodule