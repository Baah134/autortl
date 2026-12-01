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

    reg signed [15:0] d [0:7];
    reg signed [31:0] y_reg;
    integer i;

    (* use_dsp = "yes" *) wire signed [31:0] p0, p1, p2, p3;
    (* use_dsp = "yes" *) wire signed [31:0] p4, p5, p6, p7;

    assign p0 = d[0] * C0;
    assign p1 = d[1] * C1;
    assign p2 = d[2] * C2;
    assign p3 = d[3] * C3;
    assign p4 = d[4] * C4;
    assign p5 = d[5] * C5;
    assign p6 = d[6] * C6;
    assign p7 = d[7] * C7;

    // Each result packs a 32-bit sum and a 32-bit shifted carry.
    function [63:0] compress3;
        input [31:0] a, b, c;
        reg [31:0] majority;
        begin
            majority = (a & b) | (a & c) | (b & c);
            compress3 = {a ^ b ^ c, majority[30:0], 1'b0};
        end
    endfunction

    wire [31:0] sum1a, carry1a, sum1b, carry1b;
    wire [31:0] sum2a, carry2a, sum2b, carry2b;
    wire [31:0] sum3, carry3;
    wire [31:0] sum4, carry4;
    (* use_dsp = "no" *) wire [31:0] total;

    // Eight to six, with p6 and p7 passing through.
    assign {sum1a, carry1a} = compress3(p0, p1, p2);
    assign {sum1b, carry1b} = compress3(p3, p4, p5);

    // Six to four.
    assign {sum2a, carry2a} = compress3(sum1a, carry1a, p6);
    assign {sum2b, carry2b} = compress3(sum1b, carry1b, p7);

    // Four to three, then three to two.
    assign {sum3, carry3} = compress3(sum2a, carry2a, sum2b);
    assign {sum4, carry4} = compress3(sum3, carry3, carry2b);
    assign total = sum4 + carry4;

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

    // Direct-reference edge vector, evaluated by hand.
    // Set C1 to -32767 and all other coefficients to -32768.
    // After a reset edge, drive eight -32768 samples, then 32767,
    // then 0, then assert rst with x_in = 32767. Deassert rst
    // and drive 0 on the next edge. Expected outputs in edge order:
    // 00000000 (reset), 00000000, 40000000, 7fff8000, bfff8000,
    // ffff8000, 3fff8000, 7fff8000, bfff8000, ffff8000,
    // 80000000, 00000000 (reset), 00000000.
    // Reversing tap order gives 80000000 on the third sample edge.
    // Truncating products to 16 bits gives 00000000 on the second
    // sample edge. Using post-edge taps gives 40000000 on the first
    // sample edge. An extra cycle gives 00000000 on the second.
    // RTL simulation, mutation runs, and routed timing are unverified.
endmodule