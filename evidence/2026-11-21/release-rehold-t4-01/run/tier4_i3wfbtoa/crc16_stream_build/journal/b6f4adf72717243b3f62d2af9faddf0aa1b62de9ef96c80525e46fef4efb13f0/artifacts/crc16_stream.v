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
    wire        accept;

    genvar i;
    generate
        for (i = 0; i < 4; i = i + 1) begin : g_crc_terms
            // The two terms share a five-input set for LUT inference.
            // On restart, the two seed ones cancel in the lower term.
            assign t[i] = in_data[i] ^ in_data[i+4]
                        ^ ((slot_crc[i+8] ^ slot_crc[i+12]) & ~slot_last);
            assign t[i+4] = in_data[i+4] ^ (slot_crc[i+12] | slot_last);
        end
    endgenerate

    // Expand the shifted XORs with restart selection at the point of use.
    // Physical dual-output packing is determined by Vivado.
    assign next_crc[4:0]   = t[4:0];
    assign next_crc[6:5]   = t[6:5] ^ t[1:0];
    assign next_crc[7]     = t[7] ^ t[2];
    assign next_crc[9:8]   = t[4:3] ^ (slot_crc[1:0] | {2{slot_last}});
    assign next_crc[11:10] = t[6:5] ^ (slot_crc[3:2] | {2{slot_last}});
    assign next_crc[12]    = t[7] ^ t[0] ^ (slot_crc[4] | slot_last);
    assign next_crc[14:13] = t[2:1] ^ (slot_crc[6:5] | {2{slot_last}});
    assign next_crc[15]    = t[3] ^ (slot_crc[7] | slot_last);

    assign in_ready  = !slot_valid || out_ready;
    assign accept    = in_valid && in_ready;
    assign out_crc   = slot_crc;
    assign out_last  = slot_last;
    assign out_valid = slot_valid;

    always @(posedge clk) begin
        if (rst) begin
            slot_last  <= 1'b1;
            slot_valid <= 1'b0;
        end else if (accept) begin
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