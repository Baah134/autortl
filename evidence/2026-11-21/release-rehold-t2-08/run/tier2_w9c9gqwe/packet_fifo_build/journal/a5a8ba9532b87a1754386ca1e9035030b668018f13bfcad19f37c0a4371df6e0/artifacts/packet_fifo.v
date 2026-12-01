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

    // Bit i is set when at least i+1 tuples are queued.
    reg [DEPTH-1:0] occupied;
    reg [WIDTH:0] slots [0:DEPTH-1];

    wire push;
    wire pop;
    wire [DEPTH+1:0] occupied_with_sentinels;
    wire [DEPTH-1:0] occupied_after_pop;
    wire [DEPTH:0] append_boundary;

    assign out_valid = occupied[0];
    assign in_ready = !occupied[DEPTH-1] || out_ready;
    assign push = in_valid && in_ready;
    assign pop = out_valid && out_ready;
    assign {out_last, out_data} = slots[0];

    assign occupied_with_sentinels = {1'b0, occupied, 1'b1};
    assign occupied_after_pop = occupied_with_sentinels[DEPTH+1:2];
    assign append_boundary = {pop ? occupied_after_pop : occupied, 1'b1};

    always @(posedge clk) begin
        if (rst)
            occupied <= {DEPTH{1'b0}};
        else if (push && !pop)
            occupied <= occupied_with_sentinels[DEPTH-1:0];
        else if (pop && !push)
            occupied <= occupied_after_pop;
    end

    genvar slot;
    generate
        for (slot = 0; slot < DEPTH; slot = slot + 1) begin : gen_slot
            wire append_here;

            // Append at the occupied-to-vacant boundary after any pop.
            assign append_here = push &&
                                 append_boundary[slot] &&
                                 !append_boundary[slot+1];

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