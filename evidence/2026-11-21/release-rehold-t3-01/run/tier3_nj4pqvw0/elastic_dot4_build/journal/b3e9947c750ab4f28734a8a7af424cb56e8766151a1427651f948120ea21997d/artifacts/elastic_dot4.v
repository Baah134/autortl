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

    // Behavioral control equations leave dual-output LUT packing to Vivado.
    // Candidate promotion is pending evaluator, integration, receipt and
    // routed timing and utilization evidence.
    wire stage2_ready;
    wire stage1_capture;
    wire stage2_capture;
    reg  v1;
    reg  v2;

    (* use_dsp = "yes" *) wire [16:0] first01;
    (* use_dsp = "yes" *) wire [16:0] first23;
    (* use_dsp = "yes" *) reg  [16:0] partial01;
    (* use_dsp = "yes" *) reg  [16:0] partial23;
    (* use_dsp = "yes" *) reg  [17:0] result;

    assign stage2_ready = !v2 || out_ready;
    assign in_ready = !v1 || !v2 || out_ready;
    assign stage1_capture = !rst && in_valid && (!v1 || !v2 || out_ready);
    assign stage2_capture = !rst && v1 && (!v2 || out_ready);

    assign out_valid = v2;
    assign out_data = result;

    assign first01 = {1'b0, a0} * {1'b0, b0};
    assign first23 = {1'b0, a2} * {1'b0, b2};

    always @(posedge clk) begin
        if (stage1_capture) begin
            partial01 <= first01 + ({1'b0, a1} * {1'b0, b1});
            partial23 <= first23 + ({1'b0, a3} * {1'b0, b3});
        end
    end

    always @(posedge clk) begin
        if (stage2_capture)
            result <= {1'b0, partial01} + {1'b0, partial23};
    end

    always @(posedge clk) begin
        if (rst) begin
            v1 <= 1'b0;
            v2 <= 1'b0;
        end else begin
            if (in_ready)
                v1 <= in_valid;
            if (stage2_ready)
                v2 <= v1;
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