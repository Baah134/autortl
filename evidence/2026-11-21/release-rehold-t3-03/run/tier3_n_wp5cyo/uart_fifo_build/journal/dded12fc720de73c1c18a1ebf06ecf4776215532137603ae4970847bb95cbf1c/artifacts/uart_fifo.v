`timescale 1ns/1ps
// @latency 1
module byte_fifo #(
    parameter DEPTH = 8
) (
    input  wire       clk,
    input  wire       rst,
    input  wire [7:0] in_data,
    input  wire       in_valid,
    output wire       in_ready,
    output wire [7:0] out_data,
    output wire       out_valid,
    input  wire       out_ready
);

    localparam PTR_WIDTH = (DEPTH > 1) ? $clog2(DEPTH) : 1;
    localparam COUNT_WIDTH = $clog2(DEPTH) + 1;
    localparam [PTR_WIDTH-1:0] LAST_ADDR = DEPTH - 1;
    localparam [COUNT_WIDTH-1:0] ALMOST_FULL_COUNT = DEPTH - 1;

    (* ram_style = "distributed" *) reg [7:0] storage [0:DEPTH-1];
    reg [PTR_WIDTH-1:0] read_ptr;
    reg [PTR_WIDTH-1:0] write_ptr;
    reg [COUNT_WIDTH-1:0] occupancy;
    reg ready_reg;

    wire push;
    wire pop;
    wire occupancy_update;
    wire [COUNT_WIDTH-1:0] occupancy_toggle;

    assign in_ready = ready_reg;
    assign out_valid = (occupancy != 0);
    assign out_data = out_valid ? storage[read_ptr] : 8'h00;

    assign push = in_valid && in_ready;
    assign pop = out_valid && out_ready;

    // Empty admits only a push, and full admits only a pop even with an offer.
    // With both transfers or neither, the count holds. These guards keep the
    // count in [0, DEPTH] for depth one and for non-power-of-two depths.
    assign occupancy_update = push ^ pop;
    assign occupancy_toggle[0] = 1'b1;

    genvar bit_index;
    generate
        for (bit_index = 1; bit_index < COUNT_WIDTH; bit_index = bit_index + 1) begin : gen_occupancy_toggle
            assign occupancy_toggle[bit_index] =
                push ? (&occupancy[bit_index-1:0]) : (~|occupancy[bit_index-1:0]);
        end
    endgenerate

    always @(posedge clk) begin
        if (!rst && push)
            storage[write_ptr] <= in_data;
    end

    always @(posedge clk) begin
        if (rst) begin
            read_ptr  <= 0;
            write_ptr <= 0;
            occupancy <= 0;
            ready_reg <= 1'b1;
        end else begin
            if (push)
                write_ptr <= (write_ptr == LAST_ADDR) ? 0 : write_ptr + 1'b1;

            if (pop)
                read_ptr <= (read_ptr == LAST_ADDR) ? 0 : read_ptr + 1'b1;

            if (occupancy_update)
                occupancy <= occupancy ^ occupancy_toggle;

            // Track whether the occupancy after this edge is below DEPTH.
            if (push && !pop) begin
                if (occupancy == ALMOST_FULL_COUNT)
                    ready_reg <= 1'b0;
            end else if (pop && !push) begin
                ready_reg <= 1'b1;
            end
        end
    end

endmodule

`timescale 1ns/1ps
// @latency 1
module uart_tx #(
    parameter CLKS_PER_BIT = 16
) (
    input  wire       clk,
    input  wire       rst,
    input  wire [7:0] tx_data,
    input  wire       tx_valid,
    output wire       tx_ready,
    output wire       tx
);

    localparam TIMER_WIDTH = $clog2(CLKS_PER_BIT);
    localparam [TIMER_WIDTH-1:0] LAST_CYCLE = CLKS_PER_BIT - 1;
    localparam [TIMER_WIDTH-1:0] NEXT_TO_LAST_CYCLE = CLKS_PER_BIT - 2;

    reg [TIMER_WIDTH-1:0] elapsed;
    reg [3:0] frame_position;
    reg [7:0] shift_data;
    reg ready_reg;
    reg tx_reg;

    assign tx_ready = ready_reg;
    assign tx = tx_reg;

    generate
        if ((CLKS_PER_BIT & (CLKS_PER_BIT - 1)) == 0) begin : gen_wrapping_timer
            // LAST_CYCLE is all ones, so the increment wraps at the bit boundary.
            always @(posedge clk) begin
                if (rst || ready_reg)
                    elapsed <= {TIMER_WIDTH{1'b0}};
                else
                    elapsed <= elapsed + 1'b1;
            end
        end else begin : gen_explicit_clear_timer
            always @(posedge clk) begin
                if (rst || ready_reg || elapsed == LAST_CYCLE)
                    elapsed <= {TIMER_WIDTH{1'b0}};
                else
                    elapsed <= elapsed + 1'b1;
            end
        end
    endgenerate

    always @(posedge clk) begin
        if (rst) begin
            frame_position <= 4'd0;
            shift_data     <= 8'd0;
            ready_reg      <= 1'b1;
            tx_reg         <= 1'b1;
        end else if (ready_reg) begin
            // Ready covers both idle and the final cycle of the stop bit.
            frame_position <= 4'd0;
            ready_reg      <= !tx_valid;
            tx_reg         <= !tx_valid;
            if (tx_valid)
                shift_data <= tx_data;
        end else if (elapsed == LAST_CYCLE) begin
            frame_position <= frame_position + 4'd1;
            tx_reg         <= shift_data[0];
            shift_data     <= {1'b1, shift_data[7:1]};
        end else begin
            if ((frame_position[3] && frame_position[0]) && elapsed == NEXT_TO_LAST_CYCLE)
                ready_reg <= 1'b1;
        end
    end

endmodule

`timescale 1ns/1ps
// Candidate routed LUT count, setup slack, and hold slack are unmeasured.
// Comparison against iteration 1 requires routed reports for both builds.
module uart_fifo (
    input wire clk,
    input wire rst,
    input wire [7:0] in_data,
    input wire in_valid,
    output wire in_ready,
    output wire tx
);

    wire [7:0] w_byte_fifo_out_data;
    wire w_byte_fifo_out_valid;
    wire w_uart_tx_tx_ready;

    byte_fifo #(.DEPTH(8)) u_byte_fifo (
        .clk(clk),
        .rst(rst),
        .in_data(in_data),
        .in_valid(in_valid),
        .in_ready(in_ready),
        .out_data(w_byte_fifo_out_data),
        .out_valid(w_byte_fifo_out_valid),
        .out_ready(w_uart_tx_tx_ready)
    );

    uart_tx #(.CLKS_PER_BIT(16)) u_uart_tx (
        .clk(clk),
        .rst(rst),
        .tx_data(w_byte_fifo_out_data),
        .tx_valid(w_byte_fifo_out_valid),
        .tx_ready(w_uart_tx_tx_ready),
        .tx(tx)
    );

endmodule