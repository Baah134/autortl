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

    reg  [DEPTH-1:0] occupied;
    wire [DEPTH+1:0] padded_occupied;
    wire [DEPTH-1:0] after_pop;
    wire [DEPTH:0] append_prefix;
    wire [WIDTH-1:0] slots [0:DEPTH-1];
    wire push;
    wire pop;

    assign out_valid = occupied[0];
    assign in_ready = !occupied[DEPTH-1] || out_ready;
    assign out_data = slots[0];
    assign push = in_valid && in_ready;
    assign pop = out_valid && out_ready;

    // The end bits supply the values shifted in at the head and tail.
    assign padded_occupied = {1'b0, occupied, 1'b1};
    assign after_pop = pop ? padded_occupied[DEPTH+1:2] : occupied;
    assign append_prefix = {after_pop, 1'b1};

    always @(posedge clk) begin
        if (rst)
            occupied <= {DEPTH{1'b0}};
        else if (push && !pop)
            occupied <= padded_occupied[DEPTH-1:0];
        else if (pop && !push)
            occupied <= padded_occupied[DEPTH+1:2];
    end

    genvar slot;
    generate
        for (slot = 0; slot < DEPTH; slot = slot + 1) begin : g_slot
            reg [WIDTH-1:0] payload;
            wire write_slot;

            // The first empty slot follows the occupied prefix after retirement.
            assign write_slot = push && append_prefix[slot] &&
                                !append_prefix[slot+1];
            assign slots[slot] = payload;

            if (slot < DEPTH - 1) begin : g_shift
                always @(posedge clk) begin
                    if (!rst) begin
                        if (write_slot)
                            payload <= in_data;
                        else if (pop && occupied[slot+1])
                            payload <= slots[slot+1];
                    end
                end
            end else begin : g_tail
                always @(posedge clk) begin
                    if (!rst && write_slot)
                        payload <= in_data;
                end
            end
        end
    endgenerate

endmodule

// @latency 1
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
    sync_fifo_core #(.WIDTH(8), .DEPTH(3)) u_sync_fifo_core (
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