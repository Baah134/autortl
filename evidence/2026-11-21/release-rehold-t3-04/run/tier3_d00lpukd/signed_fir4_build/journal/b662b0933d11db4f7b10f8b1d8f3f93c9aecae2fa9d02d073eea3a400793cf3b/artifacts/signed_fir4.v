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

    reg signed [7:0] prev1, prev2, prev3;
    reg signed [12:0] data1, data2, data3;
    reg valid1, valid2, valid3;
    reg next_valid1, next_valid2, next_valid3;
    (* DONT_TOUCH = "TRUE" *) reg full_flag;

    wire ready1, ready2, ready3;
    (* DONT_TOUCH = "TRUE" *) wire port_ready;

    assign ready3 = !valid3 || out_ready;
    assign ready2 = !valid2 || ready3;
    assign ready1 = !valid1 || ready2;
    assign port_ready = !full_flag || out_ready;
    assign in_ready = port_ready;
    assign out_valid = valid3;
    assign out_data = data3;

    wire signed [9:0] sample0, tap0;
    wire signed [10:0] sample1, sample2, tap1, tap2;
    wire signed [8:0] sample3, tap3;
    wire signed [10:0] tap0_ext, diff01;
    wire signed [11:0] tap2_ext, tap3_ext, diff23;
    wire signed [12:0] diff01_ext, diff23_ext, fir_result;

    assign sample0 = {{2{x[7]}}, x};
    assign sample1 = {{3{prev1[7]}}, prev1};
    assign sample2 = {{3{prev2[7]}}, prev2};
    assign sample3 = {prev3[7], prev3};

    assign tap0 = (sample0 <<< 1) + sample0;
    assign tap1 = (sample1 <<< 2) + sample1;
    assign tap2 = (sample2 <<< 3) - sample2;
    assign tap3 = sample3 <<< 1;

    assign tap0_ext = {tap0[9], tap0};
    assign tap2_ext = {tap2[10], tap2};
    assign tap3_ext = {{3{tap3[8]}}, tap3};
    assign diff01 = tap0_ext - tap1;
    assign diff23 = tap2_ext - tap3_ext;

    assign diff01_ext = {{2{diff01[10]}}, diff01};
    assign diff23_ext = {diff23[11], diff23};
    assign fir_result = diff01_ext + diff23_ext;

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
            prev1 <= 8'sd0;
            prev2 <= 8'sd0;
            prev3 <= 8'sd0;
            valid1 <= 1'b0;
            valid2 <= 1'b0;
            valid3 <= 1'b0;
            full_flag <= 1'b0;
        end else begin
            valid1 <= next_valid1;
            valid2 <= next_valid2;
            valid3 <= next_valid3;
            full_flag <= next_valid1 & next_valid2 & next_valid3;

            if (ready1 && in_valid) begin
                data1 <= fir_result;
                prev1 <= x;
                prev2 <= prev1;
                prev3 <= prev2;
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