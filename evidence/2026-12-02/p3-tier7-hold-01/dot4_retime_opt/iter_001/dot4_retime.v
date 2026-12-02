`timescale 1ns/1ps
// @latency 4
// Four-term signed dot product with a fixed latency of four cycles.
module dot4_retime (
    input  wire               clk,
    input  wire               rst,
    input  wire               in_valid,
    input  wire signed [15:0] a0, a1, a2, a3,
    input  wire signed [15:0] b0, b1, b2, b3,
    output reg                out_valid,
    output reg  signed [33:0] y
);
    reg signed [15:0] ra0, ra1, ra2, ra3, rb0, rb1, rb2, rb3;
    reg signed [31:0] p0, p1, p2, p3;
    reg signed [33:0] s2a, s2b, s3;
    reg v1, v2, v3;

    always @(posedge clk) begin
        ra0 <= a0; ra1 <= a1; ra2 <= a2; ra3 <= a3;
        rb0 <= b0; rb1 <= b1; rb2 <= b2; rb3 <= b3;

        p0 <= ra0 * rb0;
        p1 <= ra1 * rb1;
        p2 <= ra2 * rb2;
        p3 <= ra3 * rb3;

        s2a <= {{2{p0[31]}}, p0} + {{2{p1[31]}}, p1};
        s2b <= {{2{p2[31]}}, p2} + {{2{p3[31]}}, p3};
        s3 <= s2a + s2b;
        y  <= s3;
    end

    always @(posedge clk) begin
        if (rst) begin
            v1 <= 1'b0;
            v2 <= 1'b0;
            v3 <= 1'b0;
            out_valid <= 1'b0;
        end else begin
            v1 <= in_valid;
            v2 <= v1;
            v3 <= v2;
            out_valid <= v3;
        end
    end
endmodule