`timescale 1ns/1ps
// @latency 512
module delay512 (
    input  wire        clk,
    input  wire [15:0] din,
    output reg  [15:0] dout
);
    reg [15:0] block_mem [0:15];
    reg [15:0] delay_chain [0:31];
    reg [3:0] block_index;
    reg [4:0] sample_index;
    reg [15:0] selected_sample;
    integer i;

    always @(posedge clk) begin
        block_mem[block_index] <= din;
        selected_sample <= block_mem[block_index];

        if (sample_index == 5'd31) begin
            sample_index <= 5'd0;
            block_index <= block_index + 1'b1;
        end else begin
            sample_index <= sample_index + 1'b1;
        end

        delay_chain[0] <= selected_sample;
        for (i = 1; i < 32; i = i + 1)
            delay_chain[i] <= delay_chain[i-1];
        dout <= delay_chain[31];
    end
endmodule