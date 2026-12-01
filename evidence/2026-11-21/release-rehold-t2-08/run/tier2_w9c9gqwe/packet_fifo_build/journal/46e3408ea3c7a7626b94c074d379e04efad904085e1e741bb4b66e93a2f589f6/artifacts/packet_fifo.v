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
    output reg              out_valid,
    input  wire             out_ready
);

    function integer count_width;
        input integer capacity;
        integer remaining;
        begin
            count_width = 0;
            for (remaining = capacity; remaining > 0; remaining = remaining >> 1)
                count_width = count_width + 1;
        end
    endfunction

    localparam COUNT_WIDTH = count_width(DEPTH);
    localparam [COUNT_WIDTH-1:0] CAPACITY = DEPTH;

    reg [COUNT_WIDTH-1:0] occupancy;
    reg [WIDTH:0] slots [0:DEPTH-1];

    wire push;
    wire pop;

    assign in_ready = (occupancy < CAPACITY) || out_ready;
    assign push = in_valid && in_ready;
    assign pop = out_valid && out_ready;
    assign {out_last, out_data} = slots[0];

    always @(posedge clk) begin
        if (rst)
            occupancy <= {COUNT_WIDTH{1'b0}};
        else if (push && !pop)
            occupancy <= occupancy + 1'b1;
        else if (pop && !push)
            occupancy <= occupancy - 1'b1;
    end

    // Register whether the FIFO will be nonempty after this edge.
    always @(posedge clk) begin
        if (rst)
            out_valid <= 1'b0;
        else if (push)
            out_valid <= 1'b1;
        else if (pop)
            out_valid <= (occupancy != 1'b1);
    end

    genvar slot;
    generate
        for (slot = 0; slot < DEPTH; slot = slot + 1) begin : gen_slot
            localparam [COUNT_WIDTH-1:0] SLOT_INDEX = slot;
            localparam [COUNT_WIDTH-1:0] NEXT_INDEX = slot + 1;
            wire append_here;

            // Decode the occupancy after the pop using constant comparisons.
            assign append_here = push &&
                (pop ? (occupancy == NEXT_INDEX) : (occupancy == SLOT_INDEX));

            if (slot < DEPTH - 1) begin : gen_shift
                always @(posedge clk) begin
                    if (!rst) begin
                        if (append_here)
                            slots[slot] <= {in_last, in_data};
                        else if (pop)
                            slots[slot] <= slots[slot+1];
                    end
                end
            end else begin : gen_tail
                always @(posedge clk) begin
                    if (!rst && append_here)
                        slots[slot] <= {in_last, in_data};
                end
            end
        end
    endgenerate

endmodule

// @latency 1
module packet_fifo (
    input  wire       clk,
    input  wire       rst,
    input  wire [7:0] in_data,
    input  wire       in_last,
    input  wire       in_valid,
    output wire       in_ready,
    output wire [7:0] out_data,
    output wire       out_last,
    output wire       out_valid,
    input  wire       out_ready
);

    packet_fifo_core #(.WIDTH(8), .DEPTH(3)) u_packet_fifo_core (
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