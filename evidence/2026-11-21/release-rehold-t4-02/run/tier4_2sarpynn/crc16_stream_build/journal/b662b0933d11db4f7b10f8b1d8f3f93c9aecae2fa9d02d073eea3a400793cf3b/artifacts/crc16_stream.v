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

    localparam [15:0] CRC_POLY = 16'h1021;

    reg [15:0] slot_crc;
    reg        slot_last;
    reg        slot_valid;

    wire [7:0] mixed_upper;
    wire [7:0] selected_lower;
    wire [15:0] next_crc;

    function [15:0] advance_crc;
        input [15:0] mixed_state;
        reg [15:0] crc;
        integer bit_index;
        begin
            crc = mixed_state;
            for (bit_index = 0; bit_index < 8; bit_index = bit_index + 1)
                crc = {crc[14:0], 1'b0} ^ ({16{crc[15]}} & CRC_POLY);
            advance_crc = crc;
        end
    endfunction

    // Each adjacent pair shares five inputs for dual-output LUT inference.
    genvar pair_index;
    generate
        for (pair_index = 0; pair_index < 4; pair_index = pair_index + 1) begin : mix_pair
            localparam LOW_BIT = 2 * pair_index;
            assign mixed_upper[LOW_BIT +: 2] =
                in_data[LOW_BIT +: 2] ^
                (slot_crc[(8 + LOW_BIT) +: 2] | {2{slot_last}});
        end
    endgenerate

    assign selected_lower = slot_crc[7:0] | {8{slot_last}};
    assign next_crc = advance_crc({mixed_upper, selected_lower});

    assign in_ready  = !slot_valid || out_ready;
    assign out_crc   = slot_crc;
    assign out_last  = slot_last;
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