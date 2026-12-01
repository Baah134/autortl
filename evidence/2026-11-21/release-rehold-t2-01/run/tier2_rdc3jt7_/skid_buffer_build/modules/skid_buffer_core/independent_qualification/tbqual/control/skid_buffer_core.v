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
    wire      push;
    wire      pop;

    assign out_valid = head_valid;
    assign out_data  = head_data;
    assign in_ready  = !tail_valid || out_ready;
    assign push      = in_valid && in_ready;
    assign pop       = out_valid && out_ready;

    always @(posedge clk) begin
        if (rst) begin
            head_valid <= 1'b0;
            tail_valid <= 1'b0;
        end else begin
            if (pop)
                head_valid <= tail_valid || push;
            else if (push)
                head_valid <= 1'b1;

            if (head_valid) begin
                if (pop)
                    tail_valid <= tail_valid && push;
                else if (push)
                    tail_valid <= 1'b1;
            end

            if (pop && tail_valid)
                head_data <= tail_data;
            else if (push && (!head_valid || pop))
                head_data <= in_data;

            if (push && head_valid && (!pop || tail_valid))
                tail_data <= in_data;
        end
    end

endmodule