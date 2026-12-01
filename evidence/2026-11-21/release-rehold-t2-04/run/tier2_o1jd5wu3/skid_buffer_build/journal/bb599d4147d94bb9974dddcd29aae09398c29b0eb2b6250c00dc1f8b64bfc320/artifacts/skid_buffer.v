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

    reg [7:0] head_data;
    reg [7:0] tail_data;
    reg       head_valid;
    reg       tail_valid;

    wire       push;
    wire       pop;
    wire       promote_tail;
    wire       write_head;
    wire       write_tail;
    wire [7:0] next_head_data;

    assign out_data  = head_data;
    assign out_valid = head_valid;
    assign in_ready  = !tail_valid || out_ready;
    assign push      = in_valid && in_ready;
    assign pop       = out_valid && out_ready;

    assign promote_tail = pop && tail_valid;
    assign write_head   = !rst && (promote_tail || (push && (!head_valid || pop)));
    assign write_tail   = push && head_valid && (!pop || tail_valid);

    // Express four mux pairs in RTL for Vivado to pack.
    // Dual-output LUT packing remains unverified.
    genvar pair;
    generate
        for (pair = 0; pair < 4; pair = pair + 1) begin : gen_head_mux
            assign next_head_data[2*pair +: 2] =
                promote_tail ? tail_data[2*pair +: 2] : in_data[2*pair +: 2];
        end
    endgenerate

    always @(posedge clk) begin
        if (write_head)
            head_data <= next_head_data;

        if (rst) begin
            head_valid <= 1'b0;
            tail_valid <= 1'b0;
        end else begin
            head_valid <= (head_valid && !pop) || tail_valid || push;
            tail_valid <= (tail_valid && !pop) || write_tail;

            if (write_tail)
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