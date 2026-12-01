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

// @latency 1
module regfile8x8 (
    input  wire       clk,
    input  wire       rst,
    input  wire       wr_en,
    input  wire [2:0] wr_addr,
    input  wire [7:0] wr_data,
    input  wire [2:0] rd_addr,
    output wire [7:0] rd_data
);

    (* ram_style = "distributed" *) reg [7:0] payload [0:7];
    reg  [7:0] valid_words;
    reg  [7:0] rd_data_reg;
    wire [7:0] rd_payload;
    wire       write_enable;

    assign write_enable = wr_en && !rst;
    assign rd_payload   = payload[rd_addr];
    assign rd_data      = rd_data_reg;

    always @(posedge clk) begin
        if (write_enable)
            payload[wr_addr] <= wr_data;
    end

    always @(posedge clk) begin
        if (rst) begin
            valid_words <= 8'b0;
            rd_data_reg <= 8'b0;
        end else begin
            // Sample both payload and validity before the same-edge write.
            rd_data_reg <= valid_words[rd_addr] ? rd_payload : 8'b0;
            if (write_enable)
                valid_words[wr_addr] <= 1'b1;
        end
    end

endmodule

module rr_regfile (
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
    input  wire [2:0] rd_addr,
    output wire [3:0] grant,
    output wire [7:0] rd_data
);

    wire       w_rr_arbiter4_wr_en;
    wire [2:0] w_rr_arbiter4_wr_addr;
    wire [7:0] w_rr_arbiter4_wr_data;

    rr_arbiter4 u_rr_arbiter4 (
        .clk(clk),
        .rst(rst),
        .req(req),
        .addr0(addr0),
        .data0(data0),
        .addr1(addr1),
        .data1(data1),
        .addr2(addr2),
        .data2(data2),
        .addr3(addr3),
        .data3(data3),
        .grant(grant),
        .wr_en(w_rr_arbiter4_wr_en),
        .wr_addr(w_rr_arbiter4_wr_addr),
        .wr_data(w_rr_arbiter4_wr_data)
    );

    regfile8x8 u_regfile8x8 (
        .clk(clk),
        .rst(rst),
        .wr_en(w_rr_arbiter4_wr_en),
        .wr_addr(w_rr_arbiter4_wr_addr),
        .wr_data(w_rr_arbiter4_wr_data),
        .rd_addr(rd_addr),
        .rd_data(rd_data)
    );

endmodule