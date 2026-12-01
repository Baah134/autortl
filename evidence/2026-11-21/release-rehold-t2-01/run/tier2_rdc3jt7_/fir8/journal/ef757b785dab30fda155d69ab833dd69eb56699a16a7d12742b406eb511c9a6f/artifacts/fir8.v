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
    reg signed [31:0] y_out_reg;
    integer i;

    wire signed [31:0] p0, p1, p2, p3, p4, p5, p6, p7;
    wire [31:0] sum_1a, carry_1a, sum_1b, carry_1b;
    wire [31:0] sum_2a, carry_2a, sum_2b, carry_2b;
    wire [31:0] sum_3, carry_3;
    wire [31:0] sum_4, carry_4;
    wire [31:0] final_sum;
    wire [2:0] block_generate;
    wire [2:1] block_propagate;
    wire [3:0] block_cin;
    genvar block;

    // Return the shifted carry and sum as two words modulo 2**32.
    function [63:0] compress3;
        input [31:0] a, b, c;
        reg [31:0] majority;
        begin
            majority = (a & b) | (a & c) | (b & c);
            compress3 = {majority[30:0], 1'b0, (a ^ b ^ c)};
        end
    endfunction

    assign p0 = d[0] * C0;
    assign p1 = d[1] * C1;
    assign p2 = d[2] * C2;
    assign p3 = d[3] * C3;
    assign p4 = d[4] * C4;
    assign p5 = d[5] * C5;
    assign p6 = d[6] * C6;
    assign p7 = d[7] * C7;

    // Layer 1 leaves p6 and p7 for layer 2.
    assign {carry_1a, sum_1a} = compress3(p0, p1, p2);
    assign {carry_1b, sum_1b} = compress3(p3, p4, p5);

    assign {carry_2a, sum_2a} = compress3(sum_1a, carry_1a, p6);
    assign {carry_2b, sum_2b} = compress3(sum_1b, carry_1b, p7);

    // Layer 3 leaves carry_2b for layer 4.
    assign {carry_3, sum_3} = compress3(sum_2a, carry_2a, sum_2b);
    assign {carry_4, sum_4} = compress3(sum_3, carry_3, carry_2b);

    // Compute the carries into the upper eight-bit blocks in parallel.
    assign block_cin[0] = 1'b0;
    assign block_cin[1] = block_generate[0];
    assign block_cin[2] = block_generate[1]
                        | (block_propagate[1] & block_generate[0]);
    assign block_cin[3] = block_generate[2]
                        | (block_propagate[2] & block_generate[1])
                        | (block_propagate[2] & block_propagate[1]
                           & block_generate[0]);

    generate
        for (block = 0; block < 4; block = block + 1) begin : output_add
            wire [7:0] a, b;
            wire [8:0] sum_with_cin;

            assign a = sum_4[8*block +: 8];
            assign b = carry_4[8*block +: 8];

            if (block < 3) begin : generate_carry
                assign block_generate[block] = (a > ~b);
            end
            if (block > 0 && block < 3) begin : propagate_carry
                assign block_propagate[block] = &(a ^ b);
            end

            // The low bit supplies the carry into the eight-bit sum.
            assign sum_with_cin = {a, 1'b1} + {b, block_cin[block]};
            assign final_sum[8*block +: 8] = sum_with_cin[8:1];
        end
    endgenerate

    assign y_out = y_out_reg;

    always @(posedge clk) begin
        if (rst) begin
            for (i = 0; i < 8; i = i + 1)
                d[i] <= 16'sd0;
            y_out_reg <= 32'sd0;
        end else begin
            d[0] <= x_in;
            for (i = 1; i < 8; i = i + 1)
                d[i] <= d[i-1];
            y_out_reg <= final_sum;
        end
    end

    // Frozen testbench, independent FIR checks, and routed timing were not run.
endmodule