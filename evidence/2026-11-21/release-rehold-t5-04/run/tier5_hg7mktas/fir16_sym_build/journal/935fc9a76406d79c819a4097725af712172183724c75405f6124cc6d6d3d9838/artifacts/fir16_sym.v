`timescale 1ns/1ps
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

    // history[0] is the most recently accepted sample.
    reg signed [15:0] history [0:14];

    reg v1, v2, v3, v4, v5;
    wire ready1, ready2, ready3, ready4, ready5;

    reg signed [16:0] pair_sum [0:7];
    reg signed [26:0] product [0:7];
    reg signed [27:0] subtotal [0:3];
    reg signed [27:0] accumulator;
    reg signed [15:0] result;

    (* use_dsp = "yes" *) wire signed [26:0] biased_product;
    wire signed [27:0] lower_sum;
    wire signed [27:0] upper_sum;
    wire [14:0] saturated_low;

    integer tap;
    genvar pair_index;

    function saturate_bit;
        input sign_bit;
        input range_bit;
        input data_bit;
        begin
            saturate_bit = (~sign_bit & range_bit) |
                           (data_bit & (~sign_bit | range_bit));
        end
    endfunction

    assign ready5 = !v5 || out_ready;
    assign ready4 = !v4 || ready5;
    assign ready3 = !v3 || ready4;
    assign ready2 = !v2 || ready3;
    assign ready1 = !v1 || ready2;

    assign in_ready = ready1;
    assign out_valid = v5;
    assign out_sample = result;

    // Carry the rounding bias through the existing sum stages.
    assign biased_product = (pair_sum[0] * (-10'sd6)) + 27'sd1024;
    assign lower_sum = subtotal[0] + subtotal[1];
    assign upper_sum = subtotal[2] + subtotal[3];

    // Each pair has four distinct inputs and is eligible for dual-output
    // LUT packing. Vivado determines the physical packing.
    generate
        for (pair_index = 0; pair_index < 7; pair_index = pair_index + 1) begin : saturation_pair
            assign saturated_low[2*pair_index +: 2] = {
                saturate_bit(accumulator[27], accumulator[26],
                             accumulator[12 + 2*pair_index]),
                saturate_bit(accumulator[27], accumulator[26],
                             accumulator[11 + 2*pair_index])
            };
        end
    endgenerate

    assign saturated_low[14] = saturate_bit(accumulator[27], accumulator[26],
                                            accumulator[25]);

    always @(posedge clk) begin
        if (rst) begin
            v1 <= 1'b0;
            v2 <= 1'b0;
            v3 <= 1'b0;
            v4 <= 1'b0;
            v5 <= 1'b0;
            for (tap = 0; tap < 15; tap = tap + 1)
                history[tap] <= 16'sd0;
        end else begin
            if (ready1) begin
                v1 <= in_valid;
                if (in_valid) begin
                    history[0] <= in_sample;
                    for (tap = 1; tap < 15; tap = tap + 1)
                        history[tap] <= history[tap-1];

                    pair_sum[0] <= in_sample + history[14];
                    pair_sum[1] <= history[0] + history[13];
                    pair_sum[2] <= history[1] + history[12];
                    pair_sum[3] <= history[2] + history[11];
                    pair_sum[4] <= history[3] + history[10];
                    pair_sum[5] <= history[4] + history[9];
                    pair_sum[6] <= history[5] + history[8];
                    pair_sum[7] <= history[6] + history[7];
                end
            end

            if (ready2) begin
                v2 <= v1;
                if (v1) begin
                    product[0] <= biased_product;
                    product[1] <= pair_sum[1] * (-10'sd20);
                    product[2] <= pair_sum[2] * (-10'sd24);
                    product[3] <= pair_sum[3] * 10'sd18;
                    product[4] <= pair_sum[4] * 10'sd110;
                    product[5] <= pair_sum[5] * 10'sd226;
                    product[6] <= pair_sum[6] * 10'sd330;
                    product[7] <= pair_sum[7] * 10'sd390;
                end
            end

            if (ready3) begin
                v3 <= v2;
                if (v2) begin
                    subtotal[0] <= product[0] + product[1];
                    subtotal[1] <= product[2] + product[3];
                    subtotal[2] <= product[4] + product[5];
                    subtotal[3] <= product[6] + product[7];
                end
            end

            if (ready4) begin
                v4 <= v3;
                if (v3)
                    accumulator <= lower_sum + upper_sum;
            end

            if (ready5) begin
                v5 <= v4;
                if (v4)
                    result <= {accumulator[27], saturated_low};
            end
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