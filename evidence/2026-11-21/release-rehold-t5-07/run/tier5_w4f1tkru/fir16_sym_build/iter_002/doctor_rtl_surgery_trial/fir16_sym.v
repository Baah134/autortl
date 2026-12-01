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
    (* use_dsp = "yes" *) reg signed [27:0] acc4;
    reg signed [15:0] sample5;

    reg v1, v2, v3, v4, v5;
    wire ready1, ready2, ready3, ready4, ready5;
    (* use_dsp = "yes" *) wire signed [27:0] cascade_sum4;
    wire signed [27:0] pair_sum4;
    wire signed [16:0] rounded4;
    wire overflow4;
    integer i;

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

    // sum3[0] has one RTL consumer, cascade_sum4. Replication requires
    // replanning with the actual 281-load net, its driver, and its sinks.
    // Target PCIN for cascade_sum4, signed A:B for pair_sum4, and C for
    // the rounding bias. The acc4 enable defines the PREG boundary.
    // Scoreboard simulation, routed mapping, slack, and LUT use are unverified.
    assign cascade_sum4 = sum3[0] + sum3[1];
    assign pair_sum4 = sum3[2] + sum3[3];

    // The biased accumulator fits in 28 signed bits. Its upper 17 bits
    // give the floor quotient after division by 2048.
    assign rounded4 = $signed(acc4[27:11]);
    assign overflow4 = rounded4[16] ^ rounded4[15];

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
                if (v1)
                    for (i = 0; i < 8; i = i + 1)
                        product2[i] <= pair1[i] * coefficient(i);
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
                    acc4 <= cascade_sum4 + pair_sum4 + 28'sd1024;
            end

            if (ready5) begin
                v5 <= v4;
                if (v4)
                    sample5 <= overflow4
                             ? {rounded4[16], {15{~rounded4[16]}}}
                             : rounded4[15:0];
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