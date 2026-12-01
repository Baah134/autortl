`timescale 1ns/1ps
// @latency 1
module rr_arbiter4 (
    input  wire       clk,
    input  wire       rst,
    input  wire [3:0] req,
    input  wire [2:0] addr0,
    input  wire [7:0] data0,
    input  wire [2:0] addr1,
    input  wire [7:0] data1,
    input  wire [2:0] addr2,
    input  wire [7:0] data2,
    input  wire [2:0] addr3,
    input  wire [7:0] data3,
    output wire [3:0] grant,
    output wire       wr_en,
    output wire [2:0] wr_addr,
    output wire [7:0] wr_data
);

    reg [1:0] last;
    reg [3:0] grant_reg;
    reg       wr_en_reg;
    reg [2:0] wr_addr_reg;
    reg [7:0] wr_data_reg;

    reg [1:0] winner;
    reg [2:0] winner_addr;
    reg [7:0] winner_data;

    assign grant   = grant_reg;
    assign wr_en   = wr_en_reg;
    assign wr_addr = wr_addr_reg;
    assign wr_data = wr_data_reg;

    always @(*) begin
        winner = last;
        case (last)
            2'd0: begin
                if      (req[1]) winner = 2'd1;
                else if (req[2]) winner = 2'd2;
                else if (req[3]) winner = 2'd3;
            end
            2'd1: begin
                if      (req[2]) winner = 2'd2;
                else if (req[3]) winner = 2'd3;
                else if (req[0]) winner = 2'd0;
            end
            2'd2: begin
                if      (req[3]) winner = 2'd3;
                else if (req[0]) winner = 2'd0;
                else if (req[1]) winner = 2'd1;
            end
            2'd3: begin
                if      (req[0]) winner = 2'd0;
                else if (req[1]) winner = 2'd1;
                else if (req[2]) winner = 2'd2;
            end
        endcase
    end

    always @(*) begin
        winner_addr = 3'd0;
        winner_data = 8'd0;
        case (winner)
            2'd0: begin
                winner_addr = addr0;
                winner_data = data0;
            end
            2'd1: begin
                winner_addr = addr1;
                winner_data = data1;
            end
            2'd2: begin
                winner_addr = addr2;
                winner_data = data2;
            end
            2'd3: begin
                winner_addr = addr3;
                winner_data = data3;
            end
        endcase
    end

    always @(posedge clk) begin
        if (rst) begin
            last        <= 2'd3;
            grant_reg   <= 4'b0000;
            wr_en_reg   <= 1'b0;
            wr_addr_reg <= 3'd0;
            wr_data_reg <= 8'd0;
        end else if (|req) begin
            last        <= winner;
            grant_reg   <= 4'b0001 << winner;
            wr_en_reg   <= 1'b1;
            wr_addr_reg <= winner_addr;
            wr_data_reg <= winner_data;
        end else begin
            grant_reg   <= 4'b0000;
            wr_en_reg   <= 1'b0;
            wr_addr_reg <= 3'd0;
            wr_data_reg <= 8'd0;
        end
    end

endmodule