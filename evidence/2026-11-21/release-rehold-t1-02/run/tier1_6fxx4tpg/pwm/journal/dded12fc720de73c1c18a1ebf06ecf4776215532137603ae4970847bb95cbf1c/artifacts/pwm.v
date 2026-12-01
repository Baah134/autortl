`timescale 1ns/1ps

module pwm (
    input  wire       clk,
    input  wire       rst,
    input  wire [7:0] duty,
    output wire       pwm_out
);
    localparam [31:0] LESS_TABLE = 32'h80E0F8FE;

    (* use_dsp = "yes" *) reg [47:0] accumulator;
    (* use_dsp = "yes" *) reg [47:0] compare_result;

    wire [7:0] phase;
    wire [4:0] less;
    genvar group_index;

    assign phase = accumulator[7:0];
    assign less[0] = 1'b0;
    assign pwm_out = compare_result[0];

    generate
        for (group_index = 0; group_index < 4; group_index = group_index + 1) begin : compare_group
            wire [4:0] table_index;

            assign table_index = {phase[2*group_index +: 2],
                                  duty[2*group_index +: 2],
                                  less[group_index]};
            assign less[group_index + 1] = LESS_TABLE[table_index];
        end
    endgenerate

    // Sample the pre-edge comparison with synchronous reset priority.
    // The synthesis hint does not guarantee DSP output register mapping.
    // Independent simulation and candidate routed metrics are unverified.
    always @(posedge clk) begin
        if (rst) begin
            accumulator <= 48'd0;
            compare_result <= 48'd0;
        end else begin
            accumulator <= accumulator + 48'd1;
            compare_result <= {47'd0, less[4]};
        end
    end
endmodule