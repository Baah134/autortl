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

    // Let p1 and p6 enter at the second compressor level.
    assign {sum1a, carry1a} = compress3(p0, p2, p3);
    assign {sum1b, carry1b} = compress3(p4, p5, p7);
    assign {sum2a, carry2a} = compress3(sum1a, carry1a, p1);
    assign {sum2b, carry2b} = compress3(sum1b, carry1b, p6);
    assign {sum3, carry3} = compress3(sum2a, carry2a, sum2b);
    assign {sum4, carry4} = compress3(sum3, carry3, carry2b);

    (* use_dsp = "no" *) wire [8:0] low_sum, mid_sum1, mid_sum2;
    (* use_dsp = "no" *) wire [31:0] total;
    wire propagate1, propagate2;
    wire carry8, carry16, carry24;

    // Compute byte carries in parallel and keep the final add modulo 2^32.
    assign low_sum  = {1'b0, sum4[7:0]}   + {1'b0, carry4[7:0]};
    assign mid_sum1 = {1'b0, sum4[15:8]}  + {1'b0, carry4[15:8]};
    assign mid_sum2 = {1'b0, sum4[23:16]} + {1'b0, carry4[23:16]};
    assign propagate1 = &(sum4[15:8] ^ carry4[15:8]);
    assign propagate2 = &(sum4[23:16] ^ carry4[23:16]);

    assign carry8  = low_sum[8];
    assign carry16 = mid_sum1[8] | (propagate1 & carry8);
    assign carry24 = mid_sum2[8] | (propagate2 & mid_sum1[8])
                                 | (propagate2 & propagate1 & carry8);

    assign total[7:0]   = low_sum[7:0];
    assign total[15:8]  = sum4[15:8]  + carry4[15:8]  + {7'b0, carry8};
    assign total[23:16] = sum4[23:16] + carry4[23:16] + {7'b0, carry16};
    assign total[31:24] = sum4[31:24] + carry4[31:24] + {7'b0, carry24};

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

    // Simulation and routed setup and hold timing are unverified.
endmodule