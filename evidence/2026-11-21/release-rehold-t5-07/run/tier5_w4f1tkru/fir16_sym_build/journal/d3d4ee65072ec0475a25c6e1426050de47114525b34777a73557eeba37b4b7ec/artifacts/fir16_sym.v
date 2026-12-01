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
    reg signed [16:0] pair1 [0:7];
    reg signed [26:0] product2 [0:7];
    reg signed [27:0] sum3 [0:3];
    reg signed [27:0] acc4;
    reg signed [15:0] sample5;

    reg v1, v2, v3, v4, v5;
    wire ready1, ready2, ready3, ready4, ready5;
    (* use_dsp = "yes" *) wire signed [26:0] biased_product0;
    wire signed [16:0] rounded4;
    wire [15:0] saturated4;

    integer i;
    genvar pair_index;

    function signed [9:0] coefficient;
        input integer tap;
        begin
            case (tap)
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

    assign in_ready = ready1;
    assign out_valid = v5;
    assign out_sample = sample5;

    // Fold the rounding bias into the DSP multiply-add for tap 0.
    assign biased_product0 = (pair1[0] * -10'sd6) + 27'sd1024;
    assign rounded4 = $signed(acc4[27:11]);

    // Shared truth-table inputs allow Vivado to pack each pair into a dual-output LUT.
    generate
        for (pair_index = 0; pair_index < 7; pair_index = pair_index + 1) begin : g_saturate_pair
            localparam [15:0] EVEN_TABLE = 16'hA0FA;
            localparam [15:0] ODD_TABLE  = 16'hC0FC;
            wire [3:0] table_index;

            assign table_index = {rounded4[16:15], rounded4[2*pair_index+1:2*pair_index]};
            assign saturated4[2*pair_index]   = EVEN_TABLE[table_index];
            assign saturated4[2*pair_index+1] = ODD_TABLE[table_index];
        end
    endgenerate

    localparam [7:0] BIT14_TABLE = 8'h8E;
    wire [2:0] bit14_index;
    assign bit14_index = {rounded4[16:15], rounded4[14]};
    assign saturated4[14] = BIT14_TABLE[bit14_index];
    assign saturated4[15] = rounded4[16];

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

                    pair1[0] <= $signed({in_sample[15], in_sample})
                              + $signed({history[14][15], history[14]});
                    for (i = 1; i < 8; i = i + 1)
                        pair1[i] <= $signed({history[i-1][15], history[i-1]})
                                  + $signed({history[14-i][15], history[14-i]});
                end
            end

            if (ready2) begin
                v2 <= v1;
                if (v1) begin
                    product2[0] <= biased_product0;
                    for (i = 1; i < 8; i = i + 1)
                        product2[i] <= pair1[i] * coefficient(i);
                end
            end

            if (ready3) begin
                v3 <= v2;
                if (v2)
                    for (i = 0; i < 4; i = i + 1)
                        sum3[i] <= $signed({product2[2*i][26], product2[2*i]})
                                 + $signed({product2[2*i+1][26], product2[2*i+1]});
            end

            if (ready4) begin
                v4 <= v3;
                if (v3)
                    acc4 <= (sum3[0] + sum3[1]) + (sum3[2] + sum3[3]);
            end

            if (ready5) begin
                v5 <= v4;
                if (v4)
                    sample5 <= saturated4;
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