`timescale 1ns/1ps
// @latency 1
module uart_rx_core #(
    parameter OVERSAMPLE_DIV = 2
)(
    input  wire       clk,
    input  wire       rst,
    input  wire       rx,
    output wire [7:0] rx_data,
    output wire       rx_strobe,
    output wire       frame_err
);

    function integer counter_width;
        input integer max_value;
        integer remaining;
        begin
            counter_width = 0;
            for (remaining = max_value; remaining > 0; remaining = remaining >> 1)
                counter_width = counter_width + 1;
        end
    endfunction

    localparam integer PHASE_WIDTH = counter_width(16 * OVERSAMPLE_DIV - 1);
    localparam [PHASE_WIDTH-1:0] PHASE_LAST = 16 * OVERSAMPLE_DIV - 1;
    localparam [PHASE_WIDTH-1:0] VOTE_FIRST = 7 * OVERSAMPLE_DIV - 1;
    localparam [PHASE_WIDTH-1:0] VOTE_SECOND = 8 * OVERSAMPLE_DIV - 1;
    localparam [PHASE_WIDTH-1:0] VOTE_THIRD = 9 * OVERSAMPLE_DIV - 1;

    localparam [1:0] IDLE = 2'd0;
    localparam [1:0] BUSY = 2'd1;
    localparam [1:0] WAIT_IDLE = 2'd2;

    (* ASYNC_REG = "TRUE" *) reg sync1, sync2;
    reg [1:0] state;
    reg [PHASE_WIDTH-1:0] phase_count;
    reg [3:0] bit_index;
    reg vote_first, vote_second;
    reg [7:0] received_bits;
    reg [7:0] data_reg;
    reg strobe_reg, error_reg;
    wire majority;

    assign majority = (vote_first & vote_second) |
                      (vote_first & sync2) |
                      (vote_second & sync2);

    assign rx_data = data_reg;
    assign rx_strobe = strobe_reg;
    assign frame_err = error_reg;

    always @(posedge clk) begin
        if (rst) begin
            sync1 <= 1'b1;
            sync2 <= 1'b1;
            state <= IDLE;
            phase_count <= {PHASE_WIDTH{1'b0}};
            bit_index <= 4'd0;
            vote_first <= 1'b0;
            vote_second <= 1'b0;
            received_bits <= 8'd0;
            data_reg <= 8'd0;
            strobe_reg <= 1'b0;
            error_reg <= 1'b0;
        end else begin
            sync1 <= rx;
            sync2 <= sync1;
            strobe_reg <= 1'b0;
            error_reg <= 1'b0;

            case (state)
                IDLE: begin
                    if (!sync2) begin
                        phase_count <= {PHASE_WIDTH{1'b0}};
                        bit_index <= 4'd0;
                        state <= BUSY;
                    end
                end

                BUSY: begin
                    // The stored count precedes this edge's frame offset by one.
                    if (phase_count == PHASE_LAST) begin
                        phase_count <= {PHASE_WIDTH{1'b0}};
                        bit_index <= bit_index + 4'd1;
                    end else begin
                        phase_count <= phase_count + 1'b1;
                    end

                    if (phase_count == VOTE_FIRST)
                        vote_first <= sync2;

                    if (phase_count == VOTE_SECOND)
                        vote_second <= sync2;

                    if (phase_count == VOTE_THIRD) begin
                        case (bit_index)
                            4'd0: begin
                                if (majority)
                                    state <= IDLE;
                            end

                            4'd9: begin
                                if (majority) begin
                                    data_reg <= received_bits;
                                    strobe_reg <= 1'b1;
                                    state <= IDLE;
                                end else begin
                                    error_reg <= 1'b1;
                                    state <= WAIT_IDLE;
                                end
                            end

                            default: begin
                                received_bits <= {majority, received_bits[7:1]};
                            end
                        endcase
                    end
                end

                WAIT_IDLE: begin
                    if (sync2)
                        state <= IDLE;
                end

                default: state <= IDLE;
            endcase
        end
    end

endmodule

`timescale 1ns/1ps
// @latency 1
module rx_fifo #(
    parameter ADDR_BITS = 2
) (
    input  wire       clk,
    input  wire       rst,
    input  wire       wr_en,
    input  wire [7:0] wr_data,
    output wire [7:0] out_data,
    output wire       out_valid,
    input  wire       out_ready,
    output wire       overflow
);

    localparam DEPTH = 2 ** ADDR_BITS;
    localparam [ADDR_BITS:0] FULL_COUNT = {1'b1, {ADDR_BITS{1'b0}}};
    localparam [ADDR_BITS:0] ONE_COUNT = {{ADDR_BITS{1'b0}}, 1'b1};

    // The head holds one byte, so the tail ring always has a free slot.
    // At full occupancy, simultaneous promotion and insertion use distinct addresses.
    (* ram_style = "distributed" *) reg [7:0] storage [0:DEPTH-1];
    reg [ADDR_BITS-1:0] read_ptr;
    reg [ADDR_BITS-1:0] write_ptr;
    reg [ADDR_BITS:0] count;
    reg [7:0] head_data;
    reg overflow_reg;

    wire pop;
    wire push;
    wire single_entry;
    wire tail_pop;
    wire tail_push;
    wire head_load;

    assign out_valid = (count != 0);
    assign out_data = head_data;
    assign overflow = overflow_reg;

    assign pop = out_ready && out_valid;
    assign push = wr_en && ((count < FULL_COUNT) || pop);
    assign single_entry = (count == ONE_COUNT);
    assign tail_pop = pop && !single_entry;
    assign head_load = push && (!out_valid || (pop && single_entry));
    assign tail_push = push && !head_load;

    always @(posedge clk) begin
        if (!rst && tail_push)
            storage[write_ptr] <= wr_data;
    end

    always @(posedge clk) begin
        if (rst) begin
            read_ptr     <= {ADDR_BITS{1'b0}};
            write_ptr    <= {ADDR_BITS{1'b0}};
            count        <= {(ADDR_BITS+1){1'b0}};
            head_data    <= 8'd0;
            overflow_reg <= 1'b0;
        end else begin
            overflow_reg <= wr_en && !push;

            if (tail_pop)
                read_ptr <= read_ptr + 1'b1;

            if (tail_push)
                write_ptr <= write_ptr + 1'b1;

            if (tail_pop)
                head_data <= storage[read_ptr];
            else if (head_load)
                head_data <= wr_data;
            else if (pop)
                head_data <= 8'd0;

            case ({push, pop})
                2'b10: count <= count + 1'b1;
                2'b01: count <= count - 1'b1;
                default: count <= count;
            endcase
        end
    end

endmodule

`timescale 1ns/1ps
// @latency 1
module rx_err_count (
    input  wire       clk,
    input  wire       rst,
    input  wire       ferr_in,
    input  wire       ovf_in,
    output wire [3:0] ferr_count,
    output wire [3:0] ovf_count
);

    reg [3:0] ferr_count_reg;
    reg [3:0] ovf_count_reg;

    assign ferr_count = ferr_count_reg;
    assign ovf_count  = ovf_count_reg;

    always @(posedge clk) begin
        if (rst) begin
            ferr_count_reg <= 4'd0;
            ovf_count_reg  <= 4'd0;
        end else begin
            if (ferr_in && (ferr_count_reg != 4'd15))
                ferr_count_reg <= ferr_count_reg + 4'd1;

            if (ovf_in && (ovf_count_reg != 4'd15))
                ovf_count_reg <= ovf_count_reg + 4'd1;
        end
    end

endmodule

`timescale 1ns/1ps
module uart_rx_fifo (
    input wire clk,
    input wire rst,
    input wire rx,
    output wire [7:0] out_data,
    output wire out_valid,
    input wire out_ready,
    output wire frame_err,
    output wire [3:0] ferr_count,
    output wire [3:0] ovf_count
);
    wire w_uart_rx_core_rx_strobe;
    wire [7:0] w_uart_rx_core_rx_data;
    wire w_uart_rx_core_frame_err;
    wire w_rx_fifo_overflow;

    assign frame_err = w_uart_rx_core_frame_err;

    uart_rx_core #( .OVERSAMPLE_DIV(2) ) u_uart_rx_core (
        .clk(clk),
        .rst(rst),
        .rx(rx),
        .rx_data(w_uart_rx_core_rx_data),
        .rx_strobe(w_uart_rx_core_rx_strobe),
        .frame_err(w_uart_rx_core_frame_err)
    );

    rx_fifo #( .ADDR_BITS(2) ) u_rx_fifo (
        .clk(clk),
        .rst(rst),
        .wr_en(w_uart_rx_core_rx_strobe),
        .wr_data(w_uart_rx_core_rx_data),
        .out_data(out_data),
        .out_valid(out_valid),
        .out_ready(out_ready),
        .overflow(w_rx_fifo_overflow)
    );

    rx_err_count u_rx_err_count (
        .clk(clk),
        .rst(rst),
        .ferr_in(w_uart_rx_core_frame_err),
        .ovf_in(w_rx_fifo_overflow),
        .ferr_count(ferr_count),
        .ovf_count(ovf_count)
    );
endmodule