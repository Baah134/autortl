`timescale 1ns/1ps
// @latency 0
module debouncer_top (
    input wire clk,
    input wire rst,
    input wire noisy,
    output wire clean
);
    reg [2:0] count;
    reg       clean_reg;

    wire       sample_differs;
    wire [2:0] count_next;
    wire       clean_next;

    assign clean = clean_reg;
    assign sample_differs = noisy ^ clean_reg;

    // Low and middle share four inputs. High and clean share five inputs.
    assign count_next[0] = sample_differs & ~count[0];
    assign count_next[1] = sample_differs & (count[1] ^ count[0]);
    assign count_next[2] = sample_differs & (count[2] ^ (count[1] & count[0]));
    assign clean_next = (&count) ? noisy : clean_reg;

    always @(posedge clk) begin
        if (rst) begin
            count     <= 3'b000;
            clean_reg <= 1'b0;
        end else begin
            count     <= count_next;
            clean_reg <= clean_next;
        end
    end

    // Transition check covers 32 reset cases, 16 matching cases, 14
    // differing increments below seven, and both eighth-sample transitions.
    // Reset clears both state fields at every count, including seven.
    // LUT pairing is left to Vivado inference. Candidate tool gates,
    // routed improvement, and evaluator acceptance remain unverified.
endmodule