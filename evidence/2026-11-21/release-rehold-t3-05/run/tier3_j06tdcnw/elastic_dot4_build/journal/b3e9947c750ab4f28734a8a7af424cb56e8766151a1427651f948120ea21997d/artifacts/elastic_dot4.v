`timescale 1ns/1ps
// @latency 2
module elastic_dot4_core (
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
    input  wire        in_valid,
    output wire        in_ready,
    output wire [17:0] out_data,
    output wire        out_valid,
    input  wire        out_ready
);

    // The lane 0 product feeds an enabled multiply-add for DSP inference.
    // Dedicated cascade routing and DSP register mapping require checking
    // the synthesized netlist. This candidate has no verification results.
    wire signed [8:0] lane0_a;
    wire signed [8:0] lane0_b;
    wire signed [8:0] lane1_a;
    wire signed [8:0] lane1_b;
    (* use_dsp = "yes" *) wire signed [16:0] lane0_product;
    (* use_dsp = "yes" *) reg [16:0] partial01;

    (* use_dsp = "yes" *) wire [15:0] product2;
    (* use_dsp = "yes" *) wire [15:0] product3;
    (* use_dsp = "no" *) reg [16:0] partial23;
    (* use_dsp = "no" *) reg [17:0] result;

    reg  v1;
    reg  v2;
    wire stage2_ready;
    wire capture_input;

    assign lane0_a = {1'b0, a0};
    assign lane0_b = {1'b0, b0};
    assign lane1_a = {1'b0, a1};
    assign lane1_b = {1'b0, b1};
    assign lane0_product = lane0_a * lane0_b;

    assign product2 = $signed({1'b0, a2}) * $signed({1'b0, b2});
    assign product3 = $signed({1'b0, a3}) * $signed({1'b0, b3});

    assign stage2_ready = !v2 || out_ready;
    assign in_ready = !v1 || stage2_ready;
    assign capture_input = !rst && in_ready && in_valid;
    assign out_valid = v2;
    assign out_data = result;

    always @(posedge clk) begin
        if (capture_input) begin
            // The unsigned pair sum is at most 130050 and fits in 17 bits.
            partial01 <= (lane1_a * lane1_b) + lane0_product;
            partial23 <= {1'b0, product2} + {1'b0, product3};
        end
    end

    always @(posedge clk) begin
        if (rst) begin
            v1 <= 1'b0;
            v2 <= 1'b0;
        end else begin
            if (in_ready)
                v1 <= in_valid;

            if (stage2_ready) begin
                v2 <= v1;
                if (v1)
                    result <= {1'b0, partial01} + {1'b0, partial23};
            end
        end
    end

endmodule

// @latency 2
module elastic_dot4 (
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
    input  wire        in_valid,
    output wire        in_ready,
    output wire [17:0] out_data,
    output wire        out_valid,
    input  wire        out_ready
);

    elastic_dot4_core u_elastic_dot4_core (
        .clk(clk),
        .rst(rst),
        .a0(a0),
        .b0(b0),
        .a1(a1),
        .b1(b1),
        .a2(a2),
        .b2(b2),
        .a3(a3),
        .b3(b3),
        .in_valid(in_valid),
        .in_ready(in_ready),
        .out_data(out_data),
        .out_valid(out_valid),
        .out_ready(out_ready)
    );

endmodule