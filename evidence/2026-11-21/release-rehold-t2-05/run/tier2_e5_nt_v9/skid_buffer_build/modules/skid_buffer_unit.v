`timescale 1ns/1ps
// @latency 1
module skid_buffer_core (
    input  wire       clk,
    input  wire       rst,
    input  wire [7:0] in_data,
    input  wire       in_valid,
    output wire       in_ready,
    output wire [7:0] out_data,
    output wire       out_valid,
    input  wire       out_ready
);

    reg [1:0] occupancy;
    reg [7:0] head_data;
    reg [7:0] tail_data;

    wire full;
    wire push;
    wire pop;

    assign full = (occupancy == 2'd2);
    assign out_valid = (occupancy != 2'd0);
    assign out_data = head_data;
    assign in_ready = !full || out_ready;

    assign push = in_valid && in_ready;
    assign pop = out_valid && out_ready;

    always @(posedge clk) begin
        if (rst) begin
            occupancy <= 2'd0;
        end else begin
            if (push && !pop)
                occupancy <= occupancy + 2'd1;
            else if (pop && !push)
                occupancy <= occupancy - 2'd1;

            if (pop && full)
                head_data <= tail_data;
            else if (push && (!out_valid || pop))
                head_data <= in_data;

            if (push && (full || (out_valid && !pop)))
                tail_data <= in_data;
        end
    end

endmodule
`timescale 1ns/1ps
// @latency 1
// Inherited minimum accepted-transfer age from transparent typed child wiring; not measured timing.
module skid_buffer (
    input wire clk,
    input wire rst,
    input wire [7:0] in_data,
    input wire in_valid,
    output wire in_ready,
    output wire [7:0] out_data,
    output wire out_valid,
    input wire out_ready
);
    skid_buffer_core u_skid_buffer_core (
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
