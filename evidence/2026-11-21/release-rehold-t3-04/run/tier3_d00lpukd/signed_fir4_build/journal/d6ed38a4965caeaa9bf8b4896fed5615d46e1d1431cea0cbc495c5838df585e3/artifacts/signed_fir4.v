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

    wire ready1, ready2, ready3;
    assign ready3 = !valid3 || out_ready;
    assign ready2 = !valid2 || ready3;
    assign ready1 = !valid1 || ready2;
    assign in_ready = ready1;
    assign out_valid = valid3;
    assign out_data = data3;

    wire signed [12:0] sample0, sample1, sample2, sample3;
    wire signed [12:0] tap0, tap1, tap2, tap3;
    wire signed [12:0] fir_result;

    assign sample0 = {{5{x[7]}}, x};
    assign sample1 = {{5{prev1[7]}}, prev1};
    assign sample2 = {{5{prev2[7]}}, prev2};
    assign sample3 = {{5{prev3[7]}}, prev3};

    assign tap0 = (sample0 <<< 1) + sample0;
    assign tap1 = (sample1 <<< 2) + sample1;
    assign tap2 = (sample2 <<< 3) - sample2;
    assign tap3 = sample3 <<< 1;
    assign fir_result = (tap0 - tap1) + (tap2 - tap3);

    always @(posedge clk) begin
        if (rst) begin
            prev1 <= 8'sd0;
            prev2 <= 8'sd0;
            prev3 <= 8'sd0;
            valid1 <= 1'b0;
            valid2 <= 1'b0;
            valid3 <= 1'b0;
        end else begin
            if (ready1) begin
                valid1 <= in_valid;
                if (in_valid) begin
                    data1 <= fir_result;
                    prev1 <= x;
                    prev2 <= prev1;
                    prev3 <= prev2;
                end
            end

            if (ready2) begin
                valid2 <= valid1;
                if (valid1)
                    data2 <= data1;
            end

            if (ready3) begin
                valid3 <= valid2;
                if (valid2)
                    data3 <= data2;
            end
        end
    end

endmodule
`timescale 1ns/1ps
// @latency 3
// Inherited minimum accepted-transfer age from transparent typed child wiring; not measured timing.
module signed_fir4 (
    input wire clk,
    input wire rst,
    input wire signed [7:0] x,
    input wire in_valid,
    output wire in_ready,
    output wire signed [12:0] out_data,
    output wire out_valid,
    input wire out_ready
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
