`timescale 1ns/1ps

module pwm (
    input  wire       clk,
    input  wire       rst,
    input  wire [7:0] duty,
    output wire       pwm_out
);
    reg  [7:0] phase;
    reg        pwm_reg;
    wire [7:0] next_phase;

    // Express the cascaded carry increment in arithmetic form for inference.
    // Each phase bit propagates its carry in and XORs it into the sum.
    // The low nibble starts with carry one and feeds the high nibble.
    assign next_phase = phase + 8'd1;
    assign pwm_out = pwm_reg;

    // The reference phase is the number of non-reset edges since reset
    // modulo 256. Reset establishes zero in both implementations.
    // The frozen counter increments 0 through 254 and explicitly wraps
    // 255 to zero, so its upper 24 bits remain zero by induction.
    // At every edge the reference output is zero on reset, or one iff
    // the pre-edge reference phase is in [0, duty). This holds for all
    // phase and duty pairs, with duty chosen independently at each edge.
    //
    // With reset low, adjacent (phase, duty) pairs (0, 0) and (1, 2)
    // give outputs 0 and 1. An inclusive comparison fails at (0, 0)
    // and a post-increment comparison fails at (1, 2).
    // At phase 255 with duty 1, either reset level gives output zero
    // and next phase zero. The next non-reset edge with duty 1 gives one.

    always @(posedge clk) begin
        if (rst) begin
            phase   <= 8'd0;
            pwm_reg <= 1'b0;
        end else begin
            phase   <= next_phase;
            pwm_reg <= (phase < duty);
        end
    end
endmodule