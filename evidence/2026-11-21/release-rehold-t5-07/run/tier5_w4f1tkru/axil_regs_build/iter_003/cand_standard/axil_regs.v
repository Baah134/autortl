`timescale 1ns/1ps
// @latency 1
module axil_wr_if (
    input  wire        clk,
    input  wire        rst,
    input  wire        awvalid,
    output wire        awready,
    input  wire [5:0]  awaddr,
    input  wire        wvalid,
    output wire        wready,
    input  wire [31:0] wdata,
    input  wire [3:0]  wstrb,
    output wire        bvalid,
    input  wire        bready,
    output wire [1:0]  bresp,
    output wire        wr_en,
    output wire [2:0]  wr_idx,
    output wire [31:0] wr_data,
    output wire [3:0]  wr_strb
);

    reg        aw_full;
    reg [5:0]  aw_addr;
    reg        w_full;
    reg [31:0] w_data;
    reg [3:0]  w_strb;
    reg        bvalid_reg;
    reg [1:0]  bresp_reg;

    wire do_write;

    assign awready = !aw_full;
    assign wready  = !w_full;
    assign bvalid  = bvalid_reg;
    assign bresp   = bresp_reg;

    assign do_write = aw_full && w_full && !bvalid_reg;
    assign wr_en    = do_write && !aw_addr[5];
    assign wr_idx   = aw_addr[4:2];
    assign wr_data  = w_data;
    assign wr_strb  = w_strb;

    always @(posedge clk) begin
        if (rst) begin
            aw_full    <= 1'b0;
            aw_addr    <= 6'b0;
            w_full     <= 1'b0;
            w_data     <= 32'b0;
            w_strb     <= 4'b0;
            bvalid_reg <= 1'b0;
            bresp_reg  <= 2'b00;
        end else begin
            if (do_write) begin
                aw_full    <= 1'b0;
                w_full     <= 1'b0;
                bvalid_reg <= 1'b1;
                bresp_reg  <= {aw_addr[5], 1'b0};
            end else if (bvalid_reg && bready) begin
                bvalid_reg <= 1'b0;
            end

            if (awvalid && awready) begin
                aw_full <= 1'b1;
                aw_addr <= awaddr;
            end

            if (wvalid && wready) begin
                w_full <= 1'b1;
                w_data <= wdata;
                w_strb <= wstrb;
            end
        end
    end

endmodule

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

    wire        write_ctrl;
    wire        write_scratch;
    wire        write_config;
    wire [7:0]  irq_clear;
    wire [6:0]  group_all_ones;
    wire [31:0] write_count_next;

    assign write_ctrl    = wr_en && (wr_idx == 3'd0);
    assign write_scratch = wr_en && (wr_idx == 3'd1);
    assign write_config  = wr_en && (wr_idx == 3'd2);
    assign irq_clear = (wr_en && (wr_idx == 3'd4) && wr_strb[0])
                     ? wr_data[7:0] : 8'h00;

    assign ctrl = ctrl_reg;
    assign irq  = |(irq_status & irq_mask);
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

    genvar group_index;
    generate
        for (group_index = 0; group_index < 8; group_index = group_index + 1) begin : count_group
            wire [3:0] count_bits;
            wire       group_enable;

            assign count_bits = write_count[4*group_index +: 4];

            if (group_index == 0) begin : first_group
                assign group_enable = wr_en;
            end else begin : higher_group
                assign group_enable = wr_en & (&group_all_ones[group_index-1:0]);
            end

            if (group_index < 7) begin : carry_source
                assign group_all_ones[group_index] = &count_bits;
            end

            // Each pair depends on a shared set of at most five LUT inputs.
            assign write_count_next[4*group_index +: 2] = {
                count_bits[1] ^ (group_enable & count_bits[0]),
                count_bits[0] ^ group_enable
            };
            assign write_count_next[4*group_index+2 +: 2] = {
                count_bits[3] ^ (group_enable & (&count_bits[2:0])),
                count_bits[2] ^ (group_enable & (&count_bits[1:0]))
            };
        end
    endgenerate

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
            status_reg  <= status_in;
            irq_status  <= (irq_status & ~irq_clear) | irq_set;
            write_count <= write_count_next;

            if (wr_en && (wr_idx == 3'd3) && wr_strb[0])
                irq_mask <= wr_data[7:0];

            for (lane = 0; lane < 4; lane = lane + 1) begin
                if (write_ctrl && wr_strb[lane])
                    ctrl_reg[8*lane +: 8] <= wr_data[8*lane +: 8];
                if (write_scratch && wr_strb[lane])
                    scratch_reg[8*lane +: 8] <= wr_data[8*lane +: 8];
                if (write_config && wr_strb[lane])
                    config_reg[8*lane +: 8] <= wr_data[8*lane +: 8];
            end
        end
    end

endmodule

`timescale 1ns/1ps
// @latency 1
module axil_rd_if (
    input  wire         clk,
    input  wire         rst,
    input  wire         arvalid,
    output wire         arready,
    input  wire [5:0]   araddr,
    output wire         rvalid,
    input  wire         rready,
    output wire [31:0]  rdata,
    output wire [1:0]   rresp,
    input  wire [255:0] regs_flat
);

    reg        rvalid_q;
    reg [31:0] rdata_q;
    reg [1:0]  rresp_q;
    wire [7:0] word_offset;

    assign word_offset = {araddr[4:2], 5'b00000};
    assign arready = !rvalid_q;
    assign rvalid = rvalid_q;
    assign rdata = rdata_q;
    assign rresp = rresp_q;

    always @(posedge clk) begin
        if (rst) begin
            rvalid_q <= 1'b0;
            rdata_q  <= 32'b0;
            rresp_q  <= 2'b00;
        end else if (arvalid && arready) begin
            rvalid_q <= 1'b1;
            rdata_q  <= araddr[5] ? 32'b0 : regs_flat[word_offset +: 32];
            rresp_q  <= araddr[5] ? 2'b10 : 2'b00;
        end else if (rvalid_q && rready) begin
            rvalid_q <= 1'b0;
        end
    end

endmodule

`timescale 1ns/1ps
module axil_regs (
    input wire clk,
    input wire rst,
    input wire awvalid,
    output wire awready,
    input wire [5:0] awaddr,
    input wire wvalid,
    output wire wready,
    input wire [31:0] wdata,
    input wire [3:0] wstrb,
    output wire bvalid,
    input wire bready,
    output wire [1:0] bresp,
    input wire arvalid,
    output wire arready,
    input wire [5:0] araddr,
    output wire rvalid,
    input wire rready,
    output wire [31:0] rdata,
    output wire [1:0] rresp,
    input wire [7:0] irq_set,
    input wire [31:0] status_in,
    output wire [31:0] ctrl,
    output wire irq
);

    wire w_axil_wr_if_wr_en;
    wire [2:0] w_axil_wr_if_wr_idx;
    wire [31:0] w_axil_wr_if_wr_data;
    wire [3:0] w_axil_wr_if_wr_strb;
    wire [255:0] w_axil_regbank_regs_flat;

    axil_wr_if u_axil_wr_if (
        .clk(clk),
        .rst(rst),
        .awvalid(awvalid),
        .awready(awready),
        .awaddr(awaddr),
        .wvalid(wvalid),
        .wready(wready),
        .wdata(wdata),
        .wstrb(wstrb),
        .bvalid(bvalid),
        .bready(bready),
        .bresp(bresp),
        .wr_en(w_axil_wr_if_wr_en),
        .wr_idx(w_axil_wr_if_wr_idx),
        .wr_data(w_axil_wr_if_wr_data),
        .wr_strb(w_axil_wr_if_wr_strb)
    );

    axil_regbank u_axil_regbank (
        .clk(clk),
        .rst(rst),
        .wr_en(w_axil_wr_if_wr_en),
        .wr_idx(w_axil_wr_if_wr_idx),
        .wr_data(w_axil_wr_if_wr_data),
        .wr_strb(w_axil_wr_if_wr_strb),
        .irq_set(irq_set),
        .status_in(status_in),
        .regs_flat(w_axil_regbank_regs_flat),
        .ctrl(ctrl),
        .irq(irq)
    );

    axil_rd_if u_axil_rd_if (
        .clk(clk),
        .rst(rst),
        .arvalid(arvalid),
        .arready(arready),
        .araddr(araddr),
        .rvalid(rvalid),
        .rready(rready),
        .rdata(rdata),
        .rresp(rresp),
        .regs_flat(w_axil_regbank_regs_flat)
    );

endmodule