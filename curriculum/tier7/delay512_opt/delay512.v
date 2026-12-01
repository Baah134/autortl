`timescale 1ns/1ps
// @latency 512
// 512-cycle delay line for 16-bit samples: after every rising edge, dout is
// the din sampled 512 edges earlier. There is no reset; outputs are
// unspecified until 512 samples have entered.
// First design: a 512-stage shift register.
module delay512 (
    input  wire        clk,
    input  wire [15:0] din,
    output reg  [15:0] dout
);
    reg [15:0] taps [0:511];
    integer i;

    always @(posedge clk) begin
        taps[0] <= din;
        for (i = 1; i < 512; i = i + 1)
            taps[i] <= taps[i-1];
        dout <= taps[511];
    end
endmodule
