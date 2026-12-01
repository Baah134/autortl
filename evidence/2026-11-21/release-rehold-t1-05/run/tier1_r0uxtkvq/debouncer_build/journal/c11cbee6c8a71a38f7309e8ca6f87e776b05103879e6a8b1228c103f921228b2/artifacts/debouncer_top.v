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

    wire mismatch;
    wire [2:0] count_next;
    wire clean_next;

    assign clean = clean_reg;
    assign mismatch = noisy ^ clean_reg;

    assign count_next[0] = mismatch & ~mismatch_count[0];
    assign count_next[1] = mismatch & (mismatch_count[1] ^ mismatch_count[0]);
    assign count_next[2] = mismatch &
                          (mismatch_count[2] ^ (&mismatch_count[1:0]));
    assign clean_next = clean_reg ^ (mismatch & (&mismatch_count));

    // The reset branch clears both registers in all 32 reset cases.
    // With reset low, the 16 match cases clear the count and hold clean.
    // For each mismatch direction, counts 0 through 6 advance to 1 through 7.
    // At count 7, both mismatch directions wrap to 0 and update clean to noisy.
    // The eighth sample sees the old clean before its edge. The ninth sees
    // the value registered on the eighth edge.
    always @(posedge clk) begin
        if (rst) begin
            mismatch_count <= 3'd0;
            clean_reg      <= 1'b0;
        end else begin
            mismatch_count <= count_next;
            clean_reg      <= clean_next;
        end
    end
endmodule