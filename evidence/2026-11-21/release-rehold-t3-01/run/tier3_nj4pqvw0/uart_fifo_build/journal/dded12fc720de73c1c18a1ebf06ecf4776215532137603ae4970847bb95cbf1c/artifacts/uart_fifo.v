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

    function integer address_width;
        input integer depth;
        integer remaining;
        begin
            remaining = depth - 1;
            address_width = 0;
            while (remaining > 0) begin
                remaining = remaining >> 1;
                address_width = address_width + 1;
            end
            if (address_width == 0)
                address_width = 1;
        end
    endfunction

    localparam integer ADDR_WIDTH = address_width(DEPTH);
    localparam [ADDR_WIDTH-1:0] LAST_ADDR = DEPTH - 1;

    (* ram_style = "distributed" *) reg [7:0] byte_store [0:DEPTH-1];

    reg [ADDR_WIDTH-1:0] write_addr;
    reg [ADDR_WIDTH-1:0] read_addr;
    reg write_wrap;
    reg read_wrap;
    reg ready_reg;

    wire [ADDR_WIDTH-1:0] next_write_addr;
    wire [ADDR_WIDTH-1:0] next_read_addr;
    wire next_write_wrap;
    wire next_read_wrap;

    generate
        if (DEPTH >= 2 && ((DEPTH & (DEPTH - 1)) == 0)) begin : g_power_of_two
            localparam [ADDR_WIDTH:0] POINTER_STEP = 1'b1;
            wire [ADDR_WIDTH:0] next_write_ptr;
            wire [ADDR_WIDTH:0] next_read_ptr;

            assign next_write_ptr  = {write_wrap, write_addr} + POINTER_STEP;
            assign next_read_ptr   = {read_wrap, read_addr} + POINTER_STEP;
            assign next_write_addr = next_write_ptr[ADDR_WIDTH-1:0];
            assign next_read_addr  = next_read_ptr[ADDR_WIDTH-1:0];
            assign next_write_wrap = next_write_ptr[ADDR_WIDTH];
            assign next_read_wrap  = next_read_ptr[ADDR_WIDTH];
        end else begin : g_explicit_rollover
            wire write_rollover = (write_addr == LAST_ADDR);
            wire read_rollover = (read_addr == LAST_ADDR);

            // At DEPTH=1 the address stays at zero and each advance toggles wrap.
            assign next_write_addr =
                write_rollover ? {ADDR_WIDTH{1'b0}} : (write_addr + 1'b1);
            assign next_read_addr =
                read_rollover ? {ADDR_WIDTH{1'b0}} : (read_addr + 1'b1);
            assign next_write_wrap = write_wrap ^ write_rollover;
            assign next_read_wrap  = read_wrap ^ read_rollover;
        end
    endgenerate

    wire enqueue = in_valid && in_ready;
    wire dequeue = out_valid && out_ready;
    wire would_fill = (next_write_addr == read_addr) &&
                      (next_write_wrap != read_wrap);

    assign in_ready = ready_reg;
    assign out_valid = !((write_addr == read_addr) && (write_wrap == read_wrap));
    assign raw_head = byte_store[read_addr];
    assign out_data = out_valid ? raw_head : 8'h00;

    always @(posedge clk) begin
        if (!rst && enqueue)
            byte_store[write_addr] <= in_data;
    end

    always @(posedge clk) begin
        if (rst) begin
            write_addr <= {ADDR_WIDTH{1'b0}};
            read_addr  <= {ADDR_WIDTH{1'b0}};
            write_wrap <= 1'b0;
            read_wrap  <= 1'b0;
            ready_reg  <= 1'b1;
        end else begin
            if (enqueue) begin
                write_addr <= next_write_addr;
                write_wrap <= next_write_wrap;
            end

            if (dequeue) begin
                read_addr <= next_read_addr;
                read_wrap <= next_read_wrap;
            end

            // No transfer holds readiness. Enqueue alone clears it only on fill.
            // Dequeue alone opens readiness on that edge, including from full.
            // Both transfers require pre-edge readiness and keep it asserted.
            ready_reg <= dequeue || (ready_reg && !(in_valid && would_fill));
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

    function integer phase_width;
        input integer clocks_per_bit;
        integer remaining;
        begin
            remaining = clocks_per_bit - 1;
            phase_width = 0;
            while (remaining > 0) begin
                remaining = remaining >> 1;
                phase_width = phase_width + 1;
            end
        end
    endfunction

    localparam integer PHASE_WIDTH = phase_width(CLKS_PER_BIT);
    localparam [PHASE_WIDTH-1:0] LAST_PHASE = CLKS_PER_BIT - 1;
    localparam [PHASE_WIDTH-1:0] NEXT_TO_LAST_PHASE = CLKS_PER_BIT - 2;
    localparam PHASE_WRAPS_NATURALLY =
        (CLKS_PER_BIT >= 2) && ((CLKS_PER_BIT & (CLKS_PER_BIT - 1)) == 0);

    reg [PHASE_WIDTH-1:0] phase;
    reg [3:0] frame_bit;
    reg [7:0] data_shift;
    reg ready_reg;
    reg tx_reg;

    wire last_phase = (phase == LAST_PHASE);

    assign tx_ready = ready_reg;
    assign tx = tx_reg;

    always @(posedge clk) begin
        if (rst || ready_reg || (!PHASE_WRAPS_NATURALLY && last_phase))
            phase <= {PHASE_WIDTH{1'b0}};
        else
            phase <= phase + 1'b1;
    end

    always @(posedge clk) begin
        if (rst) begin
            frame_bit  <= 4'd0;
            data_shift <= 8'd0;
            ready_reg  <= 1'b1;
            tx_reg     <= 1'b1;
        end else if (ready_reg) begin
            frame_bit <= 4'd0;
            if (tx_valid) begin
                data_shift <= tx_data;
                ready_reg  <= 1'b0;
                tx_reg     <= 1'b0;
            end else begin
                tx_reg <= 1'b1;
            end
        end else if (last_phase) begin
            frame_bit <= frame_bit + 4'd1;
            if (frame_bit < 4'd8) begin
                tx_reg     <= data_shift[0];
                data_shift <= {1'b0, data_shift[7:1]};
            end else begin
                tx_reg <= 1'b1;
            end
        end else if (frame_bit == 4'd9 && phase == NEXT_TO_LAST_PHASE) begin
            ready_reg <= 1'b1;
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

    uart_tx #(.CLKS_PER_BIT(16)) u_uart_tx (
        .clk(clk),
        .rst(rst),
        .tx_data(fifo_raw_head),
        .tx_valid(fifo_out_valid),
        .tx_ready(uart_tx_ready),
        .tx(tx)
    );
endmodule