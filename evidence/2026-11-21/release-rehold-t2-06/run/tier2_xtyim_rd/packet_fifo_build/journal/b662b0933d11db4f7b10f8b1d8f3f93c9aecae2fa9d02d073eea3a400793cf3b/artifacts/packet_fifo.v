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
    wire [DEPTH+1:0] padded_occupied;
    wire [WIDTH:0] slot_data [0:DEPTH-1];
    wire push;
    wire pop;

    // Boundary bits supply the occupied predecessor at the head
    // and the empty successor at the tail.
    assign padded_occupied = {1'b0, occupied, 1'b1};
    assign out_valid = occupied[0];
    assign in_ready = !occupied[DEPTH-1] || out_ready;
    assign push = in_valid && in_ready;
    assign pop = out_valid && out_ready;
    assign {out_last, out_data} = slot_data[0];

    always @(posedge clk) begin
        if (rst)
            occupied <= {DEPTH{1'b0}};
        else if (push && !pop)
            occupied <= padded_occupied[DEPTH-1:0];
        else if (pop && !push)
            occupied <= padded_occupied[DEPTH+1:2];
    end

    genvar slot_index;
    generate
        for (slot_index = 0; slot_index < DEPTH; slot_index = slot_index + 1) begin : slots
            reg [WIDTH:0] payload;
            wire prev_occupied;
            wire slot_occupied;
            wire next_occupied;
            wire load_input;

            assign prev_occupied = padded_occupied[slot_index];
            assign slot_occupied = occupied[slot_index];
            assign next_occupied = padded_occupied[slot_index+2];

            // Append at the first empty slot after accounting for the pop.
            assign load_input = push &&
                                (pop ? (slot_occupied && !next_occupied)
                                     : (prev_occupied && !slot_occupied));
            assign slot_data[slot_index] = payload;

            if (slot_index < DEPTH - 1) begin : with_successor
                wire shift_down;

                assign shift_down = pop && next_occupied;

                always @(posedge clk) begin
                    if (!rst) begin
                        if (load_input)
                            payload <= {in_last, in_data};
                        else if (shift_down)
                            payload <= slot_data[slot_index+1];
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