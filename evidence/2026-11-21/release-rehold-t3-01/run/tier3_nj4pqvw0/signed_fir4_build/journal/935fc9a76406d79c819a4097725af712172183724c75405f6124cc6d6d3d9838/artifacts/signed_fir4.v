`timescale 1ns/1ps

// @latency 3
module signed_fir4_core (
    input  wire               clk,
    input  wire               rst,
    input  wire signed [7:0]  x,
    input  wire               in_valid,
    output wire               in_ready,
    output wire signed [12:0] out_data,
    output wire               out_valid,
    input  wire               out_ready
);

    reg signed [7:0] x_prev1, x_prev2, x_prev3;
    reg v1, v2, v3;
    reg next_v1, next_v2, next_v3;
    (* dont_touch = "true" *) reg full;
    (* dont_touch = "true" *) reg signed [12:0] data1;
    reg signed [12:0] data2, data3;
    wire r1, r2, r3;

    wire signed [12:0] x_ext;
    wire signed [12:0] prev1_ext, prev2_ext, prev3_ext;
    (* use_dsp = "no" *) wire signed [12:0] tap0, tap1, tap2, tap3;
    (* use_dsp = "no", keep = "true" *)
    wire signed [12:0] diff01, diff23;
    wire signed [47:0] diff01_ext, diff23_ext;
    (* use_dsp = "yes" *) wire signed [47:0] dsp_sum;

    assign x_ext     = {{5{x[7]}}, x};
    assign prev1_ext = {{5{x_prev1[7]}}, x_prev1};
    assign prev2_ext = {{5{x_prev2[7]}}, x_prev2};
    assign prev3_ext = {{5{x_prev3[7]}}, x_prev3};

    assign tap0 = (x_ext <<< 1) + x_ext;
    assign tap1 = (prev1_ext <<< 2) + prev1_ext;
    assign tap2 = (prev2_ext <<< 3) - prev2_ext;
    assign tap3 = prev3_ext <<< 1;

    assign diff01 = tap0 - tap1;
    assign diff23 = tap2 - tap3;
    assign diff01_ext = {{35{diff01[12]}}, diff01};
    assign diff23_ext = {{35{diff23[12]}}, diff23};

    // Infer a combinational DSP adder with data1 kept as a fabric register.
    // The exact sum ranges from -2169 to 2166 and fits in bits [12:0].
    // Candidate DSP utilization and routed timing into data1 are unverified.
    assign dsp_sum = diff01_ext + diff23_ext;

    assign r3 = !v3 || out_ready;
    assign r2 = !v2 || r3;
    assign r1 = !v1 || r2;

    assign in_ready  = !full || out_ready;
    assign out_valid = v3;
    assign out_data  = data3;

    always @(*) begin
        next_v1 = v1;
        next_v2 = v2;
        next_v3 = v3;

        if (r1)
            next_v1 = in_valid;
        if (r2)
            next_v2 = v1;
        if (r3)
            next_v3 = v2;
    end

    always @(posedge clk) begin
        if (rst) begin
            x_prev1 <= 8'sd0;
            x_prev2 <= 8'sd0;
            x_prev3 <= 8'sd0;
            v1      <= 1'b0;
            v2      <= 1'b0;
            v3      <= 1'b0;
            full    <= 1'b0;
        end else begin
            v1   <= next_v1;
            v2   <= next_v2;
            v3   <= next_v3;
            full <= next_v1 & next_v2 & next_v3;

            if (r1 && in_valid) begin
                x_prev1 <= x;
                x_prev2 <= x_prev1;
                x_prev3 <= x_prev2;
                data1   <= dsp_sum[12:0];
            end
            if (r2 && v1)
                data2 <= data1;
            if (r3 && v2)
                data3 <= data2;
        end
    end

endmodule

// @latency 3
module signed_fir4 (
    input  wire               clk,
    input  wire               rst,
    input  wire signed [7:0]  x,
    input  wire               in_valid,
    output wire               in_ready,
    output wire signed [12:0] out_data,
    output wire               out_valid,
    input  wire               out_ready
);

    signed_fir4_core u_signed_fir4_core (
        .clk(clk),
        .rst(rst),
        .x(x),
        .in_valid(in_valid),
        .in_ready(in_ready),
        .out_data(out_data),
        .out_valid(out_valid),
        .out_ready(out_ready)
    );

endmodule