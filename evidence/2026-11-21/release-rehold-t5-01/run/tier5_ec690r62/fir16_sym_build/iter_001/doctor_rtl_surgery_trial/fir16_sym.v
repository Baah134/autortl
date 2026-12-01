`timescale 1ns/1ps

// The path excerpt identifies a DSP launch cell and a DSP capture pin.
// It omits the 281-load net and its sink pins. In this RTL, subtotal[0]
// has one consumer, the left_sum adder. Please provide the routed net,
// its driver pin, and its sink pins to identify the register and split
// its loads. The supplied RTL is preserved pending that identification.

// @latency 5
module fir16_sym_core (
    input  wire               clk,
    input  wire               rst,
    input  wire signed [15:0] in_sample,
    input  wire               in_valid,
    output wire               in_ready,
    output wire signed [15:0] out_sample,
    output wire               out_valid,
    input  wire               out_ready
);

    reg v1, v2, v3, v4, v5;
    wire ready1, ready2, ready3, ready4, ready5;

    reg signed [15:0] history [1:15];
    wire signed [15:0] taps [0:15];
    reg signed [16:0] pair_sum [0:7];
    reg signed [26:0] product [0:7];
    reg signed [27:0] subtotal [0:3];
    wire signed [27:0] left_sum, right_sum;
    (* use_dsp = "yes" *) reg signed [27:0] accumulator;
    wire signed [16:0] rounded;
    reg signed [15:0] result;

    assign ready5 = !v5 || out_ready;
    assign ready4 = !v4 || ready5;
    assign ready3 = !v3 || ready4;
    assign ready2 = !v2 || ready3;
    assign ready1 = !v1 || ready2;

    assign in_ready = ready1;
    assign out_valid = v5;
    assign out_sample = result;
    assign taps[0] = in_sample;

    integer j;
    always @(posedge clk) begin
        if (rst) begin
            v1 <= 1'b0;
            v2 <= 1'b0;
            v3 <= 1'b0;
            v4 <= 1'b0;
            v5 <= 1'b0;
            for (j = 1; j <= 15; j = j + 1)
                history[j] <= 16'sd0;
        end else begin
            if (ready1)
                v1 <= in_valid;
            if (ready2)
                v2 <= v1;
            if (ready3)
                v3 <= v2;
            if (ready4)
                v4 <= v3;
            if (ready5)
                v5 <= v4;

            if (ready1 && in_valid) begin
                history[1] <= in_sample;
                for (j = 2; j <= 15; j = j + 1)
                    history[j] <= history[j-1];
            end
        end
    end

    genvar i;
    generate
        for (i = 1; i <= 15; i = i + 1) begin : gen_taps
            assign taps[i] = history[i];
        end

        for (i = 0; i < 8; i = i + 1) begin : gen_pairs
            localparam signed [9:0] COEFF =
                (i == 0) ? -10'sd6  :
                (i == 1) ? -10'sd20 :
                (i == 2) ? -10'sd24 :
                (i == 3) ?  10'sd18 :
                (i == 4) ?  10'sd110 :
                (i == 5) ?  10'sd226 :
                (i == 6) ?  10'sd330 : 10'sd390;

            wire signed [15:0] near_tap, far_tap;
            assign near_tap = taps[i];
            assign far_tap = taps[15-i];

            always @(posedge clk) begin
                if (!rst && ready1 && in_valid)
                    pair_sum[i] <= $signed({near_tap[15], near_tap})
                                 + $signed({far_tap[15], far_tap});

                if (!rst && ready2 && v1)
                    product[i] <= pair_sum[i] * COEFF;
            end
        end

        for (i = 0; i < 4; i = i + 1) begin : gen_subtotals
            wire signed [26:0] left_product, right_product;
            assign left_product = product[2*i];
            assign right_product = product[2*i+1];

            always @(posedge clk) begin
                if (!rst && ready3 && v2)
                    subtotal[i] <= $signed({left_product[26], left_product})
                                 + $signed({right_product[26], right_product});
            end
        end
    endgenerate

    assign left_sum = subtotal[0] + subtotal[1];
    assign right_sum = subtotal[2] + subtotal[3];
    assign rounded = accumulator[27:11];

    // The final DSP ALU inference target is A:B + PCIN + C.
    // Candidate simulation and mapped DSP port usage are unverified.
    always @(posedge clk) begin
        if (!rst && ready4 && v3)
            accumulator <= left_sum + right_sum + 28'sd1024;

        if (!rst && ready5 && v4) begin
            if (rounded[16] ^ rounded[15])
                result <= rounded[16] ? 16'sh8000 : 16'sh7fff;
            else
                result <= rounded[15:0];
        end
    end

endmodule

// @latency 5
module fir16_sym (
    input  wire               clk,
    input  wire               rst,
    input  wire signed [15:0] in_sample,
    input  wire               in_valid,
    output wire               in_ready,
    output wire signed [15:0] out_sample,
    output wire               out_valid,
    input  wire               out_ready
);
    fir16_sym_core u_fir16_sym_core (
        .clk(clk),
        .rst(rst),
        .in_sample(in_sample),
        .in_valid(in_valid),
        .in_ready(in_ready),
        .out_sample(out_sample),
        .out_valid(out_valid),
        .out_ready(out_ready)
    );
endmodule