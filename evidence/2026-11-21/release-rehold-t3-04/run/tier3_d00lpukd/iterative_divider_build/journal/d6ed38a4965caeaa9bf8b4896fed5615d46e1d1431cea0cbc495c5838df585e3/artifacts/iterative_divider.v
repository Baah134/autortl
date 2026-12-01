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

    // WIDTH - 1 fits in four bits for the supported range of 1 through 16.
    localparam [3:0] FIRST_ITERATION = WIDTH - 1;

    reg busy;
    reg result_valid;
    reg [3:0] iterations_remaining;
    reg [WIDTH-1:0] divisor_reg;
    reg [WIDTH-1:0] quotient_work;
    reg [WIDTH-1:0] remainder_work;
    reg [WIDTH-1:0] quotient_reg;
    reg [WIDTH-1:0] remainder_reg;

    wire [WIDTH:0] trial_remainder;
    wire [WIDTH+1:0] trial_difference;
    wire quotient_bit;
    wire [WIDTH-1:0] next_quotient;
    wire [WIDTH-1:0] next_remainder;

    assign in_ready = !busy && !result_valid;
    assign out_valid = result_valid;
    assign quotient = quotient_reg;
    assign remainder = remainder_reg;

    assign trial_remainder = {remainder_work, quotient_work[WIDTH-1]};
    assign trial_difference = {1'b0, trial_remainder} - {2'b00, divisor_reg};
    assign quotient_bit = !trial_difference[WIDTH+1];
    assign next_quotient = (quotient_work << 1) | {{(WIDTH-1){1'b0}}, quotient_bit};
    assign next_remainder = quotient_bit ? trial_difference[WIDTH-1:0]
                                         : trial_remainder[WIDTH-1:0];

    // A zero divisor makes every subtraction succeed without changing the
    // trial remainder, so the result is all quotient ones and the dividend.
    always @(posedge clk) begin
        if (rst) begin
            busy                 <= 1'b0;
            result_valid         <= 1'b0;
            iterations_remaining <= 4'd0;
            divisor_reg          <= {WIDTH{1'b0}};
            quotient_work        <= {WIDTH{1'b0}};
            remainder_work       <= {WIDTH{1'b0}};
            quotient_reg         <= {WIDTH{1'b0}};
            remainder_reg        <= {WIDTH{1'b0}};
        end else if (busy) begin
            quotient_work  <= next_quotient;
            remainder_work <= next_remainder;
            if (iterations_remaining == 4'd0) begin
                busy          <= 1'b0;
                result_valid  <= 1'b1;
                quotient_reg  <= next_quotient;
                remainder_reg <= next_remainder;
            end else begin
                iterations_remaining <= iterations_remaining - 4'd1;
            end
        end else if (result_valid) begin
            if (out_ready)
                result_valid <= 1'b0;
        end else if (in_valid && in_ready) begin
            busy                 <= 1'b1;
            iterations_remaining <= FIRST_ITERATION;
            divisor_reg          <= divisor;
            quotient_work        <= dividend;
            remainder_work       <= {WIDTH{1'b0}};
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
