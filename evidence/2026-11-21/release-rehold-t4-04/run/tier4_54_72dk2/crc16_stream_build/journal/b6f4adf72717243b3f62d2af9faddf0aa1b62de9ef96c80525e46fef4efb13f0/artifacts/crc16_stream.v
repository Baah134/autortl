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

    reg  [15:0] slot_crc;
    reg         slot_last;
    reg         slot_valid;

    wire [7:0]  mix;
    wire [3:0]  folded_mix;
    wire [15:0] next_crc;

    assign in_ready  = !slot_valid || out_ready;
    assign out_crc   = slot_crc;
    assign out_last  = slot_last;
    assign out_valid = slot_valid;

    // A completed frame selects the all-ones seed for the next byte.
    assign mix = in_data ^ (slot_crc[15:8] | {8{slot_last}});

    // The x^12 tap feeds the first four shifts back into the last four.
    assign folded_mix = mix[3:0] ^ mix[7:4];

    // The 0x1021 taps place the shift feedback at offsets 12, 5, and 0.
    assign next_crc[15] = (slot_crc[7] | slot_last) ^ folded_mix[3];
    assign next_crc[14] = (slot_crc[6] | slot_last) ^ folded_mix[2];
    assign next_crc[13] = (slot_crc[5] | slot_last) ^ folded_mix[1];
    assign next_crc[12] = (slot_crc[4] | slot_last) ^ folded_mix[0] ^ mix[7];
    assign next_crc[11] = (slot_crc[3] | slot_last) ^ mix[6];
    assign next_crc[10] = (slot_crc[2] | slot_last) ^ mix[5];
    assign next_crc[9]  = (slot_crc[1] | slot_last) ^ mix[4];
    assign next_crc[8]  = (slot_crc[0] | slot_last) ^ folded_mix[3];
    assign next_crc[7]  = mix[7] ^ folded_mix[2];
    assign next_crc[6]  = mix[6] ^ folded_mix[1];
    assign next_crc[5]  = mix[5] ^ folded_mix[0];
    assign next_crc[4]  = mix[4];
    assign next_crc[3:0] = folded_mix;

    always @(posedge clk) begin
        if (rst) begin
            slot_crc   <= 16'h0000;
            slot_last  <= 1'b1;
            slot_valid <= 1'b0;
        end else if (in_ready) begin
            slot_valid <= in_valid;
            if (in_valid) begin
                slot_crc  <= next_crc;
                slot_last <= in_last;
            end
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