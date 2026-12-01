`timescale 1ns/1ps
// @latency 1
module counter8_core (
    input  wire       clk,
    input  wire       rst,
    input  wire       enable,
    output wire [7:0] count
);

    reg  [7:0] count_reg;
    wire [7:0] incremented;
    (* keep = "true" *) wire carry_into_bit4;

    assign count = count_reg;
    assign carry_into_bit4 = &count_reg[3:0];

    // Each adjacent pair uses at most five distinct inputs for LUT packing.
    assign incremented[0] = ~count_reg[0];
    assign incremented[1] = count_reg[1] ^ count_reg[0];

    assign incremented[2] = count_reg[2] ^ (&count_reg[1:0]);
    assign incremented[3] = count_reg[3] ^ (&count_reg[2:0]);

    assign incremented[4] = count_reg[4] ^ carry_into_bit4;
    assign incremented[5] = count_reg[5] ^ (carry_into_bit4 & count_reg[4]);

    assign incremented[6] = count_reg[6] ^ (carry_into_bit4 & (&count_reg[5:4]));
    assign incremented[7] = count_reg[7] ^ (carry_into_bit4 & (&count_reg[6:4]));

    // For every binary state, the increment clears all trailing ones and
    // sets the first zero, if present. Thus 7F becomes 80 and FF becomes 00.
    // For {rst, enable} = 00, 01, 10, 11 the next state is respectively
    // hold, increment modulo 256, zero, zero for all 256 states.
    // Broken carry (carry_into_bit4 stuck low) fails for every enabled,
    // non-reset state ending in F, including 7F -> 70 and FF -> F0.
    // Enable-over-reset fails with both controls high in every state
    // except FF. From 00 it produces 01 instead of 00.
    always @(posedge clk) begin
        if (rst)
            count_reg <= 8'd0;
        else if (enable)
            count_reg <= incremented;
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