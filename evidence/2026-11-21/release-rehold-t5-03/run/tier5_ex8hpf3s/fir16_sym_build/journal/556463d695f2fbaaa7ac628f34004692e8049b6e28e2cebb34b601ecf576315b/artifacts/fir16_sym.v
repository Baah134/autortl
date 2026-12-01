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

    reg signed [15:0] history [0:14];
    reg v1, v2, v3, v4, v5;

    wire ready5 = !v5 || out_ready;
    wire ready4 = !v4 || ready5;
    wire ready3 = !v3 || ready4;
    wire ready2 = !v2 || ready3;
    wire ready1 = !v1 || ready2;

    assign in_ready = ready1;
    assign out_valid = v5;

    wire signed [26:0] product [0:7];
    reg signed [27:0] sum3 [0:3];
    reg signed [27:0] sum4 [0:1];
    reg signed [15:0] result5;

    assign out_sample = result5;

    wire signed [27:0] acc = sum4[0] + sum4[1];
    wire signed [27:0] biased_acc = acc + 28'sd1024;
    wire signed [16:0] quotient = biased_acc >>> 11;

    localparam [63:0] PAIR_CLAMP_TABLE = 64'hDD44DD44_D4D4D4D4;
    localparam [7:0] BIT14_CLAMP_TABLE = 8'hD4;

    wire signed [15:0] saturated;
    wire [2:0] bit14_address = {quotient[14], quotient[15], quotient[16]};

    assign saturated[15] = quotient[16];
    assign saturated[14] = BIT14_CLAMP_TABLE[bit14_address];

    // Both outputs share the payload and quotient high bits. The lower
    // output reads the lower half, and the upper output reads the upper half.
    // Each table passes its payload for high bits 00 or 11, emits one for
    // positive overflow (01), and emits zero for negative overflow (10).
    genvar pair_index;
    generate
        for (pair_index = 0; pair_index < 7; pair_index = pair_index + 1) begin : gen_saturation_table
            wire [4:0] shared_address =
                {1'b0, quotient[2*pair_index +: 2], quotient[15], quotient[16]};
            wire [5:0] lower_address = {1'b0, shared_address};
            wire [5:0] upper_address = {1'b1, shared_address};

            assign saturated[2*pair_index] = PAIR_CLAMP_TABLE[lower_address];
            assign saturated[2*pair_index+1] = PAIR_CLAMP_TABLE[upper_address];
        end
    endgenerate

    // Table boundary results for quotients -32769, -32768, -32767,
    // 32766, 32767, and 32768 are 8000, 8000, 8001, 7ffe, 7fff, and 7fff.
    // Accumulator ties at -1024 and +1024 round to 0 and 1, respectively.
    // Candidate simulation, routed LUT packing, and the separate mutant
    // run remain unverified. For the mutant, XOR saturated[0] with
    // quotient[15] & ~quotient[16] to present 7ffe on positive overflow.

    genvar tap;
    generate
        for (tap = 0; tap < 8; tap = tap + 1) begin : gen_tap
            localparam signed [9:0] COEFF =
                (tap == 0) ? -10'sd6  :
                (tap == 1) ? -10'sd20 :
                (tap == 2) ? -10'sd24 :
                (tap == 3) ?  10'sd18 :
                (tap == 4) ?  10'sd110 :
                (tap == 5) ?  10'sd226 :
                (tap == 6) ?  10'sd330 : 10'sd390;

            wire signed [15:0] recent_sample;
            reg signed [16:0] pair1;
            reg signed [26:0] product2;

            if (tap == 0) begin : gen_input
                assign recent_sample = in_sample;
            end else begin : gen_history
                assign recent_sample = history[tap-1];
            end

            always @(posedge clk) begin
                if (!rst) begin
                    if (ready1 && in_valid)
                        pair1 <= recent_sample + history[14-tap];
                    if (ready2 && v1)
                        product2 <= pair1 * COEFF;
                end
            end

            assign product[tap] = product2;
        end
    endgenerate

    integer i;
    always @(posedge clk) begin
        if (rst) begin
            v1 <= 1'b0;
            v2 <= 1'b0;
            v3 <= 1'b0;
            v4 <= 1'b0;
            v5 <= 1'b0;
            result5 <= 16'sd0;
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
                    sum3[0] <= product[0] + product[1];
                    sum3[1] <= product[2] + product[3];
                    sum3[2] <= product[4] + product[5];
                    sum3[3] <= product[6] + product[7];
                end
            end

            if (ready4) begin
                v4 <= v3;
                if (v3) begin
                    sum4[0] <= sum3[0] + sum3[1];
                    sum4[1] <= sum3[2] + sum3[3];
                end
            end

            if (ready5) begin
                v5 <= v4;
                if (v4)
                    result5 <= saturated;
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