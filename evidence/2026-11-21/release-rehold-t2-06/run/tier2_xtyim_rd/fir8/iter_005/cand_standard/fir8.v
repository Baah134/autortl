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
    localparam GROUP_SIZE = 6;
    localparam STAGES = 10;
    localparam RECORD_WIDTH = 24;

    reg signed [15:0] d [0:7];
    reg signed [31:0] y_out_reg;
    integer i;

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

    // Remove the bias from flipping the sign bit of each shifted term.
    // For a negative digit, also restore the unit lost by complementing.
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

    // Two low padding bytes represent the empty columns at -2 and -1.
    function [8*(COLUMNS+2)-1:0] populated_heights;
        input [2*TERM_SLOTS-1:0] digits;
        input [31:0] correction;
        integer column;
        begin
            populated_heights = 0;
            for (column = 0; column < COLUMNS; column = column + 1)
                populated_heights[8*(column+2) +: 8] =
                    count_bits(column_mask(column, digits, correction));
        end
    endfunction

    function [8*COLUMNS-1:0] precompressed_heights;
        input [8*(COLUMNS+2)-1:0] populated;
        integer column;
        integer height;
        begin
            precompressed_heights = 0;
            for (column = 0; column < COLUMNS; column = column + 1) begin
                height = populated[8*(column+2) +: 8];
                precompressed_heights[8*column +: 8] =
                    (height % GROUP_SIZE) + (height / GROUP_SIZE)
                    + (populated[8*(column+1) +: 8] / GROUP_SIZE)
                    + (populated[8*column +: 8] / GROUP_SIZE);
            end
        end
    endfunction

    localparam [8*(COLUMNS+2)-1:0] POPULATED_HEIGHTS =
        populated_heights(DIGITS, CORRECTION);
    localparam [8*COLUMNS-1:0] PRECOMPRESSED_HEIGHTS =
        precompressed_heights(POPULATED_HEIGHTS);

    // Each record packs the height, full-adder count, and half-adder count.
    function [(STAGES+1)*COLUMNS*RECORD_WIDTH-1:0] reduction_schedule;
        input [8*COLUMNS-1:0] seed_heights;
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
                    seed_heights[8*column +: 8];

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
        reduction_schedule(PRECOMPRESSED_HEIGHTS);

    // At counts 0 through 6, the middle bit is set for 2, 3, and 6.
    // The high bit is set for 4, 5, and 6. The low bit is parity.
    // Each table byte fixes the upper three inputs and enumerates the lower
    // three inputs in ascending binary order from its least significant bit.
    localparam [63:0] COUNT_MIDDLE = 64'h8117177E177E7EE8;
    localparam [63:0] COUNT_HIGH   = 64'hFEE8E880E8808000;

    wire [COLUMN_CAPACITY-1:0] populated [0:COLUMNS-1];
    wire [COLUMN_CAPACITY-1:0] heap [0:(STAGES+1)*COLUMNS-1];
    wire [COLUMN_CAPACITY-1:0] carry_bits [0:STAGES*COLUMNS-1];
    wire [31:0] row_a;
    wire [31:0] row_b;
    (* use_dsp = "no" *) wire [31:0] result;

    genvar column, term, group, stage, bit_index;
    generate
        for (column = 0; column < COLUMNS; column = column + 1) begin : columns
            localparam [TERM_SLOTS:0] MASK = column_mask(column, DIGITS, CORRECTION);
            localparam HEIGHT = POPULATED_HEIGHTS[8*(column+2) +: 8];

            for (term = 0; term < TERM_SLOTS; term = term + 1) begin : terms
                if (MASK[term]) begin : active
                    localparam TAP = term / DIGITS_PER_TAP;
                    localparam SHIFT = term % DIGITS_PER_TAP;
                    localparam SAMPLE_BIT = column - SHIFT;
                    localparam POSITION =
                        count_bits(MASK & ((129'd1 << term) - 129'd1));
                    localparam NEGATIVE = (DIGITS[2*term +: 2] == 2'b10);

                    assign populated[column][POSITION] =
                        d[TAP][SAMPLE_BIT] ^ (SAMPLE_BIT == 15) ^ NEGATIVE;
                end
            end

            if (CORRECTION[column]) begin : add_correction
                assign populated[column][HEIGHT-1] = 1'b1;
            end
            if (HEIGHT < COLUMN_CAPACITY) begin : zero_fill
                assign populated[column][COLUMN_CAPACITY-1:HEIGHT] = 0;
            end
        end

        for (column = 0; column < COLUMNS; column = column + 1) begin : precompress
            localparam HEIGHT = POPULATED_HEIGHTS[8*(column+2) +: 8];
            localparam GROUPS = HEIGHT / GROUP_SIZE;
            localparam LEFTOVER = HEIGHT % GROUP_SIZE;
            localparam PREVIOUS_GROUPS =
                POPULATED_HEIGHTS[8*(column+1) +: 8] / GROUP_SIZE;
            localparam OUT_HEIGHT = PRECOMPRESSED_HEIGHTS[8*column +: 8];

            for (group = 0; group < GROUPS; group = group + 1) begin : groups
                wire [5:0] bits_in;

                assign bits_in = populated[column][GROUP_SIZE*group +: GROUP_SIZE];
                assign heap[column][group] = ^bits_in;

                if (column+1 < COLUMNS) begin : middle
                    localparam DEST_HEIGHT = POPULATED_HEIGHTS[8*(column+3) +: 8];
                    localparam DEST_LOCAL =
                        DEST_HEIGHT / GROUP_SIZE + DEST_HEIGHT % GROUP_SIZE;
                    assign heap[column+1][DEST_LOCAL+group] = COUNT_MIDDLE[bits_in];
                end

                if (column+2 < COLUMNS) begin : high
                    localparam DEST_HEIGHT = POPULATED_HEIGHTS[8*(column+4) +: 8];
                    localparam NEXT_HEIGHT = POPULATED_HEIGHTS[8*(column+3) +: 8];
                    localparam DEST_LOCAL =
                        DEST_HEIGHT / GROUP_SIZE + DEST_HEIGHT % GROUP_SIZE;
                    assign heap[column+2][DEST_LOCAL+NEXT_HEIGHT/GROUP_SIZE+group] =
                        COUNT_HIGH[bits_in];
                end
            end

            if (LEFTOVER != 0) begin : pass_bits
                assign heap[column][GROUPS +: LEFTOVER] =
                    populated[column][GROUP_SIZE*GROUPS +: LEFTOVER];
            end

            // Entries are local outputs, then middle bits, then high bits.
            if (OUT_HEIGHT < COLUMN_CAPACITY) begin : zero_fill
                assign heap[column][COLUMN_CAPACITY-1:OUT_HEIGHT] = 0;
            end
        end

        for (column = 0; column < COLUMNS; column = column + 1) begin : reduce_columns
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

                if ((column != 0) && (OUT_HEIGHT > LOCAL_HEIGHT)) begin : receive_carries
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

    // Each group preserves its weighted sum modulo 2^32. Each signed digit
    // plus its share of CORRECTION equals the signed shifted sample modulo
    // 2^32, so the reduction represents the signed multiply-and-sum over
    // the pre-edge history for every coefficient setting.
    // A column-zero group with count two detects a middle-bit weight of four
    // in place of two. A unit impulse detects a one-edge output offset.
    // Independent cycle simulation and mutation runs remain unverified.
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
endmodule