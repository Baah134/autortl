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

    function integer bits_for_max;
        input integer max_value;
        integer remaining;
        begin
            bits_for_max = 1;
            for (remaining = max_value >> 1; remaining > 0;
                 remaining = remaining >> 1)
                bits_for_max = bits_for_max + 1;
        end
    endfunction

    reg [WIDTH:0] head;
    wire [WIDTH:0] in_tuple;
    wire push;
    wire pop;

    assign in_tuple = {in_last, in_data};
    assign {out_last, out_data} = head;
    assign push = in_valid && in_ready;
    assign pop = out_valid && out_ready;

    generate
        if (DEPTH == 1) begin : g_head_only
            reg occupied;

            assign out_valid = occupied;
            assign in_ready = !occupied || out_ready;

            always @(posedge clk) begin
                if (rst) begin
                    occupied <= 1'b0;
                end else begin
                    if (push) begin
                        head <= in_tuple;
                        occupied <= 1'b1;
                    end else if (pop) begin
                        occupied <= 1'b0;
                    end
                end
            end
        end else begin : g_head_and_tail
            localparam TAIL_DEPTH = DEPTH - 1;
            localparam PTR_WIDTH = bits_for_max(TAIL_DEPTH - 1);
            localparam COUNT_WIDTH = bits_for_max(DEPTH);
            localparam [PTR_WIDTH-1:0] LAST_ADDR = TAIL_DEPTH - 1;
            localparam [COUNT_WIDTH-1:0] CAPACITY = DEPTH;

            (* ram_style = "distributed" *)
            reg [WIDTH:0] tail [0:TAIL_DEPTH-1];
            reg [PTR_WIDTH-1:0] read_ptr;
            reg [PTR_WIDTH-1:0] write_ptr;
            reg [COUNT_WIDTH-1:0] occupancy;
            reg occupied;
            wire [WIDTH:0] tail_front;
            wire tail_pop;
            wire tail_push;
            wire load_input;

            assign out_valid = occupied;
            assign in_ready = (occupancy < CAPACITY) || out_ready;
            assign tail_front = tail[read_ptr];
            assign tail_pop = pop && (occupancy > 1);
            assign load_input = push &&
                                (!out_valid || (pop && (occupancy == 1)));
            assign tail_push = push && !load_input;

            always @(posedge clk) begin
                if (!rst && tail_push)
                    tail[write_ptr] <= in_tuple;
            end

            always @(posedge clk) begin
                if (rst) begin
                    occupancy <= {COUNT_WIDTH{1'b0}};
                    occupied <= 1'b0;
                    read_ptr <= {PTR_WIDTH{1'b0}};
                    write_ptr <= {PTR_WIDTH{1'b0}};
                end else begin
                    // Capture the pre-edge tail tuple even when its slot is written.
                    if (tail_pop)
                        head <= tail_front;
                    else if (load_input)
                        head <= in_tuple;

                    if (tail_pop) begin
                        if (read_ptr == LAST_ADDR)
                            read_ptr <= {PTR_WIDTH{1'b0}};
                        else
                            read_ptr <= read_ptr + 1'b1;
                    end

                    if (tail_push) begin
                        if (write_ptr == LAST_ADDR)
                            write_ptr <= {PTR_WIDTH{1'b0}};
                        else
                            write_ptr <= write_ptr + 1'b1;
                    end

                    if (push && !pop) begin
                        occupancy <= occupancy + 1'b1;
                        occupied <= 1'b1;
                    end else if (pop && !push) begin
                        occupancy <= occupancy - 1'b1;
                        occupied <= (occupancy > 1);
                    end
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