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
    wire signed [47:0] partial_sum [0:7];

    // After edge n, tap k contains the sum of Cj*x[n-1-(j-k)]
    // for j=k through 7, with samples at or before the last reset zeroed.
    // The low 32 bits therefore match direct convolution modulo 2^32.
    // DSP register and cascade mapping, simulation, routed timing, and
    // evaluator acceptance remain to be verified before promotion.
    genvar k;
    generate
        for (k = 0; k < 8; k = k + 1) begin : tap
            localparam signed [15:0] COEFF =
                (k == 0) ? C0 :
                (k == 1) ? C1 :
                (k == 2) ? C2 :
                (k == 3) ? C3 :
                (k == 4) ? C4 :
                (k == 5) ? C5 :
                (k == 6) ? C6 : C7;

            (* use_dsp = "yes" *) reg signed [31:0] product_reg;
            (* use_dsp = "yes" *) reg signed [47:0] sum_reg;
            wire signed [47:0] cascade_in;

            if (k == 7) begin : first_stage
                assign cascade_in = 48'sd0;
            end else begin : chained_stage
                assign cascade_in = partial_sum[k+1];
            end

            always @(posedge clk) begin
                if (rst) begin
                    product_reg <= 32'sd0;
                    sum_reg     <= 48'sd0;
                end else begin
                    product_reg <= x_in * COEFF;
                    sum_reg     <= product_reg + cascade_in;
                end
            end

            assign partial_sum[k] = sum_reg;
        end
    endgenerate

    assign y_out = partial_sum[0][31:0];
endmodule