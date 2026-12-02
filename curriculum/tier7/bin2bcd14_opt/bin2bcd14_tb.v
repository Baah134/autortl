`timescale 1ns/1ps
// Independent testbench for bin2bcd14: after each rising edge, bcd holds the
// four decimal digits of (bin sampled at that edge) mod 10000. Every one of
// the 16384 input values is applied once, in a scrambled order.
module bin2bcd14_tb;
    reg clk = 1'b0;
    reg [13:0] bin = 0;
    wire [15:0] bcd;

    bin2bcd14 dut(.clk(clk), .bin(bin), .bcd(bcd));

    always #5 clk = ~clk;

    reg [15:0] expect;
    reg        armed = 1'b0;
    integer errors = 0, checks = 0, n, v;

    function [15:0] pack;
        input integer x;
        integer r;
        begin
            r = x % 10000;
            pack[15:12] = (r / 1000) % 10;
            pack[11:8]  = (r / 100) % 10;
            pack[7:4]   = (r / 10) % 10;
            pack[3:0]   = r % 10;
        end
    endfunction

    always @(posedge clk) begin
        expect <= pack(bin);
        armed <= 1'b1;
    end

    always @(negedge clk) begin
        if (armed) begin
            checks = checks + 1;
            if (bcd !== expect) begin
                errors = errors + 1;
                if (errors <= 10) $display("FAIL: check %0d bcd=%h expected %h", checks, bcd, expect);
            end
        end
    end

    initial begin
        for (n = 0; n < 16384; n = n + 1) begin
            v = (n * 7919) % 16384;   // 7919 is odd, so this visits every value once
            bin = v; @(posedge clk); #1;
        end
        @(negedge clk); #1;
        if (checks < 16384) begin
            errors = errors + 1;
            $display("FAIL: only %0d values were checked", checks);
        end
        $display("checked: %0d values", checks);
        if (errors == 0) $display("TEST PASSED");
        else $display("TEST FAILED: %0d errors", errors);
        $finish;
    end
endmodule
