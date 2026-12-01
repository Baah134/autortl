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
    localparam [127:0] COEFFICIENTS = {C7, C6, C5, C4, C3, C2, C1, C0};

    // Vivado inference determines the DSP count, register configuration,
    // and cascade routing. Iteration 3 comparison, independent simulation,
    // and mutant testing remain unverified.
    wire signed [47:0] tap_state [0:8];
    wire signed [47:0] first_tap;

    assign tap_state[8] = 48'sd0;
    assign first_tap = tap_state[0];
    assign y_out = first_tap[31:0];

    genvar tap;
    generate
        for (tap = 0; tap < 8; tap = tap + 1) begin : gen_tap
            localparam signed [15:0] COEFFICIENT = COEFFICIENTS[16*tap +: 16];

            (* use_dsp = "yes" *) reg signed [31:0] product;
            (* use_dsp = "yes" *) reg signed [47:0] result;

            assign tap_state[tap] = result;

            // The product replaces the delayed sample at this tap.
            // Each sum consumes the preceding edge's product and next-tap
            // result. The low 32 bits retain modulo-2^32 arithmetic.
            always @(posedge clk) begin
                if (rst) begin
                    product <= 32'sd0;
                    result  <= 48'sd0;
                end else begin
                    product <= x_in * COEFFICIENT;
                    result  <= product + tap_state[tap+1];
                end
            end
        end
    endgenerate
endmodule