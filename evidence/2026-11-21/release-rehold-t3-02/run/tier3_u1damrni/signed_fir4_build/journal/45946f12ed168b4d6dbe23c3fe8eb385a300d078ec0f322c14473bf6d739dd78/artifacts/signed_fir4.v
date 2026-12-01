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
    reg signed [12:0] data1, data2, data3;
    reg valid1, valid2, valid3;
    reg full;
    reg next_valid1, next_valid2, next_valid3;

    wire ready1, ready2, ready3;
    assign ready3 = !valid3 || out_ready;
    assign ready2 = !valid2 || ready3;
    assign ready1 = !valid1 || ready2;

    assign in_ready = out_ready || !full;
    assign out_valid = valid3;
    assign out_data = data3;

    wire signed [9:0]  sample0, term0;
    wire signed [10:0] sample1, term1;
    wire signed [10:0] sample2, term2;
    wire signed [8:0]  sample3, term3;

    assign sample0 = x;
    assign sample1 = history1;
    assign sample2 = history2;
    assign sample3 = history3;

    assign term0 = (sample0 <<< 1) + sample0;
    assign term1 = (sample1 <<< 2) + sample1;
    assign term2 = (sample2 <<< 3) - sample2;
    assign term3 = sample3 <<< 1;

    wire signed [10:0] term0_extended, term1_extended;
    wire signed [11:0] term2_extended, term3_extended;
    wire signed [10:0] diff01;
    wire signed [11:0] diff23;
    wire signed [12:0] diff01_extended, diff23_extended;
    wire signed [12:0] fir_result;

    assign term0_extended = term0;
    assign term1_extended = term1;
    assign term2_extended = term2;
    assign term3_extended = term3;

    // The differences span [-1019, 1021] and [-1150, 1145].
    assign diff01 = term0_extended - term1_extended;
    assign diff23 = term2_extended - term3_extended;
    assign diff01_extended = diff01;
    assign diff23_extended = diff23;
    assign fir_result = diff01_extended + diff23_extended;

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
                data1 <= fir_result;
                history1 <= x;
                history2 <= history1;
                history3 <= history2;
            end

            if (ready2 && valid1)
                data2 <= data1;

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