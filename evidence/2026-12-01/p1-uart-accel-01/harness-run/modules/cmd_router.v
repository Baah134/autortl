`timescale 1ns/1ps
// @latency 1
// Inherited minimum accepted-transfer age from transparent typed child wiring; not measured timing.
module cmd_router (
    input wire clk,
    input wire rst,
    input wire [7:0] cmd_data,
    input wire cmd_valid,
    output wire cmd_ready,
    output wire [7:0] rsp_data,
    output wire rsp_valid,
    input wire rsp_ready,
    output wire [7:0] crc_data,
    output wire crc_last,
    output wire crc_valid,
    input wire crc_ready,
    input wire [15:0] crc_result,
    input wire crc_result_last,
    input wire crc_result_valid,
    output wire crc_result_ready,
    output wire [15:0] fir_sample,
    output wire fir_valid,
    input wire fir_ready,
    input wire [15:0] fir_result,
    input wire fir_result_valid,
    output wire fir_result_ready
);
    cmd_router_core u_cmd_router_core (
        .clk(clk),
        .rst(rst),
        .cmd_data(cmd_data),
        .cmd_valid(cmd_valid),
        .cmd_ready(cmd_ready),
        .rsp_data(rsp_data),
        .rsp_valid(rsp_valid),
        .rsp_ready(rsp_ready),
        .crc_data(crc_data),
        .crc_last(crc_last),
        .crc_valid(crc_valid),
        .crc_ready(crc_ready),
        .crc_result(crc_result),
        .crc_result_last(crc_result_last),
        .crc_result_valid(crc_result_valid),
        .crc_result_ready(crc_result_ready),
        .fir_sample(fir_sample),
        .fir_valid(fir_valid),
        .fir_ready(fir_ready),
        .fir_result(fir_result),
        .fir_result_valid(fir_result_valid),
        .fir_result_ready(fir_result_ready)
    );
endmodule
