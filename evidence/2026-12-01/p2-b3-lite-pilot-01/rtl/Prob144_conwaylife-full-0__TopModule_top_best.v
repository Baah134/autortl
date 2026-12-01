`timescale 1ns/1ps
// @latency 1
module TopModule_top (
    input  wire         clk,
    input  wire         load,
    input  wire [255:0] data,
    output wire [255:0] q
);
    reg [255:0] state;
    wire [255:0] next_state;
    (* keep = "true" *) wire [255:0] triplet_parity;
    (* keep = "true" *) wire [255:0] triplet_majority;

    wire [31:0] row_zero_left;
    wire [31:0] row_zero_right;
    wire [31:0] row_zero_center;
    (* use_dsp = "yes" *) wire [31:0] row_zero_pair_count;
    (* use_dsp = "yes" *) wire [31:0] row_zero_triplet_count;

    // Each unsigned lane holds at most two after the first add and
    // three after the second. Neither add carries into another lane.
    // The DSP attributes request inference. Cascade mapping and the
    // evaluator, routed timing, and utilization gates remain unverified.
    assign row_zero_pair_count = row_zero_left + row_zero_right;
    assign row_zero_triplet_count = row_zero_center + row_zero_pair_count;

    // Both encoding tables share the same five inputs for dual-output LUT packing.
    function [31:0] partial_sum_table;
        input code_bit;
        integer address;
        reg [2:0] sum;
        reg [1:0] code;
        begin
            for (address = 0; address < 32; address = address + 1) begin
                sum = {1'b0, address[4], 1'b0}
                    + {1'b0, address[3], 1'b0}
                    + {2'b00, address[2]}
                    + {2'b00, address[1]}
                    + {2'b00, address[0]};
                case (sum)
                    3'd1:    code = 2'b01;
                    3'd2:    code = 2'b10;
                    3'd3:    code = 2'b11;
                    default: code = 2'b00;
                endcase
                partial_sum_table[address] = code[code_bit];
            end
        end
    endfunction

    localparam [31:0] PARTIAL_LOW  = partial_sum_table(1'b0);
    localparam [31:0] PARTIAL_HIGH = partial_sum_table(1'b1);

    // Indexed by {current cell, right neighbor, partial code}.
    localparam [15:0] EVOLUTION = 16'h6C48;

    // Every binary neighborhood has a seven-neighbor partial count s,
    // a right bit, and a current bit. For s equal to 1, 2, or 3,
    // the table implements the Life rule at the direct total s + right.
    // For s equal to 0 or 4 through 7, that total cannot equal 2 or 3.
    // Load selects either data value independently of the neighborhood.
    //
    // Directed witnesses with all other state bits zero:
    // Bits 1, 17, 31 give a birth at bit 16. Swapping the parity and
    // majority outputs of row-zero lane 0 suppresses that birth.
    // Bits 15, 240, 255 give a birth at bit 0 requiring both wraps.
    // Bits 0, 15, 240 give a birth at bit 255 requiring both wraps.
    // Loading zero over a birth pattern must clear the entire grid.
    // Loading a one at bit 255 over an empty grid must set bit 255.
    assign q = state;

    genvar r, c;
    generate
        for (r = 0; r < 16; r = r + 1) begin : gen_row
            localparam integer ROW   = 16 * r;
            localparam integer ABOVE = 16 * ((r + 15) % 16);
            localparam integer BELOW = 16 * ((r + 1) % 16);

            for (c = 0; c < 16; c = c + 1) begin : gen_col
                localparam integer CELL  = ROW + c;
                localparam integer LEFT  = ROW + ((c + 15) % 16);
                localparam integer RIGHT = ROW + ((c + 1) % 16);

                wire [4:0] partial_address;
                (* keep = "true" *) wire [1:0] partial_code;
                wire [3:0] evolution_address;

                if (r == 0) begin : gen_packed_triplet
                    assign row_zero_left[2*c +: 2]   = {1'b0, state[LEFT]};
                    assign row_zero_right[2*c +: 2]  = {1'b0, state[RIGHT]};
                    assign row_zero_center[2*c +: 2] = {1'b0, state[CELL]};

                    assign triplet_parity[CELL]   = row_zero_triplet_count[2*c];
                    assign triplet_majority[CELL] = row_zero_triplet_count[2*c+1];
                end else begin : gen_logic_triplet
                    assign triplet_parity[CELL] =
                        state[LEFT] ^ state[CELL] ^ state[RIGHT];
                    assign triplet_majority[CELL] =
                        (state[LEFT] & state[CELL]) |
                        (state[LEFT] & state[RIGHT]) |
                        (state[CELL] & state[RIGHT]);
                end

                assign partial_address = {
                    triplet_majority[ABOVE + c], triplet_majority[BELOW + c],
                    triplet_parity[ABOVE + c], triplet_parity[BELOW + c],
                    state[LEFT]
                };

                assign partial_code[0] = PARTIAL_LOW[partial_address];
                assign partial_code[1] = PARTIAL_HIGH[partial_address];

                assign evolution_address = {state[CELL], state[RIGHT], partial_code};

                assign next_state[CELL] =
                    load ? data[CELL] : EVOLUTION[evolution_address];
            end
        end
    endgenerate

    always @(posedge clk) begin
        state <= next_state;
    end
endmodule