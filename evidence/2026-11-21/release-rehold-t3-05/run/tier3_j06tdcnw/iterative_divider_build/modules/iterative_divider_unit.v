`timescale 1ns/1ps
// @latency 9
module iterative_divider_core #(
    parameter WIDTH = 8
) (
    input  wire             clk,
    input  wire             rst,
    input  wire [WIDTH-1:0] dividend,
    input  wire [WIDTH-1:0] divisor,
    input  wire             in_valid,
    output wire             in_ready,
    output wire [WIDTH-1:0] quotient,
    output wire [WIDTH-1:0] remainder,
    output wire             out_valid,
    input  wire             out_ready
);

    // WIDTH is supported from 1 through 16.
    localparam [3:0] FIRST_ITERATION = WIDTH - 1;

    reg busy;
    reg result_valid;
    reg [3:0] iterations_left_minus_one;
    reg [WIDTH-1:0] divisor_reg;
    reg [WIDTH-1:0] quotient_reg;
    reg [WIDTH-1:0] remainder_reg;

    wire [WIDTH:0] trial_remainder;
    wire [WIDTH+1:0] trial_difference;
    wire quotient_bit;
    wire [WIDTH-1:0] next_quotient;

    assign in_ready = !busy && !result_valid;
    assign out_valid = result_valid;
    assign quotient = quotient_reg;
    assign remainder = remainder_reg;

    assign trial_remainder = {remainder_reg, quotient_reg[WIDTH-1]};
    assign trial_difference = {1'b0, trial_remainder} - {2'b00, divisor_reg};
    assign quotient_bit = !trial_difference[WIDTH+1];
    assign next_quotient = (quotient_reg << 1) | {{(WIDTH-1){1'b0}}, quotient_bit};

    always @(posedge clk) begin
        if (rst) begin
            busy <= 1'b0;
            result_valid <= 1'b0;
            iterations_left_minus_one <= 4'd0;
            divisor_reg <= {WIDTH{1'b0}};
            quotient_reg <= {WIDTH{1'b0}};
            remainder_reg <= {WIDTH{1'b0}};
        end else if (busy) begin
            // A zero divisor yields one quotient bit per step and leaves
            // the accumulated dividend bits in the remainder.
            quotient_reg <= next_quotient;
            remainder_reg <= quotient_bit ? trial_difference[WIDTH-1:0]
                                          : trial_remainder[WIDTH-1:0];
            if (iterations_left_minus_one == 4'd0) begin
                busy <= 1'b0;
                result_valid <= 1'b1;
            end else begin
                iterations_left_minus_one <= iterations_left_minus_one - 4'd1;
            end
        end else if (result_valid) begin
            if (out_ready)
                result_valid <= 1'b0;
        end else if (in_valid && in_ready) begin
            busy <= 1'b1;
            iterations_left_minus_one <= FIRST_ITERATION;
            divisor_reg <= divisor;
            quotient_reg <= dividend;
            remainder_reg <= {WIDTH{1'b0}};
        end
    end

endmodule
`timescale 1ns/1ps
// @latency 9
// Inherited minimum accepted-transfer age from transparent typed child wiring; not measured timing.
module iterative_divider (
    input wire clk,
    input wire rst,
    input wire [7:0] dividend,
    input wire [7:0] divisor,
    input wire in_valid,
    output wire in_ready,
    output wire [7:0] quotient,
    output wire [7:0] remainder,
    output wire out_valid,
    input wire out_ready
);
    iterative_divider_core #( .WIDTH(8) ) u_iterative_divider_core (
        .clk(clk),
        .rst(rst),
        .dividend(dividend),
        .divisor(divisor),
        .in_valid(in_valid),
        .in_ready(in_ready),
        .quotient(quotient),
        .remainder(remainder),
        .out_valid(out_valid),
        .out_ready(out_ready)
    );
endmodule
