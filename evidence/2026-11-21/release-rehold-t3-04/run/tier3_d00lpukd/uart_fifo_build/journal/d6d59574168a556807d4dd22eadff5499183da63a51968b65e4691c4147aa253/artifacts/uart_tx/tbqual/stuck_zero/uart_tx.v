`timescale 1ns/1ps
// @latency 1
module uart_tx (clk, rst, tx_data, tx_valid, tx_ready, tx);
parameter CLKS_PER_BIT = 16;
input wire clk;
input wire rst;
input wire [7:0] tx_data;
input wire tx_valid;
output wire tx_ready;
output wire tx;
assign tx_ready = 0;
assign tx = 0;
endmodule
