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

    function integer counter_width;
        input integer width_value;
        integer count;
        begin
            counter_width = 0;
            for (count = width_value - 1; count > 0; count = count >> 1)
                counter_width = counter_width + 1;
            if (counter_width == 0)
                counter_width = 1;
        end
    endfunction

    localparam integer COUNT_WIDTH = counter_width(WIDTH);
    localparam [COUNT_WIDTH-1:0] FIRST_ITERATION = WIDTH - 1;
    localparam [COUNT_WIDTH-1:0] COUNT_ZERO = {COUNT_WIDTH{1'b0}};
    localparam [COUNT_WIDTH-1:0] COUNT_ONE = 1'b1;

    reg busy;
    reg result_valid;
    reg [COUNT_WIDTH-1:0] iterations_remaining;
    reg [WIDTH-1:0] divisor_reg;
    reg [WIDTH-1:0] quotient_work;
    reg [WIDTH-1:0] remainder_work;
    reg [WIDTH-1:0] quotient_reg;
    reg [WIDTH-1:0] remainder_reg;

    wire [WIDTH:0] trial_remainder;
    wire [WIDTH:0] trial_difference;
    wire quotient_bit;
    wire [WIDTH-1:0] next_quotient;
    wire [WIDTH-1:0] next_remainder;

    assign in_ready = !busy && !result_valid;
    assign out_valid = result_valid;
    assign quotient = quotient_reg;
    assign remainder = remainder_reg;

    // Let P_j be the unsigned prefix of the first j captured dividend
    // bits and b_j its newest bit. The initial remainder equals P_0 = 0.
    // Each step consumes b_j from the work register's MSB. If the prior
    // remainder is at most P_(j-1), the trial is at most
    // 2*P_(j-1) + b_j = P_j. The selected remainder is at most the
    // trial, so the bound holds by induction, including for divisor zero.
    // For 1 <= j <= WIDTH and WIDTH in 1..16, P_j < 2**WIDTH, so the
    // trial fits in WIDTH bits even at the final compute step.
    assign trial_remainder = {remainder_work, quotient_work[WIDTH-1]};
    assign trial_difference = {1'b0, trial_remainder[WIDTH-1:0]}
                            - {1'b0, divisor_reg[WIDTH-1:0]};

    // Zero extension keeps high-bit operands unsigned. Bit WIDTH is set
    // exactly when the trial is smaller than the divisor. Equality gives
    // a quotient bit of one and remainder zero. A zero divisor gives all
    // quotient bits one and leaves the final remainder equal to the dividend.
    assign quotient_bit = !trial_difference[WIDTH];
    assign next_quotient = (quotient_work << 1)
                         | {{(WIDTH-1){1'b0}}, quotient_bit};
    assign next_remainder = quotient_bit ? trial_difference[WIDTH-1:0]
                                         : trial_remainder[WIDTH-1:0];

    // Capture at k starts computation at k+1. The final step at k+WIDTH
    // registers both outputs and asserts valid. The held result can retire
    // at k+WIDTH+1 at the earliest. Readiness stays low through retirement.
    always @(posedge clk) begin
        if (rst) begin
            busy                 <= 1'b0;
            result_valid         <= 1'b0;
            iterations_remaining <= COUNT_ZERO;
            divisor_reg          <= {WIDTH{1'b0}};
            quotient_work        <= {WIDTH{1'b0}};
            remainder_work       <= {WIDTH{1'b0}};
            quotient_reg         <= {WIDTH{1'b0}};
            remainder_reg        <= {WIDTH{1'b0}};
        end else if (busy) begin
            quotient_work  <= next_quotient;
            remainder_work <= next_remainder;
            if (iterations_remaining == COUNT_ZERO) begin
                busy          <= 1'b0;
                result_valid  <= 1'b1;
                quotient_reg  <= next_quotient;
                remainder_reg <= next_remainder;
            end else begin
                iterations_remaining <= iterations_remaining - COUNT_ONE;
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