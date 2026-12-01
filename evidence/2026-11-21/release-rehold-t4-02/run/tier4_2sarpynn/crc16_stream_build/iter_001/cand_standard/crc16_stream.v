`timescale 1ns/1ps
// @latency 1
module crc16_stream_core (
    input  wire        clk,
    input  wire        rst,
    input  wire [7:0]  in_data,
    input  wire        in_last,
    input  wire        in_valid,
    output wire        in_ready,
    output wire [15:0] out_crc,
    output wire        out_last,
    output wire        out_valid,
    input  wire        out_ready
);

    reg [15:0] slot_crc;
    reg        slot_last;
    reg        slot_valid;
    wire [15:0] next_crc;

    function [15:0] update_crc;
        input [15:0] state;
        input [7:0]  data;
        input        restart;
        reg   [7:0]  feedback;
        reg   [7:0]  low_state;
        begin
            // For polynomial 0x1021, fold the upper nibble into the
            // lower nibble before applying the three XOR terms.
            feedback[7:4] = data[7:4] ^
                            (state[15:12] | {4{restart}});
            // The two seed nibbles cancel in the lower feedback nibble.
            feedback[3:0] = data[3:0] ^ data[7:4] ^
                            ((state[11:8] ^ state[15:12]) & {4{!restart}});
            low_state = state[7:0] | {8{restart}};

            update_crc = {low_state, 8'h00} ^
                         {feedback[3:0], 12'h000} ^
                         {3'b000, feedback, 5'b00000} ^
                         {8'h00, feedback};
        end
    endfunction

    assign next_crc = update_crc(slot_crc, in_data, slot_last);
    assign in_ready = !slot_valid || out_ready;
    assign out_crc = slot_crc;
    assign out_last = slot_last;
    assign out_valid = slot_valid;

    always @(posedge clk) begin
        if (rst) begin
            slot_crc   <= 16'h0000;
            slot_last  <= 1'b1;
            slot_valid <= 1'b0;
        end else if (in_valid && in_ready) begin
            slot_crc   <= next_crc;
            slot_last  <= in_last;
            slot_valid <= 1'b1;
        end else if (slot_valid && out_ready) begin
            slot_valid <= 1'b0;
        end
    end

endmodule

// @latency 1
module crc16_stream (
    input  wire        clk,
    input  wire        rst,
    input  wire [7:0]  in_data,
    input  wire        in_last,
    input  wire        in_valid,
    output wire        in_ready,
    output wire [15:0] out_crc,
    output wire        out_last,
    output wire        out_valid,
    input  wire        out_ready
);

    crc16_stream_core u_crc16_stream_core (
        .clk(clk),
        .rst(rst),
        .in_data(in_data),
        .in_last(in_last),
        .in_valid(in_valid),
        .in_ready(in_ready),
        .out_crc(out_crc),
        .out_last(out_last),
        .out_valid(out_valid),
        .out_ready(out_ready)
    );

endmodule