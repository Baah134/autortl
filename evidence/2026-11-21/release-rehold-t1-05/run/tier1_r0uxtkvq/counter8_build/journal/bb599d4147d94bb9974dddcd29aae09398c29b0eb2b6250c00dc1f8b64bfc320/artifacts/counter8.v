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

    assign count = count_reg;

    // Adding the one-bit enable lets Vivado infer the carry chain.
    // Carry into bit 0 is enable. Each bit XORs its incoming carry
    // and propagates that carry only when the current bit is one.
    assign next_count = count_reg + {7'b0, enable};

    // For every binary state, reset yields zero for either enable value.
    // With reset low, adding zero holds and adding one wraps modulo 256.
    // Only the rising clock edge updates count.
    // Analytical mutant witnesses (count, rst, enable):
    // Reset priority:  (8'h01, 1, 1) must yield 8'h00, not 8'h02.
    // Disabled hold:   (8'h01, 0, 0) must yield 8'h01, not 8'h02.
    // Broken cascade:  (8'h0f, 0, 1) must yield 8'h10, not 8'h00.
    always @(posedge clk) begin
        if (rst)
            count_reg <= 8'd0;
        else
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
        .clk   (clk),
        .rst   (rst),
        .enable(enable),
        .count (count)
    );

endmodule