`timescale 1ns/1ps
// @latency 512
module delay512 (
    input  wire        clk,
    input  wire [15:0] din,
    output reg  [15:0] dout
);
    reg [15:0] mem [0:511];
    reg [8:0] wr_ptr;

    always @(posedge clk) begin
        mem[wr_ptr] <= din;
        dout <= mem[wr_ptr];
        wr_ptr <= wr_ptr + 9'd1;
    end
endmodule