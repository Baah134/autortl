`timescale 1ns/1ps
// @latency 1
module uart_tx #(
    parameter CLKS_PER_BIT = 16
) (
    input  wire       clk,
    input  wire       rst,
    input  wire [7:0] tx_data,
    input  wire       tx_valid,
    output wire       tx_ready,
    output wire       tx
);

    localparam TIMER_WIDTH = $clog2(CLKS_PER_BIT);
    localparam [TIMER_WIDTH-1:0] LAST_CYCLE = CLKS_PER_BIT - 1;
    localparam [TIMER_WIDTH-1:0] NEXT_TO_LAST_CYCLE = CLKS_PER_BIT - 2;

    reg [TIMER_WIDTH-1:0] elapsed;
    reg [3:0] frame_position;
    reg [7:0] shift_data;
    reg ready_reg;
    reg tx_reg;

    assign tx_ready = ready_reg;
    assign tx = tx_reg;

    always @(posedge clk) begin
        if (rst) begin
            elapsed        <= {TIMER_WIDTH{1'b0}};
            frame_position <= 4'd0;
            shift_data     <= 8'd0;
            ready_reg      <= 1'b1;
            tx_reg         <= 1'b1;
        end else if (ready_reg) begin
            // Ready covers both idle and the final cycle of the stop bit.
            elapsed        <= {TIMER_WIDTH{1'b0}};
            frame_position <= 4'd0;
            ready_reg      <= !tx_valid;
            tx_reg         <= !tx_valid;
            if (tx_valid)
                shift_data <= tx_data;
        end else if (elapsed != LAST_CYCLE) begin
            elapsed        <= {TIMER_WIDTH{1'b0}};
            frame_position <= frame_position + 4'd1;
            if (frame_position == 4'd8) begin
                tx_reg <= 1'b1;
            end else begin
                tx_reg     <= shift_data[0];
                shift_data <= {1'b0, shift_data[7:1]};
            end
        end else begin
            elapsed <= elapsed + 1'b1;
            if (frame_position == 4'd9 && elapsed == NEXT_TO_LAST_CYCLE)
                ready_reg <= 1'b1;
        end
    end

endmodule