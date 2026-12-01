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
    localparam [127:0] COEFFICIENTS = {C7, C6, C5, C4, C3, C2, C1, C0};
    wire [47:0] tap_state [0:7];

    assign y_out = tap_state[0][31:0];

    genvar tap;
    generate
        for (tap = 0; tap < 8; tap = tap + 1) begin : gen_tap
            localparam signed [15:0] COEFFICIENT = COEFFICIENTS[16*tap +: 16];

            (* use_dsp = "no" *) wire signed [31:0] product;
            reg [29:0] a_q;
            reg [17:0] b_q;
            wire [47:0] next_tap;
            (* use_dsp = "yes" *) reg [47:0] result;

            assign product = x_in * COEFFICIENT;
            assign tap_state[tap] = result;

            if (tap == 7) begin : gen_last
                assign next_tap = 48'd0;
            end else begin : gen_next
                assign next_tap = tap_state[tap+1];
            end

            // The low 32 bits of each sum implement modulo-2^32 arithmetic.
            always @(posedge clk) begin
                if (rst) begin
                    a_q    <= 30'd0;
                    b_q    <= 18'd0;
                    result <= 48'd0;
                end else begin
                    a_q    <= {16'd0, product[31:18]};
                    b_q    <= product[17:0];
                    result <= {a_q, b_q} + next_tap;
                end
            end
        end
    endgenerate

    // DSP register absorption, dedicated cascade routing, and timing require
    // confirmation from the fixed synthesis and implementation flow.
endmodule