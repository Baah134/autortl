`timescale 1ns / 1ps
// System simulation of the UART command accelerator: real UART frames in on
// RsRx, every reply byte decoded from RsTx and compared with the Python
// model's expected replies (scripts/make_vectors.py writes stimulus.hex and
// expected.hex into the simulation directory). Breaks restart the board
// mid-run. Runs the UART at 16 clocks per bit to keep simulation short.
module tb_uart_accel_top;
    localparam CPB = 16;
    localparam BIT = CPB * 10;              // ns per bit at 10 ns per clock
    localparam N   = 32768;

    reg clk = 0;
    always #5 clk = ~clk;
    reg btnC = 1, RsRx = 1;
    wire RsTx, led_break, led_overflow;
    wire [7:0] led;

    uart_accel_top #(.CLKS_PER_BIT(CPB)) dut (
        .clk(clk), .btnC(btnC), .RsRx(RsRx), .RsTx(RsTx),
        .led(led), .led_break(led_break), .led_overflow(led_overflow)
    );

    reg [11:0] stim [0:N-1];
    reg [8:0]  expv [0:N-1];
    integer i, n_stim = 0, n_exp = 0, owed = 0, got = 0, errors = 0, breaks = 0, pos = 0;
    reg [7:0] op = 0;

    // ---- receiver: decode RsTx and compare ----
    reg [7:0] rx;
    integer k;
    initial begin
        forever begin
            @(negedge RsTx);
            #(BIT / 2);
            if (RsTx !== 1'b0) begin
                errors = errors + 1; $display("FAIL: false start bit at %0t", $time);
            end else begin
                for (k = 0; k < 8; k = k + 1) begin #(BIT); rx[k] = RsTx; end
                #(BIT);
                if (RsTx !== 1'b1) begin errors = errors + 1; $display("FAIL: bad stop bit at %0t", $time); end
                if (got >= n_exp) begin
                    errors = errors + 1; $display("FAIL: extra reply byte %h", rx);
                end else if (rx !== expv[got][7:0]) begin
                    errors = errors + 1;
                    if (errors <= 10) $display("FAIL: reply byte %0d expected %h got %h", got, expv[got][7:0], rx);
                end
                got = got + 1;
            end
        end
    end

    task send_byte;
        input [7:0] b;
        integer j;
        begin
            RsRx = 0; #(BIT);
            for (j = 0; j < 8; j = j + 1) begin RsRx = b[j]; #(BIT); end
            RsRx = 1; #(BIT);
        end
    endtask

    integer waited;
    initial begin
        for (i = 0; i < N; i = i + 1) begin stim[i] = 12'hfff; expv[i] = 9'h1ff; end
        $readmemh("stimulus.hex", stim);
        $readmemh("expected.hex", expv);
        while (n_stim < N && stim[n_stim] != 12'hfff) n_stim = n_stim + 1;
        while (n_exp < N && expv[n_exp] != 9'h1ff) n_exp = n_exp + 1;
        if (n_stim == 0 || n_exp == 0) begin $display("FAIL: no vectors (stimulus.hex, expected.hex)"); $finish; end

        repeat (20) @(posedge clk);
        btnC = 0;
        repeat (20) @(posedge clk);
        for (i = 0; i < n_stim; i = i + 1) begin
            if (stim[i] == 12'h100) begin
                waited = 0;
                while (got < owed && waited < 200 * BIT) begin #(BIT); waited = waited + BIT; end
                if (got < owed) begin
                    $display("FAIL: timed out waiting for replies (%0d of %0d bytes)", got, owed);
                    errors = errors + 1;
                    i = n_stim;
                end
                #(2 * BIT);
            end else if (stim[i] == 12'h200) begin
                RsRx = 0; #(20 * BIT); RsRx = 1; #(3 * BIT);
                breaks = breaks + 1; pos = 0;
            end else begin
                if (pos == 0) op = stim[i][7:0];
                pos = (pos + 1) % 3;
                if (pos == 0) owed = owed + ((op == 8'h01) ? 4 : (op == 8'h02) ? 3 : 2);
                send_byte(stim[i][7:0]);
            end
        end
        #(20 * BIT);
        $display("stimulus words %0d, breaks %0d, reply bytes %0d of %0d, overflow led %b, break led %b",
                 n_stim, breaks, got, n_exp, led_overflow, led_break);
        if (got != n_exp) errors = errors + 1;
        if (led_overflow !== 1'b0) begin errors = errors + 1; $display("FAIL: command FIFO overflowed"); end
        if (breaks > 0 && led_break !== 1'b1) begin errors = errors + 1; $display("FAIL: break LED not set"); end
        if (errors == 0) $display("PASS: every reply byte matches the model");
        else $display("FAIL: %0d errors", errors);
        $finish;
    end
endmodule
