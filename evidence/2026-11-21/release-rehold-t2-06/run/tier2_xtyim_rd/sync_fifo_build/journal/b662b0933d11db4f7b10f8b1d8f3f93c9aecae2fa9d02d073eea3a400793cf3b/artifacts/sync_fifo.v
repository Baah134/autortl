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

    function integer ceil_log2;
        input integer value;
        integer remaining;
        begin
            remaining = value - 1;
            ceil_log2 = 0;
            while (remaining > 0) begin
                remaining = remaining >> 1;
                ceil_log2 = ceil_log2 + 1;
            end
        end
    endfunction

    localparam COUNT_WIDTH = ceil_log2(DEPTH + 1);
    localparam [COUNT_WIDTH-1:0] CAPACITY = DEPTH;
    localparam [COUNT_WIDTH-1:0] ONE_WORD = 1;

    reg [WIDTH-1:0] head;
    reg [COUNT_WIDTH-1:0] occupancy;
    reg valid_reg;

    wire push;
    wire pop;
    wire load_head;
    wire refill_head;
    wire [WIDTH-1:0] tail_word;

    assign out_data = head;
    assign out_valid = valid_reg;
    assign in_ready = (occupancy < CAPACITY) || out_ready;
    assign push = in_valid && in_ready;
    assign pop = out_valid && out_ready;
    assign load_head = push && (!out_valid || (pop && occupancy == ONE_WORD));
    assign refill_head = pop && (occupancy > ONE_WORD);

    generate
        if (DEPTH > 1) begin : g_tail
            localparam PTR_WIDTH = (DEPTH > 2) ? ceil_log2(DEPTH - 1) : 1;
            localparam [PTR_WIDTH-1:0] LAST_ADDR = DEPTH - 2;

            reg [WIDTH-1:0] tail [0:DEPTH-2];
            wire [PTR_WIDTH-1:0] read_addr;
            wire [PTR_WIDTH-1:0] write_addr;
            wire write_tail;

            assign write_tail = push && !load_head;
            assign tail_word = tail[read_addr];

            always @(posedge clk) begin
                if (!rst && write_tail)
                    tail[write_addr] <= in_data;
            end

            if (DEPTH == 2) begin : g_single_slot
                assign read_addr = 1'b0;
                assign write_addr = 1'b0;
            end else begin : g_ring
                reg [PTR_WIDTH-1:0] read_ptr;
                reg [PTR_WIDTH-1:0] write_ptr;

                assign read_addr = read_ptr;
                assign write_addr = write_ptr;

                always @(posedge clk) begin
                    if (rst) begin
                        read_ptr <= {PTR_WIDTH{1'b0}};
                        write_ptr <= {PTR_WIDTH{1'b0}};
                    end else begin
                        if (refill_head)
                            read_ptr <= (read_ptr == LAST_ADDR) ?
                                        {PTR_WIDTH{1'b0}} : read_ptr + 1'b1;
                        if (write_tail)
                            write_ptr <= (write_ptr == LAST_ADDR) ?
                                         {PTR_WIDTH{1'b0}} : write_ptr + 1'b1;
                    end
                end
            end
        end else begin : g_no_tail
            assign tail_word = {WIDTH{1'b0}};
        end
    endgenerate

    always @(posedge clk) begin
        if (rst) begin
            occupancy <= {COUNT_WIDTH{1'b0}};
            valid_reg <= 1'b0;
        end else begin
            if (load_head)
                head <= in_data;
            else if (refill_head)
                // Capture the pre-edge word even when the tail write shares its address.
                head <= tail_word;

            case ({push, pop})
                2'b10: begin
                    occupancy <= occupancy + 1'b1;
                    valid_reg <= 1'b1;
                end
                2'b01: begin
                    occupancy <= occupancy - 1'b1;
                    valid_reg <= (occupancy != ONE_WORD);
                end
                default: ;
            endcase
        end
    end

endmodule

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

    sync_fifo_core #(
        .WIDTH(8),
        .DEPTH(3)
    ) u_sync_fifo_core (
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