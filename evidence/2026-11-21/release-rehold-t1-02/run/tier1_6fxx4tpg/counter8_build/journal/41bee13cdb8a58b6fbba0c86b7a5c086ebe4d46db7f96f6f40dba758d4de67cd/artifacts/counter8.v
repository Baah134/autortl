`timescale 1ns/1ps
// @latency 1
module counter8_core (
    input  wire       clk,
    input  wire       rst,
    input  wire       enable,
    output wire [7:0] count
);

    reg [7:0] count_reg;
    wire [7:0] incremented_count;
    (* keep = "true" *) wire low_nibble_carry;

    assign low_nibble_carry = &count_reg[3:0];

    // Each pair has at most five distinct inputs for dual-output LUT mapping.
    assign incremented_count[1:0] = {
        count_reg[1] ^ count_reg[0],
        count_reg[0] ^ 1'b1
    };
    assign incremented_count[3:2] = {
        count_reg[3] ^ (&count_reg[2:0]),
        count_reg[2] ^ (&count_reg[1:0])
    };
    assign incremented_count[5:4] = {
        count_reg[5] ^ (low_nibble_carry & count_reg[4]),
        count_reg[4] ^ low_nibble_carry
    };
    assign incremented_count[7:6] = {
        count_reg[7] ^ (low_nibble_carry & (&count_reg[6:4])),
        count_reg[6] ^ (low_nibble_carry & (&count_reg[5:4]))
    };

    assign count = count_reg;

    // For every binary state, adding one flips bit i exactly when the
    // lower i bits are all ones. The carry above bit 7 is discarded.
    // For each of those 256 states, {rst, enable} = 00 holds, 01 increments,
    // and both 10 and 11 clear the count on the rising edge.
    // Analytical mutant witnesses (state, rst, enable -> expected, mutant):
    // Suppress carry into bit 4:   8'h0f, 0, 1 -> 8'h10, 8'h00
    // Increment while disabled:   8'h01, 0, 0 -> 8'h01, 8'h02
    // Give enable reset priority: 8'h01, 1, 1 -> 8'h00, 8'h02
    // Candidate simulation and physical LUT mapping are unverified.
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