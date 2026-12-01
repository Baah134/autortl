`timescale 1ns/1ps
module mux4 (
    input  wire       clk,
    input  wire       rst,
    input  wire [7:0] a, b, c, d,
    input  wire [1:0] sel,
    output wire [7:0] y
);
    reg [2:0] replace_stage;
    reg [7:0] y_reg;
    wire [7:0] stage_a;
    wire [7:0] stage_b;
    wire [7:0] stage_c;

    always @(*) begin
        replace_stage = 3'b000;
        case (sel)
            2'd0: replace_stage = 3'b001;
            2'd1: replace_stage = 3'b010;
            2'd2: replace_stage = 3'b100;
            default: replace_stage = 3'b000;
        endcase
    end

    // Model the three carry mux stages in behavioral RTL.
    // Device mapping and candidate acceptance are unverified.
    assign stage_a = replace_stage[0] ? a : d;
    assign stage_b = replace_stage[1] ? b : stage_a;
    assign stage_c = replace_stage[2] ? c : stage_b;

    always @(posedge clk) begin
        if (rst)
            y_reg <= 8'd0;
        else
            y_reg <= stage_c;
    end

    assign y = y_reg;
endmodule