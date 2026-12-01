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

    reg signed [7:0] prior1;
    reg signed [7:0] prior2;
    reg signed [7:0] prior3;

    reg v1;
    reg v2;
    reg v3;
    reg signed [12:0] data1;
    reg signed [12:0] data2;
    reg signed [12:0] data3;

    wire r1;
    wire r2;
    wire r3;
    wire signed [12:0] x_ext;
    wire signed [12:0] prior1_ext;
    wire signed [12:0] prior2_ext;
    wire signed [12:0] prior3_ext;
    wire signed [12:0] tap0;
    wire signed [12:0] tap1;
    wire signed [12:0] tap2;
    wire signed [12:0] tap3;
    wire signed [12:0] fir_result;

    assign r3 = !v3 || out_ready;
    assign r2 = !v2 || r3;
    assign r1 = !v1 || r2;
    assign in_ready = r1;
    assign out_valid = v3;
    assign out_data = data3;

    assign x_ext = x;
    assign prior1_ext = prior1;
    assign prior2_ext = prior2;
    assign prior3_ext = prior3;

    assign tap0 = (x_ext <<< 1) + x_ext;
    assign tap1 = (prior1_ext <<< 2) + prior1_ext;
    assign tap2 = (prior2_ext <<< 3) - prior2_ext;
    assign tap3 = prior3_ext <<< 1;
    assign fir_result = (tap0 - tap1) + (tap2 - tap3);

    always @(posedge clk) begin
        if (rst) begin
            prior1 <= 8'sd0;
            prior2 <= 8'sd0;
            prior3 <= 8'sd0;
            v1 <= 1'b0;
            v2 <= 1'b0;
            v3 <= 1'b0;
        end else begin
            if (r1) begin
                v1 <= in_valid;
                if (in_valid) begin
                    data1 <= fir_result;
                    prior1 <= x;
                    prior2 <= prior1;
                    prior3 <= prior2;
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
