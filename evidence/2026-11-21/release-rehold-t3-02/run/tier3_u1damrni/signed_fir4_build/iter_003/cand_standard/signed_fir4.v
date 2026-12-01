`timescale 1ns/1ps
// @latency 3
module signed_fir4_core (
    input  wire               clk,
    input  wire               rst,
    input  wire signed [7:0]  x,
    input  wire               in_valid,
    output wire               in_ready,
    output wire signed [12:0] out_data,
    output wire               out_valid,
    input  wire               out_ready
);

    reg signed [7:0] history1, history2, history3;
    reg signed [12:0] data2, data3;
    reg valid1, valid2, valid3;
    reg full;
    reg next_valid1, next_valid2, next_valid3;

    wire ready1, ready2, ready3;
    wire capture1;
    assign ready3 = !valid3 || out_ready;
    assign ready2 = !valid2 || ready3;
    assign ready1 = !valid1 || ready2;
    assign capture1 = ready1 && in_valid && !rst;

    assign in_ready = out_ready || !full;
    assign out_valid = valid3;
    assign out_data = data3;

    wire signed [12:0] sample0, sample1, sample2, sample3;
    wire signed [12:0] term0, term1, term2, term3;
    wire signed [12:0] diff01, diff23;
    wire signed [47:0] addend_ab, addend_c;

    assign sample0 = x;
    assign sample1 = history1;
    assign sample2 = history2;
    assign sample3 = history3;

    assign term0 = (sample0 <<< 1) + sample0;
    assign term1 = (sample1 <<< 2) + sample1;
    assign term2 = (sample2 <<< 3) - sample2;
    assign term3 = sample3 <<< 1;
    assign diff01 = term0 - term1;
    assign diff23 = term2 - term3;
    assign addend_ab = diff01;
    assign addend_c = diff23;

    // Request DSP inference for the final add and its enabled output register.
    // DSP mapping, routed timing, and scoreboard results require a harness run.
    (* use_dsp = "yes" *) reg signed [47:0] stage1_sum;
    always @(posedge clk) begin
        if (capture1)
            stage1_sum <= addend_ab + addend_c;
    end

    always @(*) begin
        next_valid1 = valid1;
        next_valid2 = valid2;
        next_valid3 = valid3;

        if (ready1)
            next_valid1 = in_valid;
        if (ready2)
            next_valid2 = valid1;
        if (ready3)
            next_valid3 = valid2;
    end

    always @(posedge clk) begin
        if (rst) begin
            history1 <= 8'sd0;
            history2 <= 8'sd0;
            history3 <= 8'sd0;
            valid1 <= 1'b0;
            valid2 <= 1'b0;
            valid3 <= 1'b0;
            full <= 1'b0;
        end else begin
            valid1 <= next_valid1;
            valid2 <= next_valid2;
            valid3 <= next_valid3;
            full <= next_valid1 & next_valid2 & next_valid3;

            if (ready1 && in_valid) begin
                history1 <= x;
                history2 <= history1;
                history3 <= history2;
            end

            if (ready2 && valid1)
                data2 <= stage1_sum[12:0];

            if (ready3 && valid2)
                data3 <= data2;
        end
    end

endmodule

// @latency 3
module signed_fir4 (
    input  wire               clk,
    input  wire               rst,
    input  wire signed [7:0]  x,
    input  wire               in_valid,
    output wire               in_ready,
    output wire signed [12:0] out_data,
    output wire               out_valid,
    input  wire               out_ready
);

    signed_fir4_core u_signed_fir4_core (
        .clk(clk),
        .rst(rst),
        .x(x),
        .in_valid(in_valid),
        .in_ready(in_ready),
        .out_data(out_data),
        .out_valid(out_valid),
        .out_ready(out_ready)
    );

endmodule