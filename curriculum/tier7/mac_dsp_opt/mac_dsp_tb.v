`timescale 1ns/1ps
// Independent testbench for mac_dsp: on a rising edge, rst=1 clears acc;
// otherwise en=1 loads (clr ? 0 : acc) + a*b (unsigned, 40-bit wraparound);
// en=0 holds. acc is checked after every edge against a 64-bit model.
module mac_dsp_tb;
    reg clk = 1'b0, rst = 1'b1, en = 1'b0, clr = 1'b0;
    reg [15:0] a = 0, b = 0;
    wire [39:0] acc;

    mac_dsp dut(.clk(clk), .rst(rst), .en(en), .clr(clr), .a(a), .b(b), .acc(acc));

    always #5 clk = ~clk;

    reg [63:0] model = 0;
    integer errors = 0, checks = 0, wraps = 0, n;
    integer seed = 32'h0ac0_51de;

    reg armed = 1'b0;  // acc is unknown until the first (reset) edge

    always @(posedge clk) begin
        armed <= 1'b1;
        if (rst) model <= 0;
        else if (en) model <= ((clr ? 64'd0 : model) + a * b) & 64'h00FF_FFFF_FFFF;
    end

    always @(negedge clk) if (armed) begin
        checks = checks + 1;
        if (acc !== model[39:0]) begin
            errors = errors + 1;
            if (errors <= 10) $display("FAIL: check %0d acc=%h expected %h", checks, acc, model[39:0]);
        end
    end

    initial begin
        repeat (3) @(posedge clk);
        #1 rst = 1'b0;
        // Directed: single products, clear, hold.
        en = 1; clr = 1; a = 16'hFFFF; b = 16'hFFFF; @(posedge clk); #1;
        clr = 0; a = 16'h0001; b = 16'h0001; @(posedge clk); #1;
        en = 0; a = 16'h1234; b = 16'h5678; repeat (3) @(posedge clk); #1;
        en = 1; a = 16'h8000; b = 16'h0002; @(posedge clk); #1;
        // Drive the accumulator past 2^40 with the largest product.
        a = 16'hFFFF; b = 16'hFFFF; clr = 0;
        for (n = 0; n < 300; n = n + 1) begin
            @(posedge clk); #1;
            if (model[39:0] < 40'h00_FFFE_0001) wraps = wraps + 1;
        end
        // clr together with en=0 must do nothing.
        en = 0; clr = 1; repeat (2) @(posedge clk); #1;
        // Random traffic, with resets.
        for (n = 0; n < 4000; n = n + 1) begin
            a = $random(seed); b = $random(seed);
            en = ($random(seed) % 4) != 0;
            clr = ($random(seed) % 16) == 0;
            rst = ($random(seed) % 200) == 0;
            @(posedge clk); #1;
        end
        rst = 0; en = 0;
        @(negedge clk); #1;
        if (wraps == 0) begin
            errors = errors + 1;
            $display("FAIL: the accumulator never wrapped at 40 bits");
        end
        $display("checked: %0d checks", checks);
        if (errors == 0) $display("TEST PASSED");
        else $display("TEST FAILED: %0d errors", errors);
        $finish;
    end
endmodule
