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
    wire [7:0]  high_terms;
    wire [7:0]  low_state;
    wire [15:0] next_crc;

    function [15:0] shift_crc_byte;
        input [15:0] mixed_crc;
        reg [15:0] crc;
        integer bit_index;
        begin
            crc = mixed_crc;
            for (bit_index = 0; bit_index < 8; bit_index = bit_index + 1) begin
                crc = {crc[14:0], 1'b0} ^
                      (crc[15] ? 16'h1021 : 16'h0000);
            end
            shift_crc_byte = crc;
        end
    endfunction

    // Each pair is eligible for dual-output LUT packing using five inputs.
    genvar pair_index;
    generate
        for (pair_index = 0; pair_index < 4; pair_index = pair_index + 1) begin : gen_high_pair
            localparam integer BIT_LO = 2 * pair_index;
            localparam integer BIT_HI = BIT_LO + 1;
            wire [4:0] pair_inputs;

            assign pair_inputs = {slot_last, slot_crc[8 + BIT_HI],
                                  slot_crc[8 + BIT_LO], in_data[BIT_HI],
                                  in_data[BIT_LO]};
            assign high_terms[BIT_LO] =
                pair_inputs[0] ^ (pair_inputs[2] | pair_inputs[4]);
            assign high_terms[BIT_HI] =
                pair_inputs[1] ^ (pair_inputs[3] | pair_inputs[4]);
        end
    endgenerate

    assign low_state = slot_crc[7:0] | {8{slot_last}};
    assign next_crc  = shift_crc_byte({high_terms, low_state});

    assign in_ready  = !slot_valid || out_ready;
    assign out_crc   = slot_crc;
    assign out_last  = slot_last;
    assign out_valid = slot_valid;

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
        .clk       (clk),
        .rst       (rst),
        .in_data   (in_data),
        .in_last   (in_last),
        .in_valid  (in_valid),
        .in_ready  (in_ready),
        .out_crc   (out_crc),
        .out_last  (out_last),
        .out_valid (out_valid),
        .out_ready (out_ready)
    );

endmodule