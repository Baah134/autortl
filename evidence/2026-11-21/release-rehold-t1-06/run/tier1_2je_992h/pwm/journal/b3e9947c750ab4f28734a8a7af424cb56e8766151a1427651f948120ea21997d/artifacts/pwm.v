`timescale 1ns/1ps

module pwm (
    input  wire       clk,
    input  wire       rst,
    input  wire [7:0] duty,
    output wire       pwm_out
);
    reg [7:0] phase;
    reg       pwm_q;

    (* use_dsp = "yes" *) wire [47:0] difference;
    assign difference = {40'd0, phase} - {40'd0, duty};
    assign pwm_out = pwm_q;

    always @(posedge clk) begin
        if (rst) begin
            phase <= 8'd0;
            pwm_q <= 1'b0;
        end else begin
            phase <= phase + 8'd1;
            pwm_q <= difference[47];
        end
    end

    // Primitive mapping and independent simulation remain unverified.
endmodule