`timescale 1ns/1ps
// @latency 1
// Reference: double dabble (shift and add 3) on 14 bits. Five BCD digits come
// out for inputs up to 16383; the top digit is dropped, which is bin mod 10000.
module bin2bcd14 (
    input  wire        clk,
    input  wire [13:0] bin,
    output reg  [15:0] bcd
);
    reg [33:0] s;  // 20 BCD bits above 14 binary bits
    integer i;

    always @(*) begin
        s = {20'd0, bin};
        for (i = 0; i < 14; i = i + 1) begin
            if (s[17:14] > 4) s[17:14] = s[17:14] + 4'd3;
            if (s[21:18] > 4) s[21:18] = s[21:18] + 4'd3;
            if (s[25:22] > 4) s[25:22] = s[25:22] + 4'd3;
            if (s[29:26] > 4) s[29:26] = s[29:26] + 4'd3;
            if (s[33:30] > 4) s[33:30] = s[33:30] + 4'd3;
            s = s << 1;
        end
    end

    always @(posedge clk)
        bcd <= s[29:14];
endmodule
