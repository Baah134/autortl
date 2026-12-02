`timescale 1ns/1ps
// Independent testbench for dot4_retime: y = a0*b0 + a1*b1 + a2*b2 + a3*b3
// (signed 16-bit operands, signed 34-bit result), latency 4, valid pipeline
// cleared by synchronous rst. The model keeps its own four-slot history of
// sampled inputs; it never looks inside the design.
module dot4_retime_tb;
    reg clk = 1'b0, rst = 1'b1, in_valid = 1'b0;
    reg signed [15:0] a0 = 0, a1 = 0, a2 = 0, a3 = 0, b0 = 0, b1 = 0, b2 = 0, b3 = 0;
    wire out_valid;
    wire signed [33:0] y;

    dot4_retime dut(.clk(clk), .rst(rst), .in_valid(in_valid),
                    .a0(a0), .a1(a1), .a2(a2), .a3(a3), .b0(b0), .b1(b1), .b2(b2), .b3(b3),
                    .out_valid(out_valid), .y(y));

    always #5 clk = ~clk;

    // Model history, index 0 = sampled at the latest edge.
    reg signed [63:0] hist_y [0:3];
    reg               hist_v [0:3];
    integer errors = 0, checks = 0, valids = 0, cycle = 0, k;
    integer seed = 32'h5eed_d074;

    function signed [63:0] dot;
        input signed [15:0] x0, x1, x2, x3, w0, w1, w2, w3;
        dot = x0 * w0 + x1 * w1 + x2 * w2 + x3 * w3;
    endfunction

    task drive_random;
        begin
            a0 = $random(seed); a1 = $random(seed); a2 = $random(seed); a3 = $random(seed);
            b0 = $random(seed); b1 = $random(seed); b2 = $random(seed); b3 = $random(seed);
            in_valid = ($random(seed) & 3) != 0;
        end
    endtask

    task drive_corner;
        input integer which;
        begin
            case (which % 6)
                0: begin a0 = -16'sd32768; a1 = -16'sd32768; a2 = -16'sd32768; a3 = -16'sd32768;
                         b0 = -16'sd32768; b1 = -16'sd32768; b2 = -16'sd32768; b3 = -16'sd32768; end
                1: begin a0 = 16'sd32767; a1 = 16'sd32767; a2 = 16'sd32767; a3 = 16'sd32767;
                         b0 = -16'sd32768; b1 = -16'sd32768; b2 = -16'sd32768; b3 = -16'sd32768; end
                2: begin a0 = -16'sd1; a1 = 16'sd1; a2 = -16'sd1; a3 = 16'sd1;
                         b0 = 16'sd1; b1 = 16'sd1; b2 = 16'sd1; b3 = 16'sd1; end
                3: begin a0 = 16'sd32767; a1 = 16'sd0; a2 = 16'sd0; a3 = 16'sd0;
                         b0 = 16'sd32767; b1 = 16'sd5; b2 = 16'sd5; b3 = 16'sd5; end
                4: begin a0 = 16'sd0; a1 = 16'sd0; a2 = 16'sd0; a3 = -16'sd7;
                         b0 = 16'sd9; b1 = 16'sd9; b2 = 16'sd9; b3 = 16'sd3; end
                default: begin a0 = 16'sd1000; a1 = -16'sd2000; a2 = 16'sd3000; a3 = -16'sd4000;
                         b0 = 16'sd4; b1 = 16'sd3; b2 = -16'sd2; b3 = -16'sd1; end
            endcase
            in_valid = 1'b1;
        end
    endtask

    // Sample exactly what the design samples at each rising edge.
    always @(posedge clk) begin
        for (k = 3; k > 0; k = k - 1) begin
            hist_y[k] <= hist_y[k-1];
            hist_v[k] <= rst ? 1'b0 : hist_v[k-1];
        end
        hist_y[0] <= dot(a0, a1, a2, a3, b0, b1, b2, b3);
        hist_v[0] <= rst ? 1'b0 : in_valid;
        cycle <= cycle + 1;
    end

    // Check after every edge once four edges have passed.
    always @(negedge clk) begin
        if (cycle >= 4) begin
            checks = checks + 1;
            if (out_valid !== hist_v[3]) begin
                errors = errors + 1;
                if (errors <= 10) $display("FAIL: cycle %0d out_valid=%b expected %b", cycle, out_valid, hist_v[3]);
            end else if (hist_v[3] === 1'b1) begin
                valids = valids + 1;
                if ({{30{y[33]}}, y} !== hist_y[3]) begin
                    errors = errors + 1;
                    if (errors <= 10) $display("FAIL: cycle %0d y=%0d expected %0d", cycle, y, hist_y[3]);
                end
            end
        end
    end

    integer n;
    initial begin
        for (k = 0; k < 4; k = k + 1) begin hist_y[k] = 0; hist_v[k] = 1'b0; end
        // Hold reset with valid input for five edges: nothing may come out.
        in_valid = 1'b1;
        repeat (5) @(posedge clk);
        #1 rst = 1'b0;
        for (n = 0; n < 12; n = n + 1) begin drive_corner(n); @(posedge clk); #1; end
        for (n = 0; n < 3000; n = n + 1) begin
            if (n == 1500) rst = 1'b1;          // reset in the middle of a busy stream
            if (n == 1502) rst = 1'b0;
            if (n % 97 == 0) drive_corner(n / 97); else drive_random;
            @(posedge clk); #1;
        end
        in_valid = 1'b0;
        repeat (6) @(posedge clk);
        @(negedge clk); #1;
        if (valids < 2000) begin
            errors = errors + 1;
            $display("FAIL: only %0d valid outputs were checked", valids);
        end
        $display("checked: %0d cycles, %0d valid outputs", checks, valids);
        if (errors == 0) $display("TEST PASSED");
        else $display("TEST FAILED: %0d errors", errors);
        $finish;
    end
endmodule
