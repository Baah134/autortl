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
    wire signed [31:0] fir_sum;
    integer i;

    function [45:0] compress23;
        input [22:0] a, b, c;
        reg [22:0] carry;
        begin
            carry = (a & b) | (a & c) | (b & c);
            compress23 = {a ^ b ^ c, carry[21:0], 1'b0};
        end
    endfunction

    function [63:0] compress3;
        input [31:0] a, b, c;
        reg [31:0] carry;
        begin
            carry = (a & b) | (a & c) | (b & c);
            compress3 = {a ^ b ^ c, carry[30:0], 1'b0};
        end
    endfunction

    generate
        if ((C0 === 16'd3)  && (C1 === 16'd7)  &&
            (C2 === 16'd12) && (C3 === 16'd18) &&
            (C4 === 16'd18) && (C5 === 16'd12) &&
            (C6 === 16'd7)  && (C7 === 16'd3)) begin : g_default
            (* use_dsp = "no" *) wire signed [16:0] pair07, pair16, pair25, pair34;
            wire signed [22:0] ext07, ext16, ext25, ext34;
            wire [22:0] term0, term1, term2, term3;
            wire [22:0] term4, term5, term6, term7;
            wire [22:0] sum1a, carry1a, sum1b, carry1b;
            wire [22:0] sum2a, carry2a, sum2b, carry2b;
            wire [22:0] sum3, carry3, sum4, carry4;
            wire [45:0] first_compression;
            (* use_dsp = "no" *) wire signed [22:0] narrow_sum;

            assign pair07 = d[0] + d[7];
            assign pair16 = d[1] + d[6];
            assign pair25 = d[2] + d[5];
            assign pair34 = d[3] + d[4];

            assign ext07 = pair07;
            assign ext16 = pair16;
            assign ext25 = pair25;
            assign ext34 = pair34;

            assign term0 = ext07 << 1;
            assign term1 = ext07;
            assign term2 = ext16 << 3;
            assign term3 = ~ext16;
            assign term4 = ext25 << 3;
            assign term5 = ext25 << 2;
            assign term6 = ext34 << 4;
            assign term7 = ext34 << 1;

            // Insert the two's-complement correction in the vacant carry bit.
            assign first_compression = compress23(term2, term3, term4);
            assign sum1a = first_compression[45:23];
            assign carry1a = {first_compression[22:1], 1'b1};
            assign {sum1b, carry1b} = compress23(term0, term1, term5);

            assign {sum2a, carry2a} = compress23(sum1a, carry1a, term6);
            assign {sum2b, carry2b} = compress23(sum1b, carry1b, term7);

            assign {sum3, carry3} = compress23(sum2a, carry2a, sum2b);
            assign {sum4, carry4} = compress23(sum3, carry3, carry2b);
            assign narrow_sum = sum4 + carry4;

            // The default coefficients sum to 80, so the result fits in 23 bits.
            assign fir_sum = {{9{narrow_sum[22]}}, narrow_sum};
        end else begin : g_override
            wire signed [31:0] p0, p1, p2, p3, p4, p5, p6, p7;
            wire [31:0] sum1a, carry1a, sum1b, carry1b;
            wire [31:0] sum2a, carry2a, sum2b, carry2b;
            wire [31:0] sum3, carry3, sum4, carry4;
            (* use_dsp = "no" *) wire [31:0] full_sum;

            assign p0 = d[0] * C0;
            assign p1 = d[1] * C1;
            assign p2 = d[2] * C2;
            assign p3 = d[3] * C3;
            assign p4 = d[4] * C4;
            assign p5 = d[5] * C5;
            assign p6 = d[6] * C6;
            assign p7 = d[7] * C7;

            assign {sum1a, carry1a} = compress3(p0, p1, p2);
            assign {sum1b, carry1b} = compress3(p3, p4, p5);

            assign {sum2a, carry2a} = compress3(sum1a, carry1a, p6);
            assign {sum2b, carry2b} = compress3(sum1b, carry1b, p7);

            assign {sum3, carry3} = compress3(sum2a, carry2a, sum2b);
            assign {sum4, carry4} = compress3(sum3, carry3, carry2b);
            assign full_sum = sum4 + carry4;
            assign fir_sum = full_sum;
        end
    endgenerate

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
            y_reg <= fir_sum;
        end
    end
endmodule