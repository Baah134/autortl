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

    wire signed [24:0] sample_operand;
    wire signed [47:0] tap_state [0:8];

    assign sample_operand = {{9{x_in[15]}}, x_in};
    assign tap_state[8] = 48'sd0;
    assign y_out = tap_state[0][31:0];

    // DSP register placement and cascade routing depend on Vivado inference.
    // Candidate simulation and routed mapping have not been verified.
    genvar tap;
    generate
        for (tap = 0; tap < 8; tap = tap + 1) begin : gen_tap
            localparam signed [15:0] COEFFICIENT = COEFFICIENTS[16*tap +: 16];
            localparam signed [17:0] COEFFICIENT_OPERAND = COEFFICIENT;

            (* use_dsp = "yes" *) reg signed [42:0] product;
            (* use_dsp = "yes" *) reg signed [47:0] result;

            assign tap_state[tap] = result;

            always @(posedge clk) begin
                if (rst) begin
                    product <= 43'sd0;
                    result  <= 48'sd0;
                end else begin
                    // Capture the product on the original input-capture edge.
                    product <= sample_operand * COEFFICIENT_OPERAND;
                    // Both operands come from the preceding clock edge.
                    result  <= product + tap_state[tap+1];
                end
            end
        end
    endgenerate
endmodule