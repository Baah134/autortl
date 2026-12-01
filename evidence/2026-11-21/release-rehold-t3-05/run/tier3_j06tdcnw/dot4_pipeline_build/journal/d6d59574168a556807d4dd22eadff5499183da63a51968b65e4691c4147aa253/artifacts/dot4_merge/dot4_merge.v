`timescale 1ns/1ps
// @latency 1
module dot4_merge (
    input  wire        clk,
    input  wire        rst,
    input  wire [16:0] left_sum,
    input  wire [16:0] right_sum,
    output wire [17:0] dot_result
);

    reg [17:0] result_reg;

    assign dot_result = result_reg;

    always @(posedge clk) begin
        if (rst)
            result_reg <= 18'd0;
        else
            result_reg <= {1'b0, left_sum} + {1'b0, right_sum};
    end

endmodule