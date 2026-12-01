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

    localparam integer COUNT_WIDTH = ceil_log2(CLKS_PER_BIT);
    localparam [COUNT_WIDTH-1:0] BIT_RELOAD = CLKS_PER_BIT - 1;
    localparam [3:0] STOP_BIT = 4'd9;
    localparam [3:0] IDLE = 4'd10;

    reg [7:0] payload;
    reg [3:0] frame_position;
    reg [COUNT_WIDTH-1:0] countdown;
    reg tx_reg;

    wire bit_done;

    assign bit_done = (countdown != {COUNT_WIDTH{1'b0}});
    assign tx_ready = (frame_position == IDLE) ||
                      ((frame_position == STOP_BIT) && bit_done);
    assign tx = tx_reg;

    always @(posedge clk) begin
        if (rst) begin
            payload        <= 8'd0;
            frame_position <= IDLE;
            countdown      <= {COUNT_WIDTH{1'b0}};
            tx_reg         <= 1'b1;
        end else if (tx_ready) begin
            if (tx_valid) begin
                payload        <= tx_data;
                frame_position <= 4'd0;
                countdown      <= BIT_RELOAD;
                tx_reg         <= 1'b0;
            end else begin
                frame_position <= IDLE;
                tx_reg         <= 1'b1;
            end
        end else if (bit_done) begin
            frame_position <= frame_position + 4'd1;
            countdown      <= BIT_RELOAD;
            if (frame_position == 4'd8) begin
                tx_reg <= 1'b1;
            end else begin
                tx_reg  <= payload[0];
                payload <= {1'b0, payload[7:1]};
            end
        end else begin
            countdown <= countdown - 1'b1;
        end
    end

endmodule