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

    wire [7:0]  t;
    wire [15:0] next_crc;

    // Group the two outputs of each pair for dual-output LUT inference.
    // In t[i] = x[i] ^ x[i+4], the two seed bits cancel.
    genvar i;
    generate
        for (i = 0; i < 4; i = i + 1) begin : gen_t_pair
            assign {t[i+4], t[i]} = {
                in_data[i+4] ^ (slot_crc[i+12] | slot_last),
                in_data[i] ^ in_data[i+4] ^
                    ((slot_crc[i+8] ^ slot_crc[i+12]) & ~slot_last)
            };
        end
    endgenerate

    // Expand the 16-bit XOR of the effective low byte at offset 8
    // and t at offsets 12, 5 and 0.
    assign next_crc[4:0] = t[4:0];

    assign {next_crc[5], next_crc[12]} = {
        t[5] ^ t[0],
        (slot_crc[4] | slot_last) ^ t[7] ^ t[0]
    };
    assign {next_crc[6], next_crc[13]} = {
        t[6] ^ t[1],
        (slot_crc[5] | slot_last) ^ t[1]
    };
    assign {next_crc[7], next_crc[14]} = {
        t[7] ^ t[2],
        (slot_crc[6] | slot_last) ^ t[2]
    };
    assign {next_crc[8], next_crc[15]} = {
        (slot_crc[0] | slot_last) ^ t[3],
        (slot_crc[7] | slot_last) ^ t[3]
    };
    assign {next_crc[9], next_crc[10]} = {
        (slot_crc[1] | slot_last) ^ t[4],
        (slot_crc[2] | slot_last) ^ t[5]
    };
    assign next_crc[11] = (slot_crc[3] | slot_last) ^ t[6];

    assign in_ready = !slot_valid || out_ready;
    assign out_crc = slot_crc;
    assign out_last = slot_last;
    assign out_valid = slot_valid;

    always @(posedge clk) begin
        if (rst) begin
            slot_crc   <= 16'b0;
            slot_last  <= 1'b1;
            slot_valid <= 1'b0;
        end else if (in_valid && in_ready) begin
            slot_crc   <= next_crc;
            slot_last  <= in_last;
            slot_valid <= 1'b1;
        end else if (out_ready) begin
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