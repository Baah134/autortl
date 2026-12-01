`timescale 1ns/1ps

// Replanning required. When the FIFO is full, in_ready must follow
// out_ready between rising edges. A direct register output cannot
// preserve that behavior. The supplied RTL is preserved.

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

    localparam COUNT_WIDTH = ceil_log2(DEPTH + 1);
    localparam [COUNT_WIDTH-1:0] CAPACITY = DEPTH;

    reg [COUNT_WIDTH-1:0] occupancy;
    wire [WIDTH:0] slot_data [0:DEPTH-1];
    wire push;
    wire pop;

    assign out_valid = (occupancy != {COUNT_WIDTH{1'b0}});
    assign in_ready = (occupancy < CAPACITY) || out_ready;
    assign push = in_valid && in_ready;
    assign pop = out_valid && out_ready;
    assign {out_last, out_data} = slot_data[0];

    always @(posedge clk) begin
        if (rst)
            occupancy <= {COUNT_WIDTH{1'b0}};
        else if (push && !pop)
            occupancy <= occupancy + 1'b1;
        else if (pop && !push)
            occupancy <= occupancy - 1'b1;
    end

    genvar slot_index;
    generate
        for (slot_index = 0; slot_index < DEPTH; slot_index = slot_index + 1) begin : slots
            localparam [COUNT_WIDTH-1:0] INDEX = slot_index;
            localparam [COUNT_WIDTH-1:0] NEXT_INDEX = slot_index + 1;

            reg [WIDTH:0] payload;
            wire load_input;

            // A pop frees one position before the incoming tuple is appended.
            assign load_input = push &&
                                (pop ? (occupancy == NEXT_INDEX)
                                     : (occupancy == INDEX));
            assign slot_data[slot_index] = payload;

            if (slot_index < DEPTH - 1) begin : with_successor
                wire shift_down;
                assign shift_down = pop && (occupancy > NEXT_INDEX);

                always @(posedge clk) begin
                    if (!rst) begin
                        if (load_input)
                            payload <= {in_last, in_data};
                        else if (shift_down)
                            payload <= slot_data[slot_index + 1];
                    end
                end
            end else begin : tail
                always @(posedge clk) begin
                    if (!rst && load_input)
                        payload <= {in_last, in_data};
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