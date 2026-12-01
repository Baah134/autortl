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

    reg [WIDTH-1:0] slots [0:DEPTH-1];
    reg [DEPTH:1] occupancy_at_least;
    wire [DEPTH+1:0] threshold;
    wire push;
    wire pop;

    // Threshold zero is always true. The threshold above capacity is false.
    assign threshold = {1'b0, occupancy_at_least, 1'b1};
    assign out_valid = occupancy_at_least[1];
    assign in_ready  = !occupancy_at_least[DEPTH] || out_ready;
    assign out_data  = slots[0];
    assign push      = in_valid && in_ready;
    assign pop       = out_valid && out_ready;

    always @(posedge clk) begin
        if (rst)
            occupancy_at_least <= {DEPTH{1'b0}};
        else if (push && !pop)
            occupancy_at_least <= threshold[DEPTH-1:0];
        else if (pop && !push)
            occupancy_at_least <= threshold[DEPTH+1:2];
    end

    genvar slot;
    generate
        for (slot = 0; slot < DEPTH; slot = slot + 1) begin : gen_slot
            wire exact_slot;
            wire exact_next;
            wire append_here;

            assign exact_slot = threshold[slot] && !threshold[slot+1];
            assign exact_next = threshold[slot+1] && !threshold[slot+2];

            // A pop moves the first free slot one position toward the head.
            assign append_here = push && (pop ? exact_next : exact_slot);

            if (slot < DEPTH - 1) begin : gen_shift
                wire shift_here;

                assign shift_here = out_ready && threshold[slot+2];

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

// The supplied routed report covers the baseline. Candidate setup and hold are unverified.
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