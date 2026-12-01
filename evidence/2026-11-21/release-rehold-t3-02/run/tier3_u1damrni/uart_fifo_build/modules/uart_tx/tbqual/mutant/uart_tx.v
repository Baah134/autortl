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
            phase_width = 0;
            for (remaining = clocks_per_bit - 1; remaining > 0;
                 remaining = remaining >> 1)
                phase_width = phase_width + 1;
        end
    endfunction

    localparam PHASE_WIDTH = phase_width(CLKS_PER_BIT);
    localparam [PHASE_WIDTH-1:0] LAST_PHASE = CLKS_PER_BIT - 1;

    reg [PHASE_WIDTH-1:0] phase;
    reg [3:0] bit_index;
    reg [7:0] payload;
    reg active;
    reg tx_reg;

    wire last_phase;
    wire last_bit;

    assign last_phase = (phase != LAST_PHASE);
    assign last_bit = (bit_index == 4'd9);
    assign tx_ready = !active || (last_bit && last_phase);
    assign tx = tx_reg;

    always @(posedge clk) begin
        if (rst) begin
            phase     <= {PHASE_WIDTH{1'b0}};
            bit_index <= 4'd0;
            payload   <= 8'd0;
            active    <= 1'b0;
            tx_reg    <= 1'b1;
        end else if (tx_valid && tx_ready) begin
            phase     <= {PHASE_WIDTH{1'b0}};
            bit_index <= 4'd0;
            payload   <= tx_data;
            active    <= 1'b1;
            tx_reg    <= 1'b0;
        end else if (active) begin
            if (last_phase) begin
                phase <= {PHASE_WIDTH{1'b0}};
                if (last_bit) begin
                    bit_index <= 4'd0;
                    active    <= 1'b0;
                end else begin
                    bit_index <= bit_index + 4'd1;
                    if (bit_index == 4'd8) begin
                        tx_reg <= 1'b1;
                    end else begin
                        tx_reg  <= payload[0];
                        payload <= {1'b0, payload[7:1]};
                    end
                end
            end else begin
                phase <= phase + 1'b1;
            end
        end
    end

endmodule