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

    function integer phase_width;
        input integer clocks_per_bit;
        integer remaining;
        begin
            remaining = clocks_per_bit - 1;
            phase_width = 0;
            while (remaining > 0) begin
                remaining = remaining >> 1;
                phase_width = phase_width + 1;
            end
        end
    endfunction

    localparam integer PHASE_WIDTH = phase_width(CLKS_PER_BIT);
    localparam [PHASE_WIDTH-1:0] LAST_PHASE = CLKS_PER_BIT - 1;
    localparam [PHASE_WIDTH-1:0] NEXT_TO_LAST_PHASE = CLKS_PER_BIT - 2;

    reg [PHASE_WIDTH-1:0] phase;
    reg [3:0] frame_bit;
    reg [7:0] data_shift;
    reg ready_reg;
    reg tx_reg;

    assign tx_ready = ready_reg;
    assign tx = tx_reg;

    always @(posedge clk) begin
        if (rst) begin
            phase      <= {PHASE_WIDTH{1'b0}};
            frame_bit  <= 4'd0;
            data_shift <= 8'd0;
            ready_reg  <= 1'b1;
            tx_reg     <= 1'b1;
        end else if (ready_reg) begin
            phase     <= {PHASE_WIDTH{1'b0}};
            frame_bit <= 4'd0;
            if (tx_valid) begin
                data_shift <= tx_data;
                ready_reg  <= 1'b0;
                tx_reg     <= 1'b0;
            end else begin
                tx_reg <= 1'b1;
            end
        end else if (phase == LAST_PHASE) begin
            phase     <= {PHASE_WIDTH{1'b0}};
            frame_bit <= frame_bit + 4'd1;
            if (frame_bit < 4'd8) begin
                tx_reg     <= data_shift[0];
                data_shift <= {1'b0, data_shift[7:1]};
            end else begin
                tx_reg <= 1'b1;
            end
        end else begin
            phase <= phase + 1'b1;
            if (frame_bit == 4'd9 && phase == NEXT_TO_LAST_PHASE)
                ready_reg <= 1'b1;
        end
    end
endmodule