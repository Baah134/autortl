`timescale 1ns/1ps

module pwm (
    input  wire       clk,
    input  wire       rst,
    input  wire [7:0] duty,
    output wire       pwm_out
);
    reg [31:0] counter;
    reg        pwm_out_reg;

    (* use_dsp = "yes" *) wire [32:0] count_minus_duty;

    assign count_minus_duty = {1'b0, counter} - {25'd0, duty};
    assign pwm_out = pwm_out_reg;

    always @(posedge clk) begin
        if (rst) begin
            counter     <= 32'd0;
            pwm_out_reg <= 1'b0;
        end else begin
            if (counter == 32'd255)
                counter <= 32'd0;
            else
                counter <= counter + 32'd1;

            pwm_out_reg <= count_minus_duty[32];
        end
    end
endmodule