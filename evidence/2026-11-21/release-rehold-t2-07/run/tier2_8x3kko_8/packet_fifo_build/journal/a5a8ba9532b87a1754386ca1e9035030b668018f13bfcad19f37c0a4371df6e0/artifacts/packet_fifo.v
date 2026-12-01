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

    reg  [DEPTH-1:0] occupied;
    wire [WIDTH:0] slots [0:DEPTH-1];
    wire [WIDTH:0] incoming_tuple;
    wire push;
    wire pop;
    wire push_only;
    wire pop_only;
    wire replace_tail;

    assign out_valid = occupied[0];
    assign in_ready = !occupied[DEPTH-1] || out_ready;
    assign {out_last, out_data} = slots[0];
    assign incoming_tuple = {in_last, in_data};

    assign push = in_valid && in_ready;
    assign pop = out_valid && out_ready;
    assign push_only = push && !pop;
    assign pop_only = pop && !push;
    assign replace_tail = push && pop;

    genvar slot;
    generate
        for (slot = 0; slot < DEPTH; slot = slot + 1) begin : gen_slot
            reg [WIDTH:0] tuple_reg;
            wire prev_occupied;
            wire next_occupied;
            wire first_clear;
            wire last_set;
            wire append_slot;
            wire write_slot;

            if (slot == 0) begin : head
                assign prev_occupied = 1'b1;
            end else begin : has_prev
                assign prev_occupied = occupied[slot-1];
            end

            if (slot < DEPTH - 1) begin : has_next
                wire shift_slot;

                assign next_occupied = occupied[slot+1];
                assign shift_slot = pop && next_occupied;

                always @(posedge clk) begin
                    if (!rst && (shift_slot || write_slot))
                        tuple_reg <= shift_slot ? slots[slot+1] : incoming_tuple;
                end
            end else begin : tail
                assign next_occupied = 1'b0;

                always @(posedge clk) begin
                    if (!rst && write_slot)
                        tuple_reg <= incoming_tuple;
                end
            end

            // Both boundaries use the occupied prefix before the edge.
            assign first_clear = prev_occupied && !occupied[slot];
            assign last_set = occupied[slot] && !next_occupied;
            assign append_slot = push_only && first_clear;
            assign write_slot = append_slot || (replace_tail && last_set);
            assign slots[slot] = tuple_reg;

            always @(posedge clk) begin
                if (rst)
                    occupied[slot] <= 1'b0;
                else if (append_slot)
                    occupied[slot] <= 1'b1;
                else if (pop_only && last_set)
                    occupied[slot] <= 1'b0;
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