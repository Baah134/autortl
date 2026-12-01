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
    reg signed [15:0] d [0:0];

    (* use_dsp = "yes" *) reg signed [31:0] sum1, sum2, sum3, sum4;
    (* use_dsp = "yes" *) reg signed [31:0] sum5, sum6, sum7;
    (* use_dsp = "yes" *) reg signed [31:0] y_reg;

    assign y_out = y_reg;

    // Expanding the prior-stage sums gives the signed convolution
    // modulo 2^32, with C0 applied to the sample captured one edge earlier.
    // The supplied routed report covers the baseline. Candidate timing is unverified.
    always @(posedge clk) begin
        if (rst) begin
            d[0]  <= 16'sd0;
            sum1  <= 32'sd0;
            sum2  <= 32'sd0;
            sum3  <= 32'sd0;
            sum4  <= 32'sd0;
            sum5  <= 32'sd0;
            sum6  <= 32'sd0;
            sum7  <= 32'sd0;
            y_reg <= 32'sd0;
        end else begin
            d[0]  <= x_in;
            sum7  <= d[0] * C7;
            sum6  <= d[0] * C6 + sum7;
            sum5  <= d[0] * C5 + sum6;
            sum4  <= d[0] * C4 + sum5;
            sum3  <= d[0] * C3 + sum4;
            sum2  <= d[0] * C2 + sum3;
            sum1  <= d[0] * C1 + sum2;
            y_reg <= d[0] * C0 + sum1;
        end
    end
endmodule