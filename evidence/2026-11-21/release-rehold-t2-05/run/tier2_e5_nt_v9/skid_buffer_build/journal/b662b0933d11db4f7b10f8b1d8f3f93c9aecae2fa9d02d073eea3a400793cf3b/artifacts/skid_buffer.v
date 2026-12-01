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

    reg       head_valid;
    reg       tail_valid;
    reg [7:0] head_data;
    reg [7:0] tail_data;

    wire       push;
    wire       pop;
    wire       head_write;
    wire [7:0] head_data_next;

    assign out_valid = head_valid;
    assign out_data = head_data;
    assign in_ready = !tail_valid || out_ready;

    assign push = in_valid && in_ready;
    assign pop = head_valid && out_ready;
    assign head_write = !rst && ((pop && tail_valid) ||
                                (push && (!head_valid || pop)));

    // Each pair of bit muxes shares tail_valid and uses four payload inputs,
    // allowing Vivado to pack the pair into one dual-output LUT.
    assign head_data_next = tail_valid ? tail_data : in_data;

    always @(posedge clk) begin
        if (head_write)
            head_data <= head_data_next;

        if (rst) begin
            head_valid <= 1'b0;
            tail_valid <= 1'b0;
        end else begin
            head_valid <= in_valid || tail_valid ||
                          (head_valid && !out_ready);
            tail_valid <= (tail_valid && (!out_ready || in_valid)) ||
                          (head_valid && in_valid && !out_ready);

            if (push && (tail_valid || (head_valid && !pop)))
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