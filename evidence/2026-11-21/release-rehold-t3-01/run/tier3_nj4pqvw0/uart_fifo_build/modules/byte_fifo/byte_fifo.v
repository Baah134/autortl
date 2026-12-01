`timescale 1ns/1ps
// @latency 1
module byte_fifo #(
    parameter DEPTH = 8
) (
    input  wire       clk,
    input  wire       rst,
    input  wire [7:0] in_data,
    input  wire       in_valid,
    output wire       in_ready,
    output wire [7:0] out_data,
    output wire       out_valid,
    input  wire       out_ready
);

    localparam ADDR_WIDTH = (DEPTH > 1) ? $clog2(DEPTH) : 1;
    localparam [ADDR_WIDTH-1:0] LAST_ADDR = DEPTH - 1;

    (* ram_style = "distributed" *) reg [7:0] byte_store [0:DEPTH-1];

    reg [ADDR_WIDTH-1:0] write_addr;
    reg [ADDR_WIDTH-1:0] read_addr;
    reg write_wrap;
    reg read_wrap;

    wire same_addr = (write_addr == read_addr);
    wire same_wrap = (write_wrap == read_wrap);
    wire enqueue = in_valid && in_ready;
    wire dequeue = out_valid && out_ready;

    // Address equality identifies the occupancy endpoints.
    assign in_ready = !(same_addr && !same_wrap);
    assign out_valid = !(same_addr && same_wrap);
    assign out_data = out_valid ? byte_store[read_addr] : 8'h00;

    always @(posedge clk) begin
        if (!rst && enqueue)
            byte_store[write_addr] <= in_data;
    end

    always @(posedge clk) begin
        if (rst) begin
            write_addr <= {ADDR_WIDTH{1'b0}};
            read_addr  <= {ADDR_WIDTH{1'b0}};
            write_wrap <= 1'b0;
            read_wrap  <= 1'b0;
        end else begin
            if (enqueue) begin
                if (write_addr == LAST_ADDR) begin
                    write_addr <= {ADDR_WIDTH{1'b0}};
                    write_wrap <= ~write_wrap;
                end else begin
                    write_addr <= write_addr + 1'b1;
                end
            end

            if (dequeue) begin
                if (read_addr == LAST_ADDR) begin
                    read_addr <= {ADDR_WIDTH{1'b0}};
                    read_wrap <= ~read_wrap;
                end else begin
                    read_addr <= read_addr + 1'b1;
                end
            end
        end
    end

endmodule