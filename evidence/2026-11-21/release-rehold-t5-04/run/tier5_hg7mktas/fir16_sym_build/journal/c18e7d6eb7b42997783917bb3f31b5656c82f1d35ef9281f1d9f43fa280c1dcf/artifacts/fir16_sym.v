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
    reg [5:1] valid;
    wire [6:1] ready;
    wire [5:1] predecessor_valid;
    wire [5:1] payload_en;

    reg signed [16:0] pair_sum [0:7];
    reg signed [26:0] product [0:7];
    reg signed [27:0] subtotal [0:3];
    reg signed [27:0] accumulator;
    reg signed [15:0] result;

    (* use_dsp = "yes" *) wire signed [26:0] biased_product;
    wire signed [27:0] lower_sum;
    wire signed [27:0] upper_sum;

    integer tap;
    genvar slot;

    assign ready[6] = out_ready;
    assign predecessor_valid = {valid[4:1], in_valid};

    // Express both functions over the same slot inputs for LUT packing.
    // Shared LUT mapping, routed depth and fanout, and candidate checker
    // and mutant results remain unverified.
    generate
        for (slot = 1; slot <= 5; slot = slot + 1) begin : g_slot
            assign ready[slot] = !valid[slot] || ready[slot+1];
            assign payload_en[slot] = (!valid[slot] || ready[slot+1])
                                    && predecessor_valid[slot] && !rst;

            always @(posedge clk) begin
                if (rst)
                    valid[slot] <= 1'b0;
                else if (ready[slot])
                    valid[slot] <= predecessor_valid[slot];
            end
        end
    endgenerate

    assign in_ready = ready[1];
    assign out_valid = valid[5];
    assign out_sample = result;

    // Carry the rounding bias through the existing sum stages.
    assign biased_product = (pair_sum[0] * (-10'sd6)) + 27'sd1024;
    assign lower_sum = subtotal[0] + subtotal[1];
    assign upper_sum = subtotal[2] + subtotal[3];

    always @(posedge clk) begin
        if (rst) begin
            for (tap = 0; tap < 15; tap = tap + 1)
                history[tap] <= 16'sd0;
        end else if (payload_en[1]) begin
            history[0] <= in_sample;
            for (tap = 1; tap < 15; tap = tap + 1)
                history[tap] <= history[tap-1];
        end

        if (payload_en[1]) begin
            pair_sum[0] <= in_sample + history[14];
            pair_sum[1] <= history[0] + history[13];
            pair_sum[2] <= history[1] + history[12];
            pair_sum[3] <= history[2] + history[11];
            pair_sum[4] <= history[3] + history[10];
            pair_sum[5] <= history[4] + history[9];
            pair_sum[6] <= history[5] + history[8];
            pair_sum[7] <= history[6] + history[7];
        end

        if (payload_en[2]) begin
            product[0] <= biased_product;
            product[1] <= pair_sum[1] * (-10'sd20);
            product[2] <= pair_sum[2] * (-10'sd24);
            product[3] <= pair_sum[3] * 10'sd18;
            product[4] <= pair_sum[4] * 10'sd110;
            product[5] <= pair_sum[5] * 10'sd226;
            product[6] <= pair_sum[6] * 10'sd330;
            product[7] <= pair_sum[7] * 10'sd390;
        end

        if (payload_en[3]) begin
            subtotal[0] <= product[0] + product[1];
            subtotal[1] <= product[2] + product[3];
            subtotal[2] <= product[4] + product[5];
            subtotal[3] <= product[6] + product[7];
        end

        if (payload_en[4])
            accumulator <= lower_sum + upper_sum;

        if (payload_en[5]) begin
            case (accumulator[27:26])
                2'b01: result <= 16'sh7fff;
                2'b10: result <= 16'sh8000;
                default: result <= accumulator[26:11];
            endcase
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