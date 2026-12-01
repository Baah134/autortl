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

    localparam [1:0] IDLE      = 2'd0;
    localparam [1:0] BUSY      = 2'd1;
    localparam [1:0] WAIT_IDLE = 2'd2;

    localparam integer PHASE_BITS = $clog2(16 * OVERSAMPLE_DIV);
    localparam POWER_OF_TWO = (OVERSAMPLE_DIV & (OVERSAMPLE_DIV - 1)) == 0;

    localparam [PHASE_BITS-1:0] LAST_PHASE  = 16 * OVERSAMPLE_DIV - 1;
    localparam [PHASE_BITS-1:0] FIRST_VOTE  = 7 * OVERSAMPLE_DIV;
    localparam [PHASE_BITS-1:0] SECOND_VOTE = 8 * OVERSAMPLE_DIV;
    localparam [PHASE_BITS-1:0] THIRD_VOTE  = 9 * OVERSAMPLE_DIV;

    (* ASYNC_REG = "TRUE" *) reg sync1, sync2;
    reg [1:0] state;
    reg [PHASE_BITS-1:0] phase;
    reg [3:0] bit_index;
    reg vote_first, vote_second;
    reg [7:0] received;
    reg [7:0] data_reg;
    reg strobe_reg, error_reg;
    wire majority;
    wire last_phase_match;

    assign last_phase_match = (phase == LAST_PHASE);
    assign majority = (vote_first & vote_second) |
                      (vote_first & sync2) |
                      (vote_second & sync2);

    assign rx_data   = data_reg;
    assign rx_strobe = strobe_reg;
    assign frame_err = error_reg;

    always @(posedge clk) begin
        if (rst) begin
            sync1       <= 1'b1;
            sync2       <= 1'b1;
            state       <= IDLE;
            phase       <= {PHASE_BITS{1'b0}};
            bit_index   <= 4'd0;
            vote_first  <= 1'b0;
            vote_second <= 1'b0;
            received    <= 8'd0;
            data_reg    <= 8'd0;
            strobe_reg  <= 1'b0;
            error_reg   <= 1'b0;
        end else begin
            sync1      <= rx;
            sync2      <= sync1;
            strobe_reg <= 1'b0;
            error_reg  <= 1'b0;

            case (state)
                IDLE: begin
                    if (!sync2) begin
                        state     <= BUSY;
                        phase     <= 1'b1;
                        bit_index <= 4'd0;
                    end
                end

                BUSY: begin
                    // A power-of-two divisor wraps at the phase register width.
                    if (!POWER_OF_TWO && last_phase_match)
                        phase <= {PHASE_BITS{1'b0}};
                    else
                        phase <= phase + 1'b1;

                    if (last_phase_match)
                        bit_index <= bit_index + 4'd1;

                    case (phase)
                        FIRST_VOTE:  vote_first  <= sync2;
                        SECOND_VOTE: vote_second <= sync2;
                        THIRD_VOTE: begin
                            case (bit_index)
                                4'd0: begin
                                    if (majority)
                                        state <= IDLE;
                                end
                                4'd9: begin
                                    if (majority) begin
                                        state      <= IDLE;
                                        data_reg   <= received;
                                        strobe_reg <= 1'b1;
                                    end else begin
                                        state     <= WAIT_IDLE;
                                        error_reg <= 1'b1;
                                    end
                                end
                                default: received <= {majority, received[7:1]};
                            endcase
                        end
                        default: begin end
                    endcase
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
    localparam [ADDR_BITS:0] CAPACITY = DEPTH;

    (* ram_style = "distributed" *) reg [7:0] storage [0:DEPTH-1];
    reg [ADDR_BITS-1:0] read_ptr;
    reg [ADDR_BITS-1:0] write_ptr;
    reg [ADDR_BITS:0] count;
    reg [7:0] head_reg;
    reg overflow_reg;

    wire [ADDR_BITS-1:0] next_read_ptr;
    wire multiple_entries;
    wire pop;
    wire push;

    assign next_read_ptr = read_ptr + 1'b1;
    assign multiple_entries = |count[ADDR_BITS:1];

    assign out_valid = (count != 0);
    assign out_data  = head_reg;
    assign overflow  = overflow_reg;

    assign pop  = out_ready && out_valid;
    assign push = wr_en && ((count < CAPACITY) || pop);

    always @(posedge clk) begin
        if (!rst && push)
            storage[write_ptr] <= wr_data;
    end

    always @(posedge clk) begin
        if (rst) begin
            read_ptr     <= {ADDR_BITS{1'b0}};
            write_ptr    <= {ADDR_BITS{1'b0}};
            count        <= {(ADDR_BITS+1){1'b0}};
            head_reg     <= 8'd0;
            overflow_reg <= 1'b0;
        end else begin
            if (pop)
                read_ptr <= next_read_ptr;

            if (push)
                write_ptr <= write_ptr + 1'b1;

            if (push && !pop)
                count <= count + 1'b1;
            else if (pop && !push)
                count <= count - 1'b1;

            if (pop && multiple_entries)
                head_reg <= storage[next_read_ptr];
            else if (push && (!out_valid || pop))
                head_reg <= wr_data;
            else if (pop)
                head_reg <= 8'd0;

            overflow_reg <= wr_en && !push;
        end
    end

endmodule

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
            if (ferr_in && (ferr_count_reg < 4'd15))
                ferr_count_reg <= ferr_count_reg + 4'd1;

            if (ovf_in && (ovf_count_reg < 4'd15))
                ovf_count_reg <= ovf_count_reg + 4'd1;
        end
    end

endmodule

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