`timescale 1ns/1ps
// @latency 0
module TopModule_top (
    input wire clk,
    input wire areset,
    input wire predict_valid,
    input wire [6:0] predict_pc,
    output wire predict_taken,
    output wire [6:0] predict_history,
    input wire train_valid,
    input wire train_taken,
    input wire train_mispredicted,
    input wire [6:0] train_history,
    input wire [6:0] train_pc
);

    reg [6:0] global_history;
    reg [127:0] counter_valid;
    (* ram_style = "distributed" *) reg [1:0] counters [0:127];

    wire [6:0] predict_index;
    wire [6:0] train_index;
    wire [1:0] predict_counter;
    wire [1:0] train_counter;
    wire [1:0] next_counter;
    wire counter_write;
    wire predict_entry_valid;
    wire train_entry_valid;

    (* keep = "true" *) wire [7:0] predict_group_valid;
    (* keep = "true" *) wire [7:0] train_group_valid;

    assign predict_index = predict_pc ^ global_history;
    assign train_index = train_pc ^ train_history;

    genvar group_index, quartet_index;
    generate
        for (group_index = 0; group_index < 8; group_index = group_index + 1) begin : gen_group
            wire [3:0] predict_quartet_valid;
            wire [3:0] train_quartet_valid;
            wire [1:0] predict_half_valid;
            wire [1:0] train_half_valid;

            // Four 4:1 selectors per port feed the two levels of slice muxes.
            for (quartet_index = 0; quartet_index < 4; quartet_index = quartet_index + 1) begin : gen_quartet
                wire [3:0] valid_bits;

                assign valid_bits = counter_valid[16*group_index + 4*quartet_index +: 4];
                assign predict_quartet_valid[quartet_index] = valid_bits[predict_index[1:0]];
                assign train_quartet_valid[quartet_index] = valid_bits[train_index[1:0]];
            end

            assign predict_half_valid[0] = predict_index[2]
                                         ? predict_quartet_valid[1] : predict_quartet_valid[0];
            assign predict_half_valid[1] = predict_index[2]
                                         ? predict_quartet_valid[3] : predict_quartet_valid[2];
            assign train_half_valid[0] = train_index[2]
                                       ? train_quartet_valid[1] : train_quartet_valid[0];
            assign train_half_valid[1] = train_index[2]
                                       ? train_quartet_valid[3] : train_quartet_valid[2];

            assign predict_group_valid[group_index] = predict_index[3]
                                                   ? predict_half_valid[1] : predict_half_valid[0];
            assign train_group_valid[group_index] = train_index[3]
                                                 ? train_half_valid[1] : train_half_valid[0];
        end
    endgenerate

    wire [3:0] predict_groups_low;
    wire [3:0] predict_groups_high;
    wire [3:0] train_groups_low;
    wire [3:0] train_groups_high;

    assign predict_groups_low = predict_group_valid[3:0];
    assign predict_groups_high = predict_group_valid[7:4];
    assign train_groups_low = train_group_valid[3:0];
    assign train_groups_high = train_group_valid[7:4];

    assign predict_entry_valid = predict_index[6]
                               ? predict_groups_high[predict_index[5:4]]
                               : predict_groups_low[predict_index[5:4]];
    assign train_entry_valid = train_index[6]
                             ? train_groups_high[train_index[5:4]]
                             : train_groups_low[train_index[5:4]];

    assign predict_counter = counters[predict_index];
    assign train_counter = train_entry_valid ? counters[train_index] : 2'b01;
    assign next_counter = train_taken
                        ? ((train_counter == 2'b11) ? 2'b11 : train_counter + 2'd1)
                        : ((train_counter == 2'b00) ? 2'b00 : train_counter - 2'd1);
    assign counter_write = train_valid && !areset;

    assign predict_history = global_history;
    assign predict_taken = predict_entry_valid ? predict_counter[1] : 1'b0;

    always @(posedge clk) begin
        if (counter_write)
            counters[train_index] <= next_counter;
    end

    always @(posedge clk or posedge areset) begin
        if (areset)
            counter_valid <= 128'b0;
        else if (counter_write)
            counter_valid[train_index] <= 1'b1;
    end

    always @(posedge clk or posedge areset) begin
        if (areset)
            global_history <= 7'b0;
        else if (train_valid && train_mispredicted)
            global_history <= {train_history[5:0], train_taken};
        else if (predict_valid)
            global_history <= {global_history[5:0], predict_taken};
    end

endmodule