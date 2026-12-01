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

    function integer bits_for;
        input integer max_value;
        integer value;
        begin
            bits_for = 1;
            for (value = max_value >> 1; value > 0; value = value >> 1)
                bits_for = bits_for + 1;
        end
    endfunction

    // Bit k is set when at least k+1 tuples are queued.
    reg [DEPTH-1:0] occupancy_flags;
    reg [WIDTH:0] head;

    wire [WIDTH:0] input_tuple;
    wire [WIDTH:0] tail_front;
    wire [WIDTH:0] next_head;
    wire has_tail_tuple;
    wire push;
    wire pop;
    wire head_enable;

    assign out_valid = occupancy_flags[0];
    assign in_ready = out_ready || !occupancy_flags[DEPTH-1];
    assign push = in_valid && in_ready;
    assign pop = out_valid && out_ready;

    assign input_tuple = {in_last, in_data};
    assign {out_last, out_data} = head;
    assign next_head = has_tail_tuple ? tail_front : input_tuple;
    assign head_enable = !rst && ((!out_valid && push) ||
                                  (pop && (has_tail_tuple || push)));

    always @(posedge clk) begin
        if (rst)
            occupancy_flags <= {DEPTH{1'b0}};
        else if (push && !pop)
            occupancy_flags <= (occupancy_flags << 1) | 1'b1;
        else if (pop && !push)
            occupancy_flags <= occupancy_flags >> 1;
    end

    always @(posedge clk) begin
        if (head_enable)
            head <= next_head;
    end

    generate
        if (DEPTH > 1) begin : gen_tail
            localparam TAIL_DEPTH = DEPTH - 1;
            localparam PTR_WIDTH = bits_for(TAIL_DEPTH - 1);
            localparam [PTR_WIDTH-1:0] LAST_SLOT = TAIL_DEPTH - 1;

            reg [WIDTH:0] tail [0:TAIL_DEPTH-1];
            reg [PTR_WIDTH-1:0] read_ptr;
            reg [PTR_WIDTH-1:0] write_ptr;
            wire load_input;
            wire promote_tail;
            wire append_tail;

            assign has_tail_tuple = occupancy_flags[1];
            assign load_input = push && (!out_valid || (pop && !has_tail_tuple));
            assign promote_tail = pop && has_tail_tuple;
            assign append_tail = push && !load_input;
            assign tail_front = tail[read_ptr];

            always @(posedge clk) begin
                if (rst) begin
                    read_ptr  <= {PTR_WIDTH{1'b0}};
                    write_ptr <= {PTR_WIDTH{1'b0}};
                end else begin
                    // The head samples the old front before a same-slot write takes effect.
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
            assign has_tail_tuple = 1'b0;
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