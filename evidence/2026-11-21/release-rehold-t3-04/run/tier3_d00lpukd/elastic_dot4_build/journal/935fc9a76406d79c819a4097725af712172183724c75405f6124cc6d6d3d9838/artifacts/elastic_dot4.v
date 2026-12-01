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

    wire stage2_ready;
    wire capture_pairs;
    reg v1;
    reg v2;

    // Request DSP inference for each registered sum of products.
    // Cascade routing, PREG absorption, and candidate acceptance are unverified.
    (* use_dsp = "yes" *) reg [16:0] partial01;
    (* use_dsp = "yes" *) reg [16:0] partial23;
    (* use_dsp = "no" *) reg [17:0] result;

    assign stage2_ready = !v2 || out_ready;
    assign in_ready = !v1 || stage2_ready;
    assign capture_pairs = !rst && in_ready && in_valid;
    assign out_valid = v2;
    assign out_data = result;

    always @(posedge clk) begin
        if (capture_pairs) begin
            partial01 <= ({1'b0, a0} * {1'b0, b0})
                       + ({1'b0, a1} * {1'b0, b1});
            partial23 <= ({1'b0, a2} * {1'b0, b2})
                       + ({1'b0, a3} * {1'b0, b3});
        end
    end

    always @(posedge clk) begin
        if (rst) begin
            v1 <= 1'b0;
            v2 <= 1'b0;
        end else begin
            if (stage2_ready) begin
                v2 <= v1;
                if (v1)
                    result <= {1'b0, partial01} + {1'b0, partial23};
            end

            if (in_ready)
                v1 <= in_valid;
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