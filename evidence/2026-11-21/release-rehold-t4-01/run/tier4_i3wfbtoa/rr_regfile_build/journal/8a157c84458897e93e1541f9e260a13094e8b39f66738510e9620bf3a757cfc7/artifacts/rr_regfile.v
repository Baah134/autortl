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
    reg [3:0] grant_q;
    reg       wr_en_q;
    reg [2:0] wr_addr_q;
    reg [7:0] wr_data_q;

    reg  [3:0] priority_mask;
    wire [3:0] masked_req;
    wire [3:0] eligible_req;
    wire [3:0] next_grant;

    reg [1:0] next_last;
    reg [2:0] next_addr;
    reg [7:0] next_data;

    assign grant   = grant_q;
    assign wr_en   = wr_en_q;
    assign wr_addr = wr_addr_q;
    assign wr_data = wr_data_q;

    always @(*) begin
        priority_mask = 4'b0000;
        case (last)
            2'd0: priority_mask = 4'b1110;
            2'd1: priority_mask = 4'b1100;
            2'd2: priority_mask = 4'b1000;
            default: priority_mask = 4'b0000;
        endcase
    end

    assign masked_req   = req & priority_mask;
    assign eligible_req = (|masked_req) ? masked_req : req;

    assign next_grant[0] = eligible_req[0];
    assign next_grant[1] = eligible_req[1] & ~eligible_req[0];
    assign next_grant[2] = eligible_req[2] & ~(|eligible_req[1:0]);
    assign next_grant[3] = eligible_req[3] & ~(|eligible_req[2:0]);

    always @(*) begin
        next_last = last;
        next_addr = 3'b000;
        next_data = 8'b0;
        case (next_grant)
            4'b0001: begin
                next_last = 2'd0;
                next_addr = addr0;
                next_data = data0;
            end
            4'b0010: begin
                next_last = 2'd1;
                next_addr = addr1;
                next_data = data1;
            end
            4'b0100: begin
                next_last = 2'd2;
                next_addr = addr2;
                next_data = data2;
            end
            4'b1000: begin
                next_last = 2'd3;
                next_addr = addr3;
                next_data = data3;
            end
            default: begin
                next_last = last;
                next_addr = 3'b000;
                next_data = 8'b0;
            end
        endcase
    end

    always @(posedge clk) begin
        if (rst) begin
            last      <= 2'd3;
            grant_q   <= 4'b0000;
            wr_en_q   <= 1'b0;
            wr_addr_q <= 3'b000;
            wr_data_q <= 8'b0;
        end else begin
            last      <= next_last;
            grant_q   <= next_grant;
            wr_en_q   <= |next_grant;
            wr_addr_q <= next_addr;
            wr_data_q <= next_data;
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
    (* ram_style = "distributed" *) reg [7:0] mem [0:7];
    reg  [7:0] valid;
    reg  [7:0] rd_data_reg;
    wire       write_commit;
    wire [7:0] ram_read;

    assign write_commit = wr_en & ~rst;
    assign ram_read = mem[rd_addr];
    assign rd_data = rd_data_reg;

    always @(posedge clk) begin
        if (write_commit)
            mem[wr_addr] <= wr_data;
    end

    always @(posedge clk) begin
        if (rst) begin
            valid       <= 8'b0;
            rd_data_reg <= 8'b0;
        end else begin
            // Sample the RAM byte and validity before this edge's write.
            rd_data_reg <= valid[rd_addr] ? ram_read : 8'b0;
            if (write_commit)
                valid[wr_addr] <= 1'b1;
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