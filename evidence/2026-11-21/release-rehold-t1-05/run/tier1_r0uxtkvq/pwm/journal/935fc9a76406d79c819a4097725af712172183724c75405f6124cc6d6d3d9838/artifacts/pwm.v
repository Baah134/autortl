`timescale 1ns/1ps

module pwm (
    input  wire       clk,
    input  wire       rst,
    input  wire [7:0] duty,
    output wire       pwm_out
);
    (* use_dsp = "yes" *) reg [47:0] accumulator;
    (* use_dsp = "yes" *) reg [47:0] difference_reg;

    wire [47:0] count_extended;
    wire [47:0] duty_extended;

    assign count_extended = {40'd0, accumulator[7:0]};
    assign duty_extended  = {40'd0, duty};
    assign pwm_out = difference_reg[47];

    // The difference is in [-255, 255], so bit 47 is set exactly
    // when the pre-edge count is strictly less than the sampled duty.
    always @(posedge clk) begin
        if (rst) begin
            accumulator    <= 48'd0;
            difference_reg <= 48'd0;
        end else begin
            accumulator    <= accumulator + 48'd1;
            difference_reg <= count_extended - duty_extended;
        end
    end

    // DSP mapping, simulation, mutation checks, and routed timing are unverified.
endmodule