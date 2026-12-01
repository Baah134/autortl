`timescale 1ns/1ps
// @latency 0
module debouncer_top (
    input wire clk,
    input wire rst,
    input wire noisy,
    output wire clean
);
    reg [2:0] count;
    reg clean_reg;

    wire mismatch;
    wire [2:0] count_next;
    wire clean_enable;

    assign clean = clean_reg;
    assign mismatch = noisy ^ clean_reg;

    // Low and middle bits share the mismatch and low counter inputs.
    assign count_next[0] = mismatch & ~count[0];
    assign count_next[1] = mismatch & (count[1] ^ count[0]);

    // High bit and clean enable share the same five inputs.
    assign count_next[2] = mismatch & (count[2] ^ (&count[1:0]));
    assign clean_enable = mismatch & (&count);

    always @(posedge clk) begin
        if (rst) begin
            count <= 3'b000;
            clean_reg <= 1'b0;
        end else begin
            count <= count_next;
            if (clean_enable)
                clean_reg <= noisy;
        end
    end

    // Physical LUT pairing is left to Vivado. Pairing, mutation checks,
    // and candidate acceptance gates remain unverified.
endmodule