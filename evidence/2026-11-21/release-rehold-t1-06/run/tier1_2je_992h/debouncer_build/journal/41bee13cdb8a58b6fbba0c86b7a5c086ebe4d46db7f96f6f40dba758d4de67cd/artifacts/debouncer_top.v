`timescale 1ns/1ps
// @latency 0
module debouncer_top (
    input  wire clk,
    input  wire rst,
    input  wire noisy,
    output wire clean
);
    reg       clean_reg;
    reg [2:0] differing_count;
    wire      mismatch;
    wire      update_clean;
    wire [2:0] next_count;

    assign clean = clean_reg;
    assign mismatch = noisy ^ clean_reg;

    // The three-bit increment wraps to zero on the eighth mismatch.
    assign next_count[0] = mismatch & ~differing_count[0];
    assign next_count[1] = mismatch & (differing_count[1] ^ differing_count[0]);
    assign next_count[2] = mismatch & (differing_count[2] ^ (&differing_count[1:0]));
    assign update_clean = mismatch & (&differing_count);

    always @(posedge clk) begin
        if (rst) begin
            differing_count <= 3'd0;
            clean_reg <= 1'b0;
        end else begin
            differing_count <= next_count;
            if (update_clean)
                clean_reg <= noisy;
        end
    end
endmodule