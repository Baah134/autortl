`timescale 1ns/1ps
// @latency 1
module fir8 (
    input  wire               clk,
    input  wire               rst,
    input  wire signed [15:0] x_in,
    output wire signed [31:0] y_out
);
    parameter signed [15:0] C0 = 16'd3,
                            C1 = 16'd7,
                            C2 = 16'd12,
                            C3 = 16'd18,
                            C4 = 16'd18,
                            C5 = 16'd12,
                            C6 = 16'd7,
                            C7 = 16'd3;

    localparam COLUMNS = 32;
    localparam DIGITS_PER_TAP = 16;
    localparam TERM_SLOTS = 8 * DIGITS_PER_TAP;
    localparam COLUMN_CAPACITY = 65;
    localparam STAGES = 10;
    localparam RECORD_WIDTH = 24;

    reg signed [15:0] d [0:7];
    reg signed [31:0] y_out_reg;
    integer i;

    // Each digit is zero (00), positive (01), or negative (10).
    function [31:0] signed_digits;
        input signed [15:0] coefficient;
        integer remainder;
        integer k;
        begin
            signed_digits = 32'd0;
            remainder = $signed(coefficient);
            for (k = 0; k < DIGITS_PER_TAP; k = k + 1) begin
                if (remainder[0]) begin
                    if (remainder[1]) begin
                        signed_digits[2*k +: 2] = 2'b10;
                        remainder = remainder + 1;
                    end else begin
                        signed_digits[2*k +: 2] = 2'b01;
                        remainder = remainder - 1;
                    end
                end
                remainder = remainder >>> 1;
            end
        end
    endfunction

    localparam [2*TERM_SLOTS-1:0] DIGITS = {
        signed_digits(C7), signed_digits(C6),
        signed_digits(C5), signed_digits(C4),
        signed_digits(C3), signed_digits(C2),
        signed_digits(C1), signed_digits(C0)
    };

    // Flipping each shifted sign bit removes the replicated sign bits
    // and adds a bias of 2^(shift+15). Complementing a negative digit's
    // biased bits adds the same bias and subtracts 2^shift.
    function [31:0] correction_bits;
        input [2*TERM_SLOTS-1:0] digits;
        integer term;
        integer shift;
        reg [1:0] digit;
        begin
            correction_bits = 32'd0;
            for (term = 0; term < TERM_SLOTS; term = term + 1) begin
                shift = term % DIGITS_PER_TAP;
                digit = digits[2*term +: 2];
                if (digit != 2'b00)
                    correction_bits = correction_bits - (32'd1 << (shift+15));
                if (digit == 2'b10)
                    correction_bits = correction_bits + (32'd1 << shift);
            end
        end
    endfunction

    localparam [31:0] CORRECTION = correction_bits(DIGITS);

    function [TERM_SLOTS:0] column_mask;
        input integer column;
        input [2*TERM_SLOTS-1:0] digits;
        input [31:0] correction;
        integer term;
        integer shift;
        begin
            column_mask = 0;
            for (term = 0; term < TERM_SLOTS; term = term + 1) begin
                shift = term % DIGITS_PER_TAP;
                if ((column >= shift) && (column < shift+16))
                    column_mask[term] = (digits[2*term +: 2] != 2'b00);
            end
            column_mask[TERM_SLOTS] = correction[column];
        end
    endfunction

    function integer count_bits;
        input [TERM_SLOTS:0] bits;
        integer k;
        begin
            count_bits = 0;
            for (k = 0; k <= TERM_SLOTS; k = k + 1)
                count_bits = count_bits + bits[k];
        end
    endfunction

    // Each schedule record holds the column height, full-adder count,
    // and half-adder count in successive bytes, starting at the LSB.
    // Carries from one stage enter the next stage's adjacent column.
    function [(STAGES+1)*COLUMNS*RECORD_WIDTH-1:0] reduction_schedule;
        input [2*TERM_SLOTS-1:0] digits;
        input [31:0] correction;
        integer stage;
        integer column;
        integer target;
        integer incoming;
        integer height;
        integer excess;
        integer full_adders;
        integer half_adders;
        integer record;
        begin
            reduction_schedule = 0;
            for (column = 0; column < COLUMNS; column = column + 1)
                reduction_schedule[column*RECORD_WIDTH +: 8] =
                    count_bits(column_mask(column, digits, correction));

            for (stage = 1; stage <= STAGES; stage = stage + 1) begin
                case (stage)
                    1: target = 63;
                    2: target = 42;
                    3: target = 28;
                    4: target = 19;
                    5: target = 13;
                    6: target = 9;
                    7: target = 6;
                    8: target = 4;
                    9: target = 3;
                    default: target = 2;
                endcase
                incoming = 0;
                for (column = 0; column < COLUMNS; column = column + 1) begin
                    record = (stage*COLUMNS + column)*RECORD_WIDTH;
                    height = reduction_schedule[record-COLUMNS*RECORD_WIDTH +: 8];
                    excess = height + incoming - target;
                    if (excess < 0)
                        excess = 0;
                    full_adders = excess / 2;
                    half_adders = excess % 2;
                    reduction_schedule[record +: 8] = height + incoming - excess;
                    reduction_schedule[record+8 +: 8] = full_adders;
                    reduction_schedule[record+16 +: 8] = half_adders;
                    incoming = full_adders + half_adders;
                end
            end
        end
    endfunction

    localparam [(STAGES+1)*COLUMNS*RECORD_WIDTH-1:0] SCHEDULE =
        reduction_schedule(DIGITS, CORRECTION);

    wire signed [31:0] tap_extended [0:7];
    wire [COLUMN_CAPACITY-1:0] heap [0:(STAGES+1)*COLUMNS-1];
    wire [COLUMN_CAPACITY-1:0] carry_bits [0:STAGES*COLUMNS-1];
    wire [31:0] row_a;
    wire [31:0] row_b;
    wire [31:0] result;
    wire [6:0] prefix_generate [0:3];
    wire [6:0] prefix_propagate [0:3];
    wire [7:0] group_carry;

    genvar tap, column, term, stage, bit_index, group, level;
    generate
        for (tap = 0; tap < 8; tap = tap + 1) begin : extend_taps
            assign tap_extended[tap] = {{16{d[tap][15]}}, d[tap]};
        end

        for (column = 0; column < COLUMNS; column = column + 1) begin : columns
            localparam [TERM_SLOTS:0] MASK = column_mask(column, DIGITS, CORRECTION);
            localparam HEIGHT = count_bits(MASK);

            for (term = 0; term < TERM_SLOTS; term = term + 1) begin : terms
                if (MASK[term]) begin : active
                    localparam TAP = term / DIGITS_PER_TAP;
                    localparam SHIFT = term % DIGITS_PER_TAP;
                    localparam POSITION = count_bits(MASK & ((129'd1 << term) - 129'd1));
                    localparam NEGATIVE = (DIGITS[2*term +: 2] == 2'b10);
                    wire signed [31:0] shifted;

                    assign shifted = tap_extended[TAP] <<< SHIFT;
                    assign heap[column][POSITION] =
                        shifted[column] ^ (column == SHIFT+15) ^ NEGATIVE;
                end
            end

            if (CORRECTION[column]) begin : add_correction
                assign heap[column][HEIGHT-1] = 1'b1;
            end
            if (HEIGHT < COLUMN_CAPACITY) begin : zero_fill
                assign heap[column][COLUMN_CAPACITY-1:HEIGHT] = 0;
            end

            for (stage = 1; stage <= STAGES; stage = stage + 1) begin : reduce
                localparam INDEX = stage*COLUMNS + column;
                localparam SOURCE = INDEX - COLUMNS;
                localparam RECORD = INDEX*RECORD_WIDTH;
                localparam OUT_HEIGHT = SCHEDULE[RECORD +: 8];
                localparam IN_HEIGHT = SCHEDULE[SOURCE*RECORD_WIDTH +: 8];
                localparam FULL = SCHEDULE[RECORD+8 +: 8];
                localparam HALF = SCHEDULE[RECORD+16 +: 8];
                localparam USED = 3*FULL + 2*HALF;
                localparam LOCAL_HEIGHT = IN_HEIGHT - 2*FULL - HALF;

                for (bit_index = 0; bit_index < FULL; bit_index = bit_index + 1) begin : full_adder
                    wire a, b, c;
                    assign a = heap[SOURCE][3*bit_index];
                    assign b = heap[SOURCE][3*bit_index+1];
                    assign c = heap[SOURCE][3*bit_index+2];
                    assign heap[INDEX][bit_index] = a ^ b ^ c;
                    assign carry_bits[SOURCE][bit_index] = (a & b) | (a & c) | (b & c);
                end

                if (HALF != 0) begin : half_adder
                    wire a, b;
                    assign a = heap[SOURCE][3*FULL];
                    assign b = heap[SOURCE][3*FULL+1];
                    assign heap[INDEX][FULL] = a ^ b;
                    assign carry_bits[SOURCE][FULL] = a & b;
                end

                if (IN_HEIGHT > USED) begin : pass_bits
                    assign heap[INDEX][LOCAL_HEIGHT-1:FULL+HALF] =
                        heap[SOURCE][IN_HEIGHT-1:USED];
                end

                if (OUT_HEIGHT > LOCAL_HEIGHT) begin : receive_carries
                    assign heap[INDEX][OUT_HEIGHT-1:LOCAL_HEIGHT] =
                        carry_bits[SOURCE-1][OUT_HEIGHT-LOCAL_HEIGHT-1:0];
                end

                if (FULL+HALF < COLUMN_CAPACITY) begin : zero_carry_fill
                    assign carry_bits[SOURCE][COLUMN_CAPACITY-1:FULL+HALF] = 0;
                end
                if (OUT_HEIGHT < COLUMN_CAPACITY) begin : zero_heap_fill
                    assign heap[INDEX][COLUMN_CAPACITY-1:OUT_HEIGHT] = 0;
                end
            end

            assign row_a[column] = heap[STAGES*COLUMNS+column][0];
            assign row_b[column] = heap[STAGES*COLUMNS+column][1];
        end

        // Form local carries in parallel with the carry between groups.
        for (group = 0; group < 8; group = group + 1) begin : sum_groups
            wire [3:0] p;
            wire [3:0] g;
            wire [3:0] c;
            wire [2:0] local_generate;

            assign p = row_a[4*group +: 4] ^ row_b[4*group +: 4];
            assign g = row_a[4*group +: 4] & row_b[4*group +: 4];

            assign local_generate[0] = g[0];
            assign local_generate[1] = g[1] | (p[1] & g[0]);
            assign local_generate[2] = g[2] | (p[2] & g[1]) |
                                       (p[2] & p[1] & g[0]);

            assign c[0] = group_carry[group];
            assign c[1] = local_generate[0] | (p[0] & c[0]);
            assign c[2] = local_generate[1] | ((&p[1:0]) & c[0]);
            assign c[3] = local_generate[2] | ((&p[2:0]) & c[0]);
            assign result[4*group +: 4] = p ^ c;

            if (group < 7) begin : carry_out
                assign prefix_generate[0][group] =
                    (g[3] | (p[3] & g[2])) |
                    ((&p[3:2]) & local_generate[1]);
                assign prefix_propagate[0][group] = &p;
                assign group_carry[group+1] = prefix_generate[3][group];
            end
        end

        // Combine groups across spans of one, two, and four groups.
        for (level = 1; level <= 3; level = level + 1) begin : carry_prefix
            localparam SPAN = 1 << (level-1);
            for (group = 0; group < 7; group = group + 1) begin : groups
                if (group >= SPAN) begin : combine
                    assign prefix_generate[level][group] =
                        prefix_generate[level-1][group] |
                        (prefix_propagate[level-1][group] &
                         prefix_generate[level-1][group-SPAN]);
                    assign prefix_propagate[level][group] =
                        prefix_propagate[level-1][group] &
                        prefix_propagate[level-1][group-SPAN];
                end else begin : pass_group
                    assign prefix_generate[level][group] = prefix_generate[level-1][group];
                    assign prefix_propagate[level][group] = prefix_propagate[level-1][group];
                end
            end
        end
    endgenerate

    assign group_carry[0] = 1'b0;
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
            y_out_reg <= result;
        end
    end

    // Candidate simulation and routed setup and hold timing remain unverified.
endmodule