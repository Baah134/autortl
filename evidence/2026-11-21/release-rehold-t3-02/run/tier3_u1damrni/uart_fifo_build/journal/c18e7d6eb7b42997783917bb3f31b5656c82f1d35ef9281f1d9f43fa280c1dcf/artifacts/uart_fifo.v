`timescale 1ns/1ps
// @latency 1
module byte_fifo #(
    parameter DEPTH = 8,
    parameter ZERO_ON_EMPTY = 1'b1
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
    localparam COUNT_WIDTH = $clog2(DEPTH) +
                             (((DEPTH & (DEPTH - 1)) == 0) ? 1 : 0);
    localparam [PTR_WIDTH-1:0] LAST_ADDR = DEPTH - 1;
    localparam [COUNT_WIDTH-1:0] FULL_COUNT = DEPTH;

    reg [PTR_WIDTH-1:0] read_ptr;
    reg [PTR_WIDTH-1:0] write_ptr;
    reg [COUNT_WIDTH-1:0] count;

    (* ram_style = "distributed" *) reg [7:0] storage [0:DEPTH-1];

    wire enqueue;
    wire dequeue;
    wire [COUNT_WIDTH-1:0] count_delta;

    assign in_ready = (count < FULL_COUNT);
    assign out_valid = (count != 0);

    generate
        if (ZERO_ON_EMPTY) begin : mask_empty
            assign out_data = out_valid ? storage[read_ptr] : 8'b0;
        end else begin : direct_head
            assign out_data = storage[read_ptr];
        end
    endgenerate

    assign enqueue = in_valid && in_ready;
    assign dequeue = out_valid && out_ready;

    // The enabled add uses +1 for enqueue and -1 for dequeue.
    // At depth one, both deltas are 1 modulo 2.
    assign count_delta = {{(COUNT_WIDTH-1){dequeue}}, 1'b1};

    always @(posedge clk) begin
        if (!rst && enqueue)
            storage[write_ptr] <= in_data;
    end

    always @(posedge clk) begin
        if (rst) begin
            read_ptr  <= {PTR_WIDTH{1'b0}};
            write_ptr <= {PTR_WIDTH{1'b0}};
            count     <= {COUNT_WIDTH{1'b0}};
        end else begin
            if (enqueue) begin
                if (write_ptr == LAST_ADDR)
                    write_ptr <= {PTR_WIDTH{1'b0}};
                else
                    write_ptr <= write_ptr + 1'b1;
            end

            if (dequeue) begin
                if (read_ptr == LAST_ADDR)
                    read_ptr <= {PTR_WIDTH{1'b0}};
                else
                    read_ptr <= read_ptr + 1'b1;
            end

            if (enqueue ^ dequeue)
                count <= count + count_delta;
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

    function integer phase_width;
        input integer clocks_per_bit;
        integer remaining;
        begin
            phase_width = 0;
            for (remaining = clocks_per_bit - 1; remaining > 0;
                 remaining = remaining >> 1)
                phase_width = phase_width + 1;
        end
    endfunction

    localparam PHASE_WIDTH = phase_width(CLKS_PER_BIT);
    localparam [PHASE_WIDTH-1:0] LAST_PHASE = CLKS_PER_BIT - 1;
    localparam [3:0] IDLE_INDEX = 4'd10;

    reg [PHASE_WIDTH-1:0] phase;
    reg [3:0] bit_index;
    reg [7:0] payload;
    reg tx_reg;

    wire idle;
    wire last_phase;
    wire last_bit;

    assign idle = (bit_index == IDLE_INDEX);
    assign last_phase = (phase == LAST_PHASE);
    assign last_bit = (bit_index == 4'd9);
    assign tx_ready = idle || (last_bit && last_phase);
    assign tx = tx_reg;

    generate
        if ((CLKS_PER_BIT >= 2) &&
            ((CLKS_PER_BIT & (CLKS_PER_BIT - 1)) == 0)) begin : phase_wrap
            // Idle acceptance holds zero. Final-stop acceptance wraps to
            // zero as part of the increment, including at 2 and 16 clocks.
            always @(posedge clk) begin
                if (rst)
                    phase <= {PHASE_WIDTH{1'b0}};
                else if (!idle)
                    phase <= phase + 1'b1;
            end
        end else begin : phase_compare
            always @(posedge clk) begin
                if (rst)
                    phase <= {PHASE_WIDTH{1'b0}};
                else if (tx_valid && tx_ready)
                    phase <= {PHASE_WIDTH{1'b0}};
                else if (!idle) begin
                    if (last_phase)
                        phase <= {PHASE_WIDTH{1'b0}};
                    else
                        phase <= phase + 1'b1;
                end
            end
        end
    endgenerate

    always @(posedge clk) begin
        if (rst) begin
            bit_index <= IDLE_INDEX;
            payload   <= 8'd0;
            tx_reg    <= 1'b1;
        end else if (tx_valid && tx_ready) begin
            bit_index <= 4'd0;
            payload   <= tx_data;
            tx_reg    <= 1'b0;
        end else if (!idle) begin
            if (last_phase) begin
                // The stop bit advances from index 9 to idle.
                bit_index <= bit_index + 4'd1;
                if (!last_bit) begin
                    if (bit_index == 4'd8) begin
                        tx_reg <= 1'b1;
                    end else begin
                        tx_reg  <= payload[0];
                        payload <= {1'b0, payload[7:1]};
                    end
                end
            end
        end
    end

endmodule

`timescale 1ns/1ps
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

    // An empty enqueue makes the head valid after the edge.
    // At frame start, the UART samples the pre-edge head before
    // the FIFO updates its pointers or writes a concurrent enqueue.
    byte_fifo #(
        .DEPTH(8),
        .ZERO_ON_EMPTY(1'b0)
    ) u_byte_fifo (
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