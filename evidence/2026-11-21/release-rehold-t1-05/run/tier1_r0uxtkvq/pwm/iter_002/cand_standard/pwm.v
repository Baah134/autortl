`timescale 1ns/1ps

module pwm (
    input  wire       clk,
    input  wire       rst,
    input  wire [7:0] duty,
    output wire       pwm_out
);
    // Request DSP inference for the registered accumulator.
    (* use_dsp = "yes" *) reg [47:0] accumulator;
    reg pwm_out_reg;

    assign pwm_out = pwm_out_reg;

    always @(posedge clk) begin
        if (rst)
            accumulator <= 48'd0;
        else
            accumulator <= accumulator + 48'd1;
    end

    always @(posedge clk) begin
        if (rst)
            pwm_out_reg <= 1'b0;
        else
            pwm_out_reg <= (accumulator[7:0] < duty);
    end
endmodule