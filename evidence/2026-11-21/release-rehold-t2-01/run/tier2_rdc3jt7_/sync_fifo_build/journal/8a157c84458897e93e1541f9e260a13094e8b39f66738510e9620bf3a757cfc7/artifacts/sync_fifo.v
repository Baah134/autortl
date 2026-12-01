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

    localparam COUNT_WIDTH = (DEPTH < 2) ? 1 :
                             (DEPTH < 4) ? 2 :
                             (DEPTH < 8) ? 3 : 4;
    localparam [COUNT_WIDTH-1:0] CAPACITY = DEPTH;

    reg [COUNT_WIDTH-1:0] occupancy;
    reg [WIDTH-1:0] head;

    wire push;
    wire pop;
    wire load_head;
    wire promote_tail;
    wire [WIDTH-1:0] tail_front;

    assign out_valid = (occupancy != 0);
    assign in_ready = (occupancy < CAPACITY) || out_ready;
    assign out_data = head;
    assign push = in_valid && in_ready;
    assign pop = out_valid && out_ready;

    assign load_head = push && (!out_valid || (pop && (occupancy == 1)));
    assign promote_tail = pop && (occupancy > 1);

    always @(posedge clk) begin
        if (rst) begin
            occupancy <= {COUNT_WIDTH{1'b0}};
        end else begin
            if (push && !pop)
                occupancy <= occupancy + 1'b1;
            else if (pop && !push)
                occupancy <= occupancy - 1'b1;

            if (load_head || promote_tail)
                head <= promote_tail ? tail_front : in_data;
        end
    end

    generate
        if (DEPTH > 1) begin : gen_tail
            localparam TAIL_DEPTH = DEPTH - 1;
            localparam PTR_WIDTH = (TAIL_DEPTH <= 2) ? 1 :
                                   (TAIL_DEPTH <= 4) ? 2 : 3;
            localparam [PTR_WIDTH-1:0] LAST_SLOT = TAIL_DEPTH - 1;

            reg [WIDTH-1:0] tail [0:TAIL_DEPTH-1];
            reg [PTR_WIDTH-1:0] read_ptr;
            reg [PTR_WIDTH-1:0] write_ptr;
            wire append_tail;

            assign tail_front = tail[read_ptr];
            assign append_tail = push && !load_head;

            // The head samples the old tail word on a same-slot read and write.
            always @(posedge clk) begin
                if (rst) begin
                    read_ptr  <= {PTR_WIDTH{1'b0}};
                    write_ptr <= {PTR_WIDTH{1'b0}};
                end else begin
                    if (append_tail) begin
                        tail[write_ptr] <= in_data;
                        if (write_ptr == LAST_SLOT)
                            write_ptr <= {PTR_WIDTH{1'b0}};
                        else
                            write_ptr <= write_ptr + 1'b1;
                    end

                    if (promote_tail) begin
                        if (read_ptr == LAST_SLOT)
                            read_ptr <= {PTR_WIDTH{1'b0}};
                        else
                            read_ptr <= read_ptr + 1'b1;
                    end
                end
            end
        end else begin : gen_no_tail
            assign tail_front = {WIDTH{1'b0}};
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