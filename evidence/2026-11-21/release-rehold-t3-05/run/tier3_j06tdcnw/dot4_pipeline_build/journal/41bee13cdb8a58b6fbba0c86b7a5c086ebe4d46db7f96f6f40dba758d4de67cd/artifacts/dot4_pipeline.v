`timescale 1ns/1ps

// The pair stages use behavioral DSP inference. Vivado determines the
// cascade routing and register packing. Candidate synthesis and simulation
// have not been run.

// @latency 1
module dot4_pair01 (
    input  wire        clk,
    input  wire        rst,
    input  wire [7:0]  a0,
    input  wire [7:0]  b0,
    input  wire [7:0]  a1,
    input  wire [7:0]  b1,
    output wire [16:0] pair01_sum
);
    wire signed [8:0] a0_ext;
    wire signed [8:0] b0_ext;
    wire signed [8:0] a1_ext;
    wire signed [8:0] b1_ext;

    (* use_dsp = "yes" *) wire signed [17:0] product0;
    (* use_dsp = "yes" *) reg  signed [17:0] sum_reg;

    assign a0_ext = {1'b0, a0};
    assign b0_ext = {1'b0, b0};
    assign a1_ext = {1'b0, a1};
    assign b1_ext = {1'b0, b1};

    assign product0 = a0_ext * b0_ext;
    assign pair01_sum = sum_reg[16:0];

    always @(posedge clk) begin
        if (rst)
            sum_reg <= 18'sd0;
        else
            sum_reg <= product0 + a1_ext * b1_ext;
    end
endmodule

// @latency 1
module dot4_pair23 (
    input  wire        clk,
    input  wire        rst,
    input  wire [7:0]  a2,
    input  wire [7:0]  b2,
    input  wire [7:0]  a3,
    input  wire [7:0]  b3,
    output wire [16:0] pair23_sum
);
    wire signed [8:0] a2_ext;
    wire signed [8:0] b2_ext;
    wire signed [8:0] a3_ext;
    wire signed [8:0] b3_ext;

    (* use_dsp = "yes" *) wire signed [17:0] product2;
    (* use_dsp = "yes" *) reg  signed [17:0] sum_reg;

    assign a2_ext = {1'b0, a2};
    assign b2_ext = {1'b0, b2};
    assign a3_ext = {1'b0, a3};
    assign b3_ext = {1'b0, b3};

    assign product2 = a2_ext * b2_ext;
    assign pair23_sum = sum_reg[16:0];

    always @(posedge clk) begin
        if (rst)
            sum_reg <= 18'sd0;
        else
            sum_reg <= product2 + a3_ext * b3_ext;
    end
endmodule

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

module dot4_pipeline (
    input  wire        clk,
    input  wire        rst,
    input  wire [7:0]  a0,
    input  wire [7:0]  b0,
    input  wire [7:0]  a1,
    input  wire [7:0]  b1,
    input  wire [7:0]  a2,
    input  wire [7:0]  b2,
    input  wire [7:0]  a3,
    input  wire [7:0]  b3,
    output wire [17:0] dot_result
);
    wire [16:0] pair01_sum;
    wire [16:0] pair23_sum;

    dot4_pair01 u_dot4_pair01 (
        .clk(clk),
        .rst(rst),
        .a0(a0),
        .b0(b0),
        .a1(a1),
        .b1(b1),
        .pair01_sum(pair01_sum)
    );

    dot4_pair23 u_dot4_pair23 (
        .clk(clk),
        .rst(rst),
        .a2(a2),
        .b2(b2),
        .a3(a3),
        .b3(b3),
        .pair23_sum(pair23_sum)
    );

    dot4_merge u_dot4_merge (
        .clk(clk),
        .rst(rst),
        .left_sum(pair01_sum),
        .right_sum(pair23_sum),
        .dot_result(dot_result)
    );
endmodule