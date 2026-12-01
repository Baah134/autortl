`timescale 1ns/1ps
// @latency 1
module uart_rx_core #(
    parameter OVERSAMPLE_DIV = 2
) (
    input  wire       clk,
    input  wire       rst,
    input  wire       rx,
    output wire [7:0] rx_data,
    output wire       rx_strobe,
    output wire       frame_err
);

    localparam [1:0] IDLE       = 2'd0;
    localparam [1:0] BUSY       = 2'd1;
    localparam [1:0] WAIT_IDLE  = 2'd2;
    localparam [5:0] DIV_RELOAD = OVERSAMPLE_DIV - 1;

    (* ASYNC_REG = "TRUE" *) reg sync1, sync2;

    reg [1:0] state;
    reg [5:0] tick_countdown;
    reg [3:0] phase;
    reg [3:0] bit_index;
    reg vote_early;
    reg vote_middle;
    reg [7:0] received_bits;

    reg [7:0] rx_data_reg;
    reg rx_strobe_reg;
    reg frame_err_reg;

    wire majority;

    assign majority = (vote_early & vote_middle) |
                      (vote_early & sync2) |
                      (vote_middle & sync2);

    assign rx_data   = rx_data_reg;
    assign rx_strobe = rx_strobe_reg;
    assign frame_err = frame_err_reg;

    always @(posedge clk) begin
        if (rst) begin
            sync1          <= 1'b1;
            sync2          <= 1'b1;
            state          <= IDLE;
            tick_countdown <= DIV_RELOAD;
            phase          <= 4'd0;
            bit_index      <= 4'd0;
            vote_early     <= 1'b0;
            vote_middle    <= 1'b0;
            received_bits  <= 8'd0;
            rx_data_reg    <= 8'd0;
            rx_strobe_reg  <= 1'b0;
            frame_err_reg  <= 1'b0;
        end else begin
            sync1         <= rx;
            sync2         <= sync1;
            rx_strobe_reg <= 1'b0;
            frame_err_reg <= 1'b0;

            case (state)
                IDLE: begin
                    if (!sync2) begin
                        state          <= BUSY;
                        tick_countdown <= DIV_RELOAD;
                        phase          <= 4'd0;
                        bit_index      <= 4'd0;
                    end
                end

                BUSY: begin
                    if (tick_countdown != 6'd0) begin
                        tick_countdown <= tick_countdown - 6'd1;
                    end else begin
                        tick_countdown <= DIV_RELOAD;
                        phase <= phase + 4'd1;

                        // The pre-increment phase is 6 on the seventh tick.
                        case (phase)
                            4'd6: vote_early  <= sync2;
                            4'd7: vote_middle <= sync2;
                            4'd8: begin
                                if (bit_index == 4'd0) begin
                                    if (majority)
                                        state <= IDLE;
                                end else if (bit_index == 4'd9) begin
                                    if (majority) begin
                                        state         <= IDLE;
                                        rx_data_reg   <= received_bits;
                                        rx_strobe_reg <= 1'b1;
                                    end else begin
                                        state         <= WAIT_IDLE;
                                        frame_err_reg <= 1'b1;
                                    end
                                end else begin
                                    received_bits <= {majority, received_bits[7:1]};
                                end
                            end
                            4'd15: bit_index <= bit_index + 4'd1;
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

    localparam integer DEPTH = 1 << ADDR_BITS;
    localparam [ADDR_BITS:0] FULL_COUNT = {1'b1, {ADDR_BITS{1'b0}}};
    localparam [ADDR_BITS:0] ONE_ENTRY = {{ADDR_BITS{1'b0}}, 1'b1};

    (* ram_style = "distributed" *) reg [7:0] mem [0:DEPTH-1];
    reg [ADDR_BITS-1:0] read_ptr;
    reg [ADDR_BITS-1:0] write_ptr;
    reg [ADDR_BITS:0] count;
    reg [7:0] head_reg;
    reg overflow_reg;

    wire [ADDR_BITS-1:0] next_read_ptr;
    wire [7:0] next_ram_byte;
    wire pop;
    wire push;

    assign out_valid = (count != 0);
    assign out_data  = head_reg;
    assign overflow  = overflow_reg;

    assign pop  = out_ready && out_valid;
    assign push = wr_en && ((count < FULL_COUNT) || pop);

    assign next_read_ptr = read_ptr + 1'b1;
    assign next_ram_byte = mem[next_read_ptr];

    always @(posedge clk) begin
        if (rst) begin
            read_ptr     <= {ADDR_BITS{1'b0}};
            write_ptr    <= {ADDR_BITS{1'b0}};
            count        <= {(ADDR_BITS+1){1'b0}};
            overflow_reg <= 1'b0;
        end else begin
            overflow_reg <= wr_en && !push;

            if (push)
                write_ptr <= write_ptr + 1'b1;

            if (pop)
                read_ptr <= next_read_ptr;

            if (push && !pop)
                count <= count + 1'b1;
            else if (pop && !push)
                count <= count - 1'b1;
        end
    end

    always @(posedge clk) begin
        if (!rst && push)
            mem[write_ptr] <= wr_data;
    end

    // After each edge, the head is the queue's oldest byte or zero if empty.
    // During full replacement the write targets read_ptr and the refill reads
    // its successor. The two addresses differ even across wrap at depth two.
    always @(posedge clk) begin
        if (rst) begin
            head_reg <= 8'h00;
        end else if (pop) begin
            if (count == ONE_ENTRY)
                head_reg <= push ? wr_data : 8'h00;
            else
                head_reg <= next_ram_byte;
        end else if (push && !out_valid) begin
            head_reg <= wr_data;
        end
    end

    // Manual queue check: an empty push of 8'hA5 exposes A5 on that edge.
    // A simultaneous pop and push of 8'h5A next exposes 5A. A delayed head
    // fails the first comparison, and missing replacement forwarding fails
    // the second. Reset during either transfer leaves the queue empty.
    // These checks were reasoned through without running simulation.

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
    input  wire       clk,
    input  wire       rst,
    input  wire       rx,
    output wire [7:0] out_data,
    output wire       out_valid,
    input  wire       out_ready,
    output wire       frame_err,
    output wire [3:0] ferr_count,
    output wire [3:0] ovf_count
);

    wire w_uart_rx_core_rx_strobe;
    wire [7:0] w_uart_rx_core_rx_data;
    wire w_uart_rx_core_frame_err;
    wire w_rx_fifo_overflow;

    assign frame_err = w_uart_rx_core_frame_err;

    uart_rx_core #(.OVERSAMPLE_DIV(2)) u_uart_rx_core (
        .clk(clk),
        .rst(rst),
        .rx(rx),
        .rx_data(w_uart_rx_core_rx_data),
        .rx_strobe(w_uart_rx_core_rx_strobe),
        .frame_err(w_uart_rx_core_frame_err)
    );

    rx_fifo #(.ADDR_BITS(2)) u_rx_fifo (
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