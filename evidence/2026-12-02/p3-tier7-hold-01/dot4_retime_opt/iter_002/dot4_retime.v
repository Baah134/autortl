`timescale 1ns/1ps
// @latency 4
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
    reg signed [33:0] s2, s3;
    reg v1, v2, v3;

    wire signed [31:0] p0 = ra0 * rb0;
    wire signed [31:0] p1 = ra1 * rb1;
    wire signed [31:0] p2 = ra2 * rb2;
    wire signed [31:0] p3 = ra3 * rb3;
    wire signed [32:0] pair_lo = p0 + p1;
    wire signed [32:0] pair_hi = p2 + p3;
    wire signed [33:0] pair_lo_ext = {{1{pair_lo[32]}}, pair_lo};
    wire signed [33:0] pair_hi_ext = {{1{pair_hi[32]}}, pair_hi};

    always @(posedge clk) begin
        ra0 <= a0; ra1 <= a1; ra2 <= a2; ra3 <= a3;
        rb0 <= b0; rb1 <= b1; rb2 <= b2; rb3 <= b3;
        s2 <= pair_lo_ext + pair_hi_ext;
        s3 <= s2;
        y  <= s3;
    end

    always @(posedge clk) begin
        if (rst) begin
            v1 <= 1'b0; v2 <= 1'b0; v3 <= 1'b0; out_valid <= 1'b0;
        end else begin
            v1 <= in_valid; v2 <= v1; v3 <= v2; out_valid <= v3;
        end
    end
endmodule