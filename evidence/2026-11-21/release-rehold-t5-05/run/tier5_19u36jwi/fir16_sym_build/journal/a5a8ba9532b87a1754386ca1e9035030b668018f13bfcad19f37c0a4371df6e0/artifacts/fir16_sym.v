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

    assign in_ready = ready1;
    assign out_valid = valid[4];

    reg signed [16:0] pair_sum [0:7];
    reg signed [26:0] product [0:7];
    reg signed [27:0] partial_sum [0:3];
    reg signed [27:0] accumulator;
    reg signed [15:0] result;

    wire signed [15:0] tap [0:15];
    wire signed [9:0] coefficient [0:7];

    assign tap[0] = in_sample;
    assign coefficient[0] = -10'sd6;
    assign coefficient[1] = -10'sd20;
    assign coefficient[2] = -10'sd24;
    assign coefficient[3] =  10'sd18;
    assign coefficient[4] =  10'sd110;
    assign coefficient[5] =  10'sd226;
    assign coefficient[6] =  10'sd330;
    assign coefficient[7] =  10'sd390;

    assign out_sample = result;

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
            wire signed [27:0] left_product = product[2*k];
            wire signed [27:0] right_product = product[2*k+1];

            always @(posedge clk) begin
                if (!rst && ready3 && valid[1])
                    partial_sum[k] <= left_product + right_product;
            end
        end
    endgenerate

    wire signed [27:0] low_sum = partial_sum[0] + partial_sum[1];
    wire signed [27:0] high_sum = partial_sum[2] + partial_sum[3];
    wire signed [27:0] biased_sum = accumulator + 28'sd1024;
    wire signed [16:0] rounded = biased_sum[27:11];
    wire [14:0] result_low;

    // Each pair uses four distinct inputs, allowing dual-output LUT packing.
    // Vivado determines the physical packing of these behavioral functions.
    function saturate_bit;
        input sign_bit;
        input next_bit;
        input data_bit;
        begin
            saturate_bit = (~sign_bit & next_bit) |
                           (data_bit & (~sign_bit | next_bit));
        end
    endfunction

    genvar pair_index;
    generate
        for (pair_index = 0; pair_index < 7;
             pair_index = pair_index + 1) begin : saturation_pairs
            assign result_low[2*pair_index] =
                saturate_bit(rounded[16], rounded[15], rounded[2*pair_index]);
            assign result_low[2*pair_index+1] =
                saturate_bit(rounded[16], rounded[15], rounded[2*pair_index+1]);
        end
    endgenerate

    assign result_low[14] =
        saturate_bit(rounded[16], rounded[15], rounded[14]);

    always @(posedge clk) begin
        if (!rst && ready4 && valid[2])
            accumulator <= low_sum + high_sum;

        if (!rst && ready5 && valid[3])
            result <= {rounded[16], result_low};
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