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

    wire [3:0] low_index;
    wire [4:0] full_index;
    wire [2:0] count_next;
    wire clean_next;

    // Each nibble covers {noisy, clean_reg} for one counter value.
    // The counter advances modulo eight on a mismatch and clears on a match.
    // At count seven, clean_next is noisy. At all other counts it holds.
    localparam [15:0] COUNT_BIT_0 = 16'h0606;
    localparam [15:0] COUNT_BIT_1 = 16'h0660;
    localparam [31:0] COUNT_BIT_2 = 32'h00666000;
    localparam [31:0] CLEAN_NEXT  = 32'hCAAAAAAA;

    assign clean = clean_reg;
    assign low_index = {count[1:0], noisy, clean_reg};
    assign full_index = {count, noisy, clean_reg};

    assign count_next[0] = COUNT_BIT_0[low_index];
    assign count_next[1] = COUNT_BIT_1[low_index];
    assign count_next[2] = COUNT_BIT_2[full_index];
    assign clean_next = CLEAN_NEXT[full_index];

    // Vivado infers the registers and LUT logic. Candidate simulation,
    // routed timing, and LUT packing remain unverified.
    always @(posedge clk) begin
        if (rst) begin
            count     <= 3'd0;
            clean_reg <= 1'b0;
        end else begin
            count     <= count_next;
            clean_reg <= clean_next;
        end
    end
endmodule