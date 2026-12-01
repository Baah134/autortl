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

    reg  [DEPTH-1:0] slot_valid;
    reg  [WIDTH:0]   slots [0:DEPTH-1];
    wire [WIDTH:0]   input_tuple;
    wire             push;
    wire             pop;

    assign out_valid = slot_valid[0];
    assign in_ready = !slot_valid[DEPTH-1] || out_ready;
    assign push = in_valid && in_ready;
    assign pop = out_valid && out_ready;
    assign input_tuple = {in_last, in_data};
    assign {out_last, out_data} = slots[0];

    genvar slot;
    generate
        for (slot = 0; slot < DEPTH; slot = slot + 1) begin : g_slot
            wire current_valid;
            wire prev_valid;
            wire next_neighbor_valid;
            wire next_valid;
            wire write_slot;
            wire [WIDTH:0] next_tuple;

            assign current_valid = slot_valid[slot];

            if (slot == 0) begin : g_head
                assign prev_valid = 1'b1;
            end else begin : g_prev
                assign prev_valid = slot_valid[slot-1];
            end

            if (slot < DEPTH - 1) begin : g_next
                assign next_neighbor_valid = slot_valid[slot+1];
                assign next_tuple = next_neighbor_valid ? slots[slot+1]
                                                       : input_tuple;
            end else begin : g_tail
                assign next_neighbor_valid = 1'b0;
                assign next_tuple = input_tuple;
            end

            assign next_valid = pop ? (next_neighbor_valid || (push && current_valid))
                                    : (current_valid || (push && prev_valid));
            assign write_slot = !rst && next_valid && (pop || !current_valid);

            always @(posedge clk) begin
                if (rst)
                    slot_valid[slot] <= 1'b0;
                else
                    slot_valid[slot] <= next_valid;

                if (write_slot)
                    slots[slot] <= next_tuple;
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