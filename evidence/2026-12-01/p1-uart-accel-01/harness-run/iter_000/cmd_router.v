`timescale 1ns/1ps
// @latency 1
module cmd_router_core (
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

    localparam [3:0] READ_OP        = 4'd0,
                     READ_A         = 4'd1,
                     READ_B         = 4'd2,
                     SEND_CRC       = 4'd3,
                     WAIT_CRC       = 4'd4,
                     SEND_FIR       = 4'd5,
                     WAIT_FIR       = 4'd6,
                     SEND_REPLY     = 4'd7;

    reg [3:0] state;
    reg [7:0] opcode;
    reg [7:0] operand_a;
    reg [7:0] operand_b;
    reg [31:0] reply_bytes;
    reg [1:0] reply_bytes_after_current;

    assign cmd_ready = (state == READ_OP) ||
                       (state == READ_A) ||
                       (state == READ_B);

    assign rsp_data  = reply_bytes[7:0];
    assign rsp_valid = (state == SEND_REPLY);

    assign crc_data         = operand_a;
    assign crc_last         = (operand_b != 8'h00);
    assign crc_valid        = (state == SEND_CRC);
    assign crc_result_ready = (state == WAIT_CRC);

    assign fir_sample       = {operand_b, operand_a};
    assign fir_valid        = (state == SEND_FIR);
    assign fir_result_ready = (state == WAIT_FIR);

    always @(posedge clk) begin
        if (rst) begin
            state                     <= READ_OP;
            opcode                    <= 8'h00;
            operand_a                 <= 8'h00;
            operand_b                 <= 8'h00;
            reply_bytes               <= 32'h00000000;
            reply_bytes_after_current <= 2'd0;
        end else begin
            case (state)
                READ_OP: begin
                    if (cmd_valid) begin
                        opcode <= cmd_data;
                        state  <= READ_A;
                    end
                end

                READ_A: begin
                    if (cmd_valid) begin
                        operand_a <= cmd_data;
                        state     <= READ_B;
                    end
                end

                READ_B: begin
                    if (cmd_valid) begin
                        operand_b <= cmd_data;
                        case (opcode)
                            8'h01: state <= SEND_CRC;
                            8'h02: state <= SEND_FIR;
                            default: begin
                                reply_bytes               <= {16'h0000, opcode, 8'hEE};
                                reply_bytes_after_current <= 2'd1;
                                state                     <= SEND_REPLY;
                            end
                        endcase
                    end
                end

                SEND_CRC: begin
                    if (crc_ready)
                        state <= WAIT_CRC;
                end

                WAIT_CRC: begin
                    if (crc_result_valid) begin
                        reply_bytes               <= {7'b0000000, crc_result_last,
                                                       crc_result, 8'h01};
                        reply_bytes_after_current <= 2'd3;
                        state                     <= SEND_REPLY;
                    end
                end

                SEND_FIR: begin
                    if (fir_ready)
                        state <= WAIT_FIR;
                end

                WAIT_FIR: begin
                    if (fir_result_valid) begin
                        reply_bytes               <= {8'h00, fir_result, 8'h02};
                        reply_bytes_after_current <= 2'd2;
                        state                     <= SEND_REPLY;
                    end
                end

                SEND_REPLY: begin
                    if (rsp_ready) begin
                        if (reply_bytes_after_current == 2'd0) begin
                            state <= READ_OP;
                        end else begin
                            reply_bytes               <= {8'h00, reply_bytes[31:8]};
                            reply_bytes_after_current <= reply_bytes_after_current - 2'd1;
                        end
                    end
                end

                default: state <= READ_OP;
            endcase
        end
    end

endmodule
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
