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
    localparam integer COUNT_MODULUS = 32'd1 << COUNT_WIDTH;

    reg busy;
    reg result_valid;
    reg [WIDTH-1:0] divisor_reg;
    reg [WIDTH-1:0] quotient_reg;
    reg [WIDTH-1:0] remainder_reg;

    wire capture;
    wire final_iteration;
    wire [WIDTH:0] trial_remainder;
    wire [WIDTH:0] difference;
    wire quotient_bit;
    wire [WIDTH:0] shifted_quotient;

    assign in_ready = !busy && !result_valid;
    assign capture = in_valid && in_ready;
    assign out_valid = result_valid;
    assign quotient = quotient_reg;
    assign remainder = remainder_reg;

    generate
        if (WIDTH == 1) begin : gen_single_iteration
            assign final_iteration = 1'b1;
        end else begin : gen_iteration_counter
            localparam [COUNT_WIDTH-1:0] COUNT_ONE = 1'b1;
            reg [COUNT_WIDTH-1:0] iteration_count;

            assign final_iteration = &iteration_count;

            if (WIDTH == COUNT_MODULUS) begin : gen_wrap_to_zero
                // Reset and the final increment both leave the count at zero.
                always @(posedge clk) begin
                    if (rst)
                        iteration_count <= {COUNT_WIDTH{1'b0}};
                    else if (busy)
                        iteration_count <= iteration_count + COUNT_ONE;
                end
            end else begin : gen_capture_preload
                localparam [COUNT_WIDTH-1:0] COUNT_PRELOAD =
                    COUNT_MODULUS - WIDTH;

                always @(posedge clk) begin
                    if (rst)
                        iteration_count <= {COUNT_WIDTH{1'b0}};
                    else if (busy)
                        iteration_count <= iteration_count + COUNT_ONE;
                    else if (capture)
                        iteration_count <= COUNT_PRELOAD;
                end
            end
        end
    endgenerate

    // Shift dividend bits out at the MSB and quotient bits in at the LSB.
    assign trial_remainder = {remainder_reg, quotient_reg[WIDTH-1]};

    // Each trial is bounded by the consumed dividend prefix and fits in WIDTH bits.
    assign difference = {1'b0, trial_remainder[WIDTH-1:0]} -
                        {1'b0, divisor_reg};
    assign quotient_bit = !difference[WIDTH];
    assign shifted_quotient = {quotient_reg, quotient_bit};

    always @(posedge clk) begin
        if (rst) begin
            busy          <= 1'b0;
            result_valid  <= 1'b0;
            divisor_reg   <= {WIDTH{1'b0}};
            quotient_reg  <= {WIDTH{1'b0}};
            remainder_reg <= {WIDTH{1'b0}};
        end else if (busy) begin
            quotient_reg  <= shifted_quotient[WIDTH-1:0];
            remainder_reg <= quotient_bit ? difference[WIDTH-1:0]
                                          : trial_remainder[WIDTH-1:0];

            if (final_iteration) begin
                busy         <= 1'b0;
                result_valid <= 1'b1;
            end
        end else if (result_valid) begin
            if (out_ready)
                result_valid <= 1'b0;
        end else if (capture) begin
            busy          <= 1'b1;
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