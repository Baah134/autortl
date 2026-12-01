`timescale 1ns/1ps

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
    localparam [COUNT_WIDTH-1:0] LAST_FREE_COUNT = DEPTH - 1;

    reg [COUNT_WIDTH-1:0] occupancy;
    reg full;
    wire [WIDTH-1:0] slot_data [0:DEPTH-1];
    wire push;
    wire pop;

    assign out_valid = (occupancy != 0);
    assign in_ready  = !full || out_ready;
    assign out_data  = slot_data[0];

    assign push = in_valid && in_ready;
    assign pop  = out_valid && out_ready;

    // Reset establishes the invariant full == (occupancy == DEPTH).
    // A push-only edge reaches capacity from DEPTH-1, and a pop-only
    // edge always leaves space. Replacement holds both occupancy and full.
    always @(posedge clk) begin
        if (rst) begin
            occupancy <= {COUNT_WIDTH{1'b0}};
            full      <= 1'b0;
        end else if (push && !pop) begin
            occupancy <= occupancy + 1'b1;
            if (occupancy == LAST_FREE_COUNT)
                full <= 1'b1;
        end else if (pop && !push) begin
            occupancy <= occupancy - 1'b1;
            full      <= 1'b0;
        end
    end

    genvar slot;
    generate
        for (slot = 0; slot < DEPTH; slot = slot + 1) begin : gen_slot
            localparam [COUNT_WIDTH-1:0] SLOT_INDEX = slot;
            localparam [COUNT_WIDTH-1:0] NEXT_INDEX = slot + 1;

            reg [WIDTH-1:0] payload;
            wire load_input;

            assign slot_data[slot] = payload;

            // Append at the first free slot after any retirement.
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