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

    (* keep = "true" *) wire upper_present;
    (* keep = "true" *) wire upper_odd;
    wire index_middle;
    wire index_low;
    wire next_valid;

    // The upper decode functions share a four-bit input set for LUT packing.
    assign upper_present = |request[7:4];
    assign upper_odd = request[7] | (~request[6] & request[5]);

    assign index_middle = (|request[7:6]) |
                          ((~|request[5:4]) & (|request[3:2]));
    assign index_low = upper_present ? upper_odd :
                       (request[3] | (~request[2] & request[1]));
    assign next_valid = upper_present | (|request[3:0]);

    assign index = index_reg;
    assign valid = valid_reg;

    always @(posedge clk) begin
        if (rst) begin
            index_reg <= 3'd0;
            valid_reg <= 1'b0;
        end else begin
            index_reg <= {upper_present, index_middle, index_low};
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