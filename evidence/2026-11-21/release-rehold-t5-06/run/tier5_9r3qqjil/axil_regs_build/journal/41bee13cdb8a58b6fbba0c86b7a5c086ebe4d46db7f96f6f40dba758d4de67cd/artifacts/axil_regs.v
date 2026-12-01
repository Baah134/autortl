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
            end else begin
                if (bvalid_reg && bready)
                    bvalid_reg <= 1'b0;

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
    end

endmodule

`timescale 1ns/1ps
// @latency 1
module axil_regbank (
    input  wire         clk,
    input  wire         rst,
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
    reg [7:0]  irq_mask_reg;
    reg [7:0]  irq_status_reg;
    reg [31:0] status_reg;
    reg [31:0] write_count_reg;

    wire write_ctrl;
    wire write_scratch;
    wire write_config;
    wire write_irq_mask;
    wire [7:0] irq_clear;

    assign write_ctrl     = wr_en && (wr_idx == 3'd0);
    assign write_scratch  = wr_en && (wr_idx == 3'd1);
    assign write_config   = wr_en && (wr_idx == 3'd2);
    assign write_irq_mask = wr_en && (wr_idx == 3'd3) && wr_strb[0];
    assign irq_clear      = (wr_en && (wr_idx == 3'd4) && wr_strb[0])
                            ? wr_data[7:0] : 8'b0;

    assign ctrl = ctrl_reg;
    assign irq = |(irq_status_reg & irq_mask_reg);
    assign regs_flat = {
        write_count_reg,
        32'h52544C35,
        status_reg,
        24'b0, irq_status_reg,
        24'b0, irq_mask_reg,
        config_reg,
        scratch_reg,
        ctrl_reg
    };

    integer lane;
    always @(posedge clk) begin
        if (rst) begin
            ctrl_reg        <= 32'b0;
            scratch_reg     <= 32'b0;
            config_reg      <= 32'h00000100;
            irq_mask_reg    <= 8'b0;
            irq_status_reg  <= 8'b0;
            status_reg      <= 32'b0;
            write_count_reg <= 32'b0;
        end else begin
            status_reg     <= status_in;
            irq_status_reg <= (irq_status_reg & ~irq_clear) | irq_set;

            if (wr_en)
                write_count_reg <= write_count_reg + 32'd1;

            if (write_irq_mask)
                irq_mask_reg <= wr_data[7:0];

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

    reg        rvalid_reg;
    reg [31:0] rdata_reg;
    reg [1:0]  rresp_reg;

    wire [7:0]  reg_select;
    wire [31:0] control_data;
    wire [7:0]  status_low_data;
    wire [31:0] id_data;
    wire [31:0] read_data;

    assign reg_select[0] = (araddr[5:2] == 4'd0);
    assign reg_select[1] = (araddr[5:2] == 4'd1);
    assign reg_select[2] = (araddr[5:2] == 4'd2);
    assign reg_select[3] = (araddr[5:2] == 4'd3);
    assign reg_select[4] = (araddr[5:2] == 4'd4);
    assign reg_select[5] = (araddr[5:2] == 4'd5);
    assign reg_select[6] = (araddr[5:2] == 4'd6);
    assign reg_select[7] = (araddr[5:2] == 4'd7);

    assign control_data = (regs_flat[31:0]  & {32{reg_select[0]}})
                        | (regs_flat[63:32] & {32{reg_select[1]}})
                        | (regs_flat[95:64] & {32{reg_select[2]}});

    assign status_low_data = (regs_flat[103:96]  & {8{reg_select[3]}})
                           | (regs_flat[135:128] & {8{reg_select[4]}})
                           | (regs_flat[167:160] & {8{reg_select[5]}});

    assign id_data = 32'h52544C35 & {32{reg_select[6]}};

    assign read_data[7:0] = control_data[7:0] | status_low_data
                          | (regs_flat[231:224] & {8{reg_select[7]}})
                          | id_data[7:0];

    assign read_data[31:8] = control_data[31:8]
                           | (regs_flat[191:168] & {24{reg_select[5]}})
                           | (regs_flat[255:232] & {24{reg_select[7]}})
                           | id_data[31:8];

    assign arready = !rvalid_reg;
    assign rvalid  = rvalid_reg;
    assign rdata   = rdata_reg;
    assign rresp   = rresp_reg;

    always @(posedge clk) begin
        if (rst) begin
            rvalid_reg <= 1'b0;
            rdata_reg  <= 32'b0;
            rresp_reg  <= 2'b00;
        end else if (arvalid && arready) begin
            rvalid_reg <= 1'b1;
            rdata_reg  <= read_data;
            rresp_reg  <= araddr[5] ? 2'b10 : 2'b00;
        end else if (rvalid_reg && rready) begin
            rvalid_reg <= 1'b0;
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