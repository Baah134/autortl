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
    genvar column, term, stage, slot;

    function integer term_shift;
        input integer index;
        begin
            case (index)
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
        integer index;
        integer shift;
        begin
            term_count = 0;
            for (index = 0; index < limit; index = index + 1) begin
                shift = term_shift(index);
                if ((col >= shift) && (col < shift + 16))
                    term_count = term_count + 1;
            end
        end
    endfunction

    function [22:0] heap_correction;
        input [22:0] complement_units;
        integer index;
        begin
            heap_correction = complement_units;
            for (index = 0; index < 16; index = index + 1)
                heap_correction = heap_correction -
                                  (23'd1 << (15 + term_shift(index)));
        end
    endfunction

    // Each schedule entry packs the input height and the full- and
    // half-adder counts. The schedule is evaluated at elaboration.
    function [6*23*15-1:0] dadda_schedule;
        input [22:0] correction;
        reg [23*5-1:0] heights;
        integer level;
        integer col;
        integer target;
        integer height;
        integer incoming;
        integer reduction;
        integer full_count;
        integer half_count;
        begin
            dadda_schedule = 0;
            heights = 0;
            for (col = 0; col < 23; col = col + 1)
                heights[5*col +: 5] = term_count(col, 16) + correction[col];

            for (level = 0; level < 6; level = level + 1) begin
                case (level)
                    0: target = 13;
                    1: target = 9;
                    2: target = 6;
                    3: target = 4;
                    4: target = 3;
                    default: target = 2;
                endcase
                incoming = 0;
                for (col = 0; col < 23; col = col + 1) begin
                    height = heights[5*col +: 5];
                    reduction = height + incoming - target;
                    if (reduction < 0)
                        reduction = 0;
                    full_count = reduction / 2;
                    half_count = reduction % 2;
                    dadda_schedule[15*(23*level+col) +: 15] =
                        {height[4:0], full_count[4:0], half_count[4:0]};
                    heights[5*col +: 5] = height + incoming - reduction;
                    incoming = full_count + half_count;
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
            // The signed complements of d[1] and d[6] each need a unit
            // at column zero. Fold both units and all sign weights together.
            localparam [22:0] CORRECTION = heap_correction(23'd2);
            localparam [6*23*15-1:0] SCHEDULE = dadda_schedule(CORRECTION);

            wire signed [15:0] term_bits [0:15];
            wire [16:0] heap [0:7*23-1];
            wire [16:0] carry_bits [0:6*23-1];
            wire [22:0] final_a;
            wire [22:0] final_b;
            (* use_dsp = "no" *) wire signed [22:0] exact_sum;

            assign term_bits[0]  = d[0];
            assign term_bits[1]  = d[0];
            assign term_bits[2]  = d[1];
            assign term_bits[3]  = ~d[1];
            assign term_bits[4]  = d[2];
            assign term_bits[5]  = d[2];
            assign term_bits[6]  = d[3];
            assign term_bits[7]  = d[3];
            assign term_bits[8]  = d[4];
            assign term_bits[9]  = d[4];
            assign term_bits[10] = d[5];
            assign term_bits[11] = d[5];
            assign term_bits[12] = d[6];
            assign term_bits[13] = ~d[6];
            assign term_bits[14] = d[7];
            assign term_bits[15] = d[7];

            for (column = 0; column < 23; column = column + 1) begin : columns
                localparam integer TERM_COUNT = term_count(column, 16);

                for (term = 0; term < 16; term = term + 1) begin : terms
                    localparam integer BIT_INDEX = column - term_shift(term);
                    if ((BIT_INDEX >= 0) && (BIT_INDEX < 16)) begin : occupied
                        localparam integer POSITION = term_count(column, term);
                        assign heap[column][POSITION] =
                            term_bits[term][BIT_INDEX] ^ (BIT_INDEX == 15);
                    end
                end
                for (slot = TERM_COUNT; slot < 17; slot = slot + 1) begin : seed_tail
                    assign heap[column][slot] = (slot == TERM_COUNT) &&
                                                CORRECTION[column];
                end

                assign final_a[column] = heap[6*23+column][0];
                assign final_b[column] = heap[6*23+column][1];
            end

            for (stage = 0; stage < 6; stage = stage + 1) begin : stages
                for (column = 0; column < 23; column = column + 1) begin : columns
                    localparam integer INDEX = 23*stage + column;
                    localparam [14:0] ENTRY = SCHEDULE[15*INDEX +: 15];
                    localparam integer HEIGHT = ENTRY[14:10];
                    localparam integer FULL_COUNT = ENTRY[9:5];
                    localparam integer HALF_COUNT = ENTRY[4:0];
                    localparam integer ADDER_COUNT = FULL_COUNT + HALF_COUNT;
                    localparam integer CONSUMED = 3*FULL_COUNT + 2*HALF_COUNT;
                    localparam integer LOCAL_COUNT = ADDER_COUNT + HEIGHT - CONSUMED;
                    localparam integer PREVIOUS = (column == 0) ? INDEX : INDEX-1;
                    localparam [14:0] PREVIOUS_ENTRY = SCHEDULE[15*PREVIOUS +: 15];
                    localparam integer INCOMING = (column == 0) ? 0 :
                        (int_width(PREVIOUS_ENTRY[9:5]) + int_width(PREVIOUS_ENTRY[4:0]));

                    // Compress only bits from the preceding stage. Carries
                    // from the column to the left enter the next heap.
                    for (slot = 0; slot < 17; slot = slot + 1) begin : bits
                        if (slot < FULL_COUNT) begin : full_adder
                            wire a, b, c;
                            assign a = heap[INDEX][3*slot];
                            assign b = heap[INDEX][3*slot+1];
                            assign c = heap[INDEX][3*slot+2];
                            assign heap[INDEX+23][slot] = a ^ b ^ c;
                            assign carry_bits[INDEX][slot] = (a & b) | (a & c) | (b & c);
                        end else if (slot < ADDER_COUNT) begin : half_adder
                            localparam integer BASE = 3*FULL_COUNT + 2*(slot-FULL_COUNT);
                            wire a, b;
                            assign a = heap[INDEX][BASE];
                            assign b = heap[INDEX][BASE+1];
                            assign heap[INDEX+23][slot] = a ^ b;
                            assign carry_bits[INDEX][slot] = a & b;
                        end else begin : forward_bits
                            assign carry_bits[INDEX][slot] = 1'b0;
                            if (slot < LOCAL_COUNT) begin : uncompressed
                                assign heap[INDEX+23][slot] =
                                    heap[INDEX][CONSUMED+slot-ADDER_COUNT];
                            end else if (slot < LOCAL_COUNT + INCOMING) begin : incoming
                                assign heap[INDEX+23][slot] =
                                    carry_bits[PREVIOUS][slot-LOCAL_COUNT];
                            end else begin : empty
                                assign heap[INDEX+23][slot] = 1'b0;
                            end
                        end
                    end
                end
            end

            assign exact_sum = final_a + final_b;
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

    function integer int_width;
        input [4:0] count;
        begin
            int_width = {27'd0, count};
        end
    endfunction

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

    // Signed reference vectors derived by hand. Simulation and routed
    // timing were not run, and the mutant counterexamples are analytical.
    // With cleared taps, the first non-reset edge must output 00000000.
    // Removing correction bit 1 gives FFFFFFFE on that edge.
    // For a -32768 impulse, the capture edge outputs 00000000 and the
    // next edge outputs FFFE8000. These edges detect a one-cycle offset.
    // Zero-extending the 23-bit result gives 007E8000 on the second edge.
    // Eight pre-edge taps of -32768 give FFD80000. Eight of 32767
    // give 0027FFB0. Alternating those extrema gives FFFFFFD8.
    // A midstream reset edge and the next non-reset edge both give zero.
    // With all coefficients overridden to -32768 and consecutive
    // -32768 inputs, two, four, and eight populated pre-edge taps
    // give 80000000, 00000000, and 00000000 respectively.
endmodule