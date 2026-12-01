`timescale 1ns/1ps
// @latency 0
module TopModule (
    input  wire       clk,
    input  wire       areset,
    input  wire       predict_valid,
    input  wire [6:0] predict_pc,
    output wire       predict_taken,
    output wire [6:0] predict_history,
    input  wire       train_valid,
    input  wire       train_taken,
    input  wire       train_mispredicted,
    input  wire [6:0] train_history,
    input  wire [6:0] train_pc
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

    assign predict_index = predict_pc ^ global_history;
    assign train_index = train_pc ^ train_history;

    assign predict_counter = counters[predict_index];
    assign train_counter = counter_valid[train_index]
                         ? counters[train_index] : 2'b01;
    assign next_counter = train_taken
                        ? ((train_counter == 2'b11) ? 2'b11 : train_counter + 2'd1)
                        : ((train_counter == 2'b00) ? 2'b00 : train_counter - 2'd1);
    assign counter_write = train_valid && !areset;

    assign predict_history = global_history;
    assign predict_taken = counter_valid[predict_index] ? predict_counter[1] : 1'b0;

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