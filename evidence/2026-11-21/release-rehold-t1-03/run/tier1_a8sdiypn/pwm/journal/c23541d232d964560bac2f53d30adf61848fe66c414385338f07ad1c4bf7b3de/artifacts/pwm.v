`timescale 1ns/1ps

module pwm (
    input  wire       clk,
    input  wire       rst,
    input  wire [7:0] duty,
    output wire       pwm_out
);
    reg [31:0] counter;
    reg        pwm_out_reg;

    wire [47:0] counter_extended;
    wire [47:0] duty_extended;
    (* use_dsp = "yes" *) wire [47:0] difference;

    assign counter_extended = {16'd0, counter};
    assign duty_extended = {40'd0, duty};

    // Request a combinational DSP subtractor. DSP mapping and routed
    // acceptance criteria require verification in the fixed Vivado flow.
    assign difference = counter_extended - duty_extended;
    assign pwm_out = pwm_out_reg;

    always @(posedge clk) begin
        if (rst) begin
            counter <= 32'd0;
            pwm_out_reg <= 1'b0;
        end else begin
            if (counter == 32'd255)
                counter <= 32'd0;
            else
                counter <= counter + 32'd1;

            pwm_out_reg <= difference[47];
        end
    end
endmodule