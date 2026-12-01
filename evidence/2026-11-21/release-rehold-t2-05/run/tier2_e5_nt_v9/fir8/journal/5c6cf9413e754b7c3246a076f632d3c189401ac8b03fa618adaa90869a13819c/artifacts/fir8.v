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
    (* use_dsp = "yes" *) reg signed [31:0] product0, product1, product2, product3;
    (* use_dsp = "yes" *) reg signed [31:0] product4, product5, product6, product7;

    (* use_dsp = "no" *) reg signed [31:0] sum1, sum2, sum3, sum4;
    (* use_dsp = "no" *) reg signed [31:0] sum5, sum6, sum7;
    (* use_dsp = "no" *) reg signed [31:0] y_reg;

    assign y_out = y_reg;

    function [31:0] add_sections;
        input [31:0] a;
        input [31:0] b;
        reg [8:0] zero0, zero1, zero2;
        reg [7:0] zero3;
        reg [7:0] one1, one2, one3;
        reg propagate1, propagate2;
        reg carry1, carry2, carry3;
        begin
            // Each low byte sum also produces its section generate bit.
            zero0 = {1'b0, a[7:0]}   + {1'b0, b[7:0]};
            zero1 = {1'b0, a[15:8]}  + {1'b0, b[15:8]};
            zero2 = {1'b0, a[23:16]} + {1'b0, b[23:16]};
            zero3 = a[31:24] + b[31:24];

            one1 = a[15:8]  + b[15:8]  + 8'd1;
            one2 = a[23:16] + b[23:16] + 8'd1;
            one3 = a[31:24] + b[31:24] + 8'd1;

            propagate1 = &(a[15:8] ^ b[15:8]);
            propagate2 = &(a[23:16] ^ b[23:16]);

            // Look ahead across the lower sections before selecting each byte.
            carry1 = zero0[8];
            carry2 = zero1[8] | (propagate1 & zero0[8]);
            carry3 = zero2[8] | (propagate2 & zero1[8])
                              | (propagate2 & propagate1 & zero0[8]);

            add_sections = {
                (carry3 ? one3 : zero3),
                (carry2 ? one2 : zero2[7:0]),
                (carry1 ? one1 : zero1[7:0]),
                zero0[7:0]
            };
        end
    endfunction

    always @(posedge clk) begin
        if (rst) begin
            product0 <= 32'sd0;
            product1 <= 32'sd0;
            product2 <= 32'sd0;
            product3 <= 32'sd0;
            product4 <= 32'sd0;
            product5 <= 32'sd0;
            product6 <= 32'sd0;
            product7 <= 32'sd0;
            sum1     <= 32'sd0;
            sum2     <= 32'sd0;
            sum3     <= 32'sd0;
            sum4     <= 32'sd0;
            sum5     <= 32'sd0;
            sum6     <= 32'sd0;
            sum7     <= 32'sd0;
            y_reg    <= 32'sd0;
        end else begin
            product0 <= x_in * C0;
            product1 <= x_in * C1;
            product2 <= x_in * C2;
            product3 <= x_in * C3;
            product4 <= x_in * C4;
            product5 <= x_in * C5;
            product6 <= x_in * C6;
            product7 <= x_in * C7;

            sum7  <= product7;
            sum6  <= add_sections(product6, sum7);
            sum5  <= add_sections(product5, sum6);
            sum4  <= add_sections(product4, sum5);
            sum3  <= add_sections(product3, sum4);
            sum2  <= add_sections(product2, sum3);
            sum1  <= add_sections(product1, sum2);
            y_reg <= add_sections(product0, sum1);
        end
    end
endmodule