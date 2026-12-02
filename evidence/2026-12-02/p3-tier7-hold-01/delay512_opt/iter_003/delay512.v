`timescale 1ns/1ps
// @latency 512
module delay512 (
    input  wire        clk,
    input  wire [15:0] din,
    output reg  [15:0] dout
);
    reg [15:0] chains [0:15][0:31];
    integer i;

    always @(posedge clk) begin
        for (i = 0; i < 16; i = i + 1) begin
            chains[i][0] <= din;
            chains[i][31:1] <= chains[i][30:0];
        end
        dout <= chains[15][31];
    end
endmodule