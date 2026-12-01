`timescale 1ns/1ps
// @latency 1
module rx_fifo #(
    parameter ADDR_BITS = 2
) (
    input  wire       clk,
    input  wire       rst,
    input  wire       wr_en,
    input  wire [7:0] wr_data,
    output wire [7:0] out_data,
    output wire       out_valid,
    input  wire       out_ready,
    output wire       overflow
);

    localparam [ADDR_BITS:0] DEPTH = {1'b1, {ADDR_BITS{1'b0}}};
    localparam [ADDR_BITS-1:0] PTR_ONE = 1'b1;
    localparam [ADDR_BITS:0] COUNT_ONE = 1'b1;

    reg [7:0] storage [0:DEPTH-1];
    reg [ADDR_BITS-1:0] read_ptr;
    reg [ADDR_BITS-1:0] write_ptr;
    reg [ADDR_BITS:0] count;
    reg overflow_reg;

    wire pop;
    wire push;

    assign out_valid = (count != 0);
    assign out_data = out_valid ? storage[read_ptr] : 8'b0;
    assign overflow = overflow_reg;

    assign pop = out_ready && out_valid;
    assign push = wr_en && ((count < DEPTH) || pop);

    always @(posedge clk) begin
        if (rst) begin
            read_ptr     <= 0;
            write_ptr    <= 0;
            count        <= 0;
            overflow_reg <= 1'b0;
        end else begin
            overflow_reg <= wr_en && !push;

            if (pop)
                read_ptr <= read_ptr + PTR_ONE;

            if (push) begin
                storage[write_ptr] <= wr_data;
                write_ptr <= write_ptr + PTR_ONE;
            end

            case ({push, pop})
                2'b10: count <= count + COUNT_ONE;
                2'b01: count <= count - COUNT_ONE;
                default: count <= count;
            endcase
        end
    end

endmodule