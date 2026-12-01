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
    wire clean_enable;

    assign clean = clean_reg;
    assign mismatch = noisy ^ clean_reg;

    // Each bit implements a three-bit increment gated by a mismatch.
    assign count_next[0] = mismatch & ~mismatch_count[0];
    assign count_next[1] = mismatch & (mismatch_count[1] ^ mismatch_count[0]);
    assign count_next[2] = mismatch & (mismatch_count[2] ^ (&mismatch_count[1:0]));
    assign clean_enable = mismatch & (&mismatch_count);

    always @(posedge clk) begin
        if (rst) begin
            mismatch_count <= 3'd0;
            clean_reg <= 1'b0;
        end else begin
            mismatch_count <= count_next;
            if (clean_enable)
                clean_reg <= noisy;
        end
    end

    // LUT packing and promotion gates require candidate Vivado results.
endmodule