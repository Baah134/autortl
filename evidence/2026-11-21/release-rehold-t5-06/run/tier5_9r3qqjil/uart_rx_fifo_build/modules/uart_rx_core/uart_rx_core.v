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