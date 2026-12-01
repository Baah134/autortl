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
    output reg              out_valid,
    input  wire             out_ready
);

    function integer bits_for;
        input integer max_value;
        integer value;
        begin
            bits_for = 1;
            for (value = max_value >> 1; value > 0; value = value >> 1)
                bits_for = bits_for + 1;
        end
    endfunction

    localparam COUNT_WIDTH = bits_for(DEPTH);
    localparam [COUNT_WIDTH-1:0] CAPACITY = DEPTH;
    localparam [COUNT_WIDTH-1:0] ONE = 1;

    reg [COUNT_WIDTH-1:0] occupancy;
    reg [WIDTH:0] head;

    wire [WIDTH:0] input_tuple;
    wire [WIDTH:0] tail_front;
    wire push;
    wire pop;
    wire load_input;
    wire promote_tail;

    assign in_ready = (occupancy < CAPACITY) || out_ready;
    assign push = in_valid && in_ready;
    assign pop = out_valid && out_ready;

    assign input_tuple = {in_last, in_data};
    assign {out_last, out_data} = head;
    assign load_input = push && (!out_valid || ((occupancy == ONE) && pop));
    assign promote_tail = pop && (occupancy > ONE);

    always @(posedge clk) begin
        if (rst) begin
            occupancy <= {COUNT_WIDTH{1'b0}};
            out_valid <= 1'b0;
        end else if (push && !pop) begin
            occupancy <= occupancy + 1'b1;
            out_valid <= 1'b1;
        end else if (pop && !push) begin
            occupancy <= occupancy - 1'b1;
            out_valid <= (occupancy > ONE);
        end
    end

    always @(posedge clk) begin
        if (!rst) begin
            if (promote_tail)
                head <= tail_front;
            else if (load_input)
                head <= input_tuple;
        end
    end

    generate
        if (DEPTH > 1) begin : gen_tail
            localparam TAIL_DEPTH = DEPTH - 1;
            localparam PTR_WIDTH = bits_for(TAIL_DEPTH - 1);
            localparam [PTR_WIDTH-1:0] LAST_SLOT = TAIL_DEPTH - 1;

            reg [WIDTH:0] tail [0:TAIL_DEPTH-1];
            reg [PTR_WIDTH-1:0] read_ptr;
            reg [PTR_WIDTH-1:0] write_ptr;
            wire append_tail;

            assign append_tail = push && !load_input;
            assign tail_front = tail[read_ptr];

            always @(posedge clk) begin
                if (rst) begin
                    read_ptr  <= {PTR_WIDTH{1'b0}};
                    write_ptr <= {PTR_WIDTH{1'b0}};
                end else begin
                    // The head samples the old tail front even when a full
                    // FIFO appends into that same slot on this edge.
                    if (append_tail) begin
                        tail[write_ptr] <= input_tuple;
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
            assign tail_front = {(WIDTH+1){1'b0}};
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