`timescale 1ns/1ps

// @latency 1
module skid_buffer_core (
    input  wire       clk,
    input  wire       rst,
    input  wire [7:0] in_data,
    input  wire       in_valid,
    output wire       in_ready,
    output wire [7:0] out_data,
    output reg        out_valid,
    input  wire       out_ready
);

    reg full;
    reg [7:0] head_data;
    reg [7:0] tail_data;

    wire push;
    wire pop;
    wire full_pop;
    wire head_write;
    wire tail_write;
    wire [7:0] head_next;

    assign in_ready = !full || out_ready;
    assign out_data = head_data;

    assign push = in_valid && in_ready;
    assign pop = out_valid && out_ready;
    assign full_pop = full && pop;
    assign head_write = full_pop || (push && (!out_valid || pop));
    assign tail_write = push && (full || (out_valid && !pop));

    // Four two-bit mux pairs share the full-pop select for LUT packing.
    genvar pair_index;
    generate
        for (pair_index = 0; pair_index < 4; pair_index = pair_index + 1) begin : gen_head_mux_pair
            assign head_next[2*pair_index +: 2] = full_pop
                ? tail_data[2*pair_index +: 2]
                : in_data[2*pair_index +: 2];
        end
    endgenerate

    always @(posedge clk) begin
        if (rst) begin
            out_valid <= 1'b0;
            full <= 1'b0;
        end else begin
            // Register the nonempty and full flags for the updated queue.
            out_valid <= push || full || (out_valid && !pop);
            full <= tail_write || (full && !pop);

            if (head_write)
                head_data <= head_next;

            if (tail_write)
                tail_data <= in_data;
        end
    end

endmodule

// @latency 1
module skid_buffer (
    input  wire       clk,
    input  wire       rst,
    input  wire [7:0] in_data,
    input  wire       in_valid,
    output wire       in_ready,
    output wire [7:0] out_data,
    output wire       out_valid,
    input  wire       out_ready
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