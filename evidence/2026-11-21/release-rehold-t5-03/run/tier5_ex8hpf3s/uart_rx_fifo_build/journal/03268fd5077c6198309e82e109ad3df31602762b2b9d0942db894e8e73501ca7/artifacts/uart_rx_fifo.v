`timescale 1ns/1ps
// @latency 1
module uart_rx_core #(
    parameter OVERSAMPLE_DIV = 2
) (
    input wire clk,
    input wire rst,
    input wire rx,
    output wire [7:0] rx_data,
    output wire rx_strobe,
    output wire frame_err
);

    localparam [1:0] IDLE      = 2'd0;
    localparam [1:0] BUSY      = 2'd1;
    localparam [1:0] WAIT_IDLE = 2'd2;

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

    localparam integer BIT_CYCLES = 16 * OVERSAMPLE_DIV;
    localparam integer PHASE_WIDTH = ceil_log2(BIT_CYCLES);

    // The counter holds the phase of the preceding edge.
    localparam [31:0] FIRST_VOTE_FULL  = 7 * OVERSAMPLE_DIV - 1;
    localparam [31:0] SECOND_VOTE_FULL = 8 * OVERSAMPLE_DIV - 1;
    localparam [31:0] DECIDE_BIT_FULL  = 9 * OVERSAMPLE_DIV - 1;
    localparam [31:0] BIT_END_FULL    = BIT_CYCLES - 1;

    localparam [PHASE_WIDTH-1:0] FIRST_VOTE  = FIRST_VOTE_FULL[PHASE_WIDTH-1:0];
    localparam [PHASE_WIDTH-1:0] SECOND_VOTE = SECOND_VOTE_FULL[PHASE_WIDTH-1:0];
    localparam [PHASE_WIDTH-1:0] DECIDE_BIT  = DECIDE_BIT_FULL[PHASE_WIDTH-1:0];
    localparam [PHASE_WIDTH-1:0] BIT_END     = BIT_END_FULL[PHASE_WIDTH-1:0];
    localparam [PHASE_WIDTH-1:0] PHASE_ZERO  = {PHASE_WIDTH{1'b0}};
    localparam [PHASE_WIDTH-1:0] PHASE_ONE   = {{(PHASE_WIDTH-1){1'b0}}, 1'b1};

    (* ASYNC_REG = "TRUE" *) reg sync1;
    (* ASYNC_REG = "TRUE" *) reg sync2;

    reg [1:0] state;
    reg [PHASE_WIDTH-1:0] phase;
    reg [3:0] bit_index;
    reg vote_first;
    reg vote_second;
    reg [7:0] received_bits;

    reg [7:0] rx_data_reg;
    reg rx_strobe_reg;
    reg frame_err_reg;

    wire majority_vote;
    assign majority_vote = (vote_first & vote_second) |
                           (sync2 & (vote_first | vote_second));

    assign rx_data = rx_data_reg;
    assign rx_strobe = rx_strobe_reg;
    assign frame_err = frame_err_reg;

    always @(posedge clk) begin
        if (rst) begin
            sync1 <= 1'b1;
            sync2 <= 1'b1;
            state <= IDLE;
            phase <= PHASE_ZERO;
            bit_index <= 4'd0;
            vote_first <= 1'b0;
            vote_second <= 1'b0;
            received_bits <= 8'd0;
            rx_data_reg <= 8'd0;
            rx_strobe_reg <= 1'b0;
            frame_err_reg <= 1'b0;
        end else begin
            sync1 <= rx;
            sync2 <= sync1;
            rx_strobe_reg <= 1'b0;
            frame_err_reg <= 1'b0;

            case (state)
                IDLE: begin
                    if (!sync2) begin
                        state <= BUSY;
                        phase <= PHASE_ZERO;
                        bit_index <= 4'd0;
                    end
                end

                BUSY: begin
                    if (phase == BIT_END) begin
                        phase <= PHASE_ZERO;
                        bit_index <= bit_index + 4'd1;
                    end else begin
                        phase <= phase + PHASE_ONE;
                    end

                    if (phase == FIRST_VOTE) begin
                        vote_first <= sync2;
                    end else if (phase == SECOND_VOTE) begin
                        vote_second <= sync2;
                    end else if (phase == DECIDE_BIT) begin
                        if (bit_index == 4'd0) begin
                            if (majority_vote)
                                state <= IDLE;
                        end else if (bit_index == 4'd9) begin
                            if (majority_vote) begin
                                rx_data_reg <= received_bits;
                                rx_strobe_reg <= 1'b1;
                                state <= IDLE;
                            end else begin
                                frame_err_reg <= 1'b1;
                                state <= WAIT_IDLE;
                            end
                        end else begin
                            received_bits <= {majority_vote, received_bits[7:1]};
                        end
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

    localparam DEPTH = 1 << ADDR_BITS;
    localparam [ADDR_BITS:0] FULL_COUNT = {1'b1, {ADDR_BITS{1'b0}}};

    reg [7:0] head;
    reg [ADDR_BITS:0] count;
    reg out_valid_reg;
    reg overflow_reg;

    wire pop;
    wire push;
    wire pop_last;
    wire promote_tail;
    wire push_to_head;
    wire push_to_tail;
    wire [7:0] tail_head;

    assign out_data = head;
    assign out_valid = out_valid_reg;
    assign overflow = overflow_reg;

    assign pop = out_ready && out_valid;
    assign push = wr_en && ((count < FULL_COUNT) || pop);
    assign pop_last = pop && (count == 1);
    assign promote_tail = pop && (count > 1);
    assign push_to_head = push && (!out_valid || pop_last);
    assign push_to_tail = push && !push_to_head;

    generate
        if (ADDR_BITS == 1) begin : gen_single_tail
            reg [7:0] tail;

            assign tail_head = tail;

            always @(posedge clk) begin
                if (!rst && push_to_tail)
                    tail <= wr_data;
            end
        end else begin : gen_circular_tail
            reg [7:0] tail [0:DEPTH-1];
            reg [ADDR_BITS-1:0] tail_read_ptr;
            reg [ADDR_BITS-1:0] tail_write_ptr;

            assign tail_head = tail[tail_read_ptr];

            // At full occupancy, the write pointer still addresses a spare slot.
            always @(posedge clk) begin
                if (rst) begin
                    tail_read_ptr  <= {ADDR_BITS{1'b0}};
                    tail_write_ptr <= {ADDR_BITS{1'b0}};
                end else begin
                    if (promote_tail)
                        tail_read_ptr <= tail_read_ptr + 1'b1;

                    if (push_to_tail) begin
                        tail[tail_write_ptr] <= wr_data;
                        tail_write_ptr <= tail_write_ptr + 1'b1;
                    end
                end
            end
        end
    endgenerate

    always @(posedge clk) begin
        if (rst) begin
            head          <= 8'd0;
            count         <= {(ADDR_BITS+1){1'b0}};
            out_valid_reg <= 1'b0;
            overflow_reg  <= 1'b0;
        end else begin
            out_valid_reg <= push || (out_valid_reg && !pop_last);
            overflow_reg <= wr_en && !push;

            if (push_to_head)
                head <= wr_data;
            else if (promote_tail)
                head <= tail_head;
            else if (pop)
                head <= 8'd0;

            if (push && !pop)
                count <= count + 1'b1;
            else if (pop && !push)
                count <= count - 1'b1;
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
            if (ferr_in && (ferr_count_reg < 4'd15))
                ferr_count_reg <= ferr_count_reg + 4'd1;

            if (ovf_in && (ovf_count_reg < 4'd15))
                ovf_count_reg <= ovf_count_reg + 4'd1;
        end
    end

endmodule

`timescale 1ns/1ps
// Candidate integration checks, routed metrics, and evaluator acceptance are pending.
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