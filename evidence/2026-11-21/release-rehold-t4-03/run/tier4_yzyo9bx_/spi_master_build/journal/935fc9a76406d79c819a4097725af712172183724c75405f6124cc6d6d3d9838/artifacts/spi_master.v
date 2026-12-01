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
    reg [7:0] shift_reg;

    wire       cmd_accept;
    wire       sample_miso;
    wire       shift_enable;
    wire [7:0] shift_data;

    assign cmd_ready = !busy && !rsp_valid_reg;
    assign rsp_data  = shift_reg;
    assign rsp_valid = rsp_valid_reg;
    assign sclk      = sclk_reg;
    assign mosi      = mosi_reg;
    assign cs_n      = !busy;

    assign cmd_accept   = cmd_ready && cmd_valid;
    assign sample_miso  = busy && (half_count == 3'd0) && !sclk_reg;
    assign shift_enable = cmd_accept || sample_miso;
    assign shift_data   = cmd_accept ? cmd_data : {shift_reg[6:0], miso};

    always @(posedge clk) begin
        if (rst)
            shift_reg <= 8'd0;
        else if (shift_enable)
            shift_reg <= shift_data;
    end

    always @(posedge clk) begin
        if (rst) begin
            busy          <= 1'b0;
            rsp_valid_reg <= 1'b0;
            sclk_reg      <= 1'b0;
            mosi_reg      <= 1'b0;
            half_count    <= 3'd0;
            bit_count     <= 3'd0;
        end else if (busy) begin
            if (half_count != 3'd0) begin
                half_count <= half_count - 3'd1;
            end else begin
                half_count <= HALF_PERIOD_RELOAD;
                sclk_reg   <= !sclk_reg;
                if (sclk_reg) begin
                    bit_count <= bit_count + 3'd1;
                    if (bit_count == 3'd7) begin
                        busy          <= 1'b0;
                        mosi_reg      <= 1'b0;
                        rsp_valid_reg <= 1'b1;
                    end else begin
                        mosi_reg <= shift_reg[7];
                    end
                end
            end
        end else if (rsp_valid_reg) begin
            if (rsp_ready)
                rsp_valid_reg <= 1'b0;
        end else if (cmd_accept) begin
            busy       <= 1'b1;
            mosi_reg   <= cmd_data[7];
            half_count <= HALF_PERIOD_RELOAD;
        end
    end

endmodule

// @latency 33
module spi_master (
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

    spi_master_core #(.HALF_PERIOD(2)) u_spi_master_core (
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