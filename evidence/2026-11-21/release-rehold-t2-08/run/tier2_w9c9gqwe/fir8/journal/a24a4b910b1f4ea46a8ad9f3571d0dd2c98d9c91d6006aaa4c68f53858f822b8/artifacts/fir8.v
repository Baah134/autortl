`timescale 1ns/1ps
// @latency 1
(* use_dsp = "no" *)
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

    function [63:0] coefficient_magnitude;
        input signed [15:0] coefficient;
        reg signed [63:0] wide_coefficient;
        begin
            wide_coefficient = coefficient;
            coefficient_magnitude = wide_coefficient[63]
                                  ? -wide_coefficient : wide_coefficient;
        end
    endfunction

    function [63:0] suffix_bound;
        input [127:0] coefficients;
        input integer first_tap;
        reg [63:0] magnitude_sum;
        integer index;
        begin
            magnitude_sum = 64'd0;
            for (index = first_tap; index < 8; index = index + 1)
                magnitude_sum = magnitude_sum
                              + coefficient_magnitude(coefficients[16*index +: 16]);
            suffix_bound = 64'd32768 * magnitude_sum;
        end
    endfunction

    function integer bounded_signed_width;
        input [63:0] bound;
        integer width;
        begin
            bounded_signed_width = 1;
            // The positive endpoint must fit, including an exact power of two.
            for (width = 1; width < 32; width = width + 1)
                if (bound >= (64'd1 << (width - 1)))
                    bounded_signed_width = width + 1;
        end
    endfunction

    wire signed [31:0] tap_state [0:7];
    assign y_out = tap_state[0];

    genvar tap, group, level, node;
    generate
        for (tap = 0; tap < 8; tap = tap + 1) begin : gen_tap
            localparam signed [15:0] COEFFICIENT = COEFFICIENTS[16*tap +: 16];
            localparam integer PRODUCT_WIDTH =
                bounded_signed_width(64'd32768 * coefficient_magnitude(COEFFICIENT));
            localparam integer STATE_WIDTH =
                bounded_signed_width(suffix_bound(COEFFICIENTS, tap));
            localparam integer GROUP_COUNT = (STATE_WIDTH + 3) / 4;
            localparam integer PREFIX_LEVELS = (GROUP_COUNT > 4) ? 3 :
                                               (GROUP_COUNT > 2) ? 2 :
                                               (GROUP_COUNT > 1) ? 1 : 0;

            reg signed [PRODUCT_WIDTH-1:0] product;
            reg signed [STATE_WIDTH-1:0] result;
            wire signed [STATE_WIDTH-1:0] product_operand;
            wire signed [STATE_WIDTH-1:0] next_tap;
            wire [STATE_WIDTH-1:0] sum;
            wire [GROUP_COUNT-1:0] prefix_generate [0:PREFIX_LEVELS];
            wire [GROUP_COUNT-1:0] prefix_propagate [0:PREFIX_LEVELS];

            assign product_operand = product;
            assign tap_state[tap] = result;

            if (tap == 7) begin : gen_last
                assign next_tap = {STATE_WIDTH{1'b0}};
            end else begin : gen_next
                assign next_tap = tap_state[tap+1][STATE_WIDTH-1:0];
            end

            for (group = 0; group < GROUP_COUNT; group = group + 1) begin : gen_group
                localparam integer LOW = 4 * group;
                localparam integer BITS = ((STATE_WIDTH - LOW) < 4)
                                        ? (STATE_WIDTH - LOW) : 4;

                wire [BITS-1:0] left_operand;
                wire [BITS-1:0] right_operand;
                wire [BITS:0] sum_without_carry;
                wire carry_in;

                assign left_operand = product_operand[LOW +: BITS];
                assign right_operand = next_tap[LOW +: BITS];
                assign sum_without_carry = {1'b0, left_operand}
                                         + {1'b0, right_operand};
                assign prefix_generate[0][group] = sum_without_carry[BITS];
                assign prefix_propagate[0][group] = &(left_operand | right_operand);

                if (group == 0) begin : gen_first
                    assign carry_in = 1'b0;
                end else begin : gen_carry_in
                    assign carry_in = prefix_generate[PREFIX_LEVELS][group-1];
                end

                assign sum[LOW +: BITS] = left_operand + right_operand + carry_in;
            end

            // Each level doubles the number of groups covered by a prefix.
            for (level = 0; level < PREFIX_LEVELS; level = level + 1) begin : gen_level
                localparam integer DISTANCE = 1 << level;
                for (node = 0; node < GROUP_COUNT; node = node + 1) begin : gen_node
                    if (node >= DISTANCE) begin : gen_combine
                        assign prefix_generate[level+1][node] =
                            prefix_generate[level][node] |
                            (prefix_propagate[level][node] &
                             prefix_generate[level][node-DISTANCE]);
                        assign prefix_propagate[level+1][node] =
                            prefix_propagate[level][node] &
                            prefix_propagate[level][node-DISTANCE];
                    end else begin : gen_pass
                        assign prefix_generate[level+1][node] = prefix_generate[level][node];
                        assign prefix_propagate[level+1][node] = prefix_propagate[level][node];
                    end
                end
            end

            always @(posedge clk) begin
                if (rst) begin
                    product <= {PRODUCT_WIDTH{1'b0}};
                    result <= {STATE_WIDTH{1'b0}};
                end else begin
                    product <= x_in * COEFFICIENT;
                    result <= sum;
                end
            end
        end
    endgenerate
endmodule