`timescale 1ns/1ps

// @latency 1
module priority_encoder8_core (
    input  wire       clk,
    input  wire       rst,
    input  wire [7:0] request,
    output wire [2:0] index,
    output wire       valid
);

    wire [3:0] upper_request;
    wire [3:0] lower_request;
    wire       upper_any;
    wire       lower_any;
    wire       upper_odd;
    wire       lower_odd;
    wire [2:0] index_next;

    reg [2:0] index_reg;
    reg       valid_reg;

    assign upper_request = request[7:4];
    assign lower_request = request[3:0];

    // Each nibble's two functions share a four-bit input for dual-output LUT mapping.
    assign upper_any = |upper_request;
    assign upper_odd = upper_request[3] |
                       (~upper_request[2] & upper_request[1]);
    assign lower_any = |lower_request;
    assign lower_odd = lower_request[3] |
                       (~lower_request[2] & lower_request[1]);

    assign index_next[2] = upper_any;
    assign index_next[1] = (|upper_request[3:2]) |
                           (~upper_any & (|lower_request[3:2]));
    assign index_next[0] = upper_any ? upper_odd : lower_odd;

    assign index = index_reg;
    assign valid = valid_reg;

    always @(posedge clk) begin
        if (rst) begin
            index_reg <= 3'd0;
            valid_reg <= 1'b0;
        end else begin
            index_reg <= index_next;
            valid_reg <= upper_any | lower_any;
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
        .clk(clk),
        .rst(rst),
        .request(request),
        .index(index),
        .valid(valid)
    );

endmodule