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

    function integer counter_width;
        input integer width_value;
        integer remaining;
        begin
            counter_width = 1;
            remaining = (width_value - 1) >> 1;
            while (remaining > 0) begin
                counter_width = counter_width + 1;
                remaining = remaining >> 1;
            end
        end
    endfunction

    localparam COUNT_WIDTH = counter_width(WIDTH);
    localparam [COUNT_WIDTH - 1:0] LAST_ITERATION = WIDTH - 1;

    reg                     busy;
    reg                     result_valid;
    reg [COUNT_WIDTH - 1:0] iteration;
    reg [WIDTH - 1:0]       divisor_reg;
    reg [WIDTH - 1:0]       quotient_reg;
    reg [WIDTH - 1:0]       remainder_reg;

    wire [WIDTH:0]     shifted_remainder;
    wire [WIDTH - 1:0] trial_remainder;
    wire [WIDTH - 1:0] inverted_divisor;
    wire [WIDTH - 1:0] trial_difference;
    wire               quotient_bit;
    wire [WIDTH:0]     shifted_quotient;

    assign in_ready  = !busy && !result_valid;
    assign out_valid = result_valid;
    assign quotient  = quotient_reg;
    assign remainder = remainder_reg;

    // The partial remainder is bounded by the consumed dividend prefix.
    // Shifting in the next bit keeps the trial within WIDTH bits,
    // including when a zero divisor leaves the prefix unchanged.
    assign shifted_remainder = {remainder_reg, quotient_reg[WIDTH - 1]};
    assign trial_remainder = shifted_remainder[WIDTH - 1:0];

    // Express subtraction as one carry-in addition. The quotient bit is
    // the carry out of the last active bit of the same sum.
    // At WIDTH=8 the intended mapping is two CARRY4s, with the quotient
    // bit from the second carry stage. Physical mapping is unverified.
    assign inverted_divisor = ~divisor_reg;
    assign {quotient_bit, trial_difference} =
        {1'b0, trial_remainder} + {1'b0, inverted_divisor} + 1'b1;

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
            quotient_reg  <= shifted_quotient[WIDTH - 1:0];
            remainder_reg <= quotient_bit ? trial_difference : trial_remainder;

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