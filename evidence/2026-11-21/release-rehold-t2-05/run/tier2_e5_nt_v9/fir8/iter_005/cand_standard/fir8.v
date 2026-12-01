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
    wire [47:0] partial_sum [0:8];

    assign partial_sum[8] = 48'd0;
    assign y_out = partial_sum[0][31:0];

    // After edge n, tap i contributes C_i * x_in[n-1-i] to y_out.
    // Both register stages clear on reset, discarding pending samples.
    // Taking the low 32 bits preserves wraparound even for eight products
    // of (-32768) * (-32768), whose full sum is 2^33.
    // Exact DSP packing, including the zero-fed tap, depends on synthesis.
    // Candidate simulation and routed timing are unverified.

    genvar tap;
    generate
        for (tap = 0; tap < 8; tap = tap + 1) begin : gen_tap
            localparam signed [15:0] COEFF =
                (tap == 0) ? C0 :
                (tap == 1) ? C1 :
                (tap == 2) ? C2 :
                (tap == 3) ? C3 :
                (tap == 4) ? C4 :
                (tap == 5) ? C5 :
                (tap == 6) ? C6 : C7;

            (* use_dsp = "no" *) wire signed [31:0] product;
            wire [47:0] extended_product;
            reg [29:0] a_reg;
            reg [17:0] b_reg;
            (* use_dsp = "yes" *) reg [47:0] p_reg;

            assign product = x_in * COEFF;
            assign extended_product = {{16{product[31]}}, product};
            assign partial_sum[tap] = p_reg;

            always @(posedge clk) begin
                if (rst) begin
                    a_reg <= 30'd0;
                    b_reg <= 18'd0;
                    p_reg <= 48'd0;
                end else begin
                    a_reg <= extended_product[47:18];
                    b_reg <= extended_product[17:0];
                    p_reg <= {a_reg, b_reg} + partial_sum[tap+1];
                end
            end
        end
    endgenerate
endmodule