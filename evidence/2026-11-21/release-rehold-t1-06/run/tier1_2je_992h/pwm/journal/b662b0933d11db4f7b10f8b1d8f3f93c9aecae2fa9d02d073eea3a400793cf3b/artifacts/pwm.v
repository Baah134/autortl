`timescale 1ns/1ps

module pwm (
    input  wire       clk,
    input  wire       rst,
    input  wire [7:0] duty,
    output wire       pwm_out
);
    reg [7:0] phase;
    reg        pwm_q;

    assign pwm_out = pwm_q;

    // The 8-bit increment lets Vivado infer the carry chain and wraps at 255.
    always @(posedge clk) begin
        if (rst) begin
            phase <= 8'd0;
            pwm_q <= 1'b0;
        end else begin
            phase <= phase + 8'd1;
            pwm_q <= (phase < duty);
        end
    end
endmodule