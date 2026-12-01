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

    reg signed [7:0] x_prev1;
    reg signed [7:0] x_prev2;
    reg signed [7:0] x_prev3;

    reg               v1, v2, v3;
    reg signed [12:0] data1, data2, data3;
    wire              r1, r2, r3;

    wire signed [12:0] x_ext;
    wire signed [12:0] prev1_ext, prev2_ext, prev3_ext;
    wire signed [12:0] tap0, tap1, tap2, tap3;
    wire signed [12:0] fir_result;

    assign x_ext     = {{5{x[7]}}, x};
    assign prev1_ext = {{5{x_prev1[7]}}, x_prev1};
    assign prev2_ext = {{5{x_prev2[7]}}, x_prev2};
    assign prev3_ext = {{5{x_prev3[7]}}, x_prev3};

    assign tap0 = (x_ext <<< 1) + x_ext;
    assign tap1 = (prev1_ext <<< 2) + prev1_ext;
    assign tap2 = (prev2_ext <<< 3) - prev2_ext;
    assign tap3 = prev3_ext <<< 1;
    assign fir_result = (tap0 - tap1) + (tap2 - tap3);

    assign r3 = !v3 || out_ready;
    assign r2 = !v2 || r3;
    assign r1 = !v1 || r2;

    assign in_ready  = r1;
    assign out_valid = v3;
    assign out_data  = data3;

    always @(posedge clk) begin
        if (rst) begin
            x_prev1 <= 8'sd0;
            x_prev2 <= 8'sd0;
            x_prev3 <= 8'sd0;
            v1      <= 1'b0;
            v2      <= 1'b0;
            v3      <= 1'b0;
        end else begin
            if (r1)
                v1 <= in_valid;
            if (r2)
                v2 <= v1;
            if (r3)
                v3 <= v2;

            if (r1 && in_valid) begin
                x_prev1 <= x;
                x_prev2 <= x_prev1;
                x_prev3 <= x_prev2;
                data1   <= fir_result;
            end
            if (r2 && v1)
                data2 <= data1;
            if (r3 && v2)
                data3 <= data2;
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
