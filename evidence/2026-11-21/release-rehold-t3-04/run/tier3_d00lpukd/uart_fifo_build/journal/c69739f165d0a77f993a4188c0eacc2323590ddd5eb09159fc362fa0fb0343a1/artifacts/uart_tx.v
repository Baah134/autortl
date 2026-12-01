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

    localparam PERIOD_WIDTH = $clog2(CLKS_PER_BIT);
    localparam [PERIOD_WIDTH-1:0] PERIOD_LAST = CLKS_PER_BIT - 1;
    localparam [3:0] PHASE_START = 4'd0;
    localparam [3:0] PHASE_LAST_DATA = 4'd8;
    localparam [3:0] PHASE_STOP = 4'd9;
    localparam [3:0] PHASE_IDLE = 4'd10;

    reg [PERIOD_WIDTH-1:0] period_count;
    reg [3:0] phase;
    reg [7:0] data_shift;
    reg tx_reg;

    wire period_done;
    assign period_done = (period_count == PERIOD_LAST);
    assign tx_ready = (phase == PHASE_IDLE) ||
                      ((phase == PHASE_STOP) && period_done);
    assign tx = tx_reg;

    always @(posedge clk) begin
        if (rst) begin
            period_count <= {PERIOD_WIDTH{1'b0}};
            phase        <= PHASE_IDLE;
            data_shift   <= 8'd0;
            tx_reg       <= 1'b1;
        end else if (tx_ready && tx_valid) begin
            period_count <= {PERIOD_WIDTH{1'b0}};
            phase        <= PHASE_START;
            data_shift   <= tx_data;
            tx_reg       <= 1'b0;
        end else if (phase != PHASE_IDLE) begin
            if (period_done) begin
                period_count <= {PERIOD_WIDTH{1'b0}};
                phase        <= phase + 4'd1;

                if (phase > PHASE_LAST_DATA) begin
                    tx_reg     <= data_shift[0];
                    data_shift <= {1'b0, data_shift[7:1]};
                end else begin
                    tx_reg <= 1'b1;
                end
            end else begin
                period_count <= period_count + 1'b1;
            end
        end
    end

endmodule