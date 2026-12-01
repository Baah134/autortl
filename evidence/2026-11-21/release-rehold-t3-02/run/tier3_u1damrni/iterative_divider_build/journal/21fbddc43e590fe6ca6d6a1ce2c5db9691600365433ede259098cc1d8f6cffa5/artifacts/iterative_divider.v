`timescale 1ns/1ps
// @latency 9
module iterative_divider_core #(
    parameter WIDTH = 8
) (
    input  wire               clk,
    input  wire               rst,
    input  wire [WIDTH - 1:0] dividend,
    input  wire [WIDTH - 1:0] divisor,
    input  wire               in_valid,
    output wire               in_ready,
    output wire [WIDTH - 1:0] quotient,
    output wire [WIDTH - 1:0] remainder,
    output wire               out_valid,
    input  wire               out_ready
);

    localparam COUNT_WIDTH = (WIDTH > 1) ? $clog2(WIDTH) : 1;
    localparam [COUNT_WIDTH - 1:0] LAST_ITERATION = WIDTH - 1;

    reg                     busy;
    reg                     result_valid;
    reg [COUNT_WIDTH - 1:0] iteration;
    reg [WIDTH - 1:0]       divisor_reg;
    reg [WIDTH - 1:0]       quotient_reg;
    reg [WIDTH - 1:0]       remainder_reg;

    wire [WIDTH:0] trial_remainder;
    wire [WIDTH:0] trial_difference;
    wire             quotient_bit;
    wire [WIDTH:0]   shifted_quotient;

    assign in_ready = !busy && !result_valid;
    assign out_valid = result_valid;
    assign quotient = quotient_reg;
    assign remainder = remainder_reg;

    assign trial_remainder = {remainder_reg, quotient_reg[WIDTH - 1]};
    // Every trial fits in WIDTH bits. The extra difference bit detects borrow.
    assign trial_difference = trial_remainder - {1'b0, divisor_reg};
    assign quotient_bit = !trial_difference[WIDTH];
    assign shifted_quotient = {quotient_reg, quotient_bit};

    always @(posedge clk) begin
        if (rst) begin
            busy          <= 1'b0;
            result_valid  <= 1'b0;
            iteration     <= {COUNT_WIDTH{1'b0}};
            divisor_reg   <= {WIDTH{1'b0}};
            quotient_reg  <= {WIDTH{1'b0}};
            remainder_reg <= {WIDTH{1'b0}};
        end else if (busy) begin
            // A zero divisor leaves each trial unchanged and emits a one.
            quotient_reg <= shifted_quotient[WIDTH - 1:0];
            remainder_reg <= quotient_bit ? trial_difference[WIDTH - 1:0]
                                          : trial_remainder[WIDTH - 1:0];

            if (iteration == LAST_ITERATION) begin
                busy         <= 1'b0;
                result_valid <= 1'b1;
            end else begin
                iteration <= iteration + 1'b1;
            end
        end else if (result_valid) begin
            if (out_ready)
                result_valid <= 1'b0;
        end else if (in_valid && in_ready) begin
            busy          <= 1'b1;
            iteration     <= {COUNT_WIDTH{1'b0}};
            divisor_reg   <= divisor;
            quotient_reg  <= dividend;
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
