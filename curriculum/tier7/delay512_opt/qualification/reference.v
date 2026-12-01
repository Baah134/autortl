`timescale 1ns/1ps
// @latency 512
// Reference: a 512 x 16 circular buffer in one block RAM, read-first. At each
// edge the word at ptr is read out (written 512 edges earlier) and replaced by
// din, then ptr advances.
module delay512 (
    input  wire        clk,
    input  wire [15:0] din,
    output reg  [15:0] dout
);
    reg [15:0] mem [0:511];
    reg [8:0]  ptr = 9'd0;

    always @(posedge clk) begin
        mem[ptr] <= din;
        dout <= mem[ptr];
        ptr <= ptr + 9'd1;
    end
endmodule
