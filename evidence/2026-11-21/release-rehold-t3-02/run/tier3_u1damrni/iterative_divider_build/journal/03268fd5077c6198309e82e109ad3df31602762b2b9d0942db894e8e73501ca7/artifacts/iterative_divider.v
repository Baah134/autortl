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
    localparam [COUNT_WIDTH - 1:0] START_COUNT = WIDTH - 1;

    reg                     busy;
    reg                     result_valid;
    reg [COUNT_WIDTH - 1:0] iteration_count;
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

    // Each trial is bounded by the consumed dividend prefix and fits
    // in WIDTH bits, including when the divisor is zero.
    assign shifted_remainder = {remainder_reg, quotient_reg[WIDTH - 1]};
    assign trial_remainder = shifted_remainder[WIDTH - 1:0];

    // The carry out indicates that the trial subtraction did not borrow.
    assign inverted_divisor = ~divisor_reg;
    assign {quotient_bit, trial_difference} =
        {1'b0, trial_remainder} + {1'b0, inverted_divisor} + 1'b1;

    assign shifted_quotient = {quotient_reg, quotient_bit};

    always @(posedge clk) begin
        if (rst) begin
            busy            <= 1'b0;
            result_valid    <= 1'b0;
            iteration_count <= {COUNT_WIDTH{1'b0}};
            divisor_reg     <= {WIDTH{1'b0}};
            quotient_reg    <= {WIDTH{1'b0}};
            remainder_reg   <= {WIDTH{1'b0}};
        end else if (busy) begin
            iteration_count <= iteration_count - 1'b1;
            quotient_reg    <= shifted_quotient[WIDTH - 1:0];
            remainder_reg   <= quotient_bit ? trial_difference : trial_remainder;

            // The terminal edge also decrements. Capture reloads the counter.
            if (iteration_count == {COUNT_WIDTH{1'b0}}) begin
                busy         <= 1'b0;
                result_valid <= 1'b1;
            end
        end else if (result_valid) begin
            if (out_ready)
                result_valid <= 1'b0;
        end else if (in_valid && in_ready) begin
            busy            <= 1'b1;
            iteration_count <= START_COUNT;
            divisor_reg     <= divisor;
            quotient_reg    <= dividend;
            remainder_reg   <= {WIDTH{1'b0}};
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