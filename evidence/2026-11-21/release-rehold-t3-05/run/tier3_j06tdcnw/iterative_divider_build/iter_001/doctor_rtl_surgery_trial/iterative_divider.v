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

    // Size the counter for all values from zero through WIDTH (1 through 16).
    localparam COUNT_WIDTH = (WIDTH < 2) ? 1 :
                             (WIDTH < 4) ? 2 :
                             (WIDTH < 8) ? 3 :
                             (WIDTH < 16) ? 4 : 5;
    localparam [COUNT_WIDTH-1:0] STEP_COUNT = WIDTH;
    localparam [COUNT_WIDTH-1:0] ONE_STEP = 1'b1;

    reg [COUNT_WIDTH-1:0] remaining_steps;
    reg in_ready_reg;
    reg result_valid;
    reg [WIDTH-1:0] divisor_reg;
    reg [WIDTH-1:0] quotient_reg;
    reg [WIDTH-1:0] remainder_reg;

    wire computing;
    wire [WIDTH:0] trial_remainder;
    wire [WIDTH+1:0] trial_difference;
    wire quotient_bit;
    wire [WIDTH-1:0] next_quotient;

    assign computing = |remaining_steps;
    assign in_ready = in_ready_reg;
    assign out_valid = result_valid;
    assign quotient = quotient_reg;
    assign remainder = remainder_reg;

    assign trial_remainder = {remainder_reg, quotient_reg[WIDTH-1]};
    assign trial_difference = {1'b0, trial_remainder} - {2'b00, divisor_reg};
    assign quotient_bit = !trial_difference[WIDTH+1];
    assign next_quotient = (quotient_reg << 1) | {{(WIDTH-1){1'b0}}, quotient_bit};

    always @(posedge clk) begin
        if (rst) begin
            remaining_steps <= {COUNT_WIDTH{1'b0}};
            in_ready_reg <= 1'b1;
            result_valid <= 1'b0;
            divisor_reg <= {WIDTH{1'b0}};
            quotient_reg <= {WIDTH{1'b0}};
            remainder_reg <= {WIDTH{1'b0}};
        end else if (computing) begin
            remaining_steps <= remaining_steps - ONE_STEP;
            quotient_reg <= next_quotient;
            remainder_reg <= quotient_bit ? trial_difference[WIDTH-1:0]
                                          : trial_remainder[WIDTH-1:0];
            if (remaining_steps == ONE_STEP)
                result_valid <= 1'b1;
        end else if (result_valid) begin
            if (out_ready) begin
                result_valid <= 1'b0;
                in_ready_reg <= 1'b1;
            end
        end else if (in_valid && in_ready) begin
            in_ready_reg <= 1'b0;
            remaining_steps <= STEP_COUNT;
            divisor_reg <= divisor;
            quotient_reg <= dividend;
            remainder_reg <= {WIDTH{1'b0}};
        end
    end

endmodule

// @latency 9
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
    iterative_divider_core #(.WIDTH(8)) u_iterative_divider_core (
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