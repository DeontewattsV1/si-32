// Formal properties of the DMR wrapper (two si32_core netlists + comparator + sticky alarm).
`include "si32_nff.vh"
module dmr_props (input wire clk, input wire rst, input wire ce, input wire [31:0] instr, input wire [31:0] mem_rdata,
                  input wire [`SI32_NFF-1:0] flip);
  wire [31:0] pc, addr, wdata; wire [3:0] mask; wire we, re, halt, stall, alarm; wire [`SI32_NFF-1:0] state;
  si32_dmr dut (.clk(clk), .rst(rst), .ce(ce), .instr(instr), .mem_rdata(mem_rdata), .pc(pc), .addr(addr), .wdata(wdata),
                .mask(mask), .we(we), .re(re), .halt(halt), .stall(stall), .state(state), .flip(flip), .alarm(alarm));
  reg init = 1'b1;
  always @(posedge clk) init <= 1'b0;
  always @(*) if (init) assume (rst);
`ifdef SI32_DMR_INJECT
  // P5: any single flip-flop upset in core B (one bit of flip, rst low) raises alarm within 2 clocks, and it stays set
  always @(*) assume (flip == 0 || $onehot(flip));
  always @(posedge clk) if (!init && $past(!init) && $past(flip != 0 && !rst, 2) && $past(!rst) && !rst) assert (alarm);
`else
  // P4: with identical inputs the two cores never disagree: alarm stays 0 after reset (no false alarms)
  always @(posedge clk) if (!init) assert (!alarm);
`endif
endmodule
