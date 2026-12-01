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
    reg signed [31:0] y_reg;
    wire signed [31:0] fir_sum;
    integer i;
    genvar term, column, stage, slot, compressor;

    function integer term_shift;
        input integer term_index;
        begin
            case (term_index)
                0, 7, 9, 14:  term_shift = 1;
                5, 11:        term_shift = 2;
                2, 4, 10, 12: term_shift = 3;
                6, 8:         term_shift = 4;
                default:      term_shift = 0;
            endcase
        end
    endfunction

    function integer term_count;
        input integer col;
        input integer limit;
        integer t;
        integer shift;
        begin
            term_count = 0;
            for (t = 0; t < limit; t = t + 1) begin
                shift = term_shift(t);
                if ((col >= shift) && (col < shift + 16))
                    term_count = term_count + 1;
            end
        end
    endfunction

    function [7*23*11-1:0] dadda_schedule;
        input [22:0] correction;
        integer s;
        integer c;
        integer entry;
        integer target;
        integer height;
        integer incoming;
        integer excess;
        integer full_count;
        integer half_count;
        begin
            // Each entry packs {half-adder count, full-adder count, height}.
            dadda_schedule = 0;
            for (c = 0; c < 23; c = c + 1)
                dadda_schedule[11*c +: 5] =
                    term_count(c, 16) + correction[c];

            for (s = 1; s <= 6; s = s + 1) begin
                case (s)
                    1: target = 13;
                    2: target = 9;
                    3: target = 6;
                    4: target = 4;
                    5: target = 3;
                    default: target = 2;
                endcase

                incoming = 0;
                for (c = 0; c < 23; c = c + 1) begin
                    entry = 11*(23*s + c);
                    height = dadda_schedule[entry-23*11 +: 5];
                    excess = height + incoming - target;
                    if (excess < 0)
                        excess = 0;
                    full_count = excess / 2;
                    half_count = excess % 2;
                    dadda_schedule[entry +: 5] = height + incoming - excess;
                    dadda_schedule[entry+5 +: 5] = full_count;
                    dadda_schedule[entry+10] = half_count;
                    incoming = full_count + half_count;
                end
            end
        end
    endfunction

    function [6*23*17*5-1:0] depth_order;
        input [7*23*11-1:0] schedule;
        reg [7*23*17*3-1:0] heap_depth;
        reg [17*3-1:0] incoming_depth;
        reg [17*3-1:0] sorted_depth;
        integer s;
        integer c;
        integer current;
        integer prior;
        integer in_height;
        integer out_height;
        integer full_count;
        integer half_count;
        integer used;
        integer local_bits;
        integer level;
        integer pos;
        integer rank;
        reg [2:0] output_depth;
        begin
            depth_order = 0;
            heap_depth = 0;  // All seed bits start at depth zero.
            for (s = 1; s <= 6; s = s + 1) begin
                incoming_depth = 0;
                for (c = 0; c < 23; c = c + 1) begin
                    current = 23*s + c;
                    prior = current - 23;
                    in_height = schedule[11*prior +: 5];
                    out_height = schedule[11*current +: 5];
                    full_count = schedule[11*current+5 +: 5];
                    half_count = schedule[11*current+10];
                    used = 3*full_count + 2*half_count;
                    local_bits = in_height - used + full_count + half_count;

                    // Scan live slots by depth, then by original slot index.
                    sorted_depth = 0;
                    rank = 0;
                    for (level = 0; level < s; level = level + 1) begin
                        for (pos = 0; pos < in_height; pos = pos + 1) begin
                            if (heap_depth[3*(17*prior + pos) +: 3] == level) begin
                                depth_order[5*(17*(prior) + rank) +: 5] = pos;
                                sorted_depth[3*rank +: 3] = level;
                                rank = rank + 1;
                            end
                        end
                    end

                    for (pos = full_count + half_count; pos < local_bits;
                         pos = pos + 1)
                        heap_depth[3*(17*current + pos) +: 3] =
                            sorted_depth[3*(used + pos - full_count - half_count) +: 3];

                    // Record incoming carries before computing outgoing ones.
                    for (pos = local_bits; pos < out_height; pos = pos + 1)
                        heap_depth[3*(17*current + pos) +: 3] =
                            incoming_depth[3*(pos-local_bits) +: 3];

                    incoming_depth = 0;
                    for (pos = 0; pos < full_count; pos = pos + 1) begin
                        output_depth = sorted_depth[3*(3*pos+2) +: 3] + 3'd1;
                        heap_depth[3*(17*current + pos) +: 3] = output_depth;
                        incoming_depth[3*pos +: 3] = output_depth;
                    end
                    if (half_count != 0) begin
                        output_depth = sorted_depth[3*(3*full_count+1) +: 3] + 3'd1;
                        heap_depth[3*(17*current + full_count) +: 3] = output_depth;
                        incoming_depth[3*full_count +: 3] = output_depth;
                    end
                end
            end
        end
    endfunction

    function [31:0] carry_row;
        input [31:0] a;
        input [31:0] b;
        input [31:0] c;
        begin
            carry_row = ((a & b) | (a & c) | (b & c)) << 1;
        end
    endfunction

    generate
        if ((C0 == 16'd3)  && (C1 == 16'd7)  &&
            (C2 == 16'd12) && (C3 == 16'd18) &&
            (C4 == 16'd18) && (C5 == 16'd12) &&
            (C6 == 16'd7)  && (C7 == 16'd3)) begin : default_coefficients
            // Subtract the weights added by the inverted sign bits and
            // add one for each complemented 7x operand.
            localparam [22:0] CORRECTION =
                23'd2 - (23'd4 << 15) - (23'd4 << 16) -
                (23'd2 << 17) - (23'd4 << 18) - (23'd2 << 19);
            localparam [7*23*11-1:0] SCHEDULE = dadda_schedule(CORRECTION);
            localparam [6*23*17*5-1:0] ORDER = depth_order(SCHEDULE);

            wire [15:0] native_bits [0:15];
            wire [16:0] heap [0:7*23-1];
            wire [16:0] carry_bits [23:7*23-1];
            wire [22:0] sum_row;
            wire [22:0] carry;
            (* use_dsp = "no" *) wire signed [22:0] exact_sum;

            for (term = 0; term < 16; term = term + 1) begin : encode_term
                if ((term == 3) || (term == 13)) begin : complemented
                    assign native_bits[term] =
                        {d[term/2][15], ~d[term/2][14:0]};
                end else begin : direct
                    assign native_bits[term] =
                        {~d[term/2][15], d[term/2][14:0]};
                end
            end

            for (column = 0; column < 23; column = column + 1) begin : seed_column
                localparam integer TERMS = term_count(column, 16);
                localparam integer HEIGHT = SCHEDULE[11*column +: 5];

                for (term = 0; term < 16; term = term + 1) begin : place_term
                    localparam integer BIT_INDEX = column - term_shift(term);
                    if ((BIT_INDEX >= 0) && (BIT_INDEX < 16)) begin : present
                        localparam integer POSITION = term_count(column, term);
                        assign heap[column][POSITION] = native_bits[term][BIT_INDEX];
                    end
                end
                if (CORRECTION[column]) begin : place_correction
                    assign heap[column][TERMS] = 1'b1;
                end
                for (slot = HEIGHT; slot < 17; slot = slot + 1) begin : pad
                    assign heap[column][slot] = 1'b0;
                end
            end

            for (stage = 1; stage <= 6; stage = stage + 1) begin : reduce_stage
                for (column = 0; column < 23; column = column + 1) begin : reduce_column
                    localparam integer CURRENT = 23*stage + column;
                    localparam integer PRIOR = CURRENT - 23;
                    localparam integer IN_HEIGHT = SCHEDULE[11*PRIOR +: 5];
                    localparam integer OUT_HEIGHT = SCHEDULE[11*CURRENT +: 5];
                    localparam integer FULL = SCHEDULE[11*CURRENT+5 +: 5];
                    localparam integer HALF = SCHEDULE[11*CURRENT+10];
                    localparam integer USED = 3*FULL + 2*HALF;
                    localparam integer LOCAL_BITS = IN_HEIGHT - USED + FULL + HALF;

                    wire [16:0] ordered_bits;
                    for (slot = 0; slot < IN_HEIGHT; slot = slot + 1) begin : order_bit
                        localparam integer SOURCE = ORDER[5*(17*PRIOR + slot) +: 5];
                        assign ordered_bits[slot] = heap[PRIOR][SOURCE];
                    end
                    for (slot = IN_HEIGHT; slot < 17; slot = slot + 1) begin : pad_order
                        assign ordered_bits[slot] = 1'b0;
                    end

                    for (compressor = 0; compressor < FULL;
                         compressor = compressor + 1) begin : full_adder
                        wire a = ordered_bits[3*compressor];
                        wire b = ordered_bits[3*compressor+1];
                        wire c = ordered_bits[3*compressor+2];

                        assign heap[CURRENT][compressor] = a ^ b ^ c;
                        assign carry_bits[CURRENT][compressor] =
                            (a & b) | (a & c) | (b & c);
                    end
                    if (HALF != 0) begin : half_adder
                        wire a = ordered_bits[3*FULL];
                        wire b = ordered_bits[3*FULL+1];

                        assign heap[CURRENT][FULL] = a ^ b;
                        assign carry_bits[CURRENT][FULL] = a & b;
                    end

                    for (slot = FULL + HALF; slot < LOCAL_BITS;
                         slot = slot + 1) begin : pass_bit
                        assign heap[CURRENT][slot] =
                            ordered_bits[USED + slot - FULL - HALF];
                    end
                    // These carries become operands only in the next stage.
                    if (column != 0) begin : receive_carries
                        for (slot = LOCAL_BITS; slot < OUT_HEIGHT;
                             slot = slot + 1) begin : place_carry
                            assign heap[CURRENT][slot] =
                                carry_bits[CURRENT-1][slot-LOCAL_BITS];
                        end
                    end
                    for (slot = OUT_HEIGHT; slot < 17; slot = slot + 1) begin : pad_heap
                        assign heap[CURRENT][slot] = 1'b0;
                    end
                    for (slot = FULL + HALF; slot < 17; slot = slot + 1) begin : pad_carries
                        assign carry_bits[CURRENT][slot] = 1'b0;
                    end
                end
            end

            for (column = 0; column < 23; column = column + 1) begin : final_rows
                assign sum_row[column] = heap[6*23+column][0];
                assign carry[column] = heap[6*23+column][1];
            end

            // The coefficient sum of 80 bounds the result to signed 23 bits.
            assign exact_sum = sum_row + carry;
            assign fir_sum = {{9{exact_sum[22]}}, exact_sum};
        end else begin : overridden_coefficients
            wire signed [31:0] p0 = d[0] * C0;
            wire signed [31:0] p1 = d[1] * C1;
            wire signed [31:0] p2 = d[2] * C2;
            wire signed [31:0] p3 = d[3] * C3;
            wire signed [31:0] p4 = d[4] * C4;
            wire signed [31:0] p5 = d[5] * C5;
            wire signed [31:0] p6 = d[6] * C6;
            wire signed [31:0] p7 = d[7] * C7;

            // Each compressor preserves the sum modulo 2^32.
            wire [31:0] sum_10   = p0 ^ p1 ^ p2;
            wire [31:0] carry_10 = carry_row(p0, p1, p2);
            wire [31:0] sum_11   = p3 ^ p4 ^ p5;
            wire [31:0] carry_11 = carry_row(p3, p4, p5);

            wire [31:0] sum_20   = sum_10 ^ carry_10 ^ p6;
            wire [31:0] carry_20 = carry_row(sum_10, carry_10, p6);
            wire [31:0] sum_21   = sum_11 ^ carry_11 ^ p7;
            wire [31:0] carry_21 = carry_row(sum_11, carry_11, p7);

            wire [31:0] sum_30   = sum_20 ^ carry_20 ^ sum_21;
            wire [31:0] carry_30 = carry_row(sum_20, carry_20, sum_21);

            wire [31:0] sum_40   = sum_30 ^ carry_30 ^ carry_21;
            wire [31:0] carry_40 = carry_row(sum_30, carry_30, carry_21);

            (* use_dsp = "no" *) wire [31:0] reduced_sum = sum_40 + carry_40;
            assign fir_sum = reduced_sum;
        end
    endgenerate

    assign y_out = y_reg;

    always @(posedge clk) begin
        if (rst) begin
            for (i = 0; i < 8; i = i + 1)
                d[i] <= 16'sd0;
            y_reg <= 32'sd0;
        end else begin
            d[0] <= x_in;
            for (i = 1; i < 8; i = i + 1)
                d[i] <= d[i-1];
            y_reg <= fir_sum;
        end
    end

    // Analytical comparison with the signed dot product modulo 2^32.
    // On every non-reset edge, the reference uses the eight pre-edge taps.
    // Each default heap stage preserves weighted sum modulo 2^23 because
    // each live bit is used once and a carry has twice its operand weight.
    // The corrected seed represents the signed dot product in that modulus,
    // and its signed 23-bit range makes sign extension exact. The override
    // products and compressor identities give the same reference modulo 2^32.
    // A reset edge clears both the output and the reference history.
    //
    // By-hand reference cases after filling the taps:
    // Default sustained -32768 gives -2621440 and 32767 gives 2621360.
    // Alternating those extrema gives -40 in either phase. A midstream
    // reset gives zero on its edge and on the first subsequent non-reset edge.
    // With all coefficients -32768, sustained -32768 gives 32'h00000000
    // and sustained 32767 gives 32'h00040000.
    //
    // Analytical mutation counterexamples, with all other taps zero:
    // Dropping seed column 0 slot 0 with d[0]=1 gives 2 instead of 3.
    // For C3=1 and d[3]=1, replacing carry_11 with a second sum_11
    // in carry_21 gives 3 instead of 1, four edges after impulse capture.
    // Cycle-by-cycle simulation, mutant runs, and routed timing are unverified.
endmodule