`timescale 1ns/1ps
// @latency 1
module TopModule (
    input  wire         clk,
    input  wire         load,
    input  wire [255:0] data,
    output wire [255:0] q
);

    reg  [255:0] state;
    wire [255:0] next_state;

    assign q = state;

    genvar r, c;
    generate
        for (r = 0; r < 16; r = r + 1) begin : gen_row
            localparam integer ABOVE = ((r + 15) % 16) * 16;
            localparam integer ROW   = r * 16;
            localparam integer BELOW = ((r + 1) % 16) * 16;

            for (c = 0; c < 16; c = c + 1) begin : gen_col
                localparam integer LEFT  = (c + 15) % 16;
                localparam integer RIGHT = (c + 1) % 16;

                wire [1:0] above_count;
                wire [1:0] side_count;
                wire [1:0] below_count;
                wire [3:0] neighbor_count;

                assign above_count = {1'b0, state[ABOVE + LEFT]}
                                   + {1'b0, state[ABOVE + c]}
                                   + {1'b0, state[ABOVE + RIGHT]};
                assign side_count  = {1'b0, state[ROW + LEFT]}
                                   + {1'b0, state[ROW + RIGHT]};
                assign below_count = {1'b0, state[BELOW + LEFT]}
                                   + {1'b0, state[BELOW + c]}
                                   + {1'b0, state[BELOW + RIGHT]};

                assign neighbor_count = {2'b00, above_count}
                                      + {2'b00, side_count}
                                      + {2'b00, below_count};

                assign next_state[ROW + c] = (neighbor_count == 4'd3)
                                           | ((neighbor_count == 4'd2)
                                              & state[ROW + c]);
            end
        end
    endgenerate

    always @(posedge clk) begin
        if (load)
            state <= data;
        else
            state <= next_state;
    end

endmodule