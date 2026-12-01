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

    localparam COUNT_WIDTH = (DEPTH <= 1) ? 1 :
                             (DEPTH <= 3) ? 2 :
                             (DEPTH <= 7) ? 3 : 4;
    localparam [COUNT_WIDTH-1:0] CAPACITY = DEPTH;

    reg [COUNT_WIDTH-1:0] occupancy;
    reg [WIDTH:0] slots [0:DEPTH-1];
    reg out_valid_reg;

    wire push;
    wire pop;

    assign out_valid = out_valid_reg;
    assign in_ready = (occupancy < CAPACITY) || out_ready;
    assign push = in_valid && in_ready;
    assign pop = out_valid && out_ready;
    assign {out_last, out_data} = slots[0];

    always @(posedge clk) begin
        if (rst) begin
            occupancy <= {COUNT_WIDTH{1'b0}};
            out_valid_reg <= 1'b0;
        end else begin
            case ({push, pop})
                2'b10: begin
                    occupancy <= occupancy + 1'b1;
                    out_valid_reg <= 1'b1;
                end
                2'b01: begin
                    occupancy <= occupancy - 1'b1;
                    out_valid_reg <= (occupancy != 1'b1);
                end
                default: begin
                    occupancy <= occupancy;
                    out_valid_reg <= out_valid_reg;
                end
            endcase
        end
    end

    genvar slot;
    generate
        for (slot = 0; slot < DEPTH; slot = slot + 1) begin : g_slot
            localparam [COUNT_WIDTH-1:0] SLOT_INDEX = slot;
            localparam [COUNT_WIDTH-1:0] NEXT_INDEX = slot + 1;

            wire append_here;

            // Decode occupancy minus pop using constant comparisons.
            assign append_here = push &&
                                 (pop ? (occupancy == NEXT_INDEX)
                                      : (occupancy == SLOT_INDEX));

            if (slot < DEPTH - 1) begin : g_shift
                wire shift_here;

                assign shift_here = pop && (occupancy > NEXT_INDEX);

                always @(posedge clk) begin
                    if (!rst && (append_here || shift_here))
                        slots[slot] <= append_here ? {in_last, in_data}
                                                   : slots[slot+1];
                end
            end else begin : g_tail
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