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

    reg v1, v2, v3, v4, v5;
    wire ready1, ready2, ready3, ready4, ready5;

    assign ready5 = !v5 || out_ready;
    assign ready4 = !v4 || ready5;
    assign ready3 = !v3 || ready4;
    assign ready2 = !v2 || ready3;
    assign ready1 = !v1 || ready2;

    assign in_ready = ready1;
    assign out_valid = v5;

    reg signed [15:0] history [1:15];
    wire signed [15:0] taps [0:15];
    reg signed [16:0] pair_sum [0:7];
    reg signed [26:0] product [0:7];
    reg signed [27:0] subtotal [0:3];
    reg signed [27:0] accumulator;
    reg signed [15:0] result;

    assign taps[0] = in_sample;
    assign out_sample = result;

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

    // Request DSP inference for the combinational increment. The rail
    // detectors are behavioral comparisons. Dedicated pattern-detector
    // mapping, simulation, routed utilization and timing are unverified.
    (* use_dsp = "yes" *) wire signed [17:0] biased_upper;
    wire signed [16:0] rounded;
    wire positive_saturation, negative_saturation;
    wire [14:0] saturated_low;

    // Adding 1024 leaves bits [9:0] unchanged and increments bits [27:10].
    assign biased_upper = $signed(accumulator[27:10]) + 18'sd1;
    assign rounded = biased_upper[17:1];
    assign positive_saturation = (biased_upper[17:16] == 2'b01);
    assign negative_saturation = (biased_upper[17:16] == 2'b10);
    assign saturated_low = (rounded[14:0] | {15{positive_saturation}})
                         & {15{~negative_saturation}};

    always @(posedge clk) begin
        if (!rst && ready4 && v3)
            accumulator <= (subtotal[0] + subtotal[1])
                         + (subtotal[2] + subtotal[3]);

        if (!rst && ready5 && v4)
            result <= {rounded[16], saturated_low};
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