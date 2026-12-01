`timescale 1ns/1ps
// @latency 0
module debouncer_top (
    input wire clk,
    input wire rst,
    input wire noisy,
    output wire clean
);
    (* fsm_encoding = "none" *) reg [2:0] state;
    reg clean_reg;

    wire clear_state;
    wire feedback;
    wire update_clean;

    assign clean = clean_reg;
    assign clear_state = rst | (noisy == clean_reg);

    // Shift through 000, 001, 010, 101, 011, 111, 110, 100, then wrap.
    assign feedback = (state == 3'b000) |
                      (state == 3'b010) |
                      (state == 3'b011) |
                      (state == 3'b101);
    assign update_clean = (state == 3'b100) & (noisy != clean_reg);

    always @(posedge clk) begin
        if (clear_state)
            state <= 3'b000;
        else
            state <= {state[1:0], feedback};
    end

    always @(posedge clk) begin
        if (rst)
            clean_reg <= 1'b0;
        else if (update_clean)
            clean_reg <= noisy;
    end
endmodule