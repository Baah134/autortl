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
    reg v1, v2, v3, v4, v5;

    wire ready5 = !v5 || out_ready;
    wire ready4 = !v4 || ready5;
    wire ready3 = !v3 || ready4;
    wire ready2 = !v2 || ready3;
    wire ready1 = !v1 || ready2;
    wire load4 = !rst && ready4 && v3;

    assign in_ready = ready1;
    assign out_valid = v5;

    wire signed [26:0] product [0:7];
    reg signed [27:0] sum3 [0:3];
    (* use_dsp = "yes" *) reg signed [27:0] sum4_lo;
    reg signed [27:0] sum4_hi;
    reg signed [15:0] result5;

    assign out_sample = result5;

    // Target a registered DSP cascade source and one combinational DSP ALU.
    // Routed mapping, direct-form simulation, and mutant checks remain unverified.
    wire signed [47:0] cascade_operand = {{20{sum4_lo[27]}}, sum4_lo};
    wire signed [47:0] ab_operand = {{20{sum4_hi[27]}}, sum4_hi};
    (* use_dsp = "yes" *) wire signed [47:0] rounded_sum;
    assign rounded_sum = cascade_operand + ab_operand + 48'sd1024;

    wire signed [16:0] quotient = rounded_sum[27:11];
    wire signed [15:0] saturated;
    wire clamp = quotient[16] ^ quotient[15];
    wire rail_bit = ~quotient[16];

    assign saturated[15] = quotient[16];

    genvar pair_index;
    generate
        for (pair_index = 0; pair_index < 7; pair_index = pair_index + 1) begin : gen_clamp_pair
            assign saturated[2*pair_index +: 2] =
                clamp ? {2{rail_bit}} : quotient[2*pair_index +: 2];
        end
    endgenerate

    assign saturated[14] = clamp ? rail_bit : quotient[14];

    genvar tap;
    generate
        for (tap = 0; tap < 8; tap = tap + 1) begin : gen_tap
            localparam signed [9:0] COEFF =
                (tap == 0) ? -10'sd6   :
                (tap == 1) ? -10'sd20  :
                (tap == 2) ? -10'sd24  :
                (tap == 3) ?  10'sd18  :
                (tap == 4) ?  10'sd110 :
                (tap == 5) ?  10'sd226 :
                (tap == 6) ?  10'sd330 : 10'sd390;

            wire signed [15:0] recent_sample;
            reg signed [16:0] pair1;
            reg signed [26:0] product2;

            if (tap == 0) begin : gen_input
                assign recent_sample = in_sample;
            end else begin : gen_history
                assign recent_sample = history[tap-1];
            end

            always @(posedge clk) begin
                if (!rst) begin
                    if (ready1 && in_valid)
                        pair1 <= recent_sample + history[14-tap];
                    if (ready2 && v1)
                        product2 <= pair1 * COEFF;
                end
            end

            assign product[tap] = product2;
        end
    endgenerate

    always @(posedge clk) begin
        if (load4) begin
            sum4_lo <= sum3[0] + sum3[1];
            sum4_hi <= sum3[2] + sum3[3];
        end
    end

    integer i;
    always @(posedge clk) begin
        if (rst) begin
            v1 <= 1'b0;
            v2 <= 1'b0;
            v3 <= 1'b0;
            v4 <= 1'b0;
            v5 <= 1'b0;
            result5 <= 16'sd0;
            for (i = 0; i < 15; i = i + 1)
                history[i] <= 16'sd0;
        end else begin
            if (ready1) begin
                v1 <= in_valid;
                if (in_valid) begin
                    history[0] <= in_sample;
                    for (i = 1; i < 15; i = i + 1)
                        history[i] <= history[i-1];
                end
            end

            if (ready2)
                v2 <= v1;

            if (ready3) begin
                v3 <= v2;
                if (v2) begin
                    sum3[0] <= product[0] + product[1];
                    sum3[1] <= product[2] + product[3];
                    sum3[2] <= product[4] + product[5];
                    sum3[3] <= product[6] + product[7];
                end
            end

            if (ready4)
                v4 <= v3;

            if (ready5) begin
                v5 <= v4;
                if (v4)
                    result5 <= saturated;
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