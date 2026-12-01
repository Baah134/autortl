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
    wire ready1, ready2, ready3, ready4, ready5;

    reg signed [15:0] history [0:14];
    reg signed [16:0] pair_sum [0:7];
    reg signed [26:0] product [0:7];
    reg signed [27:0] partial_sum [0:3];
    reg signed [27:0] biased_acc;
    reg signed [15:0] result;

    wire signed [27:0] lower_sum;
    wire signed [27:0] upper_sum;
    wire        [14:0] clamped_low;
    wire         [2:0] last_clamp_address;

    // For sign bits {bit26, bit27} in order 00, 01, 10, 11,
    // each output gives 0, 0, 1, 0 for payload 0 and 1, 0, 1, 1 for payload 1.
    // The lower and upper halves select the even and odd payloads, respectively.
    // Physical pairing is left to Vivado. Candidate simulation and routing
    // have not been run.
    localparam [63:0] CLAMP_PAIR_TABLE = 64'hDD44_DD44_D4D4_D4D4;
    localparam  [7:0] CLAMP_BIT_TABLE  = 8'hD4;

    integer i;
    genvar k, p;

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

    assign ready5 = !v5 || out_ready;
    assign ready4 = !v4 || ready5;
    assign ready3 = !v3 || ready4;
    assign ready2 = !v2 || ready3;
    assign ready1 = !v1 || ready2;

    assign in_ready   = ready1;
    assign out_valid  = v5;
    assign out_sample = result;

    assign lower_sum = partial_sum[0] + partial_sum[1];
    assign upper_sum = partial_sum[2] + partial_sum[3];

    assign last_clamp_address = {biased_acc[25], biased_acc[26], biased_acc[27]};
    assign clamped_low[14] = CLAMP_BIT_TABLE[last_clamp_address];

    generate
        for (p = 0; p < 7; p = p + 1) begin : clamp_pair
            wire [4:0] shared_address;

            assign shared_address = {1'b0, biased_acc[12+2*p],
                                     biased_acc[11+2*p], biased_acc[26],
                                     biased_acc[27]};
            assign clamped_low[2*p]   = CLAMP_PAIR_TABLE[{1'b0, shared_address}];
            assign clamped_low[2*p+1] = CLAMP_PAIR_TABLE[{1'b1, shared_address}];
        end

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
                if (!rst) begin
                    if (ready1 && in_valid)
                        pair_sum[k] <= near_extended + far_extended;

                    if (ready2 && v1)
                        product[k] <= pair_sum[k] * H;
                end
            end
        end
    endgenerate

    always @(posedge clk) begin
        if (rst) begin
            v1 <= 1'b0;
            v2 <= 1'b0;
            v3 <= 1'b0;
            v4 <= 1'b0;
            v5 <= 1'b0;

            for (i = 0; i < 15; i = i + 1)
                history[i] <= 16'sd0;
        end else begin
            if (ready1) begin
                v1 <= in_valid;
                if (in_valid) begin
                    history[0] <= in_sample;
                    for (i = 1; i < 15; i = i + 1)
                        history[i] <= history[i-1];
                end
            end

            if (ready2)
                v2 <= v1;

            if (ready3) begin
                v3 <= v2;
                if (v2) begin
                    partial_sum[0] <= product[0] + product[1];
                    partial_sum[1] <= product[2] + product[3];
                    partial_sum[2] <= product[4] + product[5];
                    partial_sum[3] <= product[6] + product[7];
                end
            end

            if (ready4) begin
                v4 <= v3;
                if (v3)
                    biased_acc <= lower_sum + upper_sum + 28'sd1024;
            end

            if (ready5) begin
                v5 <= v4;
                if (v4)
                    result <= {biased_acc[27], clamped_low};
            end
        end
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