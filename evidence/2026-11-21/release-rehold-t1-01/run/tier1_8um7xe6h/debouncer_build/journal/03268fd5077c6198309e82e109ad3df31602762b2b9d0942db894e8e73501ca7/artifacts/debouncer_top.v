`timescale 1ns/1ps
// @latency 0
module debouncer_top (
    input  wire clk,
    input  wire rst,
    input  wire noisy,
    output wire clean
);
    (* shreg_extract = "no", extract_reset = "yes" *)
    reg [2:0] state;
    (* extract_enable = "yes", extract_reset = "yes" *)
    reg clean_reg;

    wire state_reset;
    wire shift_feedback;
    wire terminal_state;

    assign clean = clean_reg;
    assign state_reset = rst | (noisy == clean_reg);

    // Both functions share the same three inputs for dual-output LUT packing.
    // State sequence: 000 -> 001 -> 011 -> 111 -> 110 -> 101 -> 010 -> 100 -> 000.
    assign shift_feedback = state[2] ^ (~state[1] | state[0]);
    assign terminal_state = (state == 3'b100);

    always @(posedge clk) begin
        if (state_reset)
            state <= 3'b000;
        else
            state <= {state[1:0], shift_feedback};

        if (rst)
            clean_reg <= 1'b0;
        else if (terminal_state)
            clean_reg <= noisy;
    end
endmodule