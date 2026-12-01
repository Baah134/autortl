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

    wire [8:0] a0_unsigned = {1'b0, a0};
    wire [8:0] b0_unsigned = {1'b0, b0};
    wire [8:0] a1_unsigned = {1'b0, a1};
    wire [8:0] b1_unsigned = {1'b0, b1};
    wire [8:0] a2_unsigned = {1'b0, a2};
    wire [8:0] b2_unsigned = {1'b0, b2};
    wire [8:0] a3_unsigned = {1'b0, a3};
    wire [8:0] b3_unsigned = {1'b0, b3};

    (* use_dsp = "yes" *) wire [16:0] upstream01;
    (* use_dsp = "yes" *) wire [16:0] upstream23;
    (* use_dsp = "yes" *) reg  [16:0] partial01;
    (* use_dsp = "yes" *) reg  [16:0] partial23;

    // The behavioral RTL rule requires DSP inference for the registered adder.
    // Candidate DSP packing, routed metrics, and gate results are unverified.
    (* use_dsp = "yes" *) wire [17:0] final_sum;
    (* use_dsp = "yes" *) reg  [17:0] result;

    reg v1;
    reg v2;

    wire stage2_ready = !v2 || out_ready;
    wire capture_partials = !rst && in_ready && in_valid;
    wire capture_result = !rst && stage2_ready && v1;

    assign upstream01 = a0_unsigned * b0_unsigned;
    assign upstream23 = a2_unsigned * b2_unsigned;
    assign final_sum = {1'b0, partial01} + {1'b0, partial23};

    assign in_ready  = !v1 || stage2_ready;
    assign out_valid = v2;
    assign out_data  = result;

    always @(posedge clk) begin
        if (capture_partials) begin
            partial01 <= (a1_unsigned * b1_unsigned) + upstream01;
            partial23 <= (a3_unsigned * b3_unsigned) + upstream23;
        end

        if (capture_result)
            result <= final_sum;
    end

    always @(posedge clk) begin
        if (rst) begin
            v1 <= 1'b0;
            v2 <= 1'b0;
        end else begin
            if (stage2_ready)
                v2 <= v1;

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