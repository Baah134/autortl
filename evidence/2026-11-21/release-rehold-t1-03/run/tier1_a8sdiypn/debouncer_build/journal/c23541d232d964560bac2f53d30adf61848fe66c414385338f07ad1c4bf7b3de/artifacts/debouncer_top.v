`timescale 1ns/1ps
// @latency 0
module debouncer_top (
    input wire clk,
    input wire rst,
    input wire noisy,
    output wire clean
);
    (* extract_enable = "no", extract_reset = "yes" *) reg [2:0] count;
    (* extract_enable = "no", extract_reset = "yes" *) reg clean_reg;

    wire mismatch;
    wire [2:0] count_next;
    wire clean_next;

    assign clean = clean_reg;
    assign mismatch = noisy ^ clean_reg;

    assign count_next[0] = mismatch & ~count[0];
    assign count_next[1] = mismatch & (count[1] ^ count[0]);
    assign count_next[2] = mismatch & (count[2] ^ (count[1] & count[0]));
    assign clean_next = (&count) ? noisy : clean_reg;

    // Of the 64 binary cases, reset clears both registers in 32.
    // Without reset, 16 matches clear count and preserve clean, including
    // at count seven where selecting noisy gives the same value.
    // The other 16 cases increment modulo eight and load noisy at seven.
    // Dual-output LUT packing depends on Vivado mapping and is unverified.
    always @(posedge clk) begin
        if (rst) begin
            count     <= 3'b000;
            clean_reg <= 1'b0;
        end else begin
            count     <= count_next;
            clean_reg <= clean_next;
        end
    end
endmodule