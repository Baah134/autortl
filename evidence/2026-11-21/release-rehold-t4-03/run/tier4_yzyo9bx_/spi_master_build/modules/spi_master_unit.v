`timescale 1ns/1ps
// @latency 33
module spi_master_core #(
    parameter HALF_PERIOD = 2
) (
    input  wire       clk,
    input  wire       rst,
    input  wire [7:0] cmd_data,
    input  wire       cmd_valid,
    output wire       cmd_ready,
    output wire [7:0] rsp_data,
    output wire       rsp_valid,
    input  wire       rsp_ready,
    output wire       sclk,
    output wire       mosi,
    input  wire       miso,
    output wire       cs_n
);

    localparam [2:0] HALF_PERIOD_RELOAD = HALF_PERIOD - 1;

    reg       busy;
    reg       rsp_valid_reg;
    reg       sclk_reg;
    reg       mosi_reg;
    reg [2:0] half_count;
    reg [2:0] bit_count;
    reg [6:0] tx_shift;
    reg [7:0] rx_shift;

    assign cmd_ready = !busy && !rsp_valid_reg;
    assign rsp_data  = rx_shift;
    assign rsp_valid = rsp_valid_reg;
    assign sclk      = sclk_reg;
    assign mosi      = mosi_reg;
    assign cs_n      = !busy;

    always @(posedge clk) begin
        if (rst) begin
            busy          <= 1'b0;
            rsp_valid_reg <= 1'b0;
            sclk_reg      <= 1'b0;
            mosi_reg      <= 1'b0;
            half_count    <= 3'd0;
            bit_count     <= 3'd0;
            tx_shift      <= 7'd0;
            rx_shift      <= 8'd0;
        end else if (busy) begin
            if (half_count != 3'd0) begin
                half_count <= half_count - 3'd1;
            end else begin
                half_count <= HALF_PERIOD_RELOAD;
                sclk_reg   <= !sclk_reg;
                if (!sclk_reg) begin
                    rx_shift <= {rx_shift[6:0], miso};
                end else if (bit_count == 3'd7) begin
                    busy          <= 1'b0;
                    mosi_reg      <= 1'b0;
                    rsp_valid_reg <= 1'b1;
                end else begin
                    bit_count <= bit_count + 3'd1;
                    mosi_reg  <= tx_shift[6];
                    tx_shift  <= {tx_shift[5:0], 1'b0};
                end
            end
        end else if (rsp_valid_reg) begin
            if (rsp_ready)
                rsp_valid_reg <= 1'b0;
        end else if (cmd_valid) begin
            busy       <= 1'b1;
            mosi_reg   <= cmd_data[7];
            half_count <= HALF_PERIOD_RELOAD;
            bit_count  <= 3'd0;
            tx_shift   <= cmd_data[6:0];
        end
    end

endmodule
`timescale 1ns/1ps
// @latency 33
// Inherited minimum accepted-transfer age from transparent typed child wiring; not measured timing.
module spi_master (
    input wire clk,
    input wire rst,
    input wire [7:0] cmd_data,
    input wire cmd_valid,
    output wire cmd_ready,
    output wire [7:0] rsp_data,
    output wire rsp_valid,
    input wire rsp_ready,
    output wire sclk,
    output wire mosi,
    input wire miso,
    output wire cs_n
);
    spi_master_core #( .HALF_PERIOD(2) ) u_spi_master_core (
        .clk(clk),
        .rst(rst),
        .cmd_data(cmd_data),
        .cmd_valid(cmd_valid),
        .cmd_ready(cmd_ready),
        .rsp_data(rsp_data),
        .rsp_valid(rsp_valid),
        .rsp_ready(rsp_ready),
        .sclk(sclk),
        .mosi(mosi),
        .miso(miso),
        .cs_n(cs_n)
    );
endmodule
