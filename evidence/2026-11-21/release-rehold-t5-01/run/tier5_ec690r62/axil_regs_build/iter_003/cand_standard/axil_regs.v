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
    assign wready = !w_full;
    assign bvalid = bvalid_reg;
    assign bresp = bresp_reg;

    assign do_write = aw_full && w_full && !bvalid_reg;
    assign wr_en = do_write && !aw_addr[5];
    assign wr_idx = aw_addr[4:2];
    assign wr_data = w_data;
    assign wr_strb = w_strb;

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

    localparam [31:0] CONFIG_RESET = 32'h00000100;
    localparam [31:0] ID_VALUE = 32'h52544C35;

    // The lower and upper halves represent the two five-input functions
    // of each pair. Physical LUT packing is determined by Vivado.
    localparam [63:0] CTRL_SCRATCH_TABLE = 64'h02000000_01000000;
    localparam [63:0] CONFIG_MASK_TABLE  = 64'h08000000_04000000;

    reg [31:0] ctrl_reg;
    reg [31:0] scratch_reg;
    reg [31:0] config_reg;
    reg [7:0]  irq_mask;
    reg [7:0]  irq_status;
    reg [31:0] status_reg;
    reg [31:0] write_count;

    wire [7:0] irq_clear;

    assign irq_clear = (wr_en && (wr_idx == 3'd4) && wr_strb[0])
                       ? wr_data[7:0] : 8'h00;

    assign ctrl = ctrl_reg;
    assign irq = |(irq_status & irq_mask);
    assign regs_flat = {write_count, ID_VALUE, status_reg,
                        24'h000000, irq_status, 24'h000000, irq_mask,
                        config_reg, scratch_reg, ctrl_reg};

    genvar lane;
    generate
        for (lane = 0; lane < 4; lane = lane + 1) begin : register_byte
            wire [4:0] decode_inputs;
            wire [5:0] upper_index;
            wire       write_ctrl_byte;
            wire       write_scratch_byte;
            wire       write_config_byte;

            assign decode_inputs = {wr_en, wr_strb[lane], wr_idx};
            assign upper_index = {1'b1, decode_inputs};

            assign write_ctrl_byte    = CTRL_SCRATCH_TABLE[decode_inputs];
            assign write_scratch_byte = CTRL_SCRATCH_TABLE[upper_index];
            assign write_config_byte  = CONFIG_MASK_TABLE[decode_inputs];

            always @(posedge clk) begin
                if (rst) begin
                    ctrl_reg[8*lane +: 8]    <= 8'h00;
                    scratch_reg[8*lane +: 8] <= 8'h00;
                    config_reg[8*lane +: 8]  <= CONFIG_RESET[8*lane +: 8];
                end else begin
                    if (write_ctrl_byte)
                        ctrl_reg[8*lane +: 8] <= wr_data[8*lane +: 8];
                    if (write_scratch_byte)
                        scratch_reg[8*lane +: 8] <= wr_data[8*lane +: 8];
                    if (write_config_byte)
                        config_reg[8*lane +: 8] <= wr_data[8*lane +: 8];
                end
            end

            if (lane == 0) begin : mask_byte
                wire write_mask_byte;

                assign write_mask_byte = CONFIG_MASK_TABLE[upper_index];

                always @(posedge clk) begin
                    if (rst)
                        irq_mask <= 8'h00;
                    else if (write_mask_byte)
                        irq_mask <= wr_data[7:0];
                end
            end
        end
    endgenerate

    always @(posedge clk) begin
        if (rst) begin
            irq_status  <= 8'h00;
            status_reg  <= 32'h00000000;
            write_count <= 32'h00000000;
        end else begin
            status_reg <= status_in;
            irq_status <= (irq_status & ~irq_clear) | irq_set;

            if (wr_en)
                write_count <= write_count + 32'd1;
        end
    end

endmodule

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

    wire [7:0] reg_bit_offset;

    assign reg_bit_offset = {araddr[4:2], 5'b00000};
    assign arready = !rvalid_reg;
    assign rvalid = rvalid_reg;
    assign rdata = rdata_reg;
    assign rresp = rresp_reg;

    always @(posedge clk) begin
        if (rst) begin
            rvalid_reg <= 1'b0;
            rdata_reg  <= 32'b0;
            rresp_reg  <= 2'b00;
        end else if (arvalid && arready) begin
            rvalid_reg <= 1'b1;
            if (araddr[5]) begin
                rdata_reg <= 32'b0;
                rresp_reg <= 2'b10;
            end else begin
                rdata_reg <= regs_flat[reg_bit_offset +: 32];
                rresp_reg <= 2'b00;
            end
        end else if (rvalid_reg && rready) begin
            rvalid_reg <= 1'b0;
        end
    end

endmodule

module axil_regs (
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
    input  wire        arvalid,
    output wire        arready,
    input  wire [5:0]  araddr,
    output wire        rvalid,
    input  wire        rready,
    output wire [31:0] rdata,
    output wire [1:0]  rresp,
    input  wire [7:0]  irq_set,
    input  wire [31:0] status_in,
    output wire [31:0] ctrl,
    output wire        irq
);

    wire         wr_en;
    wire [2:0]   wr_idx;
    wire [31:0]  wr_data;
    wire [3:0]   wr_strb;
    wire [255:0] regs_flat;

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
        .wr_en(wr_en),
        .wr_idx(wr_idx),
        .wr_data(wr_data),
        .wr_strb(wr_strb)
    );

    axil_regbank u_axil_regbank (
        .clk(clk),
        .rst(rst),
        .wr_en(wr_en),
        .wr_idx(wr_idx),
        .wr_data(wr_data),
        .wr_strb(wr_strb),
        .irq_set(irq_set),
        .status_in(status_in),
        .regs_flat(regs_flat),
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
        .regs_flat(regs_flat)
    );

endmodule