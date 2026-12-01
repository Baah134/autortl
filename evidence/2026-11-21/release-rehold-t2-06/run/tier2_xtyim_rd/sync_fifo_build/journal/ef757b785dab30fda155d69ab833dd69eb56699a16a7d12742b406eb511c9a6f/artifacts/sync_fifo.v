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

    localparam PTR_WIDTH = (DEPTH > 1) ? ceil_log2(DEPTH) : 1;
    localparam COUNT_WIDTH = ceil_log2(DEPTH + 1);
    localparam [PTR_WIDTH-1:0] LAST_ADDR = DEPTH - 1;
    localparam [COUNT_WIDTH-1:0] CAPACITY = DEPTH;
    localparam [COUNT_WIDTH-1:0] ONE_WORD = 1;

    reg [WIDTH-1:0] storage [0:DEPTH-1];
    reg [WIDTH-1:0] head;
    reg [PTR_WIDTH-1:0] read_ptr;
    reg [PTR_WIDTH-1:0] write_ptr;
    reg [COUNT_WIDTH-1:0] occupancy;
    reg valid_reg;

    wire [PTR_WIDTH-1:0] read_successor;
    wire push;
    wire pop;

    assign read_successor = (read_ptr == LAST_ADDR) ?
                            {PTR_WIDTH{1'b0}} : read_ptr + 1'b1;
    assign out_valid = valid_reg;
    assign in_ready = (occupancy < CAPACITY) || out_ready;
    assign push = in_valid && in_ready;
    assign pop = out_valid && out_ready;

    // The routed register-to-output-buffer paths remain unverified.
    assign out_data = head;

    always @(posedge clk) begin
        if (rst) begin
            read_ptr <= {PTR_WIDTH{1'b0}};
            write_ptr <= {PTR_WIDTH{1'b0}};
            occupancy <= {COUNT_WIDTH{1'b0}};
            valid_reg <= 1'b0;
        end else begin
            if (push) begin
                storage[write_ptr] <= in_data;
                if (write_ptr == LAST_ADDR)
                    write_ptr <= {PTR_WIDTH{1'b0}};
                else
                    write_ptr <= write_ptr + 1'b1;
            end

            if (pop)
                read_ptr <= read_successor;

            if (push && (!out_valid || (pop && occupancy == ONE_WORD)))
                head <= in_data;
            else if (pop && occupancy > ONE_WORD)
                head <= storage[read_successor];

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