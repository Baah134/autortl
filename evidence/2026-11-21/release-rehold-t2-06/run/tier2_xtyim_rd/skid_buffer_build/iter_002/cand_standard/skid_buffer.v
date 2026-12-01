`timescale 1ns/1ps

// @latency 1
module skid_buffer_core (
    input  wire       clk,
    input  wire       rst,
    input  wire [7:0] in_data,
    input  wire       in_valid,
    output wire       in_ready,
    output wire [7:0] out_data,
    output reg        out_valid,
    input  wire       out_ready
);

    reg       full;
    reg [7:0] head_data;
    reg [7:0] tail_data;

    // Each pair uses the lower 32 bits for O5 and the upper 32 bits
    // for O6 with I5 high. Vivado determines the physical packing.
    // I4 through I0 are rst, full, out_valid, out_ready, and in_valid.
    localparam [63:0] FLAG_PAIR  = 64'h0000_BF20_0000_FFBA;
    localparam [63:0] WRITE_PAIR = 64'h0000_8820_0000_C88A;
    localparam [63:0] FLOW_PAIR  = 64'hC000_C000_CCFF_CCFF;

    wire [3:0] control;
    wire [5:0] lower_index;
    wire [5:0] upper_index;
    wire       next_out_valid;
    wire       next_full;
    wire       head_write;
    wire       tail_write;
    wire       full_pop;
    wire [7:0] head_next;

    assign control = {full, out_valid, out_ready, in_valid};
    assign lower_index = {2'b00, control};
    assign upper_index = {2'b10, control};

    // The reset rows are uniform. Select their constant values so the
    // first reset edge clears the flags even before they have known values.
    assign next_out_valid = rst ? FLAG_PAIR[16]  : FLAG_PAIR[lower_index];
    assign next_full      = rst ? FLAG_PAIR[48]  : FLAG_PAIR[upper_index];
    assign head_write     = rst ? WRITE_PAIR[16] : WRITE_PAIR[lower_index];
    assign tail_write     = rst ? WRITE_PAIR[48] : WRITE_PAIR[upper_index];

    assign in_ready = FLOW_PAIR[lower_index];
    assign full_pop = FLOW_PAIR[upper_index];
    assign out_data = head_data;

    genvar pair_index;
    generate
        for (pair_index = 0; pair_index < 4; pair_index = pair_index + 1) begin : gen_head_mux_pair
            assign head_next[2*pair_index +: 2] = full_pop
                ? tail_data[2*pair_index +: 2]
                : in_data[2*pair_index +: 2];
        end
    endgenerate

    always @(posedge clk) begin
        out_valid <= next_out_valid;
        full      <= next_full;

        if (head_write)
            head_data <= head_next;

        if (tail_write)
            tail_data <= in_data;
    end

endmodule

// @latency 1
module skid_buffer (
    input  wire       clk,
    input  wire       rst,
    input  wire [7:0] in_data,
    input  wire       in_valid,
    output wire       in_ready,
    output wire [7:0] out_data,
    output wire       out_valid,
    input  wire       out_ready
);

    skid_buffer_core u_skid_buffer_core (
        .clk(clk),
        .rst(rst),
        .in_data(in_data),
        .in_valid(in_valid),
        .in_ready(in_ready),
        .out_data(out_data),
        .out_valid(out_valid),
        .out_ready(out_ready)
    );

endmodule