`timescale 1ns/1ps

module pwm (
    input  wire       clk,
    input  wire       rst,
    input  wire [7:0] duty,
    output wire       pwm_out
);
    reg [31:0] counter;
    reg        pwm_q;

    wire [3:0] pair_equal;
    wire [3:0] pair_less;
    wire [4:0] compare_carry;

    assign pwm_out = pwm_q;
    assign compare_carry[0] = 1'b0;

    // Express the dual-output LUT and carry-mux logic behaviorally.
    // The exact Vivado primitive mapping has not been verified.
    genvar pair;
    generate
        for (pair = 0; pair < 4; pair = pair + 1) begin : gen_compare
            assign pair_equal[pair] =
                counter[2*pair +: 2] == duty[2*pair +: 2];
            assign pair_less[pair] =
                counter[2*pair +: 2] < duty[2*pair +: 2];
            assign compare_carry[pair+1] =
                pair_equal[pair] ? compare_carry[pair] : pair_less[pair];
        end
    endgenerate

    // For all 65,536 binary post-reset pairs, the most significant unequal
    // pair determines the unsigned order. Equal pairs pass the incoming
    // result, so complete equality returns the zero seed.
    //
    // Directed trace by inspection, as (rst, pre-count, duty) -> (count, PWM).
    // (0, 254, 255) -> (255, 1)
    // (0, 255,   1) -> (  0, 0)  A next-count comparison yields 1.
    // (0,   0,   0) -> (  1, 0)  An equality-inclusive comparison yields 1.
    // (1,   1, 255) -> (  0, 0)
    // (0,   0,   1) -> (  1, 1)
    // These checks are analytical. No simulation or synthesis was run.
    always @(posedge clk) begin
        if (rst) begin
            counter <= 32'd0;
            pwm_q   <= 1'b0;
        end else begin
            if (counter == 32'd255)
                counter <= 32'd0;
            else
                counter <= counter + 32'd1;

            pwm_q <= compare_carry[4];
        end
    end
endmodule