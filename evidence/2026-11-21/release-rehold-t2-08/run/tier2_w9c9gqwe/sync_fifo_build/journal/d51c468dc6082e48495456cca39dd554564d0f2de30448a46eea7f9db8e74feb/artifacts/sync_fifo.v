`timescale 1ns/1ps
// A direct clocked in_ready output would violate the FIFO contract.
// At full occupancy, in_ready must follow out_ready between rising edges
// so a simultaneous pop and push can occur at the next edge.
// Please replan timing closure around this required combinational path.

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

    function integer bits_required;
        input integer max_value;
        integer value;
        begin
            bits_required = 1;
            value = max_value >> 1;
            while (value > 0) begin
                bits_required = bits_required + 1;
                value = value >> 1;
            end
        end
    endfunction

    localparam integer COUNT_WIDTH = bits_required(DEPTH);
    localparam [COUNT_WIDTH-1:0] CAPACITY = DEPTH;

    wire [WIDTH-1:0] slots [0:DEPTH-1];
    reg  [COUNT_WIDTH-1:0] occupancy;
    wire push;
    wire pop;

    assign out_valid = (occupancy != {COUNT_WIDTH{1'b0}});
    assign in_ready = (occupancy < CAPACITY) || out_ready;
    assign out_data = slots[0];
    assign push = in_valid && in_ready;
    assign pop = out_valid && out_ready;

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
        for (slot = 0; slot < DEPTH; slot = slot + 1) begin : g_slot
            localparam [COUNT_WIDTH-1:0] SLOT_INDEX = slot;
            localparam [COUNT_WIDTH-1:0] NEXT_INDEX = slot + 1;

            reg [WIDTH-1:0] payload;
            wire write_slot;

            // Decode occupancy minus pop against this fixed slot index.
            assign write_slot = push &&
                                (pop ? (occupancy == NEXT_INDEX)
                                     : (occupancy == SLOT_INDEX));
            assign slots[slot] = payload;

            if (slot < DEPTH - 1) begin : g_shift
                always @(posedge clk) begin
                    if (!rst) begin
                        if (write_slot)
                            payload <= in_data;
                        else if (pop && (occupancy > NEXT_INDEX))
                            payload <= slots[slot + 1];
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