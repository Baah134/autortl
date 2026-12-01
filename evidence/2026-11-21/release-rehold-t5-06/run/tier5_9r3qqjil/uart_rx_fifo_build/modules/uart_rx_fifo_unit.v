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

    localparam integer PHASE_WIDTH = $clog2(16 * OVERSAMPLE_DIV);
    // The stored phase is the frame phase immediately before the current edge.
    localparam [PHASE_WIDTH-1:0] FIRST_SAMPLE  = 7 * OVERSAMPLE_DIV - 1;
    localparam [PHASE_WIDTH-1:0] SECOND_SAMPLE = 8 * OVERSAMPLE_DIV - 1;
    localparam [PHASE_WIDTH-1:0] THIRD_SAMPLE  = 9 * OVERSAMPLE_DIV - 1;
    localparam [PHASE_WIDTH-1:0] LAST_PHASE    = 16 * OVERSAMPLE_DIV - 1;

    (* ASYNC_REG = "TRUE" *) reg sync1;
    (* ASYNC_REG = "TRUE" *) reg sync2;

    reg [1:0] state;
    reg [PHASE_WIDTH-1:0] phase;
    reg [3:0] bit_index;
    reg first_vote;
    reg second_vote;
    reg [7:0] received_bits;
    reg [7:0] rx_data_reg;
    reg rx_strobe_reg;
    reg frame_err_reg;

    wire majority_vote;
    assign majority_vote = (first_vote & second_vote) |
                           ((first_vote | second_vote) & sync2);

    assign rx_data   = rx_data_reg;
    assign rx_strobe = rx_strobe_reg;
    assign frame_err = frame_err_reg;

    always @(posedge clk) begin
        if (rst) begin
            sync1         <= 1'b1;
            sync2         <= 1'b1;
            state         <= IDLE;
            phase         <= {PHASE_WIDTH{1'b0}};
            bit_index     <= 4'd0;
            first_vote    <= 1'b0;
            second_vote   <= 1'b0;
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
                        state     <= BUSY;
                        phase     <= {PHASE_WIDTH{1'b0}};
                        bit_index <= 4'd0;
                    end
                end

                BUSY: begin
                    if (phase == LAST_PHASE) begin
                        phase     <= {PHASE_WIDTH{1'b0}};
                        bit_index <= bit_index + 4'd1;
                    end else begin
                        phase <= phase + 1'b1;
                    end

                    case (phase)
                        FIRST_SAMPLE:  first_vote  <= sync2;
                        SECOND_SAMPLE: second_vote <= sync2;
                        THIRD_SAMPLE: begin
                            case (bit_index)
                                4'd0: begin
                                    if (majority_vote)
                                        state <= IDLE;
                                end

                                4'd9: begin
                                    if (majority_vote) begin
                                        state         <= IDLE;
                                        rx_data_reg   <= received_bits;
                                        rx_strobe_reg <= 1'b1;
                                    end else begin
                                        state         <= WAIT_IDLE;
                                        frame_err_reg <= 1'b1;
                                    end
                                end

                                default: begin
                                    // Eight LSB-first decisions fill the byte.
                                    received_bits <= {majority_vote, received_bits[7:1]};
                                end
                            endcase
                        end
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
    localparam [ADDR_BITS-1:0] PTR_ONE = 1'b1;
    localparam [ADDR_BITS:0] COUNT_ONE = 1'b1;

    reg [7:0] storage [0:DEPTH-1];
    reg [ADDR_BITS-1:0] read_ptr;
    reg [ADDR_BITS-1:0] write_ptr;
    reg [ADDR_BITS:0] count;
    reg overflow_reg;

    wire pop;
    wire push;

    assign out_valid = (count != 0);
    assign out_data = out_valid ? storage[read_ptr] : 8'b0;
    assign overflow = overflow_reg;

    assign pop = out_ready && out_valid;
    assign push = wr_en && ((count < DEPTH) || pop);

    always @(posedge clk) begin
        if (rst) begin
            read_ptr     <= 0;
            write_ptr    <= 0;
            count        <= 0;
            overflow_reg <= 1'b0;
        end else begin
            overflow_reg <= wr_en && !push;

            if (pop)
                read_ptr <= read_ptr + PTR_ONE;

            if (push) begin
                storage[write_ptr] <= wr_data;
                write_ptr <= write_ptr + PTR_ONE;
            end

            case ({push, pop})
                2'b10: count <= count + COUNT_ONE;
                2'b01: count <= count - COUNT_ONE;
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
            if (ferr_in && (ferr_count_reg < 4'd15))
                ferr_count_reg <= ferr_count_reg + 4'd1;

            if (ovf_in && (ovf_count_reg < 4'd15))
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
