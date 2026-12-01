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

    localparam integer DEPTH = 1 << ADDR_BITS;
    localparam [ADDR_BITS:0] CAPACITY = DEPTH;

    (* ram_style = "distributed" *) reg [7:0] storage [0:DEPTH-1];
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
    assign push = wr_en && ((count < CAPACITY) || pop);

    always @(posedge clk) begin
        if (!rst && push)
            storage[write_ptr] <= wr_data;
    end

    always @(posedge clk) begin
        if (rst) begin
            read_ptr     <= {ADDR_BITS{1'b0}};
            write_ptr    <= {ADDR_BITS{1'b0}};
            count        <= {(ADDR_BITS+1){1'b0}};
            overflow_reg <= 1'b0;
        end else begin
            if (pop)
                read_ptr <= read_ptr + 1'b1;

            if (push)
                write_ptr <= write_ptr + 1'b1;

            if (push && !pop)
                count <= count + 1'b1;
            else if (pop && !push)
                count <= count - 1'b1;

            overflow_reg <= wr_en && !push;
        end
    end

endmodule