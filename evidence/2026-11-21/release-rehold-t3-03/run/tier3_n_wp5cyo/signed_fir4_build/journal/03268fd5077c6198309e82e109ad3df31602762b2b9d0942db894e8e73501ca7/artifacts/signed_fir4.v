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
    reg v1, v2, v3;
    (* keep = "true" *) reg full;
    reg signed [12:0] data1, data2, data3;

    wire r3 = !v3 || out_ready;
    wire r2 = !v2 || r3;
    wire r1 = !v1 || r2;

    wire next_v1 = r1 ? in_valid : v1;
    wire next_v2 = r2 ? v1 : v2;
    wire next_v3 = r3 ? v2 : v3;

    wire signed [12:0] sample0 = {{5{x[7]}}, x};
    wire signed [12:0] sample1 = {{5{prev1[7]}}, prev1};
    wire signed [12:0] sample2 = {{5{prev2[7]}}, prev2};
    wire signed [12:0] sample3 = {{5{prev3[7]}}, prev3};

    wire signed [12:0] tap0 = (sample0 <<< 1) + sample0;
    wire signed [12:0] tap1 = (sample1 <<< 2) + sample1;
    wire signed [12:0] tap2 = (sample2 <<< 3) - sample2;
    wire signed [12:0] tap3 = sample3 <<< 1;

    (* use_dsp = "no" *) wire signed [12:0] diff01 = tap0 - tap1;
    (* use_dsp = "no" *) wire signed [12:0] diff23 = tap2 - tap3;

    wire signed [47:0] ab_operand = {{35{diff01[12]}}, diff01};
    wire signed [47:0] c_operand  = {{35{diff23[12]}}, diff23};
    (* use_dsp = "yes" *) wire signed [47:0] sum = ab_operand + c_operand;

    // Scoreboard results, routed DSP count, and setup and hold are unverified.
    assign in_ready = out_ready | ~full;
    assign out_valid = v3;
    assign out_data = data3;

    always @(posedge clk) begin
        if (rst) begin
            prev1 <= 8'sd0;
            prev2 <= 8'sd0;
            prev3 <= 8'sd0;
            v1 <= 1'b0;
            v2 <= 1'b0;
            v3 <= 1'b0;
            full <= 1'b0;
        end else begin
            full <= next_v1 & next_v2 & next_v3;

            if (r1) begin
                v1 <= in_valid;
                if (in_valid) begin
                    data1 <= sum[12:0];
                    prev1 <= x;
                    prev2 <= prev1;
                    prev3 <= prev2;
                end
            end

            if (r2) begin
                v2 <= v1;
                if (v1)
                    data2 <= data1;
            end

            if (r3) begin
                v3 <= v2;
                if (v2)
                    data3 <= data2;
            end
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