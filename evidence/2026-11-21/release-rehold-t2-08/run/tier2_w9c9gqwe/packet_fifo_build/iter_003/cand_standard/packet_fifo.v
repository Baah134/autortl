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
    wire [WIDTH:0] input_tuple;

    assign out_valid = occupied[0];
    assign in_ready = !occupied[DEPTH-1] || out_ready;
    assign push = in_valid && in_ready;
    assign pop = out_valid && out_ready;
    assign {out_last, out_data} = slots[0];

    assign input_tuple = {in_last, in_data};
    assign occupied_with_sentinels = {1'b0, occupied, 1'b1};
    assign occupied_after_pop = occupied_with_sentinels[DEPTH+1:2];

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
            wire count_is_slot;
            wire count_is_slot_plus_one;
            wire select_successor;
            wire capture_input;
            wire write_enable;
            wire [WIDTH:0] write_tuple;

            assign count_is_slot = occupied_with_sentinels[slot] &&
                                   !occupied[slot];
            assign count_is_slot_plus_one = occupied[slot] &&
                                            !occupied_after_pop[slot];

            assign select_successor = out_ready && occupied_after_pop[slot];

            // An empty head can capture a tuple at either ready level.
            assign capture_input = in_valid &&
                                   ((count_is_slot && ((slot == 0) || !out_ready)) ||
                                    (count_is_slot_plus_one && out_ready));
            assign write_enable = !rst && (select_successor || capture_input);

            if (slot < DEPTH - 1) begin : gen_shift
                assign write_tuple = select_successor ? slots[slot+1] : input_tuple;
            end else begin : gen_tail
                assign write_tuple = input_tuple;
            end

            always @(posedge clk) begin
                if (write_enable)
                    slots[slot] <= write_tuple;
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