`timescale 1ns/1ps
// @latency 0
module TopModule_top (
    input wire [255:0] in,
    input wire [7:0] sel,
    output wire out
);
    wire [15:0] bank_out;
    genvar bank;
    genvar group;

    generate
        for (bank = 0; bank < 16; bank = bank + 1) begin : gen_bank
            wire [3:0] group_out;
            wire lower_half;
            wire upper_half;

            for (group = 0; group < 4; group = group + 1) begin : gen_group
                wire [3:0] data_bits;
                assign data_bits = in[16*bank + 4*group +: 4];
                assign group_out[group] = data_bits[sel[1:0]];
            end

            assign lower_half = sel[2] ? group_out[1] : group_out[0];
            assign upper_half = sel[2] ? group_out[3] : group_out[2];
            assign bank_out[bank] = sel[3] ? upper_half : lower_half;
        end
    endgenerate

    // The behavioral multiplier provides a DSP inference candidate.
    // Multiplying by 1 or 256 places the selected bank byte in bits 15:8.
    // Exact DSP C/Z and A:B/X routing requires explicit primitive control.
    // Replan if that routing is mandatory. Mapping and promotion are unverified.
    wire [15:0] bank_bytes;
    wire [8:0] byte_multiplier;
    (* use_dsp = "yes" *) wire [24:0] product;
    wire [7:0] selected_banks;
    wire [3:0] lower_banks;
    wire [3:0] upper_banks;
    wire lower_out;
    wire upper_out;

    assign bank_bytes = {bank_out[7:0], bank_out[15:8]};
    assign byte_multiplier = {sel[7], 7'b0, ~sel[7]};
    assign product = bank_bytes * byte_multiplier;
    assign selected_banks = product[15:8];

    assign lower_banks = selected_banks[3:0];
    assign upper_banks = selected_banks[7:4];
    assign lower_out = lower_banks[sel[5:4]];
    assign upper_out = upper_banks[sel[5:4]];
    assign out = sel[6] ? upper_out : lower_out;
endmodule