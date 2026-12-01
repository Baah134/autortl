// Replanning required. The timing excerpt identifies the launch and capture
// cells, but omits the 281-load net and its sink pins. In this RTL,
// subtotal[0] feeds only lower_sum, so duplicating that register cannot
// partition its RTL consumers. Provide the routed high-fanout net's driver
// and sink pins to identify an equivalent register and a valid load split.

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
    (* use_dsp = "yes" *) reg signed [27:0] biased_accumulator;
    reg signed [15:0] result;

    wire signed [27:0] lower_sum;
    wire signed [27:0] upper_sum;
    wire signed [16:0] scaled;

    integer tap;

    assign ready5 = !v5 || out_ready;
    assign ready4 = !v4 || ready5;
    assign ready3 = !v3 || ready4;
    assign ready2 = !v2 || ready3;
    assign ready1 = !v1 || ready2;

    assign in_ready = ready1;
    assign out_valid = v5;
    assign out_sample = result;

    assign lower_sum = subtotal[0] + subtotal[1];
    assign upper_sum = subtotal[2] + subtotal[3];
    assign scaled = biased_accumulator[27:11];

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
                    product[0] <= pair_sum[0] * (-10'sd6);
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
                    biased_accumulator <= lower_sum + upper_sum + 28'sd1024;
            end

            if (ready5) begin
                v5 <= v4;
                if (v4) begin
                    if (scaled[16] == scaled[15])
                        result <= scaled[15:0];
                    else
                        result <= scaled[16] ? 16'sh8000 : 16'sh7fff;
                end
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