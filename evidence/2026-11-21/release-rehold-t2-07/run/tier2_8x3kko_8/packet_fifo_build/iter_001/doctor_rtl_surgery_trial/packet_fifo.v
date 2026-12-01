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

    reg  [COUNT_WIDTH-1:0] occupancy;
    reg  out_valid_reg;
    wire [WIDTH:0] slots [0:DEPTH-1];
    wire [WIDTH:0] incoming_tuple;
    wire push;
    wire pop;

    assign out_valid = out_valid_reg;
    assign in_ready = (occupancy < CAPACITY) || out_ready;
    assign {out_last, out_data} = slots[0];
    assign incoming_tuple = {in_last, in_data};

    assign push = in_valid && in_ready;
    assign pop = out_valid && out_ready;

    always @(posedge clk) begin
        if (rst) begin
            occupancy <= 0;
            out_valid_reg <= 1'b0;
        end else if (push && !pop) begin
            occupancy <= occupancy + 1'b1;
            out_valid_reg <= 1'b1;
        end else if (pop && !push) begin
            occupancy <= occupancy - 1'b1;
            out_valid_reg <= (occupancy != 1'b1);
        end
    end

    genvar slot;
    generate
        for (slot = 0; slot < DEPTH; slot = slot + 1) begin : gen_slot
            localparam [COUNT_WIDTH-1:0] SLOT_INDEX = slot;
            localparam [COUNT_WIDTH-1:0] NEXT_INDEX = slot + 1;

            reg [WIDTH:0] tuple_reg;
            wire write_slot;

            // Decode occupancy - pop with constant comparisons.
            assign write_slot = push && (pop ? (occupancy == NEXT_INDEX)
                                             : (occupancy == SLOT_INDEX));
            assign slots[slot] = tuple_reg;

            if (slot < DEPTH - 1) begin : has_next
                always @(posedge clk) begin
                    if (!rst) begin
                        if (write_slot)
                            tuple_reg <= incoming_tuple;
                        else if (pop && (occupancy > NEXT_INDEX))
                            tuple_reg <= slots[slot + 1];
                    end
                end
            end else begin : tail
                always @(posedge clk) begin
                    if (!rst && write_slot)
                        tuple_reg <= incoming_tuple;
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