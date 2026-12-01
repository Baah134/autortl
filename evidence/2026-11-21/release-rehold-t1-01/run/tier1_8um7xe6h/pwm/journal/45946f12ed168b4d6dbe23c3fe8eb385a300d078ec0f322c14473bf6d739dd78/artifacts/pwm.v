`timescale 1ns/1ps

module pwm (
    input  wire       clk,
    input  wire       rst,
    input  wire [7:0] duty,
    output wire       pwm_out
);
    reg [7:0] counter;
    reg       pwm_out_reg;

    // The difference is in [-255, 255], so bit 47 is set exactly
    // when the pre-edge count is less than the duty sampled at that edge.
    (* use_dsp = "yes" *) wire [47:0] difference;
    assign difference = {40'd0, counter} - {40'd0, duty};
    assign pwm_out = pwm_out_reg;

    always @(posedge clk) begin
        if (rst) begin
            counter     <= 8'd0;
            pwm_out_reg <= 1'b0;
        end else begin
            counter     <= counter + 8'd1;
            pwm_out_reg <= difference[47];
        end
    end

    // Equality at count = duty = 0 distinguishes an inclusive comparison.
    // Count = 255 and duty = 1 distinguishes sampling the incremented count.
    // Reset at count = 255 clears both registers on that edge.
    // Candidate DSP mapping, simulation, and routed acceptance are unverified.
endmodule