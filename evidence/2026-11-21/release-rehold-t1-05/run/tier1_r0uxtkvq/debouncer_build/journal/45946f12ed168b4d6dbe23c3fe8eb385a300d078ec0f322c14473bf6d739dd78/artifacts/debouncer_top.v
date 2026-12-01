`timescale 1ns/1ps
// @latency 0
module debouncer_top (
    input wire clk,
    input wire rst,
    input wire noisy,
    output wire clean
);
    reg [2:0] mismatch_count;
    reg       clean_reg;

    wire       mismatch;
    wire       count_reset;
    wire [3:0] state_bits;
    wire [3:0] advanced_state;

    assign clean = clean_reg;
    assign mismatch = noisy ^ clean_reg;
    assign count_reset = rst | ~mismatch;

    // A count overflow toggles the output bit in the same addition.
    assign state_bits = {clean_reg, mismatch_count};
    assign advanced_state = state_bits + {3'b000, mismatch};

    always @(posedge clk) begin
        if (count_reset)
            mismatch_count <= 3'd0;
        else
            mismatch_count <= advanced_state[2:0];

        if (rst)
            clean_reg <= 1'b0;
        else
            clean_reg <= advanced_state[3];
    end

    // The 64 binary transitions partition into 32 resets that clear both
    // registers, 16 matches that clear only the count, and 16 mismatches.
    // In each mismatch direction, counts 0 through 6 increment with clean
    // held. Count 7 wraps and toggles clean. At count 7 a match still holds
    // clean and a reset still clears it.
    // With eight consecutive mismatches from count zero, the eighth pre-edge
    // sample sees the old clean and the ninth sees the update in either direction.
    // Candidate mapping, routed timing, and evaluator acceptance are unverified.
endmodule