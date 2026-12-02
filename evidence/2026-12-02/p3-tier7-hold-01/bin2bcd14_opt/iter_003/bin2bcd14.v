`timescale 1ns/1ps
// @latency 1
module bin2bcd14 (
    input  wire        clk,
    input  wire [13:0] bin,
    output reg  [15:0] bcd
);
    reg [15:0] bcd_work;
    reg [3:0] digit;
    integer i;

    always @(*) begin
        bcd_work = 16'd0;
        digit = 4'd0;
        for (i = 13; i >= 0; i = i - 1) begin
            digit = bcd_work[3:0];
            bcd_work[3:0] = {
                digit[3] | (digit[2] & digit[1]),
                digit[2] ^ (digit[2] & digit[1]),
                digit[1] ^ (digit[2] & digit[1]),
                digit[0]
            };

            digit = bcd_work[7:4];
            bcd_work[7:4] = {
                digit[3] | (digit[2] & digit[1]),
                digit[2] ^ (digit[2] & digit[1]),
                digit[1] ^ (digit[2] & digit[1]),
                digit[0]
            };

            digit = bcd_work[11:8];
            bcd_work[11:8] = {
                digit[3] | (digit[2] & digit[1]),
                digit[2] ^ (digit[2] & digit[1]),
                digit[1] ^ (digit[2] & digit[1]),
                digit[0]
            };

            digit = bcd_work[15:12];
            bcd_work[15:12] = {
                digit[3] | (digit[2] & digit[1]),
                digit[2] ^ (digit[2] & digit[1]),
                digit[1] ^ (digit[2] & digit[1]),
                digit[0]
            };

            bcd_work = {bcd_work[14:0], bin[i]};
        end
    end

    always @(posedge clk) begin
        bcd <= bcd_work;
    end
endmodule