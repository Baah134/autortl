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

    (* use_dsp = "yes" *) wire [15:0] product0;
    (* use_dsp = "yes" *) wire [15:0] product1;
    (* use_dsp = "yes" *) wire [15:0] product2;
    (* use_dsp = "yes" *) wire [15:0] product3;
    (* use_dsp = "yes" *) wire [17:0] final_sum;
    wire stage2_ready;

    reg [16:0] partial01;
    reg [16:0] partial23;
    reg [17:0] result;
    reg        v1;
    reg        v2;

    assign product0 = a0 * b0;
    assign product1 = a1 * b1;
    assign product2 = a2 * b2;
    assign product3 = a3 * b3;

    // The all-255 vector adds 130050 + 130050 = 260100.
    assign final_sum = {1'b0, partial01} + {1'b0, partial23};

    assign stage2_ready = !v2 || out_ready;
    assign in_ready     = !v1 || stage2_ready;
    assign out_valid    = v2;
    assign out_data     = result;

    always @(posedge clk) begin
        if (rst) begin
            v1 <= 1'b0;
            v2 <= 1'b0;
        end else begin
            if (stage2_ready) begin
                v2 <= v1;
                if (v1)
                    result <= final_sum;
            end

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