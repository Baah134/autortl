`timescale 1ns/1ps
// @latency 5
module fir16_sym_core (
    input  wire               clk,
    input  wire               rst,
    input  wire signed [15:0] in_sample,
    input  wire               in_valid,
    output wire               in_ready,
    output wire signed [15:0] out_sample,
    output wire               out_valid,
    input  wire               out_ready
);

    reg v1, v2, v3, v4, v5;
    wire next_v1, next_v2, next_v3, next_v4, next_v5;
    wire write1, write2, write3, write4, write5;
    (* keep = "true" *) wire ready4;

    reg signed [15:0] history [0:14];
    reg signed [16:0] pair_sum [0:7];
    reg signed [26:0] product [0:7];
    reg signed [27:0] partial_sum [0:3];
    reg signed [27:0] biased_acc;
    reg signed [15:0] result;

    wire signed [27:0] lower_sum;
    wire signed [27:0] upper_sum;
    wire               overflow;
    wire        [14:0] clamped_low;

    integer i;
    genvar k;

    function signed [9:0] coefficient;
        input integer index;
        begin
            case (index)
                0: coefficient = -10'sd6;
                1: coefficient = -10'sd20;
                2: coefficient = -10'sd24;
                3: coefficient =  10'sd18;
                4: coefficient =  10'sd110;
                5: coefficient =  10'sd226;
                6: coefficient =  10'sd330;
                7: coefficient =  10'sd390;
                default: coefficient = 10'sd0;
            endcase
        end
    endfunction

    assign ready4 = out_ready || !(v4 && v5);
    assign in_ready = ready4 || !(v1 && v2 && v3);

    // Each next-valid and write pair shares at most five inputs for LUT packing.
    // A blocked slot is already occupied, so its next valid bit is high.
    assign next_v1 = !rst && (in_valid || !in_ready);
    assign write1  = !rst && in_valid && in_ready;

    assign next_v2 = !rst && (v1 || (!ready4 && v2 && v3));
    assign write2  = !rst && v1 && (ready4 || !(v2 && v3));

    assign next_v3 = !rst && (v2 || (!ready4 && v3));
    assign write3  = !rst && v2 && (ready4 || !v3);

    assign next_v4 = !rst && (v3 || (!out_ready && v4 && v5));
    assign write4  = !rst && v3 && (out_ready || !(v4 && v5));

    assign next_v5 = !rst && (v4 || (!out_ready && v5));
    assign write5  = !rst && v4 && (out_ready || !v5);

    assign out_valid  = v5;
    assign out_sample = result;

    assign lower_sum = partial_sum[0] + partial_sum[1];
    assign upper_sum = partial_sum[2] + partial_sum[3];

    // The scaled value fits in 16 bits when its top two bits agree.
    assign overflow = biased_acc[27] ^ biased_acc[26];
    assign clamped_low = overflow ? {15{~biased_acc[27]}} : biased_acc[25:11];

    generate
        for (k = 0; k < 8; k = k + 1) begin : tap_pair
            localparam signed [9:0] H = coefficient(k);

            wire signed [15:0] near_sample;
            wire signed [15:0] far_sample;
            wire signed [16:0] near_extended;
            wire signed [16:0] far_extended;

            if (k == 0) begin : current_sample
                assign near_sample = in_sample;
            end else begin : delayed_sample
                assign near_sample = history[k-1];
            end

            assign far_sample    = history[14-k];
            assign near_extended = {near_sample[15], near_sample};
            assign far_extended  = {far_sample[15], far_sample};

            always @(posedge clk) begin
                if (write1)
                    pair_sum[k] <= near_extended + far_extended;

                if (write2)
                    product[k] <= pair_sum[k] * H;
            end
        end
    endgenerate

    always @(posedge clk) begin
        v1 <= next_v1;
        v2 <= next_v2;
        v3 <= next_v3;
        v4 <= next_v4;
        v5 <= next_v5;
    end

    always @(posedge clk) begin
        if (rst) begin
            for (i = 0; i < 15; i = i + 1)
                history[i] <= 16'sd0;
        end else if (write1) begin
            history[0] <= in_sample;
            for (i = 1; i < 15; i = i + 1)
                history[i] <= history[i-1];
        end
    end

    always @(posedge clk) begin
        if (write3) begin
            partial_sum[0] <= product[0] + product[1];
            partial_sum[1] <= product[2] + product[3];
            partial_sum[2] <= product[4] + product[5];
            partial_sum[3] <= product[6] + product[7];
        end

        if (write4)
            biased_acc <= lower_sum + upper_sum + 28'sd1024;

        if (write5)
            result <= {biased_acc[27], clamped_low};
    end

endmodule

// @latency 5
module fir16_sym (
    input  wire               clk,
    input  wire               rst,
    input  wire signed [15:0] in_sample,
    input  wire               in_valid,
    output wire               in_ready,
    output wire signed [15:0] out_sample,
    output wire               out_valid,
    input  wire               out_ready
);
    fir16_sym_core u_fir16_sym_core (
        .clk(clk),
        .rst(rst),
        .in_sample(in_sample),
        .in_valid(in_valid),
        .in_ready(in_ready),
        .out_sample(out_sample),
        .out_valid(out_valid),
        .out_ready(out_ready)
    );
endmodule