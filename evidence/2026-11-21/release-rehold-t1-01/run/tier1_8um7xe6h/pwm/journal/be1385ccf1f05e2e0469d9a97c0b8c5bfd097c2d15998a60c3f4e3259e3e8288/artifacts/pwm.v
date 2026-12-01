`timescale 1ns/1ps

module pwm (
    input  wire       clk,
    input  wire       rst,
    input  wire [7:0] duty,
    output wire       pwm_out
);
    (* use_dsp = "yes" *) reg [47:0] accumulator;
    (* use_dsp = "yes" *) wire [47:0] difference;
    wire [7:0] phase;
    reg pwm_out_reg;

    assign phase = accumulator[7:0];
    assign difference = {40'd0, phase} - {40'd0, duty};
    assign pwm_out = pwm_out_reg;

    always @(posedge clk) begin
        if (rst) begin
            accumulator <= 48'd0;
            pwm_out_reg <= 1'b0;
        end else begin
            accumulator <= accumulator + 48'd1;
            pwm_out_reg <= difference[47];
        end
    end

    // The low eight bits increment modulo 256. For every phase and duty,
    // the difference is in [-255, 255], so its sign implements phase < duty.
    // At phase 0 with duty 0, an inclusive comparison gives the wrong result.
    // At phase 255 with duty changing to 1, next-phase sampling gives the
    // wrong result on the wrap edge. The following edge samples phase 0.
    // A reset edge during a high pulse clears both the output and the phase.
    // Exact DSP mapping, tool exits, routed utilization and timing are unverified.
endmodule