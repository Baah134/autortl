`timescale 1ns/1ps

// @latency 33
module spi_master_core #(
    parameter HALF_PERIOD = 2
)(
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

    localparam [2:0] HALF_PERIOD_LAST = HALF_PERIOD - 1;

    reg       busy;
    reg       response_valid;
    reg       serial_clock;
    reg       serial_out;
    reg [2:0] half_count;
    reg [2:0] bit_count;
    reg [7:0] shift_data;

    assign cmd_ready = !busy && !response_valid;
    assign rsp_data  = shift_data;
    assign rsp_valid = response_valid;
    assign sclk      = serial_clock;
    assign mosi      = serial_out;
    assign cs_n      = !busy;

    always @(posedge clk) begin
        if (rst) begin
            busy           <= 1'b0;
            response_valid <= 1'b0;
            serial_clock   <= 1'b0;
            serial_out     <= 1'b0;
            half_count     <= 3'd0;
            bit_count      <= 3'd0;
            shift_data     <= 8'd0;
        end else if (busy) begin
            if (half_count == HALF_PERIOD_LAST) begin
                half_count   <= 3'd0;
                serial_clock <= !serial_clock;

                if (!serial_clock) begin
                    shift_data <= {shift_data[6:0], miso};
                end else begin
                    bit_count <= bit_count + 3'd1;
                    if (bit_count == 3'd7) begin
                        busy           <= 1'b0;
                        response_valid <= 1'b1;
                        serial_out     <= 1'b0;
                    end else begin
                        serial_out <= shift_data[7];
                    end
                end
            end else begin
                half_count <= half_count + 3'd1;
            end
        end else if (response_valid) begin
            if (rsp_ready)
                response_valid <= 1'b0;
        end else if (cmd_valid) begin
            busy       <= 1'b1;
            serial_out <= cmd_data[7];
            half_count <= 3'd0;
            shift_data <= cmd_data;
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