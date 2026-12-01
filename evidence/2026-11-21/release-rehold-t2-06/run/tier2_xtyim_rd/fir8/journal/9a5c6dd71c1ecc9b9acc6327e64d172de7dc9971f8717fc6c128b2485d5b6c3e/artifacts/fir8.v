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
    localparam STAGES = 8;
    localparam RECORD_WIDTH = 24;
    localparam COMPRESS_RECORD_WIDTH = 40;
    localparam GROUP_COUNT = 0;
    localparam LEFTOVER_COUNT = 8;
    localparam LOCAL_END = 16;
    localparam CARRY_ONE_END = 24;
    localparam COMPRESSED_HEIGHT = 32;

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

    // Correct the bias from flipping shifted sign bits and complementing
    // the biased bits of negative digits, modulo 2^32.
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

    // A destination column holds its own group results, its leftovers,
    // then count bits from one and two columns below, in that order.
    function [COLUMNS*COMPRESS_RECORD_WIDTH-1:0] compression_layout;
        input [2*TERM_SLOTS-1:0] digits;
        input [31:0] correction;
        integer column;
        integer record;
        integer height;
        integer groups;
        integer leftovers;
        integer local_end;
        integer carry_one_end;
        integer previous_groups;
        integer second_previous_groups;
        begin
            compression_layout = 0;
            previous_groups = 0;
            second_previous_groups = 0;
            for (column = 0; column < COLUMNS; column = column + 1) begin
                record = column * COMPRESS_RECORD_WIDTH;
                height = count_bits(column_mask(column, digits, correction));
                groups = height / 6;
                leftovers = height % 6;
                local_end = groups + leftovers;
                carry_one_end = local_end + previous_groups;
                compression_layout[record+GROUP_COUNT +: 8] = groups;
                compression_layout[record+LEFTOVER_COUNT +: 8] = leftovers;
                compression_layout[record+LOCAL_END +: 8] = local_end;
                compression_layout[record+CARRY_ONE_END +: 8] = carry_one_end;
                compression_layout[record+COMPRESSED_HEIGHT +: 8] =
                    carry_one_end + second_previous_groups;
                second_previous_groups = previous_groups;
                previous_groups = groups;
            end
        end
    endfunction

    localparam [COLUMNS*COMPRESS_RECORD_WIDTH-1:0] COMPRESS_LAYOUT =
        compression_layout(DIGITS, CORRECTION);

    function [63:0] count_truth_table;
        input integer output_bit;
        integer pattern;
        integer pin;
        integer count;
        begin
            count_truth_table = 64'd0;
            for (pattern = 0; pattern < 64; pattern = pattern + 1) begin
                count = 0;
                for (pin = 0; pin < 6; pin = pin + 1)
                    count = count + ((pattern >> pin) & 1);
                count_truth_table[pattern] = count[output_bit];
            end
        end
    endfunction

    localparam [63:0] COUNT_BIT_0 = count_truth_table(0);
    localparam [63:0] COUNT_BIT_1 = count_truth_table(1);
    localparam [63:0] COUNT_BIT_2 = count_truth_table(2);

    // Each record contains the height, full-adder count and half-adder
    // count in successive bytes, starting at the least significant byte.
    function [(STAGES+1)*COLUMNS*RECORD_WIDTH-1:0] reduction_schedule;
        input [COLUMNS*COMPRESS_RECORD_WIDTH-1:0] layout;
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
                    layout[column*COMPRESS_RECORD_WIDTH+COMPRESSED_HEIGHT +: 8];

            for (stage = 1; stage <= STAGES; stage = stage + 1) begin
                case (stage)
                    1: target = 28;
                    2: target = 19;
                    3: target = 13;
                    4: target = 9;
                    5: target = 6;
                    6: target = 4;
                    7: target = 3;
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
        reduction_schedule(COMPRESS_LAYOUT);

    wire signed [31:0] tap_extended [0:7];
    wire [COLUMN_CAPACITY-1:0] raw_heap [0:COLUMNS-1];
    wire [COLUMN_CAPACITY-1:0] heap [0:(STAGES+1)*COLUMNS-1];
    wire [COLUMN_CAPACITY-1:0] carry_bits [0:STAGES*COLUMNS-1];
    wire [31:0] row_a;
    wire [31:0] row_b;
    (* use_dsp = "no" *) wire [31:0] result;

    genvar tap, column, term, group_index, leftover, stage, bit_index;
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
                    assign raw_heap[column][POSITION] =
                        shifted[column] ^ (column == SHIFT+15) ^ NEGATIVE;
                end
            end

            if (CORRECTION[column]) begin : add_correction
                assign raw_heap[column][HEIGHT-1] = 1'b1;
            end
            if (HEIGHT < COLUMN_CAPACITY) begin : zero_fill
                assign raw_heap[column][COLUMN_CAPACITY-1:HEIGHT] = 0;
            end

            for (group_index = 0;
                 group_index < COMPRESS_LAYOUT[column*COMPRESS_RECORD_WIDTH+GROUP_COUNT +: 8];
                 group_index = group_index + 1) begin : compress_six
                wire [5:0] inputs;
                assign inputs = raw_heap[column][6*group_index +: 6];
                assign heap[column][group_index] = COUNT_BIT_0[inputs];

                if (column+1 < COLUMNS) begin : send_weight_two
                    assign heap[column+1][
                        COMPRESS_LAYOUT[(column+1)*COMPRESS_RECORD_WIDTH+LOCAL_END +: 8]
                        + group_index] = COUNT_BIT_1[inputs];
                end

                if (column+2 < COLUMNS) begin : send_weight_four
                    assign heap[column+2][
                        COMPRESS_LAYOUT[(column+2)*COMPRESS_RECORD_WIDTH+CARRY_ONE_END +: 8]
                        + group_index] = COUNT_BIT_2[inputs];
                end
            end

            for (leftover = 0;
                 leftover < COMPRESS_LAYOUT[column*COMPRESS_RECORD_WIDTH+LEFTOVER_COUNT +: 8];
                 leftover = leftover + 1) begin : pass_leftovers
                assign heap[column][
                    COMPRESS_LAYOUT[column*COMPRESS_RECORD_WIDTH+GROUP_COUNT +: 8]
                    + leftover] = raw_heap[column][
                    6*COMPRESS_LAYOUT[column*COMPRESS_RECORD_WIDTH+GROUP_COUNT +: 8]
                    + leftover];
            end

            if (COMPRESS_LAYOUT[column*COMPRESS_RECORD_WIDTH+COMPRESSED_HEIGHT +: 8]
                < COLUMN_CAPACITY) begin : zero_compressed_fill
                assign heap[column][COLUMN_CAPACITY-1:
                    COMPRESS_LAYOUT[column*COMPRESS_RECORD_WIDTH+COMPRESSED_HEIGHT +: 8]] = 0;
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
    endgenerate

    assign result = row_a + row_b;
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

    // Independent simulation, mutant qualification, and routed timing
    // inspection were not run because tool use was excluded.
endmodule