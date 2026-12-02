`timescale 1ns/1ps
// @latency 1
module mac_dsp (
    input  wire        clk,
    input  wire        rst,
    input  wire        en,
    input  wire        clr,
    input  wire [15:0] a,
    input  wire [15:0] b,
    output reg  [39:0] acc
);
    wire [31:0] product;
    wire [19:0] low_sum;
    wire [19:0] high_sum;
    wire [39:0] acc_base;

    assign product = a * b;
    assign acc_base = clr ? 40'd0 : acc;
    assign low_sum = {1'b0, acc_base[19:0]} + {1'b0, product[19:0]};
    assign high_sum = {1'b0, acc_base[39:20]} +
                      {1'b0, product[31:20]} +
                      low_sum[20];

    always @(posedge clk) begin
        if (rst)
            acc <= 40'd0;
        else if (en)
            acc <= {high_sum[19:0], low_sum[19:0]};
    end
endmodule