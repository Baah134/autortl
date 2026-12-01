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

    function integer bit_width;
        input [31:0] value;
        integer i;
        begin
            bit_width = 1;
            for (i = 1; i < 32; i = i + 1)
                if (value[i])
                    bit_width = i + 1;
        end
    endfunction

    localparam COUNT_WIDTH = bit_width(DEPTH);
    localparam TAP_WIDTH = bit_width(DEPTH - 1);
    localparam [COUNT_WIDTH-1:0] FULL_COUNT = DEPTH;

    reg [COUNT_WIDTH-1:0] occupancy;
    wire enqueue;
    wire dequeue;
    wire [TAP_WIDTH-1:0] head_tap;
    wire [7:0] head_data;

    assign in_ready = (occupancy < FULL_COUNT);
    assign out_valid = (occupancy != {COUNT_WIDTH{1'b0}});
    assign out_data = out_valid ? head_data : 8'b0;

    assign enqueue = !rst && in_valid && in_ready;
    assign dequeue = out_valid && out_ready;
    assign head_tap = occupancy - 1'b1;

    genvar bit_index;
    generate
        if (DEPTH == 8) begin : g_count_depth_eight
            wire enqueue_only;
            wire dequeue_only;
            wire [3:0] next_occupancy;

            assign enqueue_only = enqueue & ~dequeue;
            assign dequeue_only = dequeue & ~enqueue;

            assign next_occupancy[0] = occupancy[0] ^ (enqueue ^ dequeue);
            assign next_occupancy[1] = occupancy[1] ^
                ((enqueue_only & occupancy[0]) |
                 (dequeue_only & ~occupancy[0]));
            assign next_occupancy[2] = occupancy[2] ^
                ((enqueue_only & (&occupancy[1:0])) |
                 (dequeue_only & (~|occupancy[1:0])));
            assign next_occupancy[3] = occupancy[3] ^
                ((enqueue_only & (&occupancy[2:0])) |
                 (dequeue_only & (~|occupancy[2:0])));

            always @(posedge clk) begin
                if (rst)
                    occupancy <= 4'b0;
                else
                    occupancy <= next_occupancy;
            end
        end else begin : g_count_generic
            always @(posedge clk) begin
                if (rst)
                    occupancy <= {COUNT_WIDTH{1'b0}};
                else if (enqueue && !dequeue)
                    occupancy <= occupancy + 1'b1;
                else if (dequeue && !enqueue)
                    occupancy <= occupancy - 1'b1;
            end
        end

        for (bit_index = 0; bit_index < 8; bit_index = bit_index + 1) begin : g_data
            (* shreg_extract = "yes" *) reg [DEPTH-1:0] data_chain;

            if (DEPTH == 1) begin : g_single
                always @(posedge clk)
                    if (enqueue)
                        data_chain[0] <= in_data[bit_index];

                assign head_data[bit_index] = data_chain[0];
            end else begin : g_shift
                always @(posedge clk)
                    if (enqueue)
                        data_chain <= {data_chain[DEPTH-2:0], in_data[bit_index]};

                assign head_data[bit_index] = data_chain[head_tap];
            end
        end
    endgenerate

endmodule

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

    function integer period_width;
        input [31:0] last_count;
        integer i;
        begin
            period_width = 0;
            for (i = 0; i < 32; i = i + 1)
                if (last_count[i])
                    period_width = i + 1;
        end
    endfunction

    localparam PERIOD_WIDTH = period_width(CLKS_PER_BIT - 1);
    localparam [PERIOD_WIDTH-1:0] PERIOD_LAST = CLKS_PER_BIT - 1;
    localparam [3:0] PHASE_START = 4'd0;
    localparam [3:0] PHASE_LAST_DATA = 4'd8;
    localparam [3:0] PHASE_STOP = 4'd9;
    localparam [3:0] PHASE_IDLE = 4'd10;

    reg [PERIOD_WIDTH-1:0] period_count;
    reg [3:0] phase;
    reg [7:0] data_shift;
    reg tx_reg;

    wire period_done;
    assign period_done = (period_count == PERIOD_LAST);
    assign tx_ready = (phase == PHASE_IDLE) ||
                      ((phase == PHASE_STOP) && period_done);
    assign tx = tx_reg;

    always @(posedge clk) begin
        if (rst) begin
            period_count <= {PERIOD_WIDTH{1'b0}};
            phase        <= PHASE_IDLE;
            data_shift   <= 8'd0;
            tx_reg       <= 1'b1;
        end else if (tx_ready && tx_valid) begin
            period_count <= {PERIOD_WIDTH{1'b0}};
            phase        <= PHASE_START;
            data_shift   <= tx_data;
            tx_reg       <= 1'b0;
        end else if (phase != PHASE_IDLE) begin
            if (period_done) begin
                period_count <= {PERIOD_WIDTH{1'b0}};
                phase        <= phase + 4'd1;

                if (phase < PHASE_LAST_DATA) begin
                    tx_reg     <= data_shift[0];
                    data_shift <= {1'b0, data_shift[7:1]};
                end else begin
                    tx_reg <= 1'b1;
                end
            end else begin
                period_count <= period_count + 1'b1;
            end
        end
    end

endmodule

module uart_fifo (
    input  wire       clk,
    input  wire       rst,
    input  wire [7:0] in_data,
    input  wire       in_valid,
    output wire       in_ready,
    output wire       tx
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