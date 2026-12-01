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

    reg signed [15:0] q;
    (* use_dsp = "yes" *) reg signed [31:0] s1, s2, s3, s4, s5, s6, s7;
    (* use_dsp = "yes" *) reg signed [31:0] y_reg;

    assign y_out = y_reg;

    // Before each edge after reset, q matches the direct-form d[0].
    // Each sK holds the sum of Cj*d[j-K+1] for j=K through 7,
    // modulo 2^32. The nonblocking updates preserve this relation.
    always @(posedge clk) begin
        if (rst) begin
            q     <= 16'sd0;
            s1    <= 32'sd0;
            s2    <= 32'sd0;
            s3    <= 32'sd0;
            s4    <= 32'sd0;
            s5    <= 32'sd0;
            s6    <= 32'sd0;
            s7    <= 32'sd0;
            y_reg <= 32'sd0;
        end else begin
            q     <= x_in;
            s7    <= q * C7;
            s6    <= (q * C6) + s7;
            s5    <= (q * C5) + s6;
            s4    <= (q * C4) + s5;
            s3    <= (q * C3) + s4;
            s2    <= (q * C2) + s3;
            s1    <= (q * C1) + s2;
            y_reg <= (q * C0) + s1;
        end
    end

    // The harness controls post-route physical optimization.
    // Iteration 4 comparison, trial execution, and acceptance remain pending.
endmodule