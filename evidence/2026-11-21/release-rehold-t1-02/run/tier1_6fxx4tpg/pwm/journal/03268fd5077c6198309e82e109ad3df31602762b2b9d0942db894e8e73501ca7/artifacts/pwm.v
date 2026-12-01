`timescale 1ns/1ps

module pwm (
    input  wire       clk,
    input  wire       rst,
    input  wire [7:0] duty,
    output wire       pwm_out
);
    // DSP mapping, independent simulation, and routed timing are unverified.
    (* use_dsp = "yes" *) reg [47:0] accumulator;
    reg pwm_out_reg;

    wire [7:0] phase;
    wire [4:0] less;
    genvar group_index;

    assign phase = accumulator[7:0];
    assign less[0] = 1'b0;
    assign pwm_out = pwm_out_reg;

    generate
        for (group_index = 0; group_index < 4; group_index = group_index + 1) begin : compare_group
            wire [1:0] phase_pair;
            wire [1:0] duty_pair;

            assign phase_pair = phase[2*group_index +: 2];
            assign duty_pair  = duty[2*group_index +: 2];
            assign less[group_index + 1] = (phase_pair == duty_pair)
                                          ? less[group_index]
                                          : (phase_pair < duty_pair);
        end
    endgenerate

    always @(posedge clk) begin
        if (rst) begin
            accumulator <= 48'd0;
            pwm_out_reg <= 1'b0;
        end else begin
            accumulator <= accumulator + 48'd1;
            pwm_out_reg <= less[4];
        end
    end
endmodule