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

    reg signed [15:0] history [0:14];
    reg [4:0] valid;

    wire ready5 = !valid[4] || out_ready;
    wire ready4 = !valid[3] || ready5;
    wire ready3 = !valid[2] || ready4;
    wire ready2 = !valid[1] || ready3;
    wire ready1 = !valid[0] || ready2;

    reg signed [16:0] pair_sum [0:7];
    reg signed [26:0] product [0:7];

    wire signed [15:0] tap [0:15];
    wire signed [9:0] coefficient [0:7];
    wire signed [47:0] partial_ext [0:3];

    assign in_ready = ready1;
    assign out_valid = valid[4];

    assign tap[0] = in_sample;
    assign coefficient[0] = -10'sd6;
    assign coefficient[1] = -10'sd20;
    assign coefficient[2] = -10'sd24;
    assign coefficient[3] =  10'sd18;
    assign coefficient[4] =  10'sd110;
    assign coefficient[5] =  10'sd226;
    assign coefficient[6] =  10'sd330;
    assign coefficient[7] =  10'sd390;

    integer i;
    always @(posedge clk) begin
        if (rst) begin
            valid <= 5'b0;
            for (i = 0; i < 15; i = i + 1)
                history[i] <= 16'sd0;
        end else begin
            if (ready1) begin
                valid[0] <= in_valid;
                if (in_valid) begin
                    history[0] <= in_sample;
                    for (i = 1; i < 15; i = i + 1)
                        history[i] <= history[i-1];
                end
            end
            if (ready2)
                valid[1] <= valid[0];
            if (ready3)
                valid[2] <= valid[1];
            if (ready4)
                valid[3] <= valid[2];
            if (ready5)
                valid[4] <= valid[3];
        end
    end

    genvar k;
    generate
        for (k = 0; k < 15; k = k + 1) begin : history_taps
            assign tap[k+1] = history[k];
        end

        for (k = 0; k < 8; k = k + 1) begin : filter_pairs
            wire signed [16:0] near_sample = tap[k];
            wire signed [16:0] far_sample = tap[15-k];

            always @(posedge clk) begin
                if (!rst && ready1 && in_valid)
                    pair_sum[k] <= near_sample + far_sample;
                if (!rst && ready2 && valid[0])
                    product[k] <= pair_sum[k] * coefficient[k];
            end
        end

        for (k = 0; k < 4; k = k + 1) begin : product_sums
            // Absolute bounds are 26*65536 + 1024, 42*65536,
            // 336*65536, and 720*65536.
            localparam integer WIDTH = (k == 0) ? 22 :
                                       (k == 1) ? 23 :
                                       (k == 2) ? 26 : 27;

            reg signed [WIDTH-1:0] partial_sum;
            wire signed [27:0] left_product = product[2*k];
            wire signed [27:0] right_product = product[2*k+1];
            wire signed [27:0] full_partial;

            if (k == 0) begin : with_rounding_bias
                (* use_dsp = "yes" *) wire signed [27:0] biased_partial;
                assign biased_partial = left_product + right_product + 28'sd1024;
                assign full_partial = biased_partial;
            end else begin : without_rounding_bias
                assign full_partial = left_product + right_product;
            end

            always @(posedge clk) begin
                if (!rst && ready3 && valid[1])
                    partial_sum <= full_partial[WIDTH-1:0];
            end

            assign partial_ext[k] = partial_sum;
        end
    endgenerate

    (* use_dsp = "yes" *) wire signed [47:0] cascade_sum;
    (* use_dsp = "yes" *) reg signed [47:0] accumulator;

    assign cascade_sum = partial_ext[0] + partial_ext[1];

    always @(posedge clk) begin
        if (!rst && ready4 && valid[2])
            accumulator <= partial_ext[2] + cascade_sum + partial_ext[3];
    end

    wire signed [16:0] rounded = accumulator[27:11];
    wire fits = (rounded[16] == rounded[15]);
    wire positive_overflow = ~rounded[16] & rounded[15];
    wire [15:0] payload = {rounded[16], rounded[14:0]};
    wire [15:0] pass_mask = {1'b1, {15{fits}}};
    wire [15:0] saturation_mask = {1'b0, {15{positive_overflow}}};

    // Behavioral AND-to-OR path with a single output register. The DSP
    // attributes are synthesis hints. PCOUT routing, PREG packing, and
    // overflow-control timing at 6.667 ns require implementation verification.
    (* use_dsp = "yes" *) wire [15:0] masked_payload;
    (* use_dsp = "yes" *) reg signed [15:0] saturated_sample;

    assign masked_payload = payload & pass_mask;
    assign out_sample = saturated_sample;

    always @(posedge clk) begin
        if (!rst && ready5 && valid[3])
            saturated_sample <= masked_payload | saturation_mask;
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