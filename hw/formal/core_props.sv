// Formal properties of the exported si32_core netlist (SymbiYosys, k-induction).
`include "si32_nff.vh"
module core_props (input wire clk, input wire rst, input wire ce, input wire [31:0] instr, input wire [31:0] mem_rdata);
  wire [31:0] pc, addr, wdata; wire [3:0] mask; wire we, re, halt, stall; wire [`SI32_NFF-1:0] state;
  si32_core dut (.clk(clk), .rst(rst), .ce(ce), .instr(instr), .mem_rdata(mem_rdata), .pc(pc), .addr(addr), .wdata(wdata),
                 .mask(mask), .we(we), .re(re), .halt(halt), .stall(stall), .state(state));
  reg init = 1'b1;
  always @(posedge clk) init <= 1'b0;
  always @(*) if (init) assume (rst);
  always @(posedge clk) begin
    // P1: reset clears every flip-flop (pc, x1..x31, M unit, misaligned unit, CSRs incl. counters)
    if (!init && $past(rst)) assert (state == 0 && pc == 0);
    // P2: the PC is always word aligned (IALIGN=32; misaligned targets trap instead)
    if (!init) assert (pc[1:0] == 2'b00);
    // P3: the core never asks for a read and a write in the same clock
    if (!init) assert (!(we && re));
  end
endmodule
