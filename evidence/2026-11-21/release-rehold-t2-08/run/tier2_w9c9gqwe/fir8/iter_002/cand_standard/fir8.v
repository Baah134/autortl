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

    reg  signed [15:0] d [0:0];
    wire signed [31:0] tap_state [0:7];

    assign y_out = tap_state[0];

    always @(posedge clk) begin
        if (rst)
            d[0] <= 16'sd0;
        else
            d[0] <= x_in;
    end

    genvar tap;
    generate
        for (tap = 0; tap < 8; tap = tap + 1) begin : gen_tap
            localparam signed [15:0] COEFFICIENT = COEFFICIENTS[16*tap +: 16];

            wire signed [31:0] next_tap;
            (* use_dsp = "yes" *) reg signed [31:0] result;

            if (tap == 7) begin : gen_last
                assign next_tap = 32'sd0;
            end else begin : gen_next
                assign next_tap = tap_state[tap+1];
            end

            assign tap_state[tap] = result;

            // Each registered result wraps modulo 2^32.
            always @(posedge clk) begin
                if (rst)
                    result <= 32'sd0;
                else
                    result <= d[0] * COEFFICIENT + next_tap;
            end
        end
    endgenerate
endmodule