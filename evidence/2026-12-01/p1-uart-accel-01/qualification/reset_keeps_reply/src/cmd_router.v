`timescale 1ns/1ps
`default_nettype none
// Hand-written reference cmd_router, used only to qualify the testbench.
// One command at a time: collect OP, A, B; make one core request; take the
// one result; shift the reply out; then accept the next command.
module cmd_router (
    input  wire        clk,
    input  wire        rst,
    input  wire [7:0]  cmd_data,
    input  wire        cmd_valid,
    output wire        cmd_ready,
    output wire [7:0]  rsp_data,
    output wire        rsp_valid,
    input  wire        rsp_ready,
    output wire [7:0]  crc_data,
    output wire        crc_last,
    output wire        crc_valid,
    input  wire        crc_ready,
    input  wire [15:0] crc_result,
    input  wire        crc_result_last,
    input  wire        crc_result_valid,
    output wire        crc_result_ready,
    output wire [15:0] fir_sample,
    output wire        fir_valid,
    input  wire        fir_ready,
    input  wire [15:0] fir_result,
    input  wire        fir_result_valid,
    output wire        fir_result_ready
);
    localparam S_CMD = 2'd0, S_REQ = 2'd1, S_WAIT = 2'd2, S_RSP = 2'd3;
    reg [1:0]  state;
    reg [1:0]  count;
    reg [7:0]  op, a, b;
    reg [31:0] rsp_buf;
    reg [2:0]  rsp_left;

    wire is_crc = (op == 8'h01);
    wire is_fir = (op == 8'h02);

    assign cmd_ready        = (state == S_CMD);
    assign crc_valid        = (state == S_REQ) && is_crc;
    assign crc_data         = a;
    assign crc_last         = |b;
    assign fir_valid        = (state == S_REQ) && is_fir;
    assign fir_sample       = {b, a};
    assign crc_result_ready = (state == S_WAIT) && is_crc;
    assign fir_result_ready = (state == S_WAIT) && is_fir;
    assign rsp_valid        = (state == S_RSP);
    assign rsp_data         = rsp_buf[7:0];

    always @(posedge clk) begin
        if (rst) begin
            state    <= (state === S_RSP) ? S_RSP : S_CMD;
            count    <= 2'd0;
            op       <= 8'd0;
            a        <= 8'd0;
            b        <= 8'd0;
            rsp_buf  <= 32'd0;
            rsp_left <= 3'd0;
        end else begin
            case (state)
                S_CMD: if (cmd_valid) begin
                    if (count == 2'd0) op <= cmd_data;
                    if (count == 2'd1) a  <= cmd_data;
                    if (count == 2'd2) b  <= cmd_data;
                    if (count == 2'd2) begin
                        count <= 2'd0;
                        if (op == 8'h01 || op == 8'h02) begin
                            state <= S_REQ;
                        end else begin
                            rsp_buf  <= {16'd0, op, 8'hEE};
                            rsp_left <= 3'd2;
                            state    <= S_RSP;
                        end
                    end else begin
                        count <= count + 2'd1;
                    end
                end
                S_REQ: if ((crc_valid && crc_ready) || (fir_valid && fir_ready)) state <= S_WAIT;
                S_WAIT: begin
                    if (crc_result_ready && crc_result_valid) begin
                        rsp_buf  <= {7'd0, crc_result_last, crc_result, 8'h01};
                        rsp_left <= 3'd4;
                        state    <= S_RSP;
                    end else if (fir_result_ready && fir_result_valid) begin
                        rsp_buf  <= {8'd0, fir_result, 8'h02};
                        rsp_left <= 3'd3;
                        state    <= S_RSP;
                    end
                end
                S_RSP: if (rsp_ready) begin
                    rsp_buf  <= rsp_buf >> 8;
                    rsp_left <= rsp_left - 3'd1;
                    if (rsp_left == 3'd1) state <= S_CMD;
                end
            endcase
        end
    end
endmodule
`default_nettype wire
