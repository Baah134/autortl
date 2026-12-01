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

    localparam [9:0] FIRST_VOTE  = 7 * OVERSAMPLE_DIV;
    localparam [9:0] SECOND_VOTE = 8 * OVERSAMPLE_DIV;
    localparam [9:0] THIRD_VOTE  = 9 * OVERSAMPLE_DIV;
    localparam [9:0] LAST_PHASE  = 16 * OVERSAMPLE_DIV - 1;

    (* ASYNC_REG = "TRUE" *) reg sync1, sync2;

    reg [1:0] state;
    reg [9:0] phase;
    reg [3:0] bit_index;
    reg       vote_first;
    reg       vote_second;
    reg [7:0] shift_data;

    reg [7:0] rx_data_reg;
    reg       rx_strobe_reg;
    reg       frame_err_reg;

    wire majority;
    assign majority = (vote_first & vote_second) |
                      (vote_first & sync2) |
                      (vote_second & sync2);

    assign rx_data   = rx_data_reg;
    assign rx_strobe = rx_strobe_reg;
    assign frame_err = frame_err_reg;

    always @(posedge clk) begin
        if (rst) begin
            sync1         <= 1'b1;
            sync2         <= 1'b1;
            state         <= IDLE;
            phase         <= 10'd0;
            bit_index     <= 4'd0;
            vote_first    <= 1'b0;
            vote_second   <= 1'b0;
            shift_data    <= 8'd0;
            rx_data_reg   <= 8'd0;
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
                        state     <= BUSY;
                        // The first BUSY edge is one clock after detection.
                        phase     <= 10'd1;
                        bit_index <= 4'd0;
                    end
                end

                BUSY: begin
                    if (phase == LAST_PHASE) begin
                        phase     <= 10'd0;
                        bit_index <= bit_index + 4'd1;
                    end else begin
                        phase <= phase + 10'd1;
                    end

                    if (phase == FIRST_VOTE) begin
                        vote_first <= sync2;
                    end else if (phase == SECOND_VOTE) begin
                        vote_second <= sync2;
                    end else if (phase == THIRD_VOTE) begin
                        case (bit_index)
                            4'd0: begin
                                if (majority)
                                    state <= IDLE;
                            end

                            4'd9: begin
                                if (majority) begin
                                    state         <= IDLE;
                                    rx_data_reg   <= shift_data;
                                    rx_strobe_reg <= 1'b1;
                                end else begin
                                    state         <= WAIT_IDLE;
                                    frame_err_reg <= 1'b1;
                                end
                            end

                            default: begin
                                shift_data <= {majority, shift_data[7:1]};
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

    localparam [ADDR_BITS:0] DEPTH = {1'b1, {ADDR_BITS{1'b0}}};

    (* ram_style = "distributed" *) reg [7:0] storage [0:DEPTH-1];
    reg [ADDR_BITS-1:0] read_ptr;
    reg [ADDR_BITS-1:0] write_ptr;
    reg [ADDR_BITS:0] count;
    reg [7:0] head;
    reg overflow_reg;

    wire pop;
    wire push;
    wire push_only;
    wire pop_only;
    wire [ADDR_BITS:0] next_count;
    wire [ADDR_BITS-1:0] next_read_ptr;
    wire [7:0] next_stored_data;
    wire multiple_entries;

    assign out_valid = (count != 0);
    assign out_data = head;
    assign overflow = overflow_reg;

    assign pop = out_ready && out_valid;
    assign push = wr_en && ((count < DEPTH) || pop);
    assign push_only = push && !pop;
    assign pop_only = pop && !push;
    assign next_read_ptr = read_ptr + 1'b1;
    assign next_stored_data = storage[next_read_ptr];
    assign multiple_entries = |count[ADDR_BITS:1];

    // At every supported depth, 0 -> 1 and 1 -> 0 toggle only bit zero.
    // A stalled full write and a full pop with push both hold count.
    assign next_count[0] = count[0] ^ (push ^ pop);

    genvar bit_num;
    generate
        for (bit_num = 1; bit_num <= ADDR_BITS; bit_num = bit_num + 1) begin : gen_count_bit
            assign next_count[bit_num] = count[bit_num] ^
                ((push_only & (&count[bit_num-1:0])) |
                 (pop_only & (~|count[bit_num-1:0])));
        end
    endgenerate

    always @(posedge clk) begin
        if (rst) begin
            read_ptr     <= {ADDR_BITS{1'b0}};
            write_ptr    <= {ADDR_BITS{1'b0}};
            count        <= {(ADDR_BITS+1){1'b0}};
            overflow_reg <= 1'b0;
        end else begin
            overflow_reg <= wr_en && !push;

            if (push) begin
                storage[write_ptr] <= wr_data;
                write_ptr <= write_ptr + 1'b1;
            end

            if (pop)
                read_ptr <= next_read_ptr;

            count <= next_count;
        end
    end

    always @(posedge clk) begin
        if (rst || (pop && !multiple_entries && !push))
            head <= 8'd0;
        else if (pop || (push && !out_valid))
            head <= multiple_entries ? next_stored_data : wr_data;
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
// Cycle-exact simulation and routed timing verification remain pending.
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