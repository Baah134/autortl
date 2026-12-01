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

    function integer address_width;
        input integer offset;
        begin
            address_width = 0;
            while (((DEPTH - offset) >> address_width) != 0)
                address_width = address_width + 1;
        end
    endfunction

    localparam ADDR_WIDTH = address_width(1);
    localparam PTR_WIDTH = (DEPTH > 1) ? ADDR_WIDTH : 1;
    localparam COUNT_WIDTH = ADDR_WIDTH +
                             (((DEPTH & (DEPTH - 1)) == 0) ? 1 : 0);
    localparam [PTR_WIDTH-1:0] LAST_ADDR = DEPTH - 1;
    localparam [COUNT_WIDTH-1:0] FULL_COUNT = DEPTH;

    reg [PTR_WIDTH-1:0] read_ptr;
    reg [PTR_WIDTH-1:0] write_ptr;
    reg [COUNT_WIDTH-1:0] count;

    (* ram_style = "distributed" *) reg [7:0] storage [0:DEPTH-1];

    wire enqueue;
    wire dequeue;
    wire count_enable;

    assign in_ready = (count < FULL_COUNT);
    assign out_valid = (count != 0);
    assign out_data = out_valid ? storage[read_ptr] : 8'b0;

    assign enqueue = in_valid && in_ready;
    assign dequeue = out_valid && out_ready;
    assign count_enable = enqueue ^ dequeue;

    generate
        if (DEPTH == 8) begin : gen_count_toggle
            wire [3:0] count_toggle;

            assign count_toggle[0] = 1'b1;
            assign count_toggle[1] = count[0] ^ dequeue;
            assign count_toggle[2] = dequeue ? (~|count[1:0]) : (&count[1:0]);
            assign count_toggle[3] = dequeue ? (~|count[2:0]) : (&count[2:0]);

            // The 7-to-8 and 8-to-7 transitions both toggle all four bits.
            always @(posedge clk) begin
                if (rst)
                    count <= 4'b0;
                else if (count_enable)
                    count <= count ^ count_toggle;
            end
        end else begin : gen_count_adder
            wire [COUNT_WIDTH-1:0] count_delta;

            // The width-sized deltas are +1 and -1, both 1 at depth one.
            assign count_delta = {{(COUNT_WIDTH-1){dequeue}}, 1'b1};

            always @(posedge clk) begin
                if (rst)
                    count <= {COUNT_WIDTH{1'b0}};
                else if (count_enable)
                    count <= count + count_delta;
            end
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

    always @(posedge clk) begin
        if (rst) begin
            phase     <= {PHASE_WIDTH{1'b0}};
            bit_index <= IDLE_INDEX;
            payload   <= 8'd0;
            tx_reg    <= 1'b1;
        end else if (tx_valid && tx_ready) begin
            phase     <= {PHASE_WIDTH{1'b0}};
            bit_index <= 4'd0;
            payload   <= tx_data;
            tx_reg    <= 1'b0;
        end else if (!idle) begin
            if (last_phase) begin
                phase <= {PHASE_WIDTH{1'b0}};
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
            end else begin
                phase <= phase + 1'b1;
            end
        end
    end

endmodule

`timescale 1ns/1ps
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