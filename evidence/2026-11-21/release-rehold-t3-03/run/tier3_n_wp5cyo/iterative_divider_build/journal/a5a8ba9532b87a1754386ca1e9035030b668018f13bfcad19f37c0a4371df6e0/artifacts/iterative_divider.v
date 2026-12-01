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

    // Count the bits needed for WIDTH - 1, with at least one bit.
    function integer iteration_count_width;
        input integer width;
        integer remaining;
        begin
            iteration_count_width = 1;
            for (remaining = (width - 1) >> 1;
                 remaining > 0;
                 remaining = remaining >> 1)
                iteration_count_width = iteration_count_width + 1;
        end
    endfunction

    localparam integer COUNT_WIDTH = iteration_count_width(WIDTH);
    localparam [COUNT_WIDTH-1:0] FIRST_ITERATION = WIDTH - 1;
    localparam [COUNT_WIDTH-1:0] COUNT_ZERO = {COUNT_WIDTH{1'b0}};
    localparam [COUNT_WIDTH-1:0] COUNT_ONE = 1'b1;

    reg busy;
    reg result_valid;
    reg [COUNT_WIDTH-1:0] iterations_after_this;
    reg [WIDTH-1:0] divisor_reg;
    reg [WIDTH-1:0] quotient_reg;
    reg [WIDTH-1:0] remainder_reg;

    wire [WIDTH:0] trial_remainder;
    wire [WIDTH:0] difference;
    wire quotient_bit;
    wire [WIDTH:0] shifted_quotient;

    assign in_ready = !busy && !result_valid;
    assign out_valid = result_valid;
    assign quotient = quotient_reg;
    assign remainder = remainder_reg;

    // Shift dividend bits out at the MSB and quotient bits in at the LSB.
    assign trial_remainder = {remainder_reg, quotient_reg[WIDTH-1]};

    // Each trial is bounded by the consumed dividend prefix and fits in WIDTH bits.
    assign difference = {1'b0, trial_remainder[WIDTH-1:0]} -
                        {1'b0, divisor_reg};
    assign quotient_bit = !difference[WIDTH];
    assign shifted_quotient = {quotient_reg, quotient_bit};

    always @(posedge clk) begin
        if (rst) begin
            busy                  <= 1'b0;
            result_valid          <= 1'b0;
            iterations_after_this <= COUNT_ZERO;
            divisor_reg           <= {WIDTH{1'b0}};
            quotient_reg          <= {WIDTH{1'b0}};
            remainder_reg         <= {WIDTH{1'b0}};
        end else if (busy) begin
            quotient_reg  <= shifted_quotient[WIDTH-1:0];
            remainder_reg <= quotient_bit ? difference[WIDTH-1:0]
                                          : trial_remainder[WIDTH-1:0];

            if (iterations_after_this == COUNT_ZERO) begin
                busy         <= 1'b0;
                result_valid <= 1'b1;
            end else begin
                iterations_after_this <= iterations_after_this - COUNT_ONE;
            end
        end else if (result_valid) begin
            if (out_ready)
                result_valid <= 1'b0;
        end else if (in_valid && in_ready) begin
            busy                  <= 1'b1;
            iterations_after_this <= FIRST_ITERATION;
            divisor_reg           <= divisor;
            quotient_reg          <= dividend;
            remainder_reg         <= {WIDTH{1'b0}};
        end
    end

endmodule

// @latency 9
module iterative_divider (
    input  wire       clk,
    input  wire       rst,
    input  wire [7:0] dividend,
    input  wire [7:0] divisor,
    input  wire       in_valid,
    output wire       in_ready,
    output wire [7:0] quotient,
    output wire [7:0] remainder,
    output wire       out_valid,
    input  wire       out_ready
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