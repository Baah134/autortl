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

    localparam [127:0] COEFFICIENTS = {C0, C1, C2, C3, C4, C5, C6, C7};
    wire signed [47:0] partial_sum [0:8];

    assign partial_sum[0] = 48'sd0;
    assign y_out = partial_sum[8][31:0];

    genvar tap;
    generate
        for (tap = 0; tap < 8; tap = tap + 1) begin : gen_tap
            localparam signed [15:0] COEFFICIENT =
                COEFFICIENTS[16*tap +: 16];

            (* use_dsp = "yes" *) reg signed [31:0] product_reg;
            (* use_dsp = "yes" *) reg signed [47:0] sum_reg;

            assign partial_sum[tap+1] = sum_reg;

            always @(posedge clk) begin
                if (rst) begin
                    product_reg <= 32'sd0;
                    sum_reg     <= 48'sd0;
                end else begin
                    product_reg <= x_in * COEFFICIENT;
                    sum_reg     <= product_reg + partial_sum[tap];
                end
            end
        end
    endgenerate

    // A sample captured at edge n contributes through Ck at edge n+1+k.
    // The signed products fit in 32 bits. Taking the low 32 bits of the
    // registered sum gives the direct-form result modulo 2^32.
    //
    // Manual checks against direct form:
    // With C0..C7 = -32768, 32767, -3, 5, -7, 11, -13, 17,
    // a unit impulse gives zero on capture, then those eight values.
    // A reversed-tap mutant gives 17 at the first output edge.
    // An extra output register or a 16-bit product mutant gives zero
    // on the first output edge for x_in=-32768 and C0=-32768,
    // where the correct result is 32'h40000000.
    // With every tap set to -32768, eight consecutive -32768 samples
    // give 32'h00000000 one edge after the eighth sample. With 32767
    // as the next sample, the following result is 32'h00008000.
    // A midstream reset clears both banks on that edge. Subsequent
    // zero samples yield zero even if x_in was nonzero during reset.
    //
    // Exact DSP register packing and PCOUT/PCIN routing require Vivado
    // verification. Candidate simulation, mutant runs and timing are pending.
endmodule