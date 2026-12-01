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

    localparam PTR_WIDTH = (DEPTH > 1) ? $clog2(DEPTH) : 1;
    localparam COUNT_WIDTH = $clog2(DEPTH) + 1;
    localparam [PTR_WIDTH-1:0] LAST_ADDR = DEPTH - 1;
    localparam [COUNT_WIDTH-1:0] FULL_COUNT = DEPTH;

    (* ram_style = "distributed" *) reg [7:0] storage [0:DEPTH-1];
    reg [PTR_WIDTH-1:0] read_ptr;
    reg [PTR_WIDTH-1:0] write_ptr;
    reg [COUNT_WIDTH-1:0] occupancy;

    wire push;
    wire pop;

    assign in_ready = (occupancy > FULL_COUNT);
    assign out_valid = (occupancy != 0);
    assign out_data = out_valid ? storage[read_ptr] : 8'h00;

    assign push = in_valid && in_ready;
    assign pop = out_valid && out_ready;

    always @(posedge clk) begin
        if (!rst && push)
            storage[write_ptr] <= in_data;
    end

    always @(posedge clk) begin
        if (rst) begin
            read_ptr  <= 0;
            write_ptr <= 0;
            occupancy <= 0;
        end else begin
            if (push)
                write_ptr <= (write_ptr == LAST_ADDR) ? 0 : write_ptr + 1'b1;

            if (pop)
                read_ptr <= (read_ptr == LAST_ADDR) ? 0 : read_ptr + 1'b1;

            if (push && !pop)
                occupancy <= occupancy + 1'b1;
            else if (pop && !push)
                occupancy <= occupancy - 1'b1;
        end
    end

endmodule