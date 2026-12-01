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