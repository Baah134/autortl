`timescale 1ns/1ps
// Independent testbench for delay512: after rising edge k, dout must equal the
// din sampled at edge k-512. Checking starts once 512 samples have entered.
// The model is a 4096-entry history indexed by edge number.
module delay512_tb;
    reg clk = 1'b0;
    reg [15:0] din = 16'd0;
    wire [15:0] dout;

    delay512 dut(.clk(clk), .din(din), .dout(dout));

    always #5 clk = ~clk;

    reg [15:0] hist [0:4095];
    integer edges = 0, errors = 0, checks = 0, n;
    integer seed = 32'h0de1_a512;

    always @(posedge clk) begin
        hist[edges % 4096] <= din;
        edges <= edges + 1;
    end

    // After edge number e (edges == e + 1 here), dout is din of edge e - 512.
    always @(negedge clk) begin
        if (edges > 512) begin
            checks = checks + 1;
            if (dout !== hist[(edges - 1 - 512) % 4096]) begin
                errors = errors + 1;
                if (errors <= 10)
                    $display("FAIL: edge %0d dout=%h expected %h", edges - 1, dout, hist[(edges - 1 - 512) % 4096]);
            end
        end
    end

    initial begin
        // Distinct ramp first, so an off-by-one delay always shows.
        for (n = 0; n < 1100; n = n + 1) begin din = n * 16'd37 + 16'd5; @(posedge clk); #1; end
        // Single-bit patterns and random data.
        for (n = 0; n < 2000; n = n + 1) begin
            din = (n % 3 == 0) ? (16'd1 << (n % 16)) : $random(seed);
            @(posedge clk); #1;
        end
        @(negedge clk); #1;
        if (checks < 2500) begin
            errors = errors + 1;
            $display("FAIL: only %0d outputs were checked", checks);
        end
        $display("checked: %0d outputs", checks);
        if (errors == 0) $display("TEST PASSED");
        else $display("TEST FAILED: %0d errors", errors);
        $finish;
    end
endmodule
