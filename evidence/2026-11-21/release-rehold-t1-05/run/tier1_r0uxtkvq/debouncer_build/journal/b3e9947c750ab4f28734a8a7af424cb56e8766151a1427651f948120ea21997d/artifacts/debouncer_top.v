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

    wire       sample_match;
    wire       count_reset;
    wire       sample_mismatch;
    wire [3:0] next_state;

    assign clean = clean_reg;
    assign sample_match = noisy ~^ clean_reg;
    assign count_reset = sample_match | rst;
    assign sample_mismatch = sample_match ^ 1'b1;

    // A carry out of the three count bits toggles the registered output.
    assign next_state = {clean_reg, mismatch_count} +
                        {3'b000, sample_mismatch};

    // Binary transition check by cases covers all 64 combinations.
    // Reset clears both registers in 32 cases. A match clears only the
    // count in 16 cases. Of the 16 mismatches, 14 advance the count and
    // two wrap it and toggle clean on the eighth edge, one per direction.
    always @(posedge clk) begin
        if (count_reset)
            mismatch_count <= 3'd0;
        else
            mismatch_count <= next_state[2:0];

        if (rst)
            clean_reg <= 1'b0;
        else
            clean_reg <= next_state[3];
    end

    // Candidate resource mapping and routed setup and hold require Vivado
    // reports from the fixed flow before promotion.
endmodule