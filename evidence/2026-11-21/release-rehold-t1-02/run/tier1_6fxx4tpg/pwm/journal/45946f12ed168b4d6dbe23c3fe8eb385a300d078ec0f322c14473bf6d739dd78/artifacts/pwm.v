`timescale 1ns/1ps

module pwm (
    input  wire       clk,
    input  wire       rst,
    input  wire [7:0] duty,
    output wire       pwm_out
);
    reg [31:0] counter;
    (* use_dsp = "yes" *) reg [47:0] difference;

    always @(posedge clk) begin
        if (rst)
            counter <= 32'd0;
        else if (counter == 32'd255)
            counter <= 32'd0;
        else
            counter <= counter + 32'd1;
    end

    // Sample the pre-edge counter and duty in the registered subtractor.
    always @(posedge clk) begin
        if (rst)
            difference <= 48'd0;
        else
            difference <= {16'd0, counter} - {40'd0, duty};
    end

    assign pwm_out = difference[47];

    // DSP mapping, simulation, and routed metrics are unverified for this RTL.
endmodule