`timescale 1ns/1ps

module pwm (
    input  wire       clk,
    input  wire       rst,
    input  wire [7:0] duty,
    output wire       pwm_out
);
    // Each byte covers one phase pair, from 0 in the low byte to 3
    // in the high byte. Within each byte the index is {duty_pair, less_in}.
    localparam [31:0] LESS_TABLE = 32'h80E0F8FE;

    (* use_dsp = "yes" *) reg [47:0] accumulator;
    reg pwm_out_reg;

    wire [7:0] phase;
    wire [4:0] less;
    genvar group_index;

    assign phase = accumulator[7:0];
    assign less[0] = 1'b0;
    assign pwm_out = pwm_out_reg;

    // An unequal pair decides the result for the bits seen so far.
    // An equal pair passes the decision from the lower bits.
    generate
        for (group_index = 0; group_index < 4; group_index = group_index + 1) begin : compare_group
            wire [4:0] table_index;

            assign table_index = {phase[2*group_index +: 2],
                                  duty[2*group_index +: 2],
                                  less[group_index]};
            assign less[group_index + 1] = LESS_TABLE[table_index];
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