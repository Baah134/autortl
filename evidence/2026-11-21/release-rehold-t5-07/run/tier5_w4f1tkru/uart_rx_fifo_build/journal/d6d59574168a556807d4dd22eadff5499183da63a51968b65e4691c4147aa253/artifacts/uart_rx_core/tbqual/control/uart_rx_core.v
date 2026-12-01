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

    // During BUSY, phase_count measures the offset before the current edge.
    localparam [9:0] FIRST_VOTE  = 7  * OVERSAMPLE_DIV - 1;
    localparam [9:0] SECOND_VOTE = 8  * OVERSAMPLE_DIV - 1;
    localparam [9:0] THIRD_VOTE  = 9  * OVERSAMPLE_DIV - 1;
    localparam [9:0] BIT_END     = 16 * OVERSAMPLE_DIV - 1;

    (* ASYNC_REG = "TRUE" *) reg sync1;
    (* ASYNC_REG = "TRUE" *) reg sync2;

    reg [1:0] state;
    reg [9:0] phase_count;
    reg [3:0] bit_index;
    reg       vote_first;
    reg       vote_second;
    reg [7:0] received_bits;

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
            sync1          <= 1'b1;
            sync2          <= 1'b1;
            state          <= IDLE;
            phase_count    <= 10'd0;
            bit_index      <= 4'd0;
            vote_first     <= 1'b0;
            vote_second    <= 1'b0;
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
                        state       <= BUSY;
                        phase_count <= 10'd0;
                        bit_index   <= 4'd0;
                    end
                end

                BUSY: begin
                    if (phase_count == BIT_END) begin
                        phase_count <= 10'd0;
                        bit_index   <= bit_index + 4'd1;
                    end else begin
                        phase_count <= phase_count + 10'd1;
                    end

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