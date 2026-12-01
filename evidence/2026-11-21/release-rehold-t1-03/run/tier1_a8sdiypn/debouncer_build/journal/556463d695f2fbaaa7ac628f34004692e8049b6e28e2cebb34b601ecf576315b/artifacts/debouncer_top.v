`timescale 1ns/1ps
// @latency 0
module debouncer_top (
    input  wire clk,
    input  wire rst,
    input  wire noisy,
    output wire clean
);
    reg [2:0] count;
    reg       clean_reg;

    wire       mismatch;
    wire [2:0] next_count;
    wire       next_clean;

    assign clean = clean_reg;
    assign mismatch = noisy ^ clean_reg;

    // Express each next-state bit directly for Vivado LUT inference.
    assign next_count[0] = mismatch & ~count[0];
    assign next_count[1] = mismatch & (count[1] ^ count[0]);
    assign next_count[2] = mismatch & (count[2] ^ (count[1] & count[0]));

    // At count seven the increment wraps, and clean takes the sample.
    assign next_clean = (&count) ? noisy : clean_reg;

    always @(posedge clk) begin
        if (rst) begin
            count     <= 3'd0;
            clean_reg <= 1'b0;
        end else begin
            count     <= next_count;
            clean_reg <= next_clean;
        end
    end
endmodule