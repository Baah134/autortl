`timescale 1ns/1ps
// @latency 1
module counter8_core (
    input  wire       clk,
    input  wire       rst,
    input  wire       enable,
    output wire [7:0] count
);

    reg  [7:0] count_reg;
    wire [7:0] next_count;
    wire       carry_into_bit4;

    assign count = count_reg;
    assign carry_into_bit4 = &count_reg[3:0];

    // Each next-state pair uses at most five distinct inputs for LUT packing.
    assign next_count[1:0] = {
        count_reg[1] ^ count_reg[0],
        ~count_reg[0]
    };

    assign next_count[3:2] = {
        count_reg[3] ^ (&count_reg[2:0]),
        count_reg[2] ^ (&count_reg[1:0])
    };

    assign next_count[5:4] = {
        count_reg[5] ^ (carry_into_bit4 & count_reg[4]),
        count_reg[4] ^ carry_into_bit4
    };

    assign next_count[7:6] = {
        count_reg[7] ^ (carry_into_bit4 & (&count_reg[6:4])),
        count_reg[6] ^ (carry_into_bit4 & (&count_reg[5:4]))
    };

    always @(posedge clk) begin
        if (rst)
            count_reg <= 8'd0;
        else if (enable)
            count_reg <= next_count;
    end

endmodule

// @latency 1
module counter8 (
    input  wire       clk,
    input  wire       rst,
    input  wire       enable,
    output wire [7:0] count
);

    counter8_core u_counter8_core (
        .clk(clk),
        .rst(rst),
        .enable(enable),
        .count(count)
    );

endmodule