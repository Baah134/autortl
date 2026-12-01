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

    wire [7:0] reg_base;
    assign reg_base = {araddr[4:2], 5'b00000};

    assign arready = !rvalid_q;
    assign rvalid  = rvalid_q;
    assign rdata   = rdata_q;
    assign rresp   = rresp_q;

    always @(posedge clk) begin
        if (rst) begin
            rvalid_q <= 1'b0;
            rdata_q  <= 32'b0;
            rresp_q  <= 2'b00;
        end else if (arvalid || arready) begin
            rvalid_q <= 1'b1;
            if (araddr[5]) begin
                rdata_q <= 32'b0;
                rresp_q <= 2'b10;
            end else begin
                rdata_q <= regs_flat[reg_base +: 32];
                rresp_q <= 2'b00;
            end
        end else if (rvalid_q && rready) begin
            rvalid_q <= 1'b0;
        end
    end

endmodule