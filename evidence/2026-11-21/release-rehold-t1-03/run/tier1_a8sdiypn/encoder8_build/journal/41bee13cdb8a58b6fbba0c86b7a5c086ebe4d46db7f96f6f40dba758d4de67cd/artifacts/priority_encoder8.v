`timescale 1ns/1ps
// @latency 1
module priority_encoder8_core (
    input  wire       clk,
    input  wire       rst,
    input  wire [7:0] request,
    output wire [2:0] index,
    output wire       valid
);

    reg  [2:0] index_q;
    reg        valid_q;
    wire       upper_present;
    wire       upper_lsb;
    wire       lower_lsb;
    wire [2:0] index_next;
    wire       valid_next;

    // These two functions share four inputs and can pack into one 7-series LUT.
    assign upper_present = |request[7:4];
    assign upper_lsb = request[7] | (request[5] & ~request[6]);

    assign lower_lsb = request[3] | (request[1] & ~request[2]);
    assign index_next[2] = upper_present;
    assign index_next[1] = (|request[7:6]) |
                           (~upper_present & (|request[3:2]));
    assign index_next[0] = upper_present ? upper_lsb : lower_lsb;
    assign valid_next = upper_present | (|request[3:0]);

    assign index = index_q;
    assign valid = valid_q;

    always @(posedge clk) begin
        if (rst) begin
            index_q <= 3'd0;
            valid_q <= 1'b0;
        end else begin
            index_q <= index_next;
            valid_q <= valid_next;
        end
    end

endmodule

// @latency 1
module priority_encoder8 (
    input  wire       clk,
    input  wire       rst,
    input  wire [7:0] request,
    output wire [2:0] index,
    output wire       valid
);

    priority_encoder8_core u_priority_encoder8_core (
        .clk     (clk),
        .rst     (rst),
        .request (request),
        .index   (index),
        .valid   (valid)
    );

endmodule