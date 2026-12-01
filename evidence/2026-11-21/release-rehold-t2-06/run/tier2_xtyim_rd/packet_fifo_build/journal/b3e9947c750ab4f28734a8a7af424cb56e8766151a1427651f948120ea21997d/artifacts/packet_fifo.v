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

    wire [DEPTH-1:0] occupied;
    wire [DEPTH+1:0] padded_occupied;
    wire [WIDTH:0] input_payload;
    wire [WIDTH:0] slot_data [0:DEPTH-1];

    // The head has a virtual occupied predecessor and the tail has
    // a virtual empty successor.
    assign padded_occupied = {1'b0, occupied, 1'b1};
    assign input_payload = {in_last, in_data};
    assign in_ready = !occupied[DEPTH-1] || out_ready;
    assign out_valid = occupied[0];
    assign {out_last, out_data} = slot_data[0];

    genvar slot_index;
    generate
        for (slot_index = 0; slot_index < DEPTH; slot_index = slot_index + 1) begin : slots
            reg slot_occupied;
            reg [WIDTH:0] payload;
            wire prev_occupied;
            wire successor_occupied;
            wire next_occupied;
            wire [WIDTH:0] next_payload;

            assign occupied[slot_index] = slot_occupied;
            assign slot_data[slot_index] = payload;
            assign prev_occupied = padded_occupied[slot_index];
            assign successor_occupied = padded_occupied[slot_index+2];

            if (slot_index == 0) begin : head
                assign next_occupied = in_valid |
                                       (out_ready ? successor_occupied : slot_occupied);
            end else begin : following
                assign next_occupied = out_ready
                                     ? (successor_occupied | (in_valid & slot_occupied))
                                     : (slot_occupied | (in_valid & prev_occupied));
            end

            if (slot_index < DEPTH - 1) begin : with_successor
                assign next_payload = (out_ready && successor_occupied)
                                    ? slot_data[slot_index+1]
                                    : input_payload;
            end else begin : tail
                assign next_payload = input_payload;
            end

            always @(posedge clk) begin
                if (rst) begin
                    slot_occupied <= 1'b0;
                end else begin
                    slot_occupied <= next_occupied;
                    if (next_occupied && (out_ready || !slot_occupied))
                        payload <= next_payload;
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