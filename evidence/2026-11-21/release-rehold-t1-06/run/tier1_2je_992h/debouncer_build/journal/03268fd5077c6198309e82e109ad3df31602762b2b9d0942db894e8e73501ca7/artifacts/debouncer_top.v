`timescale 1ns/1ps
// @latency 0
module debouncer_top (
    input wire clk,
    input wire rst,
    input wire noisy,
    output wire clean
);
    (* extract_enable = "no" *) reg [2:0] gray_count;
    (* extract_enable = "no" *) reg clean_reg;

    wire mismatch;
    wire terminal_count;
    wire [2:0] count_d;
    wire clean_d;

    assign clean = clean_reg;
    assign mismatch = noisy ^ clean_reg;
    assign terminal_count = (gray_count == 3'b100);

    // Gray sequence on mismatches: 000, 001, 011, 010, 110, 111, 101, 100.
    // Each intended LUT pair fits within the same five input signals.
    assign count_d[0] = mismatch & ~(gray_count[2] ^ gray_count[1]);
    assign count_d[1] = mismatch & ((~gray_count[2] & gray_count[0]) |
                                   (gray_count[1] & ~gray_count[0]));

    assign count_d[2] = mismatch & ((gray_count[1] & ~gray_count[0]) |
                                   (gray_count[2] & gray_count[0]));
    assign clean_d = clean_reg ^ (mismatch & terminal_count);

    always @(posedge clk) begin
        if (rst) begin
            gray_count <= 3'b000;
            clean_reg  <= 1'b0;
        end else begin
            gray_count <= count_d;
            clean_reg  <= clean_d;
        end
    end

    // The retained routed report shows three LUTs for the baseline.
    // The inferred LUT pairing requires a routed report for this module.
endmodule