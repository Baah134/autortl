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
        input integer max_count;
        integer remaining;
        begin
            counter_width = 1;
            for (remaining = max_count >> 1; remaining > 0;
                 remaining = remaining >> 1)
                counter_width = counter_width + 1;
        end
    endfunction

    localparam COUNT_WIDTH = counter_width(WIDTH - 1);
    localparam [COUNT_WIDTH-1:0] LAST_ITERATION = WIDTH - 1;

    reg busy;
    reg result_valid;
    reg [COUNT_WIDTH-1:0] iteration;
    reg [WIDTH-1:0] divisor_reg;
    reg [WIDTH-1:0] quotient_work;
    reg [WIDTH-1:0] remainder_work;
    reg [WIDTH-1:0] quotient_result;
    reg [WIDTH-1:0] remainder_result;

    wire [WIDTH-1:0] trial_remainder;
    wire [WIDTH:0] difference;
    wire quotient_bit;
    wire [WIDTH-1:0] next_quotient;
    wire [WIDTH-1:0] next_remainder;

    assign in_ready = !busy && !result_valid;
    assign out_valid = result_valid;
    assign quotient = quotient_result;
    assign remainder = remainder_result;

    // The remainder starts at zero. Before step i it is bounded by the
    // consumed (i-1)-bit dividend prefix, so the trial is bounded by the
    // next i-bit prefix. Both restoring and subtracting preserve the bound,
    // including divisor zero, which leaves the trial unchanged.
    assign trial_remainder = (remainder_work << 1) | quotient_work[WIDTH-1];
    assign difference = {1'b0, trial_remainder} - {1'b0, divisor_reg};
    assign quotient_bit = ~difference[WIDTH];
    assign next_quotient = (quotient_work << 1) | quotient_bit;
    assign next_remainder = quotient_bit ? difference[WIDTH-1:0]
                                         : trial_remainder;

    always @(posedge clk) begin
        if (rst) begin
            busy             <= 1'b0;
            result_valid     <= 1'b0;
            iteration        <= {COUNT_WIDTH{1'b0}};
            divisor_reg      <= {WIDTH{1'b0}};
            quotient_work    <= {WIDTH{1'b0}};
            remainder_work   <= {WIDTH{1'b0}};
            quotient_result  <= {WIDTH{1'b0}};
            remainder_result <= {WIDTH{1'b0}};
        end else if (busy) begin
            quotient_work  <= next_quotient;
            remainder_work <= next_remainder;
            if (iteration == LAST_ITERATION) begin
                busy             <= 1'b0;
                result_valid     <= 1'b1;
                quotient_result  <= next_quotient;
                remainder_result <= next_remainder;
            end else begin
                iteration <= iteration + 1'b1;
            end
        end else if (result_valid) begin
            if (out_ready)
                result_valid <= 1'b0;
        end else if (in_valid && in_ready) begin
            busy           <= 1'b1;
            iteration      <= {COUNT_WIDTH{1'b0}};
            divisor_reg    <= divisor;
            quotient_work  <= dividend;
            remainder_work <= {WIDTH{1'b0}};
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