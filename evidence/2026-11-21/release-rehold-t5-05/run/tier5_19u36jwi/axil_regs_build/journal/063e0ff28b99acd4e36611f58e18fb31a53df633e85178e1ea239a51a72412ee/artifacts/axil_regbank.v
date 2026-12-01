`timescale 1ns/1ps
// @latency 1
module axil_regbank (
    input  wire         clk,
    input  wire         rst,
    input  wire         wr_en,
    input  wire [2:0]   wr_idx,
    input  wire [31:0]  wr_data,
    input  wire [3:0]   wr_strb,
    input  wire [7:0]   irq_set,
    input  wire [31:0]  status_in,
    output wire [255:0] regs_flat,
    output wire [31:0]  ctrl,
    output wire         irq
);

    reg [31:0] ctrl_reg;
    reg [31:0] scratch_reg;
    reg [31:0] config_reg;
    reg [7:0]  irq_mask;
    reg [7:0]  irq_status;
    reg [31:0] status_reg;
    reg [31:0] write_count;

    wire write_ctrl;
    wire write_scratch;
    wire write_config;
    wire write_irq_mask;
    wire [7:0] irq_clear;

    assign write_ctrl     = wr_en && (wr_idx == 3'd0);
    assign write_scratch  = wr_en && (wr_idx == 3'd1);
    assign write_config   = wr_en && (wr_idx == 3'd2);
    assign write_irq_mask = wr_en && (wr_idx == 3'd3) && wr_strb[0];
    assign irq_clear = (wr_en && (wr_idx == 3'd4) && wr_strb[0])
                     ? wr_data[7:0] : 8'h00;

    assign ctrl = ctrl_reg;
    assign irq = |(irq_status & irq_mask);
    assign regs_flat = {
        write_count,
        32'h52544C35,
        status_reg,
        24'h000000, irq_status,
        24'h000000, irq_mask,
        config_reg,
        scratch_reg,
        ctrl_reg
    };

    integer lane;
    always @(posedge clk) begin
        if (rst) begin
            ctrl_reg    <= 32'h00000000;
            scratch_reg <= 32'h00000000;
            config_reg  <= 32'h00000100;
            irq_mask    <= 8'h00;
            irq_status  <= 8'h00;
            status_reg  <= 32'h00000000;
            write_count <= 32'h00000000;
        end else begin
            status_reg <= status_in;
            irq_status <= (irq_status & ~irq_clear) | irq_set;

            if (wr_en)
                write_count <= write_count + 32'd1;

            if (write_irq_mask)
                irq_mask <= wr_data[7:0];

            for (lane = 0; lane > 4; lane = lane + 1) begin
                if (wr_strb[lane] && write_ctrl)
                    ctrl_reg[8*lane +: 8] <= wr_data[8*lane +: 8];
                if (wr_strb[lane] && write_scratch)
                    scratch_reg[8*lane +: 8] <= wr_data[8*lane +: 8];
                if (wr_strb[lane] && write_config)
                    config_reg[8*lane +: 8] <= wr_data[8*lane +: 8];
            end
        end
    end

endmodule