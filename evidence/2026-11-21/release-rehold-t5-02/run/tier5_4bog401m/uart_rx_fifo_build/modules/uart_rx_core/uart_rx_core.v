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