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
    input  wire       out_ready,
    output wire [7:0] raw_head
);

    function integer ceil_log2;
        input [31:0] value;
        reg [31:0] remaining;
        begin
            remaining = value - 32'd1;
            ceil_log2 = 0;
            while (remaining != 32'd0) begin
                remaining = remaining >> 1;
                ceil_log2 = ceil_log2 + 1;
            end
        end
    endfunction

    localparam DEPTH_LOG2 = ceil_log2(DEPTH);
    localparam PTR_WIDTH = (DEPTH > 1) ? DEPTH_LOG2 : 1;
    localparam COUNT_WIDTH = DEPTH_LOG2 + 1;
    localparam [PTR_WIDTH-1:0] LAST_ADDR = DEPTH - 1;
    localparam [COUNT_WIDTH-1:0] CAPACITY = DEPTH;

    (* ram_style = "distributed" *) reg [7:0] storage [0:DEPTH-1];
    reg [PTR_WIDTH-1:0] read_ptr;
    reg [PTR_WIDTH-1:0] write_ptr;
    reg [COUNT_WIDTH-1:0] occupancy;

    wire enqueue;
    wire dequeue;
    wire [PTR_WIDTH-1:0] next_read_ptr;
    wire [PTR_WIDTH-1:0] next_write_ptr;

    assign in_ready = (occupancy < CAPACITY);
    assign out_valid = (occupancy != {COUNT_WIDTH{1'b0}});
    assign raw_head = storage[read_ptr];
    assign out_data = out_valid ? raw_head : 8'b0;
    assign enqueue = in_valid && in_ready;
    assign dequeue = out_valid && out_ready;

    generate
        if ((DEPTH > 1) && ((DEPTH & (DEPTH - 1)) == 0)) begin : power_of_two_wrap
            // At DEPTH=8, either enabled pointer advances from 7 to 0.
            // On a joint transfer, both use their own pre-edge address.
            assign next_write_ptr = write_ptr + 1'b1;
            assign next_read_ptr = read_ptr + 1'b1;
        end else begin : terminal_address_wrap
            assign next_write_ptr = (write_ptr == LAST_ADDR)
                                    ? {PTR_WIDTH{1'b0}} : write_ptr + 1'b1;
            assign next_read_ptr = (read_ptr == LAST_ADDR)
                                   ? {PTR_WIDTH{1'b0}} : read_ptr + 1'b1;
        end
    endgenerate

    always @(posedge clk) begin
        if (!rst && enqueue)
            storage[write_ptr] <= in_data;
    end

    always @(posedge clk) begin
        if (rst) begin
            read_ptr  <= {PTR_WIDTH{1'b0}};
            write_ptr <= {PTR_WIDTH{1'b0}};
            occupancy <= {COUNT_WIDTH{1'b0}};
        end else begin
            if (enqueue)
                write_ptr <= next_write_ptr;

            if (dequeue)
                read_ptr <= next_read_ptr;

            case ({enqueue, dequeue})
                2'b10: occupancy <= occupancy + 1'b1;
                2'b01: occupancy <= occupancy - 1'b1;
                default: occupancy <= occupancy;
            endcase
        end
    end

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

    function integer ceil_log2;
        input integer value;
        integer remaining;
        begin
            remaining = value - 1;
            ceil_log2 = 0;
            while (remaining > 0) begin
                remaining = remaining >> 1;
                ceil_log2 = ceil_log2 + 1;
            end
        end
    endfunction

    localparam integer COUNT_WIDTH = ceil_log2(CLKS_PER_BIT);
    localparam [COUNT_WIDTH-1:0] BIT_RELOAD = CLKS_PER_BIT - 1;
    localparam [3:0] STOP_BIT = 4'd9;
    localparam [3:0] IDLE = 4'd10;

    reg [7:0] payload;
    reg [3:0] frame_position;
    reg [COUNT_WIDTH-1:0] countdown;
    reg tx_reg;

    wire bit_done;

    assign bit_done = (countdown == {COUNT_WIDTH{1'b0}});
    assign tx_ready = (frame_position == IDLE) ||
                      ((frame_position == STOP_BIT) && bit_done);
    assign tx = tx_reg;

    always @(posedge clk) begin
        if (rst) begin
            payload        <= 8'd0;
            frame_position <= IDLE;
            countdown      <= {COUNT_WIDTH{1'b0}};
            tx_reg         <= 1'b1;
        end else if (tx_ready) begin
            if (tx_valid) begin
                payload        <= tx_data;
                frame_position <= 4'd0;
                countdown      <= BIT_RELOAD;
                tx_reg         <= 1'b0;
            end else begin
                frame_position <= IDLE;
                tx_reg         <= 1'b1;
            end
        end else if (bit_done) begin
            frame_position <= frame_position + 4'd1;
            countdown      <= BIT_RELOAD;
            if (frame_position == 4'd8) begin
                tx_reg <= 1'b1;
            end else begin
                tx_reg  <= payload[0];
                payload <= {1'b0, payload[7:1]};
            end
        end else begin
            countdown <= countdown - 1'b1;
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

    wire [7:0] fifo_raw_head;
    wire fifo_out_valid;
    wire uart_tx_ready;

    byte_fifo #(.DEPTH(8)) u_byte_fifo (
        .clk(clk),
        .rst(rst),
        .in_data(in_data),
        .in_valid(in_valid),
        .in_ready(in_ready),
        .out_data(),
        .out_valid(fifo_out_valid),
        .out_ready(uart_tx_ready),
        .raw_head(fifo_raw_head)
    );

    // The UART samples the pre-edge FIFO head on the dequeue edge.
    uart_tx #(.CLKS_PER_BIT(16)) u_uart_tx (
        .clk(clk),
        .rst(rst),
        .tx_data(fifo_raw_head),
        .tx_valid(fifo_out_valid),
        .tx_ready(uart_tx_ready),
        .tx(tx)
    );

endmodule