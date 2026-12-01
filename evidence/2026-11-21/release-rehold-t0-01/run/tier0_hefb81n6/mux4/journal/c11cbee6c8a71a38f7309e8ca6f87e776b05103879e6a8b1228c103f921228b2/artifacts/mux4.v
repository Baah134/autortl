`timescale 1ns/1ps
module mux4 (
    input  wire       clk,
    input  wire       rst,
    input  wire [7:0] a, b, c, d,
    input  wire [1:0] sel,
    output reg  [7:0] y
);
    always @(posedge clk) begin
        if (rst) begin
            y <= 8'd0;
        end else begin
            // Reduction XOR is binary only when both selector bits are known.
            case (^sel)
                1'b0, 1'b1: y <= sel[1] ? (sel[0] ? d : c)
                                          : (sel[0] ? b : a);
                default:   y <= d;
            endcase
        end
    end
endmodule