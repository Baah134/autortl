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
    localparam [COUNT_WIDTH-1:0] CAPACITY = DEPTH;

    (* ram_style = "distributed" *) reg [7:0] storage [0:DEPTH-1];
    reg [PTR_WIDTH-1:0] read_ptr;
    reg [PTR_WIDTH-1:0] write_ptr;
    reg [COUNT_WIDTH-1:0] occupancy;

    wire enqueue;
    wire dequeue;

    assign in_ready = (occupancy < CAPACITY);
    assign out_valid = (occupancy != {COUNT_WIDTH{1'b0}});
    assign out_data = out_valid ? storage[read_ptr] : 8'b0;
    assign enqueue = in_valid && in_ready;
    assign dequeue = out_valid && out_ready;

    always @(posedge clk) begin
        if (!rst && enqueue)
            storage[write_ptr] <= in_data;
    end

    always @(posedge clk) begin
        if (rst) begin
            read_ptr <= {PTR_WIDTH{1'b0}};
            write_ptr <= {PTR_WIDTH{1'b0}};
            occupancy <= {COUNT_WIDTH{1'b0}};
        end else begin
            if (enqueue)
                write_ptr <= (write_ptr == LAST_ADDR)
                             ? {PTR_WIDTH{1'b0}} : write_ptr + 1'b1;

            if (dequeue)
                read_ptr <= (read_ptr == LAST_ADDR)
                            ? {PTR_WIDTH{1'b0}} : read_ptr + 1'b1;

            case ({enqueue, dequeue})
                2'b10: occupancy <= occupancy + 1'b1;
                2'b01: occupancy <= occupancy - 1'b1;
                default: occupancy <= occupancy;
            endcase
        end
    end

endmodule