`timescale 1ns/1ps

// @latency 1
module priority_encoder8_core (
    input  wire       clk,
    input  wire       rst,
    input  wire [7:0] request,
    output wire [2:0] index,
    output wire       valid
);

    wire       upper_present;
    wire       upper_highest_odd;
    wire       lower_highest_odd;
    wire [2:0] next_index;
    reg  [2:0] index_reg;
    reg        valid_reg;

    assign upper_present = |request[7:4];
    assign upper_highest_odd = request[7] | (~request[6] & request[5]);
    assign lower_highest_odd = request[3] | (~request[2] & request[1]);

    assign next_index[2] = upper_present;
    assign next_index[1] = (|request[7:6]) |
                           (~upper_present & (|request[3:2]));
    assign next_index[0] = upper_present ? upper_highest_odd
                                         : lower_highest_odd;

    assign index = index_reg;
    assign valid = valid_reg;

    always @(posedge clk) begin
        if (rst) begin
            index_reg <= 3'd0;
            valid_reg <= 1'b0;
        end else begin
            index_reg <= next_index;
            valid_reg <= upper_present | (|request[3:0]);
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