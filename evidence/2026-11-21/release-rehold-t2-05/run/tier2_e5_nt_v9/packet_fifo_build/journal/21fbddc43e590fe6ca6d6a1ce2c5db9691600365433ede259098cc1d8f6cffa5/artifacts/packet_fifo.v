`timescale 1ns/1ps
// @latency 1
module packet_fifo_core #(
    parameter WIDTH = 8,
    parameter DEPTH = 3
) (
    input  wire               clk,
    input  wire               rst,
    input  wire [WIDTH-1:0]   in_data,
    input  wire               in_last,
    input  wire               in_valid,
    output wire               in_ready,
    output wire [WIDTH-1:0]   out_data,
    output wire               out_last,
    output wire               out_valid,
    input  wire               out_ready
);

    function integer bits_for;
        input integer max_value;
        integer value;
        begin
            bits_for = 1;
            for (value = max_value >> 1; value > 0; value = value >> 1)
                bits_for = bits_for + 1;
        end
    endfunction

    localparam PTR_WIDTH = bits_for(DEPTH - 1);
    localparam COUNT_WIDTH = bits_for(DEPTH);
    localparam [PTR_WIDTH-1:0] LAST_SLOT = DEPTH - 1;
    localparam [COUNT_WIDTH-1:0] CAPACITY = DEPTH;

    reg [WIDTH:0] entries [0:DEPTH-1];
    reg [PTR_WIDTH-1:0] read_ptr;
    reg [PTR_WIDTH-1:0] write_ptr;
    reg [COUNT_WIDTH-1:0] occupancy;
    wire push;
    wire pop;

    assign out_valid = (occupancy != 0);
    assign in_ready = (occupancy < CAPACITY) || out_ready;
    assign push = in_valid && in_ready;
    assign pop = out_valid && out_ready;
    assign {out_last, out_data} = entries[read_ptr];

    always @(posedge clk) begin
        if (rst) begin
            read_ptr  <= {PTR_WIDTH{1'b0}};
            write_ptr <= {PTR_WIDTH{1'b0}};
            occupancy <= {COUNT_WIDTH{1'b0}};
        end else begin
            if (push) begin
                entries[write_ptr] <= {in_last, in_data};
                if (write_ptr == LAST_SLOT)
                    write_ptr <= {PTR_WIDTH{1'b0}};
                else
                    write_ptr <= write_ptr + 1'b1;
            end

            if (pop) begin
                if (read_ptr == LAST_SLOT)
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
