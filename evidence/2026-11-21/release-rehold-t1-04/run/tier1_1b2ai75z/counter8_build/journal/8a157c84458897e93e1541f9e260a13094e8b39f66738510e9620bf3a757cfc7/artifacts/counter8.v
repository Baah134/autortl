`timescale 1ns/1ps
// @latency 1
module counter8_core (
    input  wire       clk,
    input  wire       rst,
    input  wire       enable,
    output wire [7:0] count
);

    reg  [7:0] count_reg;
    wire [7:0] incremented_count;
    wire [7:0] carry_in;

    assign count = count_reg;

    // Model the two cascaded carry groups in behavioral RTL.
    assign carry_in[0] = 1'b1;
    assign carry_in[3:1] = {
        &count_reg[2:0],
        &count_reg[1:0],
        count_reg[0]
    };
    assign carry_in[4] = &count_reg[3:0];
    assign carry_in[7:5] = {
        carry_in[4] & (&count_reg[6:4]),
        carry_in[4] & (&count_reg[5:4]),
        carry_in[4] & count_reg[4]
    };
    assign incremented_count = count_reg ^ carry_in;

    always @(posedge clk) begin
        if (rst)
            count_reg <= 8'd0;
        else if (enable)
            count_reg <= incremented_count;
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