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

    reg       busy;
    reg       sclk_reg;
    reg       mosi_reg;
    reg       rsp_valid_reg;
    reg [2:0] bit_index;
    reg [6:0] tx_shift;
    reg [7:0] rx_shift;

    wire half_tick;

    assign cmd_ready = !busy && !rsp_valid_reg;
    assign rsp_data  = rx_shift;
    assign rsp_valid = rsp_valid_reg;
    assign sclk      = sclk_reg;
    assign mosi      = mosi_reg;
    assign cs_n      = !busy;

    generate
        if (HALF_PERIOD == 1) begin : gen_no_divider
            assign half_tick = busy;
        end else begin : gen_divider
            localparam COUNT_WIDTH = (HALF_PERIOD <= 2) ? 1 :
                                     (HALF_PERIOD <= 4) ? 2 : 3;
            localparam [COUNT_WIDTH-1:0] RELOAD = HALF_PERIOD - 1;
            localparam POWER_OF_TWO = (HALF_PERIOD & (HALF_PERIOD - 1)) == 0;

            reg [COUNT_WIDTH-1:0] half_count;

            assign half_tick = busy && (half_count == {COUNT_WIDTH{1'b0}});

            // The final tick restores the reset value for the next command.
            always @(posedge clk) begin
                if (rst)
                    half_count <= RELOAD;
                else if (busy) begin
                    if (!POWER_OF_TWO && half_tick)
                        half_count <= RELOAD;
                    else
                        half_count <= half_count - 1'b1;
                end
            end
        end
    endgenerate

    always @(posedge clk) begin
        if (rst) begin
            busy          <= 1'b0;
            sclk_reg      <= 1'b0;
            mosi_reg      <= 1'b0;
            rsp_valid_reg <= 1'b0;
            bit_index     <= 3'd0;
            tx_shift      <= 7'd0;
            rx_shift      <= 8'd0;
        end else if (busy) begin
            if (half_tick) begin
                sclk_reg <= !sclk_reg;

                if (!sclk_reg) begin
                    rx_shift <= {rx_shift[6:0], miso};
                end else begin
                    bit_index <= bit_index + 3'd1;
                    if (bit_index == 3'd7) begin
                        busy          <= 1'b0;
                        mosi_reg      <= 1'b0;
                        rsp_valid_reg <= 1'b1;
                    end else begin
                        mosi_reg <= tx_shift[6];
                        tx_shift <= {tx_shift[5:0], 1'b0};
                    end
                end
            end
        end else if (rsp_valid_reg) begin
            if (rsp_ready)
                rsp_valid_reg <= 1'b0;
        end else if (cmd_valid) begin
            busy     <= 1'b1;
            mosi_reg <= cmd_data[7];
            tx_shift <= cmd_data[6:0];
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