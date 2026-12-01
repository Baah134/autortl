`timescale 1ns/1ps

// Iteration 5 objective-floor stop. Retain iteration 4 and skip candidate generation.
// If further optimization is desired, please request replanning.
// Any new experiment must preserve the rising-edge comparison of the pre-edge
// phase against duty, modulo-256 wrap, active-high synchronous reset priority,
// and registered pwm_out. Keep the top latency unannotated and all verification
// gates in force.

module pwm (
    input  wire       clk,
    input  wire       rst,
    input  wire [7:0] duty,
    output wire       pwm_out
);
    // Behavioral DSP inference. The PREG and RSTP mapping requires synthesis verification.
    (* use_dsp = "yes" *) reg [47:0] phase_accumulator;
    (* use_dsp = "yes" *) wire [47:0] difference;
    wire [7:0] phase;
    reg pwm_q;

    assign phase = phase_accumulator[7:0];
    assign difference = {40'd0, phase} - {40'd0, duty};
    assign pwm_out = pwm_q;

    always @(posedge clk) begin
        if (rst) begin
            phase_accumulator <= 48'd0;
            pwm_q <= 1'b0;
        end else begin
            phase_accumulator <= phase_accumulator + 48'd1;
            pwm_q <= difference[47];
        end
    end

    // For every unsigned phase/duty pair, the difference lies in [-255, 255].
    // Bit 47 therefore equals (phase < duty). The accumulator low byte
    // increments modulo 256, and pwm_q samples the pre-edge phase.
    //
    // Manual trace (pre-edge phase, rst, duty) -> (next phase, pwm_out).
    // (254, 0, 255) -> (255, 1). Comparing the next phase gives 0.
    // (255, 0,   1) -> (  0, 0). Comparing the next phase gives 1.
    // (  0, 0,   2) -> (  1, 1).
    // (  1, 1,   3) -> (  0, 0). Giving comparison priority gives 1.
    // (  0, 0,   1) -> (  1, 1).
    // A falling-edge output update would leave the previous 0 immediately
    // after the first listed rising edge if duty was 0 at the preceding fall.
    // These are analytical checks. Simulation and routed timing remain unverified.
endmodule