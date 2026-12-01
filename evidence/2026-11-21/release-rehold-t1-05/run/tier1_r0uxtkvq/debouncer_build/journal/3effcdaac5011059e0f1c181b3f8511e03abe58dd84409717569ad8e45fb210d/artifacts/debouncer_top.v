`timescale 1ns/1ps
// @latency 0
module debouncer_top (
    input wire clk,
    input wire rst,
    input wire noisy,
    output wire clean
);
    reg [2:0] mismatch_count;
    reg clean_reg;

    wire [3:0] incremented_count;
    wire clear_count;

    assign clean = clean_reg;
    assign incremented_count = {1'b0, mismatch_count} + 4'd1;
    assign clear_count = rst | (noisy == clean_reg);

    always @(posedge clk) begin
        if (clear_count)
            mismatch_count <= 3'd0;
        else
            mismatch_count <= incremented_count[2:0];

        if (rst)
            clean_reg <= 1'b0;
        else if (incremented_count[3])
            clean_reg <= noisy;
    end

    // The 32 reset cases clear both registers. The 16 non-reset match
    // cases clear the count and preserve clean, including a reload at seven.
    // For each mismatch direction, counts zero through six advance with
    // clean held. At seven the count wraps and clean takes noisy, so the
    // eighth pre-edge sample sees the old value and the ninth sees the new one.
    // Candidate simulation, routed LUT count, and timing remain unverified.
endmodule