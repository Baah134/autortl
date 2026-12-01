`timescale 1ns / 1ps
`default_nettype none
// Basys 3 top for the UART command accelerator. HAND-WRITTEN BOARD GLUE.
//
// The compute and protocol blocks are harness-built and unedited:
//   cmd_router    - built by AutoRTL from spec/design_spec.json (P1)
//   crc16_stream  - harness winner, evidence/2026-10-30/explore-tier4-02
//   fir16_sym     - harness winner, evidence/2026-11-02/fir16-ooc-02
// The glue here is only wiring: UART receiver -> byte FIFO -> router;
// router replies -> UART transmitter. The UART and FIFO come from
// ../../uart_echo and ../../harness_winners.
//
// Protocol (host side): each command is 3 bytes OP, A, B.
//   01 A B -> 01 crc_lo crc_hi last   CRC-16/CCITT-FALSE of the frame so far,
//                                     data byte A, B != 0 ends the frame
//   02 A B -> 02 y_lo y_hi            16-tap FIR output for sample {B, A}
//   other  -> EE OP
// A UART break restarts everything (router, CRC frame, FIR history).
// The host keeps at most 2^FIFO_LOG2 / 3 commands outstanding.
//
//   led[7:0]      count of replies completed (low byte)
//   led_break     latches when a break (restart) was received
//   led_overflow  latches if the command FIFO ever overflowed
module uart_accel_top #(
    parameter CLKS_PER_BIT = 868,          // 100 MHz / 115200 baud
    parameter FIFO_LOG2    = 6
) (
    input  wire       clk,
    input  wire       btnC,
    input  wire       RsRx,
    output wire       RsTx,
    output wire [7:0] led,
    output wire       led_break,
    output wire       led_overflow
);
    (* ASYNC_REG = "TRUE" *) reg btn_meta = 1'b1, btn_rst = 1'b1;
    always @(posedge clk) begin
        btn_meta <= btnC;
        btn_rst  <= btn_meta;
    end

    wire [7:0] rx_data;
    wire       rx_valid, rx_break;
    uart_rx #(.CLKS_PER_BIT(CLKS_PER_BIT)) u_rx (
        .clk(clk), .rst(btn_rst), .rx(RsRx),
        .data(rx_data), .valid(rx_valid), .frame_err(rx_break)
    );

    // A break restarts the datapath; the UART itself keeps running.
    reg soft_rst = 1'b1;
    always @(posedge clk) soft_rst <= btn_rst | rx_break;
    wire rst = btn_rst | soft_rst;

    // Command bytes wait here while the router is busy with a reply.
    wire [7:0] q_data;
    wire       q_empty, q_full, cmd_ready;
    shell_fifo #(.WIDTH(8), .DEPTH_LOG2(FIFO_LOG2)) u_cmd_fifo (
        .clk(clk), .rst(rst),
        .wr_en(rx_valid), .din(rx_data),
        .rd_en(!q_empty && cmd_ready), .dout(q_data),
        .empty(q_empty), .full(q_full)
    );

    wire [7:0]  rsp_data;
    wire        rsp_valid, rsp_ready;
    wire [7:0]  crc_data;
    wire        crc_last, crc_valid, crc_ready;
    wire [15:0] crc_result;
    wire        crc_result_last, crc_result_valid, crc_result_ready;
    wire [15:0] fir_sample, fir_result;
    wire        fir_valid, fir_ready, fir_result_valid, fir_result_ready;

    (* keep_hierarchy = "yes" *)
    cmd_router u_router (
        .clk(clk), .rst(rst),
        .cmd_data(q_data), .cmd_valid(!q_empty), .cmd_ready(cmd_ready),
        .rsp_data(rsp_data), .rsp_valid(rsp_valid), .rsp_ready(rsp_ready),
        .crc_data(crc_data), .crc_last(crc_last), .crc_valid(crc_valid), .crc_ready(crc_ready),
        .crc_result(crc_result), .crc_result_last(crc_result_last),
        .crc_result_valid(crc_result_valid), .crc_result_ready(crc_result_ready),
        .fir_sample(fir_sample), .fir_valid(fir_valid), .fir_ready(fir_ready),
        .fir_result(fir_result), .fir_result_valid(fir_result_valid), .fir_result_ready(fir_result_ready)
    );

    (* keep_hierarchy = "yes" *)
    crc16_stream u_crc (
        .clk(clk), .rst(rst),
        .in_data(crc_data), .in_last(crc_last), .in_valid(crc_valid), .in_ready(crc_ready),
        .out_crc(crc_result), .out_last(crc_result_last),
        .out_valid(crc_result_valid), .out_ready(crc_result_ready)
    );

    (* keep_hierarchy = "yes" *)
    fir16_sym u_fir (
        .clk(clk), .rst(rst),
        .in_sample(fir_sample), .in_valid(fir_valid), .in_ready(fir_ready),
        .out_sample(fir_result), .out_valid(fir_result_valid), .out_ready(fir_result_ready)
    );

    // uart_tx takes a one-cycle start while not busy; busy rises next cycle.
    wire tx_busy;
    assign rsp_ready = !tx_busy;
    uart_tx #(.CLKS_PER_BIT(CLKS_PER_BIT)) u_tx (
        .clk(clk), .rst(btn_rst),
        .start(rsp_valid && rsp_ready), .data(rsp_data),
        .tx(RsTx), .busy(tx_busy)
    );

    reg [7:0] bytes_sent;
    reg       break_seen, overflow;
    always @(posedge clk) begin
        if (btn_rst) begin
            bytes_sent <= 8'd0;
            break_seen <= 1'b0;
            overflow   <= 1'b0;
        end else begin
            if (rsp_valid && rsp_ready) bytes_sent <= bytes_sent + 8'd1;
            if (rx_break)               break_seen <= 1'b1;
            if (rx_valid && q_full)     overflow   <= 1'b1;
        end
    end
    assign led          = bytes_sent;
    assign led_break    = break_seen;
    assign led_overflow = overflow;
endmodule
`default_nettype wire
