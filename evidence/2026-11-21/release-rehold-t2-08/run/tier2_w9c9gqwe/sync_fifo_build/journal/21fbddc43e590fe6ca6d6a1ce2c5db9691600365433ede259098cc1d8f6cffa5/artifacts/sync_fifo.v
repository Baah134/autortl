`timescale 1ns/1ps
// @latency 1
module sync_fifo_core #(
    parameter WIDTH = 8,
    parameter DEPTH = 3
)(
    input  wire             clk,
    input  wire             rst,
    input  wire [WIDTH-1:0] in_data,
    input  wire             in_valid,
    output wire             in_ready,
    output wire [WIDTH-1:0] out_data,
    output wire             out_valid,
    input  wire             out_ready
);

    function integer bits_required;
        input integer max_value;
        integer value;
        begin
            bits_required = 1;
            value = max_value >> 1;
            while (value > 0) begin
                bits_required = bits_required + 1;
                value = value >> 1;
            end
        end
    endfunction

    localparam integer PTR_WIDTH = bits_required(DEPTH - 1);
    localparam integer COUNT_WIDTH = bits_required(DEPTH);
    localparam [PTR_WIDTH-1:0] LAST_ADDR = DEPTH - 1;
    localparam [COUNT_WIDTH-1:0] CAPACITY = DEPTH;

    reg [WIDTH-1:0] storage [0:DEPTH-1];
    reg [PTR_WIDTH-1:0] read_ptr;
    reg [PTR_WIDTH-1:0] write_ptr;
    reg [COUNT_WIDTH-1:0] occupancy;
    wire push;
    wire pop;

    assign out_valid = (occupancy != 0);
    assign in_ready = (occupancy < CAPACITY) || out_ready;
    assign out_data = storage[read_ptr];
    assign push = in_valid && in_ready;
    assign pop = out_valid && out_ready;

    always @(posedge clk) begin
        if (rst) begin
            read_ptr <= 0;
            write_ptr <= 0;
            occupancy <= 0;
        end else begin
            if (push) begin
                if (write_ptr == LAST_ADDR)
                    write_ptr <= 0;
                else
                    write_ptr <= write_ptr + 1'b1;
            end

            if (pop) begin
                if (read_ptr == LAST_ADDR)
                    read_ptr <= 0;
                else
                    read_ptr <= read_ptr + 1'b1;
            end

            if (push && !pop)
                occupancy <= occupancy + 1'b1;
            else if (pop && !push)
                occupancy <= occupancy - 1'b1;
        end
    end

    always @(posedge clk) begin
        if (!rst && push)
            storage[write_ptr] <= in_data;
    end

endmodule
`timescale 1ns/1ps
// @latency 1
// Inherited minimum accepted-transfer age from transparent typed child wiring; not measured timing.
module sync_fifo (
    input wire clk,
    input wire rst,
    input wire [7:0] in_data,
    input wire in_valid,
    output wire in_ready,
    output wire [7:0] out_data,
    output wire out_valid,
    input wire out_ready
);
    sync_fifo_core #( .WIDTH(8), .DEPTH(3) ) u_sync_fifo_core (
        .clk(clk),
        .rst(rst),
        .in_data(in_data),
        .in_valid(in_valid),
        .in_ready(in_ready),
        .out_data(out_data),
        .out_valid(out_valid),
        .out_ready(out_ready)
    );
endmodule
