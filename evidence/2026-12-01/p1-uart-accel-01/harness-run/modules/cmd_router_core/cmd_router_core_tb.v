`timescale 1ns/1ps
// Trusted testbench for cmd_router_core, written from design_spec.json without
// seeing any generated RTL. It never reads DUT internals.
//
// The host side sends random commands (CRC, FIR and unknown opcodes) with
// random gaps; the reply side has random backpressure with long stall
// phases. Two core models answer each request with a fixed function of the
// request after a random latency (0..7 cycles) and accept requests with
// random backpressure. Random synchronous resets (1..3 cycles) land with a
// command half received, with a core request pending and with a reply half
// sent. After every edge it checks the reply stream byte by byte, every core
// request against the command that caused it, the one-command-at-a-time rule,
// the hold rules of every valid, and that valids are low after a reset.
module cmd_router_core_tb;
    reg clk = 0;
    always #5 clk = ~clk;

    reg         rst = 1;
    reg  [7:0]  cmd_data = 0;
    reg         cmd_valid = 0;
    wire        cmd_ready;
    wire [7:0]  rsp_data;
    wire        rsp_valid;
    reg         rsp_ready = 0;
    wire [7:0]  crc_data;
    wire        crc_last, crc_valid;
    reg         crc_ready = 0;
    reg  [15:0] crc_result = 0;
    reg         crc_result_last = 0, crc_result_valid = 0;
    wire        crc_result_ready;
    wire [15:0] fir_sample;
    wire        fir_valid;
    reg         fir_ready = 0;
    reg  [15:0] fir_result = 0;
    reg         fir_result_valid = 0;
    wire        fir_result_ready;

    cmd_router_core dut (
        .clk(clk), .rst(rst),
        .cmd_data(cmd_data), .cmd_valid(cmd_valid), .cmd_ready(cmd_ready),
        .rsp_data(rsp_data), .rsp_valid(rsp_valid), .rsp_ready(rsp_ready),
        .crc_data(crc_data), .crc_last(crc_last), .crc_valid(crc_valid), .crc_ready(crc_ready),
        .crc_result(crc_result), .crc_result_last(crc_result_last),
        .crc_result_valid(crc_result_valid), .crc_result_ready(crc_result_ready),
        .fir_sample(fir_sample), .fir_valid(fir_valid), .fir_ready(fir_ready),
        .fir_result(fir_result), .fir_result_valid(fir_result_valid), .fir_result_ready(fir_result_ready)
    );

    localparam NCMD = 4000;          // commands generated
    localparam QN   = 32768;         // queue size (indices are absolute counts)

    // Core models: fixed functions, so the expected reply is known when the
    // command's last byte is accepted.
    function [15:0] crc_fn;
        input [7:0] a;
        begin crc_fn = {a ^ 8'hC3, (~a) + 8'd5}; end
    endfunction
    function [15:0] fir_fn;
        input [15:0] s;
        begin fir_fn = {s[7:0] ^ 8'h69, s[15:8] + 8'd3}; end
    endfunction

    // Expected reply bytes and expected core requests.
    reg  [7:0] exp_q [0:QN-1];
    integer    exp_wr = 0, exp_rd = 0;
    reg  [7:0] cq_op [0:QN-1];
    reg  [7:0] cq_a  [0:QN-1];
    reg  [7:0] cq_b  [0:QN-1];
    integer    cq_before [0:QN-1];   // reply bytes owed before this request may start
    integer    cq_wr = 0, cq_rd = 0;

    integer cycle = 0, errors = 0, last_progress = 0, seed = 1374865;
    integer nbytes = 0;
    reg [7:0] cur_op = 0, cur_a = 0, cur_b = 0;
    reg [15:0] t16;
    reg rst_prev = 1, took_cmd = 0;
    reg rsp_hold = 0, crc_hold = 0, fir_hold = 0;
    reg [7:0] rsp_held = 0;
    reg [8:0] crc_held = 0;
    reg [15:0] fir_held = 0;
    reg crc_busy = 0, fir_busy = 0, crc_lval = 0;
    integer crc_delay = 0, fir_delay = 0;
    reg [15:0] crc_val = 0, fir_val = 0;
    reg [31:0] r, r2;
    integer n_cmd = 0, n_crc = 0, n_fir = 0, n_bad = 0, resets = 0;
    integer rst_partial = 0, rst_core = 0, rst_reply = 0, rsp_stalls = 0, req_stalls = 0;
    integer gen_cmds = 0, rst_left = 2, stall_left = 0, drain_cycles = 0, quiet = 0;
    reg [7:0] g_op = 0, g_a = 0, g_b = 0;
    reg draining = 0, stall = 0;

    task fail;
        input [8*72-1:0] msg;
        begin
            errors = errors + 1;
            if (errors <= 12) $display("FAIL cycle %0d: %0s", cycle, msg);
        end
    endtask

    task push;
        input [7:0] v;
        begin exp_q[exp_wr % QN] = v; exp_wr = exp_wr + 1; end
    endtask

    task finish_test;
        begin
            $display("commands %0d (crc %0d, fir %0d, unknown %0d); resets %0d (partial command %0d, core pending %0d, reply pending %0d); reply stalls %0d; request stalls %0d; cycles %0d",
                     n_cmd, n_crc, n_fir, n_bad, resets, rst_partial, rst_core, rst_reply, rsp_stalls, req_stalls, cycle);
            if (n_crc < 1000 || n_fir < 1000 || n_bad < 100) fail("coverage: too few commands of some kind");
            if (rst_partial < 3 || rst_core < 3 || rst_reply < 3) fail("coverage: too few resets of some kind");
            if (rsp_stalls < 100 || req_stalls < 100) fail("coverage: too few stalls");
            if (errors == 0) $display("TEST PASSED");
            else $display("TEST FAILED: %0d errors", errors);
            $finish;
        end
    endtask

    always @(posedge clk) begin
        cycle = cycle + 1;
        took_cmd = 0;
        // ---- observe: values before this edge ----
        if (cycle > 1) begin
            if (^{cmd_ready, rsp_valid, crc_valid, fir_valid, crc_result_ready, fir_result_ready} === 1'bx)
                fail("a control output is X or Z");
            if (rst_prev && (rsp_valid !== 1'b0 || crc_valid !== 1'b0 || fir_valid !== 1'b0))
                fail("a valid is high right after a reset edge");
        end
        if (rsp_hold && (rsp_valid !== 1'b1 || rsp_data !== rsp_held))
            fail("rsp_valid dropped or rsp_data changed while stalled");
        if (crc_hold && (crc_valid !== 1'b1 || {crc_last, crc_data} !== crc_held))
            fail("crc_valid dropped or the CRC request changed while stalled");
        if (fir_hold && (fir_valid !== 1'b1 || fir_sample !== fir_held))
            fail("fir_valid dropped or fir_sample changed while stalled");
        rsp_hold = !rst && rsp_valid === 1'b1 && !rsp_ready;  rsp_held = rsp_data;
        crc_hold = !rst && crc_valid === 1'b1 && !crc_ready;  crc_held = {crc_last, crc_data};
        fir_hold = !rst && fir_valid === 1'b1 && !fir_ready;  fir_held = fir_sample;

        if (rst) begin
            if (!rst_prev) begin
                resets = resets + 1;
                if (nbytes != 0) rst_partial = rst_partial + 1;
                if (cq_rd != cq_wr || crc_busy || fir_busy) rst_core = rst_core + 1;
                if (exp_rd != exp_wr) rst_reply = rst_reply + 1;
            end
            nbytes = 0; exp_rd = exp_wr; cq_rd = cq_wr; crc_busy = 0; fir_busy = 0;
            last_progress = cycle;
        end else begin
            if (cmd_valid && cmd_ready === 1'b1) begin
                took_cmd = 1; last_progress = cycle;
                if (nbytes == 0) cur_op = cmd_data;
                else if (nbytes == 1) cur_a = cmd_data;
                else cur_b = cmd_data;
                nbytes = nbytes + 1;
                if (nbytes == 3) begin
                    nbytes = 0; n_cmd = n_cmd + 1;
                    if (cur_op == 8'h01 || cur_op == 8'h02) begin
                        cq_op[cq_wr % QN] = cur_op; cq_a[cq_wr % QN] = cur_a; cq_b[cq_wr % QN] = cur_b;
                        cq_before[cq_wr % QN] = exp_wr; cq_wr = cq_wr + 1;
                    end
                    if (cur_op == 8'h01) begin
                        n_crc = n_crc + 1; t16 = crc_fn(cur_a);
                        push(8'h01); push(t16[7:0]); push(t16[15:8]); push({7'd0, cur_b != 8'd0});
                    end else if (cur_op == 8'h02) begin
                        n_fir = n_fir + 1; t16 = fir_fn({cur_b, cur_a});
                        push(8'h02); push(t16[7:0]); push(t16[15:8]);
                    end else begin
                        n_bad = n_bad + 1;
                        push(8'hEE); push(cur_op);
                    end
                end
            end
            if (rsp_valid === 1'b1 && rsp_ready) begin
                last_progress = cycle;
                if (exp_rd == exp_wr) fail("a reply byte with no reply owed");
                else begin
                    if (rsp_data !== exp_q[exp_rd % QN]) begin
                        fail("wrong reply byte");
                        if (errors <= 12) $display("  reply byte %0d: expected %h, got %h", exp_rd, exp_q[exp_rd % QN], rsp_data);
                    end
                    exp_rd = exp_rd + 1;
                end
            end
            if (rsp_valid === 1'b1 && !rsp_ready) rsp_stalls = rsp_stalls + 1;
            if ((crc_valid === 1'b1 && !crc_ready) || (fir_valid === 1'b1 && !fir_ready)) req_stalls = req_stalls + 1;
            if (crc_valid === 1'b1 && crc_ready) begin
                last_progress = cycle;
                if (cq_rd == cq_wr || cq_op[cq_rd % QN] != 8'h01) fail("a CRC request with no CRC command owed");
                else begin
                    if (crc_data !== cq_a[cq_rd % QN] || crc_last !== (cq_b[cq_rd % QN] != 8'd0))
                        fail("wrong CRC request (crc_data or crc_last)");
                    if (exp_rd < cq_before[cq_rd % QN]) fail("a core request before the previous reply finished");
                    cq_rd = cq_rd + 1;
                end
                crc_busy = 1; r2 = $random(seed); crc_delay = r2[2:0];
                crc_val = crc_fn(crc_data); crc_lval = crc_last;
            end
            if (fir_valid === 1'b1 && fir_ready) begin
                last_progress = cycle;
                if (cq_rd == cq_wr || cq_op[cq_rd % QN] != 8'h02) fail("a FIR request with no FIR command owed");
                else begin
                    if (fir_sample !== {cq_b[cq_rd % QN], cq_a[cq_rd % QN]}) fail("wrong FIR request (fir_sample)");
                    if (exp_rd < cq_before[cq_rd % QN]) fail("a core request before the previous reply finished");
                    cq_rd = cq_rd + 1;
                end
                fir_busy = 1; r2 = $random(seed); fir_delay = r2[2:0];
                fir_val = fir_fn(fir_sample);
            end
            if (crc_result_valid && crc_result_ready === 1'b1) begin crc_busy = 0; last_progress = cycle; end
            if (fir_result_valid && fir_result_ready === 1'b1) begin fir_busy = 0; last_progress = cycle; end
        end
        rst_prev = rst;

        if (cycle - last_progress > 3000) begin
            fail("no progress for 3000 cycles");
            finish_test;
        end

        // ---- drive: inputs for the next edge ----
        #1;
        r = $random(seed);
        if (gen_cmds >= NCMD && nbytes == 0) draining = 1;
        if (rst_left > 0) begin
            rst = 1; rst_left = rst_left - 1;
        end else begin
            rst = 0;
            if (!draining && r[31:22] == 0) begin rst = 1; rst_left = r[1:0] % 3; end
        end

        if (took_cmd || !cmd_valid || rst_prev) begin
            if (draining || r[3:2] == 0) begin
                cmd_valid = 0; cmd_data = r[27:20];
            end else begin
                if (nbytes == 0) begin
                    r2 = $random(seed);
                    if (r2[4:0] < 14) g_op = 8'h01;
                    else if (r2[4:0] < 28) g_op = 8'h02;
                    else begin
                        g_op = r2[15:8];
                        if (g_op == 8'h01 || g_op == 8'h02) g_op = g_op ^ 8'h80;
                    end
                    g_a = r2[23:16];
                    case (r2[6:5])
                        2'd0: g_b = 8'h00;
                        2'd1: g_b = 8'h01;
                        default: g_b = r2[31:24];
                    endcase
                    gen_cmds = gen_cmds + 1;
                end
                cmd_valid = 1;
                cmd_data = (nbytes == 0) ? g_op : (nbytes == 1) ? g_a : g_b;
            end
        end

        if (stall_left == 0) begin
            r2 = $random(seed); stall = (r2[1:0] == 0); stall_left = r2[7:2];
        end else stall_left = stall_left - 1;
        rsp_ready = draining && exp_rd == exp_wr ? 1'b1 : (!stall && r[9:8] != 0);

        crc_ready = !crc_busy && r[12:11] != 0;
        if (crc_busy && crc_delay == 0) begin
            crc_result_valid = 1; crc_result = crc_val; crc_result_last = crc_lval;
        end else begin
            if (crc_busy) crc_delay = crc_delay - 1;
            crc_result_valid = 0; r2 = $random(seed); crc_result = r2[15:0]; crc_result_last = r2[16];
        end
        fir_ready = !fir_busy && r[14:13] != 0;
        if (fir_busy && fir_delay == 0) begin
            fir_result_valid = 1; fir_result = fir_val;
        end else begin
            if (fir_busy) fir_delay = fir_delay - 1;
            fir_result_valid = 0; r2 = $random(seed); fir_result = r2[31:16];
        end

        if (draining) begin
            drain_cycles = drain_cycles + 1;
            if (exp_rd == exp_wr && cq_rd == cq_wr && !crc_busy && !fir_busy) quiet = quiet + 1;
            else quiet = 0;
            if (quiet >= 300) finish_test;
            if (drain_cycles > 50000) begin fail("replies never drained"); finish_test; end
        end
    end

    initial begin
        #(40_000_000);
        $display("TEST FAILED: watchdog timeout");
        $finish;
    end
endmodule
