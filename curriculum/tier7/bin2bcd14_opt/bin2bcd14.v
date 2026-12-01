`timescale 1ns/1ps
// @latency 1
// Binary to BCD: bin (0..9999) to four decimal digits, registered.
// Inputs above 9999 give the digits of bin mod 10000.
// First design: the digits come from the / and % operators.
module bin2bcd14 (
    input  wire        clk,
    input  wire [13:0] bin,
    output reg  [15:0] bcd
);
    always @(posedge clk) begin
        bcd[3:0]   <= bin % 10;
        bcd[7:4]   <= (bin / 10) % 10;
        bcd[11:8]  <= (bin / 100) % 10;
        bcd[15:12] <= (bin / 1000) % 10;
    end
endmodule
