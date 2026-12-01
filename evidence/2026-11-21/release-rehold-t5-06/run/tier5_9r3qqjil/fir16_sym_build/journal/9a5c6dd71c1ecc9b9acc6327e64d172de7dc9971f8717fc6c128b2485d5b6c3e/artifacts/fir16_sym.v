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
    wire write1, write2, write3, write4, write5;

    reg signed [15:0] history [0:14];
    reg signed [16:0] pair_sum [0:7];
    reg signed [26:0] product [0:7];
    reg signed [27:0] partial_sum [0:3];
    reg signed [27:0] biased_acc;

    wire signed [27:0] lower_sum;
    wire signed [27:0] upper_sum;
    wire [15:0] scaled_word;
    wire negative_overflow;
    wire positive_overflow;
    wire [15:0] or_mask;

    integer i;
    genvar k;

    function signed [9:0] coefficient;
        input integer index;
        begin
            case (index)
                0: coefficient = -10'sd6;
                1: coefficient = -10'sd20;
                2: coefficient = -10'sd24;
                3: coefficient =  10'sd18;
                4: coefficient =  10'sd110;
                5: coefficient =  10'sd226;
                6: coefficient =  10'sd330;
                7: coefficient =  10'sd390;
                default: coefficient = 10'sd0;
            endcase
        end
    endfunction

    assign ready5 = !v5 || out_ready;
    assign write5 = ready5 && v4 && !rst;

    assign ready4 = !v4 || ready5;
    assign write4 = ready4 && v3 && !rst;

    assign ready3 = !(v3 && v4) || ready5;
    assign write3 = ready3 && v2 && !rst;

    assign ready2 = !v2 || ready3;
    assign write2 = ready2 && v1 && !rst;

    assign ready1 = !(v1 && v2) || ready3;
    assign write1 = ready1 && in_valid && !rst;

    assign in_ready  = ready1;
    assign out_valid = v5;

    assign lower_sum = partial_sum[0] + partial_sum[1];
    assign upper_sum = partial_sum[2] + partial_sum[3];

    assign scaled_word = {biased_acc[27], biased_acc[25:11]};
    assign negative_overflow = biased_acc[27] & ~biased_acc[26];
    assign positive_overflow = ~biased_acc[27] & biased_acc[26];
    assign or_mask = positive_overflow ? 16'h7fff : 16'h0000;

    // Behavioral logic-mode description. Mapping the enabled register and
    // dynamic logic mode into one DSP48E1 depends on Vivado inference.
    // Scoreboard execution and routed timing and utilization are unverified.
    (* use_dsp = "logic" *) reg signed [15:0] saturated_result;
    assign out_sample = saturated_result;

    always @(posedge clk) begin
        if (write5)
            saturated_result <= negative_overflow
                              ? (scaled_word & 16'h8000)
                              : (scaled_word | or_mask);
    end

    generate
        for (k = 0; k < 8; k = k + 1) begin : tap_pair
            localparam signed [9:0] H = coefficient(k);

            wire signed [15:0] near_sample;
            wire signed [15:0] far_sample;
            wire signed [16:0] near_extended;
            wire signed [16:0] far_extended;

            if (k == 0) begin : current_sample
                assign near_sample = in_sample;
            end else begin : delayed_sample
                assign near_sample = history[k-1];
            end

            assign far_sample    = history[14-k];
            assign near_extended = {near_sample[15], near_sample};
            assign far_extended  = {far_sample[15], far_sample};

            always @(posedge clk) begin
                if (write1)
                    pair_sum[k] <= near_extended + far_extended;

                if (write2)
                    product[k] <= pair_sum[k] * H;
            end
        end
    endgenerate

    always @(posedge clk) begin
        if (rst) begin
            v1 <= 1'b0;
            v2 <= 1'b0;
            v3 <= 1'b0;
            v4 <= 1'b0;
            v5 <= 1'b0;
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
        end
    end

    always @(posedge clk) begin
        if (rst) begin
            for (i = 0; i < 15; i = i + 1)
                history[i] <= 16'sd0;
        end else if (write1) begin
            history[0] <= in_sample;
            for (i = 1; i < 15; i = i + 1)
                history[i] <= history[i-1];
        end
    end

    always @(posedge clk) begin
        if (write3) begin
            partial_sum[0] <= product[0] + product[1];
            partial_sum[1] <= product[2] + product[3];
            partial_sum[2] <= product[4] + product[5];
            partial_sum[3] <= product[6] + product[7];
        end

        if (write4)
            biased_acc <= lower_sum + upper_sum + 28'sd1024;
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