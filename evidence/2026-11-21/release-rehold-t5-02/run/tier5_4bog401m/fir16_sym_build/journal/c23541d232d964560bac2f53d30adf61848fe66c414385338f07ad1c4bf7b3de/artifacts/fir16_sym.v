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
    reg [5:1] valid;
    wire [5:1] ready;

    reg signed [16:0] pair_sum [0:7];
    reg signed [26:0] product [0:7];
    reg signed [27:0] partial_sum [0:3];
    reg signed [27:0] accumulator;

    wire signed [27:0] lower_sum;
    wire signed [27:0] upper_sum;
    wire signed [16:0] quotient;
    wire positive_saturation;
    wire negative_saturation;
    wire [15:0] clamped_quotient;
    wire round_carry;

    // Request DSP inference for the enabled slot-5 adder and output register.
    // Physical port mapping, PREG packing, and routed timing are unverified.
    (* use_dsp = "yes" *) reg [47:0] rounded_result;

    assign ready[5] = !valid[5] || out_ready;
    assign ready[4] = !valid[4] || ready[5];
    assign ready[3] = !valid[3] || ready[4];
    assign ready[2] = !valid[2] || ready[3];
    assign ready[1] = !valid[1] || ready[2];

    assign in_ready = ready[1];
    assign out_valid = valid[5];
    assign out_sample = rounded_result[15:0];

    assign lower_sum = partial_sum[0] + partial_sum[1];
    assign upper_sum = partial_sum[2] + partial_sum[3];

    assign quotient = accumulator[27:11];
    assign positive_saturation = !quotient[16] && quotient[15];
    assign negative_saturation = quotient[16] && !quotient[15];

    assign clamped_quotient = positive_saturation ? 16'h7fff :
                              negative_saturation ? 16'h8000 :
                              quotient[15:0];

    // Increment only for quotients in the range [-32768, 32766].
    assign round_carry = accumulator[10] &&
                         !positive_saturation && !negative_saturation &&
                         (quotient[16] || !(&quotient[14:0]));

    always @(posedge clk) begin
        if (!rst && ready[5] && valid[4])
            rounded_result <= {32'b0, clamped_quotient} + {47'b0, round_carry};
    end

    integer i;
    always @(posedge clk) begin
        if (rst) begin
            valid <= 5'b0;
            for (i = 0; i < 15; i = i + 1)
                history[i] <= 16'sd0;
        end else begin
            if (ready[1])
                valid[1] <= in_valid;
            if (ready[2])
                valid[2] <= valid[1];
            if (ready[3])
                valid[3] <= valid[2];
            if (ready[4])
                valid[4] <= valid[3];
            if (ready[5])
                valid[5] <= valid[4];

            if (ready[1] && in_valid) begin
                history[0] <= in_sample;
                for (i = 1; i < 15; i = i + 1)
                    history[i] <= history[i-1];
            end

            if (ready[4] && valid[3])
                accumulator <= lower_sum + upper_sum;
        end
    end

    genvar tap;
    generate
        for (tap = 0; tap < 8; tap = tap + 1) begin : g_tap
            localparam signed [9:0] COEFFICIENT =
                (tap == 0) ? -10'sd6   :
                (tap == 1) ? -10'sd20  :
                (tap == 2) ? -10'sd24  :
                (tap == 3) ?  10'sd18  :
                (tap == 4) ?  10'sd110 :
                (tap == 5) ?  10'sd226 :
                (tap == 6) ?  10'sd330 : 10'sd390;

            wire signed [15:0] near_sample;
            wire signed [15:0] far_sample;

            if (tap == 0) begin : g_input
                assign near_sample = in_sample;
            end else begin : g_history
                assign near_sample = history[tap-1];
            end
            assign far_sample = history[14-tap];

            always @(posedge clk) begin
                if (!rst && ready[1] && in_valid)
                    pair_sum[tap] <= near_sample + far_sample;
                if (!rst && ready[2] && valid[1])
                    product[tap] <= pair_sum[tap] * COEFFICIENT;
            end
        end
    endgenerate

    genvar group;
    generate
        for (group = 0; group < 4; group = group + 1) begin : g_partial
            always @(posedge clk) begin
                if (!rst && ready[3] && valid[2])
                    partial_sum[group] <= product[2*group] + product[2*group+1];
            end
        end
    endgenerate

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