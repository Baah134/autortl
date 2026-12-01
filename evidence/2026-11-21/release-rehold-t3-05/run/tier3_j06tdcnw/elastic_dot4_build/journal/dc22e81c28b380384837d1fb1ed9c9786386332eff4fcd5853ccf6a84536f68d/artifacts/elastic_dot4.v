`timescale 1ns/1ps

// When both slots are full, in_ready must follow out_ready between clock edges.
// A direct register output would miss those changes and alter handshakes.
// Please replan timing closure around the required combinational ready path.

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

    (* use_dsp = "yes" *) wire [15:0] product0;
    (* use_dsp = "yes" *) wire [15:0] product1;
    (* use_dsp = "yes" *) wire [15:0] product2;
    (* use_dsp = "yes" *) wire [15:0] product3;

    (* use_dsp = "no" *) reg [16:0] partial01;
    (* use_dsp = "no" *) reg [16:0] partial23;

    reg v1;
    reg v2;
    wire stage2_ready;
    wire result_enable;
    wire [47:0] add_ab;
    wire [47:0] add_c;

    // Request DSP ALU and output-register inference. Vivado determines
    // the physical register packing during synthesis.
    (* use_dsp = "yes" *) reg [47:0] sum_p;

    assign product0 = $signed({1'b0, a0}) * $signed({1'b0, b0});
    assign product1 = $signed({1'b0, a1}) * $signed({1'b0, b1});
    assign product2 = $signed({1'b0, a2}) * $signed({1'b0, b2});
    assign product3 = $signed({1'b0, a3}) * $signed({1'b0, b3});

    assign stage2_ready = !v2 || out_ready;
    assign in_ready = !v1 || stage2_ready;
    assign out_valid = v2;
    assign out_data = sum_p[17:0];

    assign add_ab = {31'b0, partial01};
    assign add_c = {31'b0, partial23};
    assign result_enable = !rst && stage2_ready && v1;

    always @(posedge clk) begin
        if (result_enable)
            sum_p <= add_ab + add_c;
    end

    always @(posedge clk) begin
        if (rst) begin
            v1 <= 1'b0;
            v2 <= 1'b0;
        end else begin
            if (stage2_ready)
                v2 <= v1;

            if (in_ready) begin
                v1 <= in_valid;
                if (in_valid) begin
                    partial01 <= {1'b0, product0} + {1'b0, product1};
                    partial23 <= {1'b0, product2} + {1'b0, product3};
                end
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