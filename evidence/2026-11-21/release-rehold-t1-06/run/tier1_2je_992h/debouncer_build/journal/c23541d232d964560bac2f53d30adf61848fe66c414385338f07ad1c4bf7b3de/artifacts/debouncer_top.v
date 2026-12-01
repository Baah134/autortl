`timescale 1ns/1ps
// @latency 0
module debouncer_top (
    input wire clk,
    input wire rst,
    input wire noisy,
    output wire clean
);
    (* extract_enable = "no" *) reg [3:0] state;

    wire mismatch;
    wire clear_age;
    (* use_dsp = "yes" *) wire [3:0] sum;

    assign clean = state[3];
    assign mismatch = noisy ^ clean;
    assign clear_age = rst | ~mismatch;
    assign sum = state + {3'b000, mismatch};

    // Reset clears both fields at every age. A match adds zero and clears age.
    // On a mismatch, ages zero through six advance without changing clean.
    // At age seven, the carry toggles clean and the low bits wrap to zero.
    always @(posedge clk) begin
        if (rst)
            state[3] <= 1'b0;
        else
            state[3] <= sum[3];

        if (clear_age)
            state[2:0] <= 3'b000;
        else
            state[2:0] <= sum[2:0];
    end

    // Candidate tool receipts, primitive mapping, routed metrics, and
    // evaluator acceptance remain unverified under the no-tools instruction.
endmodule