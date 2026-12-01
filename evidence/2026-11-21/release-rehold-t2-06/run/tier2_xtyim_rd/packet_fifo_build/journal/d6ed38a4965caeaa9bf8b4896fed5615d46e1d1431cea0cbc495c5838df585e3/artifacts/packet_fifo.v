`timescale 1ns/1ps
// @latency 1
module packet_fifo_core #(
    parameter WIDTH = 8,
    parameter DEPTH = 3
) (
    input  wire             clk,
    input  wire             rst,
    input  wire [WIDTH-1:0] in_data,
    input  wire             in_last,
    input  wire             in_valid,
    output wire             in_ready,
    output wire [WIDTH-1:0] out_data,
    output wire             out_last,
    output wire             out_valid,
    input  wire             out_ready
);

    function integer ceil_log2;
        input integer value;
        integer remaining;
        begin
            ceil_log2 = 0;
            for (remaining = value - 1; remaining > 0; remaining = remaining >> 1)
                ceil_log2 = ceil_log2 + 1;
        end
    endfunction

    localparam PTR_WIDTH = (DEPTH == 1) ? 1 : ceil_log2(DEPTH);
    localparam COUNT_WIDTH = ceil_log2(DEPTH + 1);
    localparam [PTR_WIDTH-1:0] LAST_ADDR = DEPTH - 1;
    localparam [COUNT_WIDTH-1:0] CAPACITY = DEPTH;

    reg [WIDTH:0] storage [0:DEPTH-1];
    reg [PTR_WIDTH-1:0] read_ptr;
    reg [PTR_WIDTH-1:0] write_ptr;
    reg [COUNT_WIDTH-1:0] occupancy;

    wire push;
    wire pop;

    assign out_valid = (occupancy != {COUNT_WIDTH{1'b0}});
    assign in_ready = (occupancy < CAPACITY) || out_ready;
    assign push = in_valid && in_ready;
    assign pop = out_valid && out_ready;
    assign {out_last, out_data} = storage[read_ptr];

    always @(posedge clk) begin
        if (rst) begin
            read_ptr  <= {PTR_WIDTH{1'b0}};
            write_ptr <= {PTR_WIDTH{1'b0}};
            occupancy <= {COUNT_WIDTH{1'b0}};
        end else begin
            if (push) begin
                storage[write_ptr] <= {in_last, in_data};
                if (write_ptr == LAST_ADDR)
                    write_ptr <= {PTR_WIDTH{1'b0}};
                else
                    write_ptr <= write_ptr + 1'b1;
            end

            if (pop) begin
                if (read_ptr == LAST_ADDR)
                    read_ptr <= {PTR_WIDTH{1'b0}};
                else
                    read_ptr <= read_ptr + 1'b1;
            end

            if (push && !pop)
                occupancy <= occupancy + 1'b1;
            else if (pop && !push)
                occupancy <= occupancy - 1'b1;
        end
    end

endmodule
`timescale 1ns/1ps
// @latency 1
// Inherited minimum accepted-transfer age from transparent typed child wiring; not measured timing.
module packet_fifo (
    input wire clk,
    input wire rst,
    input wire [7:0] in_data,
    input wire in_last,
    input wire in_valid,
    output wire in_ready,
    output wire [7:0] out_data,
    output wire out_last,
    output wire out_valid,
    input wire out_ready
);
    packet_fifo_core #( .WIDTH(8), .DEPTH(3) ) u_packet_fifo_core (
        .clk(clk),
        .rst(rst),
        .in_data(in_data),
        .in_last(in_last),
        .in_valid(in_valid),
        .in_ready(in_ready),
        .out_data(out_data),
        .out_last(out_last),
        .out_valid(out_valid),
        .out_ready(out_ready)
    );
endmodule
