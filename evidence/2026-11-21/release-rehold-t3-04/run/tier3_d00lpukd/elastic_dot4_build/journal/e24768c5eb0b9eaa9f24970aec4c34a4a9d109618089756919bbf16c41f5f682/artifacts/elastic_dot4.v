`timescale 1ns/1ps

// A direct register output for in_ready is incompatible with the contract.
// With both slots occupied, in_ready follows out_ready between rising edges.
// A register would miss those changes and alter which transfers are accepted.
// Replan timing closure with harness-controlled physical optimization while
// preserving immediate backpressure propagation. Timing closure is unverified.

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

    // Request a fabric-input DSP48E1 adder with the output register enabled.
    // The exact primitive configuration depends on Vivado inference.
    (* use_dsp = "yes" *) reg [47:0] result;
    (* use_dsp = "yes" *) wire [47:0] final_sum;
    wire stage2_ready;
    wire result_enable;
    reg v1;
    reg v2;

    assign product0 = a0 * b0;
    assign product1 = a1 * b1;
    assign product2 = a2 * b2;
    assign product3 = a3 * b3;
    assign final_sum = {31'b0, partial01} + {31'b0, partial23};

    assign stage2_ready = !v2 || out_ready;
    assign in_ready = !v1 || stage2_ready;
    assign result_enable = !rst && stage2_ready && v1;
    assign out_valid = v2;
    assign out_data = result[17:0];

    always @(posedge clk) begin
        if (result_enable)
            result <= final_sum;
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