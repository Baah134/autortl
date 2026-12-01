`timescale 1ns/1ps

// @latency 1
module priority_encoder8_core (
    input  wire       clk,
    input  wire       rst,
    input  wire [7:0] request,
    output wire [2:0] index,
    output wire       valid
);
    reg  [2:0] index_reg;
    reg        valid_reg;
    wire [2:0] next_index;
    wire       next_valid;
    wire       lower_odd;

    assign index = index_reg;
    assign valid = valid_reg;

    assign next_index[2] = |request[7:4];
    assign next_valid = next_index[2] | (|request[3:0]);

    assign lower_odd = request[3] | (~request[2] & request[1]);
    assign next_index[0] = request[7] |
                           (~request[6] &
                            (request[5] | (~request[4] & lower_odd)));

    // Requests 7 and 6 set this bit directly. Requests 5 and 4
    // block the lower group when neither higher request is asserted.
    assign next_index[1] = (|request[7:6]) |
                           ((~|request[5:4]) & (|request[3:2]));

    always @(posedge clk) begin
        if (rst) begin
            index_reg <= 3'd0;
            valid_reg <= 1'b0;
        end else begin
            index_reg <= next_index;
            valid_reg <= next_valid;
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