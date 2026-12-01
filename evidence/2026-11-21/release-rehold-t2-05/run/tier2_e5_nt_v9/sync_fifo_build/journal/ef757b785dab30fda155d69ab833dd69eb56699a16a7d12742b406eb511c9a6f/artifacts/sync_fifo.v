`timescale 1ns/1ps
// A direct clocked in_ready output cannot preserve the contract. At full
// occupancy, in_ready must follow out_ready between rising edges so a
// simultaneous pop and push can occur on the next edge.
// Replan timing closure with the combinational ready path preserved.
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

    localparam COUNT_WIDTH = (DEPTH >= 8) ? 4 : (DEPTH >= 4) ? 3 :
                             (DEPTH >= 2) ? 2 : 1;
    localparam [COUNT_WIDTH-1:0] CAPACITY = DEPTH;

    reg [WIDTH-1:0] slots [0:DEPTH-1];
    reg [COUNT_WIDTH-1:0] occupancy;
    wire push;
    wire pop;

    assign out_valid = (occupancy != 0);
    assign in_ready  = (occupancy < CAPACITY) || out_ready;
    assign out_data  = slots[0];
    assign push      = in_valid && in_ready;
    assign pop       = out_valid && out_ready;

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
            wire append_here;

            // The first free slot after a pop is at occupancy minus one.
            assign append_here = push &&
                                 (pop ? (occupancy == NEXT_INDEX) :
                                        (occupancy == SLOT_INDEX));

            if (slot < DEPTH - 1) begin : gen_shift
                wire shift_here;

                assign shift_here = out_ready && (occupancy > NEXT_INDEX);

                always @(posedge clk) begin
                    if (!rst && (append_here || shift_here))
                        slots[slot] <= append_here ? in_data : slots[slot+1];
                end
            end else begin : gen_tail
                always @(posedge clk) begin
                    if (!rst && append_here)
                        slots[slot] <= in_data;
                end
            end
        end
    endgenerate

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