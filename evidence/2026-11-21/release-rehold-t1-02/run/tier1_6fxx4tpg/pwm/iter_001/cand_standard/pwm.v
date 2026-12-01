`timescale 1ns/1ps

module pwm (
    input  wire       clk,
    input  wire       rst,
    input  wire [7:0] duty,
    output reg        pwm_out
);
    // Reset establishes zero. The original counter increments through 255
    // and then returns to zero, so eight bits represent every reachable count.
    reg [7:0] counter;

    always @(posedge clk) begin
        if (rst) begin
            counter <= 8'd0;
            pwm_out <= 1'b0;
        end else begin
            counter <= counter + 8'd1;
            pwm_out <= (counter < duty);
        end
    end

    // Analytical check: after k non-reset edges since reset, the pre-edge
    // phase is k mod 256. For every phase and duty, the edge registers
    // whether that phase is below the current duty. A reset edge clears the
    // output even mid-period and restarts the phase for the following edge.
    //
    // Counterexamples to the mutated rules (pre-edge phase, duty, output):
    // Next-count compare: (0, 1, 1) becomes (0, 1, 0).
    // Inclusive compare:  (0, 0, 0) becomes (0, 0, 1).
    // Early wrap at 254:  (254, 255, 1), (255, 1, 0), (0, 2, 1)
    // becomes             (254, 255, 1),   (0, 1, 1), (1, 2, 1).
endmodule