`timescale 1ns/1ps
module mux4 (
    input  wire       clk,
    input  wire       rst,
    input  wire [7:0] a,
    input  wire [7:0] b,
    input  wire [7:0] c,
    input  wire [7:0] d,
    input  wire [1:0] sel,
    output wire [7:0] y
);
    wire select_a;
    wire select_b;
    wire select_c;
    wire [7:0] selected_data;
    reg  [7:0] y_reg;

    assign select_a = (sel === 2'b00);
    assign select_b = (sel === 2'b01);
    assign select_c = (sel === 2'b10);

    assign selected_data = select_a ? a :
                           select_b ? b :
                           select_c ? c : d;

    always @(posedge clk) begin
        if (rst)
            y_reg <= 8'd0;
        else
            y_reg <= selected_data;
    end

    assign y = y_reg;
endmodule