`timescale 1ns/1ps
// @latency 1
module priority_encoder8_core (
    input  wire       clk,
    input  wire       rst,
    input  wire [7:0] request,
    output wire [2:0] index,
    output wire       valid
);

    reg [2:0] index_reg;
    reg       valid_reg;
    reg [2:0] next_index;

    assign index = index_reg;
    assign valid = valid_reg;

    always @(*) begin
        next_index = 3'd0;
        if (request[7])
            next_index = 3'd7;
        else if (request[6])
            next_index = 3'd6;
        else if (request[5])
            next_index = 3'd5;
        else if (request[4])
            next_index = 3'd4;
        else if (request[3])
            next_index = 3'd3;
        else if (request[2])
            next_index = 3'd2;
        else if (request[1])
            next_index = 3'd1;
    end

    always @(posedge clk) begin
        if (rst) begin
            index_reg <= 3'd0;
            valid_reg <= 1'b0;
        end else begin
            index_reg <= next_index;
            valid_reg <= |request;
        end
    end

endmodule
`timescale 1ns/1ps
// @latency 1
// Inherited fixed logical latency from transparent typed child wiring; not measured timing.
module priority_encoder8 (
    input wire clk,
    input wire rst,
    input wire [7:0] request,
    output wire [2:0] index,
    output wire valid
);
    priority_encoder8_core u_priority_encoder8_core (
        .clk(clk),
        .rst(rst),
        .request(request),
        .index(index),
        .valid(valid)
    );
endmodule
