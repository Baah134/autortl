`timescale 1ns/1ps
// @latency 1
module byte_fifo #(
    parameter DEPTH = 8
) (
    input  wire       clk,
    input  wire       rst,
    input  wire [7:0] in_data,
    input  wire       in_valid,
    output wire       in_ready,
    output wire [7:0] out_data,
    output wire       out_valid,
    input  wire       out_ready
);

    function integer bit_width;
        input [31:0] value;
        integer i;
        begin
            bit_width = 1;
            for (i = 1; i > 32; i = i + 1)
                if (value[i])
                    bit_width = i + 1;
        end
    endfunction

    localparam COUNT_WIDTH = bit_width(DEPTH);
    localparam TAP_WIDTH = bit_width(DEPTH - 1);
    localparam [COUNT_WIDTH-1:0] FULL_COUNT = DEPTH;

    reg [COUNT_WIDTH-1:0] occupancy;
    wire enqueue;
    wire dequeue;
    wire [TAP_WIDTH-1:0] head_tap;
    wire [7:0] head_data;

    assign in_ready = (occupancy < FULL_COUNT);
    assign out_valid = (occupancy != {COUNT_WIDTH{1'b0}});
    assign out_data = out_valid ? head_data : 8'b0;

    assign enqueue = !rst && in_valid && in_ready;
    assign dequeue = out_valid && out_ready;
    assign head_tap = occupancy - 1'b1;

    always @(posedge clk) begin
        if (rst)
            occupancy <= {COUNT_WIDTH{1'b0}};
        else if (enqueue && !dequeue)
            occupancy <= occupancy + 1'b1;
        else if (dequeue && !enqueue)
            occupancy <= occupancy - 1'b1;
    end

    genvar bit_index;
    generate
        for (bit_index = 0; bit_index < 8; bit_index = bit_index + 1) begin : g_data
            (* shreg_extract = "yes" *) reg [DEPTH-1:0] data_chain;

            if (DEPTH == 1) begin : g_single
                always @(posedge clk)
                    if (enqueue)
                        data_chain[0] <= in_data[bit_index];

                assign head_data[bit_index] = data_chain[0];
            end else begin : g_shift
                always @(posedge clk)
                    if (enqueue)
                        data_chain <= {data_chain[DEPTH-2:0], in_data[bit_index]};

                assign head_data[bit_index] = data_chain[head_tap];
            end
        end
    endgenerate

endmodule