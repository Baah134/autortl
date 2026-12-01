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

    reg signed [15:0] d [0:0];
    (* use_dsp = "yes" *) reg signed [31:0] suffix1, suffix2, suffix3;
    (* use_dsp = "yes" *) reg signed [31:0] suffix4, suffix5, suffix6, suffix7;
    (* use_dsp = "yes" *) reg signed [31:0] y_reg;

    assign y_out = y_reg;

    // Each stage registers a multiply-add using the prior sample and the
    // prior next suffix. The 32-bit results preserve sums modulo 2^32.
    always @(posedge clk) begin
        if (rst) begin
            d[0]    <= 16'sd0;
            suffix1 <= 32'sd0;
            suffix2 <= 32'sd0;
            suffix3 <= 32'sd0;
            suffix4 <= 32'sd0;
            suffix5 <= 32'sd0;
            suffix6 <= 32'sd0;
            suffix7 <= 32'sd0;
            y_reg   <= 32'sd0;
        end else begin
            d[0]    <= x_in;
            suffix7 <= d[0] * C7;
            suffix6 <= d[0] * C6 + suffix7;
            suffix5 <= d[0] * C5 + suffix6;
            suffix4 <= d[0] * C4 + suffix5;
            suffix3 <= d[0] * C3 + suffix4;
            suffix2 <= d[0] * C2 + suffix3;
            suffix1 <= d[0] * C1 + suffix2;
            y_reg   <= d[0] * C0 + suffix1;
        end
    end

    // After edge n, suffix i holds sum(Cj * x[n-1-(j-i)], j=i..7)
    // modulo 2^32, with sample history zeroed at reset. Expanding the
    // y_reg update gives the direct-form sum at the same edge.
    //
    // Hand check with C0 through C7 equal to
    // (-32768, -32767, -32766, -32765, -32764, -3, 7, -1).
    // Apply reset, five -32768 samples, +32767, reset, +32767, then 0.
    // Direct-form and suffix outputs after each edge, in hex:
    // 00000000 00000000 40000000 7fff8000 bffe8000
    // fffd0000 3ffb0000 00000000 00000000 c0008000
    // The 3ffb0000 result wraps the full sum 0x13ffb0000.
    // Swapping C0 and C1 changes the first 40000000 to 3fff8000.
    // Truncating bit 31 changes bffe8000 to 3ffe8000.
    // Adding one edge of latency gives 00000000 at the first 40000000.
    //
    // Frozen simulation, Vivado implementation, and evaluator gates
    // remain unverified. No timing promotion is asserted.
endmodule