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

    localparam [1:0] IDLE      = 2'd0;
    localparam [1:0] BUSY      = 2'd1;
    localparam [1:0] WAIT_IDLE = 2'd2;

    localparam BIT_PERIOD = 16 * OVERSAMPLE_DIV;
    localparam PHASE_WIDTH = ceil_log2(BIT_PERIOD);
    localparam POWER_OF_TWO = ((BIT_PERIOD & (BIT_PERIOD - 1)) == 0);

    localparam [PHASE_WIDTH-1:0] PHASE_ZERO  = {PHASE_WIDTH{1'b0}};
    localparam [PHASE_WIDTH-1:0] PHASE_ONE   = 1'b1;
    localparam [PHASE_WIDTH-1:0] FIRST_VOTE  = 7 * OVERSAMPLE_DIV - 1;
    localparam [PHASE_WIDTH-1:0] SECOND_VOTE = 8 * OVERSAMPLE_DIV - 1;
    localparam [PHASE_WIDTH-1:0] THIRD_VOTE  = 9 * OVERSAMPLE_DIV - 1;
    localparam [PHASE_WIDTH-1:0] BIT_END     = BIT_PERIOD - 1;

    (* ASYNC_REG = "TRUE" *) reg sync1;
    (* ASYNC_REG = "TRUE" *) reg sync2;

    reg [1:0] state;
    reg [PHASE_WIDTH-1:0] phase_count;
    reg [3:0] bit_index;
    reg       vote_first;
    reg       vote_second;
    reg [7:0] received_bits;

    reg [7:0] rx_data_reg;
    reg       rx_strobe_reg;
    reg       frame_err_reg;

    wire majority;
    wire at_bit_end;

    assign majority = (vote_first & vote_second) |
                      (vote_first & sync2) |
                      (vote_second & sync2);
    assign at_bit_end = (phase_count == BIT_END);

    assign rx_data   = rx_data_reg;
    assign rx_strobe = rx_strobe_reg;
    assign frame_err = frame_err_reg;

    always @(posedge clk) begin
        if (rst) begin
            sync1         <= 1'b1;
            sync2         <= 1'b1;
            state         <= IDLE;
            phase_count   <= PHASE_ZERO;
            bit_index     <= 4'd0;
            vote_first    <= 1'b0;
            vote_second   <= 1'b0;
            received_bits <= 8'd0;
            rx_data_reg   <= 8'd0;
            rx_strobe_reg <= 1'b0;
            frame_err_reg <= 1'b0;
        end else begin
            sync1         <= rx;
            sync2         <= sync1;
            rx_strobe_reg <= 1'b0;
            frame_err_reg <= 1'b0;

            case (state)
                IDLE: begin
                    if (!sync2) begin
                        state       <= BUSY;
                        phase_count <= PHASE_ZERO;
                        bit_index   <= 4'd0;
                    end
                end

                BUSY: begin
                    if (!POWER_OF_TWO && at_bit_end)
                        phase_count <= PHASE_ZERO;
                    else
                        phase_count <= phase_count + PHASE_ONE;

                    if (at_bit_end)
                        bit_index <= bit_index + 4'd1;

                    if (phase_count == FIRST_VOTE) begin
                        vote_first <= sync2;
                    end else if (phase_count == SECOND_VOTE) begin
                        vote_second <= sync2;
                    end else if (phase_count == THIRD_VOTE) begin
                        case (bit_index)
                            4'd0: begin
                                if (majority)
                                    state <= IDLE;
                            end

                            4'd9: begin
                                if (majority) begin
                                    state         <= IDLE;
                                    rx_data_reg   <= received_bits;
                                    rx_strobe_reg <= 1'b1;
                                end else begin
                                    state         <= WAIT_IDLE;
                                    frame_err_reg <= 1'b1;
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
    localparam [ADDR_BITS:0] CAPACITY = {1'b1, {ADDR_BITS{1'b0}}};

    reg [7:0] storage [0:DEPTH-1];
    reg [7:0] head_data;
    reg [ADDR_BITS-1:0] read_ptr;
    reg [ADDR_BITS-1:0] write_ptr;
    reg [ADDR_BITS:0] count;
    reg out_valid_reg;
    reg overflow_reg;

    wire [ADDR_BITS-1:0] next_read_ptr;
    wire [ADDR_BITS:0] count_toggle;
    wire one_entry;
    wire pop;
    wire push;
    genvar bit_number;

    assign next_read_ptr = read_ptr + 1'b1;
    assign one_entry = (count == 1'b1);

    assign out_valid = out_valid_reg;
    assign out_data  = head_data;
    assign overflow  = overflow_reg;

    assign pop  = out_ready && out_valid;
    assign push = wr_en && ((count < CAPACITY) || pop);

    // The lower bits determine carry or borrow from the pre-edge count.
    assign count_toggle[0] = 1'b1;
    generate
        for (bit_number = 1; bit_number <= ADDR_BITS; bit_number = bit_number + 1) begin : gen_count_toggle
            assign count_toggle[bit_number] = push
                ? (&count[bit_number-1:0])
                : (~|count[bit_number-1:0]);
        end
    endgenerate

    always @(posedge clk) begin
        if (rst) begin
            read_ptr      <= {ADDR_BITS{1'b0}};
            write_ptr     <= {ADDR_BITS{1'b0}};
            count         <= {(ADDR_BITS+1){1'b0}};
            out_valid_reg <= 1'b0;
            overflow_reg  <= 1'b0;
            head_data     <= 8'h00;
        end else begin
            overflow_reg <= wr_en && !push;

            if (pop)
                read_ptr <= next_read_ptr;

            if (push) begin
                storage[write_ptr] <= wr_data;
                write_ptr <= write_ptr + 1'b1;
            end

            // For depths 2, 4, 8 and 16, push-only stops at capacity,
            // pop-only stops at zero, and simultaneous transfers hold count.
            if (push ^ pop)
                count <= count ^ count_toggle;

            if (push)
                out_valid_reg <= 1'b1;
            else if (pop && one_entry)
                out_valid_reg <= 1'b0;

            if (pop && one_entry && !push)
                head_data <= 8'h00;
            else if (push && (!out_valid || (pop && one_entry)))
                head_data <= wr_data;
            else if (pop)
                head_data <= storage[next_read_ptr];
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
            if (ferr_in && (ferr_count_reg != 4'd15))
                ferr_count_reg <= ferr_count_reg + 4'd1;

            if (ovf_in && (ovf_count_reg != 4'd15))
                ovf_count_reg <= ovf_count_reg + 4'd1;
        end
    end

endmodule

// Candidate RTL. Integration and routed promotion checks are pending.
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

    wire       w_uart_rx_core_rx_strobe;
    wire [7:0] w_uart_rx_core_rx_data;
    wire       w_uart_rx_core_frame_err;
    wire       w_rx_fifo_overflow;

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