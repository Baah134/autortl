`timescale 1ns/1ps
// @latency 1
module bin2bcd14 (
    input  wire        clk,
    input  wire [13:0] bin,
    output reg  [15:0] bcd
);
    reg [15:0] bcd_work;
    integer i;

    always @(*) begin
        bcd_work = 16'd0;
        for (i = 13; i >= 0; i = i - 1) begin
            if (bcd_work[3:0] >= 4'd5)
                bcd_work[3:0] = bcd_work[3:0] + 4'd3;
            if (bcd_work[7:4] >= 4'd5)
                bcd_work[7:4] = bcd_work[7:4] + 4'd3;
            if (bcd_work[11:8] >= 4'd5)
                bcd_work[11:8] = bcd_work[11:8] + 4'd3;
            if (bcd_work[15:12] >= 4'd5)
                bcd_work[15:12] = bcd_work[15:12] + 4'd3;
            bcd_work = {bcd_work[14:0], bin[i]};
        end
    end

    always @(posedge clk) begin
        bcd <= bcd_work;
    end
endmodule