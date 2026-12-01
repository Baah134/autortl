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
    localparam SLOT_WIDTH = 7;
    localparam TAP_MASK_WIDTH = 8;
    localparam DEPTH_WIDTH = 4;
    localparam META_WIDTH = TAP_MASK_WIDTH + DEPTH_WIDTH;
    localparam COLUMN_META_WIDTH = COLUMN_CAPACITY * META_WIDTH;
    localparam COLUMN_ORDER_WIDTH = COLUMN_CAPACITY * SLOT_WIDTH;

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

    // Cancel the bias from flipping each shifted sign bit. A negative
    // digit also needs the two's-complement increment at its shift.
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

    // Each record contains the height, full-adder count, and half-adder
    // count in successive bytes, starting at the LSB.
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

    // Metadata packs depth above an eight-bit tap mask. A correction bit
    // starts at depth zero with an empty tap mask.
    function [STAGES*COLUMNS*COLUMN_ORDER_WIDTH-1:0] operand_order;
        input [2*TERM_SLOTS-1:0] digits;
        input [31:0] correction;
        input [(STAGES+1)*COLUMNS*RECORD_WIDTH-1:0] schedule;

        reg [COLUMNS*COLUMN_META_WIDTH-1:0] metadata;
        reg [COLUMN_META_WIDTH-1:0] source_meta;
        reg [COLUMN_META_WIDTH-1:0] next_meta;
        reg [COLUMN_META_WIDTH-1:0] incoming_meta;
        reg [COLUMN_META_WIDTH-1:0] outgoing_meta;
        reg [TERM_SLOTS:0] mask;
        reg [COLUMN_CAPACITY-1:0] used;
        reg [TAP_MASK_WIDTH-1:0] group_taps;
        reg [TAP_MASK_WIDTH-1:0] slot_taps;
        reg [DEPTH_WIDTH-1:0] slot_depth;
        reg [DEPTH_WIDTH-1:0] best_depth;
        reg [DEPTH_WIDTH-1:0] output_depth;
        reg slot_shares_tap;
        reg best_shares_tap;

        integer stage;
        integer column;
        integer term;
        integer record;
        integer input_height;
        integer output_height;
        integer full_count;
        integer half_count;
        integer incoming_count;
        integer compressor;
        integer arity;
        integer operand;
        integer slot;
        integer best_slot;
        integer order_base;
        integer order_slot;
        integer output_slot;
        begin
            operand_order = 0;
            metadata = 0;
            for (column = 0; column < COLUMNS; column = column + 1) begin
                mask = column_mask(column, digits, correction);
                slot = 0;
                for (term = 0; term < TERM_SLOTS; term = term + 1) begin
                    if (mask[term]) begin
                        metadata[column*COLUMN_META_WIDTH+slot*META_WIDTH
                                 +: TAP_MASK_WIDTH] =
                            8'b00000001 << (term / DIGITS_PER_TAP);
                        slot = slot + 1;
                    end
                end
            end

            for (stage = 1; stage <= STAGES; stage = stage + 1) begin
                incoming_meta = 0;
                incoming_count = 0;
                for (column = 0; column < COLUMNS; column = column + 1) begin
                    record = (stage*COLUMNS + column)*RECORD_WIDTH;
                    input_height = schedule[record-COLUMNS*RECORD_WIDTH +: 8];
                    output_height = schedule[record +: 8];
                    full_count = schedule[record+8 +: 8];
                    half_count = schedule[record+16 +: 8];
                    order_base = ((stage-1)*COLUMNS + column)*COLUMN_ORDER_WIDTH;
                    order_slot = 0;
                    used = 0;
                    source_meta = metadata[column*COLUMN_META_WIDTH
                                           +: COLUMN_META_WIDTH];
                    next_meta = 0;
                    outgoing_meta = 0;

                    // Allocate full adders before the optional half adder.
                    // Within a group, depth comes first, then overlap with
                    // the taps already selected. An ascending scan breaks ties.
                    for (compressor = 0; compressor < full_count+half_count;
                         compressor = compressor + 1) begin
                        arity = (compressor < full_count) ? 3 : 2;
                        group_taps = 0;
                        output_depth = 0;
                        for (operand = 0; operand < arity; operand = operand + 1) begin
                            best_slot = -1;
                            best_depth = {DEPTH_WIDTH{1'b1}};
                            best_shares_tap = 1'b0;
                            for (slot = 0; slot < input_height; slot = slot + 1) begin
                                slot_taps = source_meta[slot*META_WIDTH
                                                        +: TAP_MASK_WIDTH];
                                slot_depth = source_meta[slot*META_WIDTH+TAP_MASK_WIDTH
                                                         +: DEPTH_WIDTH];
                                slot_shares_tap = |(slot_taps & group_taps);
                                if (!used[slot] &&
                                    ((best_slot < 0) ||
                                     (slot_depth < best_depth) ||
                                     ((slot_depth == best_depth) &&
                                      slot_shares_tap && !best_shares_tap))) begin
                                    best_slot = slot;
                                    best_depth = slot_depth;
                                    best_shares_tap = slot_shares_tap;
                                end
                            end
                            used[best_slot] = 1'b1;
                            operand_order[order_base+order_slot*SLOT_WIDTH
                                          +: SLOT_WIDTH] = best_slot;
                            order_slot = order_slot + 1;
                            group_taps = group_taps |
                                source_meta[best_slot*META_WIDTH +: TAP_MASK_WIDTH];
                            if (best_depth >= output_depth)
                                output_depth = best_depth + 4'd1;
                        end
                        next_meta[compressor*META_WIDTH +: META_WIDTH] =
                            {output_depth, group_taps};
                        outgoing_meta[compressor*META_WIDTH +: META_WIDTH] =
                            {output_depth, group_taps};
                    end

                    output_slot = full_count + half_count;
                    for (slot = 0; slot < input_height; slot = slot + 1) begin
                        if (!used[slot]) begin
                            operand_order[order_base+order_slot*SLOT_WIDTH
                                          +: SLOT_WIDTH] = slot;
                            next_meta[output_slot*META_WIDTH +: META_WIDTH] =
                                source_meta[slot*META_WIDTH +: META_WIDTH];
                            order_slot = order_slot + 1;
                            output_slot = output_slot + 1;
                        end
                    end

                    // Carries occupy the high slots of the next-stage
                    // column and are excluded from this stage's selection.
                    for (slot = 0; slot < incoming_count; slot = slot + 1)
                        next_meta[(output_height-incoming_count+slot)*META_WIDTH
                                  +: META_WIDTH] =
                            incoming_meta[slot*META_WIDTH +: META_WIDTH];

                    metadata[column*COLUMN_META_WIDTH +: COLUMN_META_WIDTH] =
                        next_meta;
                    incoming_meta = outgoing_meta;
                    incoming_count = full_count + half_count;
                end
            end
        end
    endfunction

    localparam [STAGES*COLUMNS*COLUMN_ORDER_WIDTH-1:0] ORDER =
        operand_order(DIGITS, CORRECTION, SCHEDULE);

    wire signed [31:0] tap_extended [0:7];
    wire [COLUMN_CAPACITY-1:0] heap [0:(STAGES+1)*COLUMNS-1];
    wire [COLUMN_CAPACITY-1:0] carry_bits [0:STAGES*COLUMNS-1];
    wire [31:0] row_a;
    wire [31:0] row_b;
    (* use_dsp = "no" *) wire [31:0] result;

    genvar tap, column, term, stage, bit_index;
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
                localparam [COLUMN_ORDER_WIDTH-1:0] SLOTS =
                    ORDER[SOURCE*COLUMN_ORDER_WIDTH +: COLUMN_ORDER_WIDTH];

                for (bit_index = 0; bit_index < FULL; bit_index = bit_index + 1) begin : full_adder
                    localparam SLOT_A = SLOTS[(3*bit_index)*SLOT_WIDTH +: SLOT_WIDTH];
                    localparam SLOT_B = SLOTS[(3*bit_index+1)*SLOT_WIDTH +: SLOT_WIDTH];
                    localparam SLOT_C = SLOTS[(3*bit_index+2)*SLOT_WIDTH +: SLOT_WIDTH];
                    wire a, b, c;

                    assign a = heap[SOURCE][SLOT_A];
                    assign b = heap[SOURCE][SLOT_B];
                    assign c = heap[SOURCE][SLOT_C];
                    assign heap[INDEX][bit_index] = a ^ b ^ c;
                    assign carry_bits[SOURCE][bit_index] = (a & b) | (a & c) | (b & c);
                end

                if (HALF != 0) begin : half_adder
                    localparam SLOT_A = SLOTS[(3*FULL)*SLOT_WIDTH +: SLOT_WIDTH];
                    localparam SLOT_B = SLOTS[(3*FULL+1)*SLOT_WIDTH +: SLOT_WIDTH];
                    wire a, b;

                    assign a = heap[SOURCE][SLOT_A];
                    assign b = heap[SOURCE][SLOT_B];
                    assign heap[INDEX][FULL] = a ^ b;
                    assign carry_bits[SOURCE][FULL] = a & b;
                end

                for (bit_index = 0; bit_index < IN_HEIGHT-USED;
                     bit_index = bit_index + 1) begin : pass_bits
                    localparam SLOT = SLOTS[(USED+bit_index)*SLOT_WIDTH +: SLOT_WIDTH];

                    assign heap[INDEX][FULL+HALF+bit_index] = heap[SOURCE][SLOT];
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
endmodule