`timescale 1ns/1ps
// @latency 0
module debouncer_top (
    input wire clk,
    input wire rst,
    input wire noisy,
    output wire clean
);
    // Encodings for binary counts 0 through 7, in order.
    // 000, 001, 011, 111, 110, 101, 010, 100
    (* fsm_encoding = "none", extract_reset = "yes", extract_enable = "no" *)
    reg [2:0] state;
    (* extract_reset = "yes", extract_enable = "no" *)
    reg clean_reg;

    wire state_reset;
    wire feedback;
    wire clean_next;

    assign clean = clean_reg;
    assign state_reset = rst | (noisy == clean_reg);
    assign feedback = ~state[2] ^ (state[1] & ~state[0]);
    assign clean_next = (state == 3'b100) ? noisy : clean_reg;

    // Across all eight encodings, reset clears both registers. With
    // reset low, a match clears the count and holds clean. A mismatch
    // advances the count modulo eight and changes clean only at count 7.
    // Candidate simulation, routed metrics, and acceptance remain unverified.
    always @(posedge clk) begin
        if (state_reset)
            state <= 3'b000;
        else
            state <= {state[1:0], feedback};

        if (rst)
            clean_reg <= 1'b0;
        else
            clean_reg <= clean_next;
    end
endmodule