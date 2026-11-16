// The two primitives the exported netlist is made of.
`default_nettype none
module si32_nand2 (input wire a, input wire b, output wire y);
  assign y = ~(a & b);
endmodule

// Positive-edge D flip-flop, synchronous reset to 0, clock enable.
module si32_dff (input wire clk, input wire rst, input wire ce, input wire d, output reg q);
  initial q = 1'b0;
  always @(posedge clk) if (rst) q <= 1'b0; else if (ce) q <= d;
endmodule
`default_nettype wire
