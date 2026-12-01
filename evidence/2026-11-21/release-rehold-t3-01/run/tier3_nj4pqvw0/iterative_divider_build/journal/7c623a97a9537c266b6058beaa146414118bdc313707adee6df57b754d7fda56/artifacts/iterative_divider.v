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

    // Verilog-2001 equivalent of $clog2(WIDTH+1) for positive WIDTH.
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

    localparam COUNT_WIDTH = counter_width(WIDTH);
    localparam [COUNT_WIDTH-1:0] STEP_COUNT = WIDTH;

    reg [COUNT_WIDTH-1:0] remaining_steps;
    reg in_ready_reg;
    reg result_valid;
    reg [WIDTH-1:0] divisor_reg;
    reg [WIDTH-1:0] quotient_work;
    reg [WIDTH-1:0] remainder_work;

    wire computing;
    wire [WIDTH:0] trial_remainder;
    wire [WIDTH+1:0] difference;
    wire quotient_bit;
    wire [WIDTH:0] shifted_quotient;
    wire [WIDTH-1:0] next_remainder;

    assign computing = |remaining_steps;
    assign in_ready = in_ready_reg;
    assign out_valid = result_valid;
    assign quotient = quotient_work;
    assign remainder = remainder_work;

    assign trial_remainder = {remainder_work, quotient_work[WIDTH-1]};
    assign difference = {1'b0, trial_remainder} - {2'b00, divisor_reg};
    assign quotient_bit = !difference[WIDTH+1];
    assign shifted_quotient = {quotient_work, quotient_bit};
    assign next_remainder = quotient_bit ? difference[WIDTH-1:0]
                                         : trial_remainder[WIDTH-1:0];

    always @(posedge clk) begin
        if (rst) begin
            remaining_steps <= {COUNT_WIDTH{1'b0}};
            in_ready_reg    <= 1'b1;
            result_valid    <= 1'b0;
            divisor_reg     <= {WIDTH{1'b0}};
            quotient_work   <= {WIDTH{1'b0}};
            remainder_work  <= {WIDTH{1'b0}};
        end else if (computing) begin
            remaining_steps <= remaining_steps - 1'b1;
            quotient_work   <= shifted_quotient[WIDTH-1:0];
            remainder_work  <= next_remainder;
            // The last step publishes the result with the count at zero.
            if (remaining_steps == 1'b1)
                result_valid <= 1'b1;
        end else if (result_valid) begin
            if (out_ready) begin
                result_valid <= 1'b0;
                in_ready_reg <= 1'b1;
            end
        end else if (in_valid && in_ready) begin
            remaining_steps <= STEP_COUNT;
            in_ready_reg    <= 1'b0;
            divisor_reg     <= divisor;
            quotient_work   <= dividend;
            remainder_work  <= {WIDTH{1'b0}};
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