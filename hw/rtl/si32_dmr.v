// Dual-modular redundancy: two Si-32 cores on the same inputs. Core A drives the
// bus; every output and every flip-flop of core B is compared with core A each
// clock, and any difference sets the sticky 'alarm' flag (cleared only by rst).
// With SI32_DMR_INJECT, core B is the test variant si32_core_inj whose 'flip'
// input XORs into its flip-flop D inputs (single-event-upset injection).
`include "si32_nff.vh"
`default_nettype none
module si32_dmr (
  input  wire clk, input wire rst, input wire ce,
  input  wire [31:0] instr, input wire [31:0] mem_rdata,
  output wire [31:0] pc, output wire [31:0] addr, output wire [31:0] wdata, output wire [3:0] mask,
  output wire we, output wire re, output wire halt, output wire stall,
  output wire [`SI32_NFF-1:0] state,
  input  wire [`SI32_NFF-1:0] flip,
  output reg  alarm
);
  wire [31:0] pc_b, addr_b, wdata_b; wire [3:0] mask_b; wire we_b, re_b, halt_b, stall_b;
  wire [`SI32_NFF-1:0] state_b;
  si32_core a (.clk(clk), .rst(rst), .ce(ce), .instr(instr), .mem_rdata(mem_rdata), .pc(pc), .addr(addr), .wdata(wdata),
               .mask(mask), .we(we), .re(re), .halt(halt), .stall(stall), .state(state));
`ifdef SI32_DMR_INJECT
  si32_core_inj b (.clk(clk), .rst(rst), .ce(ce), .instr(instr), .mem_rdata(mem_rdata), .pc(pc_b), .addr(addr_b), .wdata(wdata_b),
               .mask(mask_b), .we(we_b), .re(re_b), .halt(halt_b), .stall(stall_b), .state(state_b), .flip(flip));
`else
  si32_core b (.clk(clk), .rst(rst), .ce(ce), .instr(instr), .mem_rdata(mem_rdata), .pc(pc_b), .addr(addr_b), .wdata(wdata_b),
               .mask(mask_b), .we(we_b), .re(re_b), .halt(halt_b), .stall(stall_b), .state(state_b));
  wire unused_flip = ^flip;
`endif
  wire mismatch = {pc, addr, wdata, mask, we, re, halt, stall, state} != {pc_b, addr_b, wdata_b, mask_b, we_b, re_b, halt_b, stall_b, state_b};
  always @(posedge clk or posedge rst) if (rst) alarm <= 1'b0; else if (mismatch) alarm <= 1'b1;
endmodule
`default_nettype wire
