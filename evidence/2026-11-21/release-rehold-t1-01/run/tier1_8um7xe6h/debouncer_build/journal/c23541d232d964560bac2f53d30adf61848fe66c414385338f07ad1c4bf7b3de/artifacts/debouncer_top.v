`timescale 1ns/1ps
// @latency 0
module debouncer_top (
    input  wire clk,
    input  wire rst,
    input  wire noisy,
    output wire clean
);
    reg [2:0] count_state;
    reg       clean_reg;

    // Shift sequence: 000 -> 001 -> 011 -> 111 -> 110 -> 101 -> 010 -> 100 -> 000.
    localparam [7:0] FEEDBACK_TABLE = 8'b0100_1011;
    localparam [7:0] TERMINAL_TABLE = 8'b0001_0000;

    wire feedback;
    wire terminal_count;
    wire clear_count;

    // Both truth tables share the same three inputs for dual-output LUT packing.
    // Physical packing is determined by Vivado.
    assign feedback       = FEEDBACK_TABLE[count_state];
    assign terminal_count = TERMINAL_TABLE[count_state];
    assign clear_count    = rst | (noisy == clean_reg);
    assign clean          = clean_reg;

    always @(posedge clk) begin
        if (clear_count)
            count_state <= 3'b000;
        else
            count_state <= {count_state[1:0], feedback};

        if (rst)
            clean_reg <= 1'b0;
        else if (terminal_count)
            clean_reg <= noisy;
    end
endmodule