`timescale 1ns/1ps

// At full occupancy, in_ready must follow out_ready between rising edges.
// A direct clk register output would miss those transitions and change which
// transfers are accepted. Please replan the timing fix around the required
// combinational ready path.

// @latency 1
module sync_fifo_core #(
    parameter WIDTH = 8,
    parameter DEPTH = 3
) (
    input  wire             clk,
    input  wire             rst,
    input  wire [WIDTH-1:0] in_data,
    input  wire             in_valid,
    output wire             in_ready,
    output wire [WIDTH-1:0] out_data,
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

    localparam integer COUNT_WIDTH = count_width(DEPTH);
    localparam [COUNT_WIDTH-1:0] CAPACITY = DEPTH;

    reg [COUNT_WIDTH-1:0] occupancy;
    wire [WIDTH-1:0] slot_data [0:DEPTH-1];
    wire push;
    wire pop;

    assign out_valid = (occupancy != 0);
    assign in_ready  = (occupancy < CAPACITY) || out_ready;
    assign out_data  = slot_data[0];

    assign push = in_valid && in_ready;
    assign pop  = out_valid && out_ready;

    always @(posedge clk) begin
        if (rst)
            occupancy <= {COUNT_WIDTH{1'b0}};
        else if (push && !pop)
            occupancy <= occupancy + 1'b1;
        else if (pop && !push)
            occupancy <= occupancy - 1'b1;
    end

    genvar slot;
    generate
        for (slot = 0; slot < DEPTH; slot = slot + 1) begin : gen_slot
            localparam [COUNT_WIDTH-1:0] SLOT_INDEX = slot;
            localparam [COUNT_WIDTH-1:0] NEXT_INDEX = slot + 1;

            reg [WIDTH-1:0] payload;
            wire load_input;

            assign slot_data[slot] = payload;

            // Decode the occupancy after a possible pop using constant compares.
            assign load_input = push &&
                                (pop ? (occupancy == NEXT_INDEX) :
                                       (occupancy == SLOT_INDEX));

            if (slot < DEPTH - 1) begin : gen_shift
                always @(posedge clk) begin
                    if (!rst) begin
                        if (load_input)
                            payload <= in_data;
                        else if (pop && (occupancy > NEXT_INDEX))
                            payload <= slot_data[slot + 1];
                    end
                end
            end else begin : gen_tail
                always @(posedge clk) begin
                    if (!rst && load_input)
                        payload <= in_data;
                end
            end
        end
    endgenerate

endmodule

// @latency 1
module sync_fifo (
    input  wire       clk,
    input  wire       rst,
    input  wire [7:0] in_data,
    input  wire       in_valid,
    output wire       in_ready,
    output wire [7:0] out_data,
    output wire       out_valid,
    input  wire       out_ready
);

    sync_fifo_core #(
        .WIDTH(8),
        .DEPTH(3)
    ) u_sync_fifo_core (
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