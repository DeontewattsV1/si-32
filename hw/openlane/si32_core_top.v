// Physical-design top for LibreLane: the si32_core netlist without its 1,449-bit debug 'state'
// port (that port is for lockstep/DMR comparison only and would put ~1,600 pins on the die edge).
`default_nettype none
module si32_core_top (
  input  wire        clk, rst, ce,
  input  wire [31:0] instr, mem_rdata,
  output wire [31:0] pc, addr, wdata,
  output wire [3:0]  mask,
  output wire        we, re, halt, stall
);
  /* verilator lint_off PINCONNECTEMPTY */
  si32_core core (.clk(clk), .rst(rst), .ce(ce), .instr(instr), .mem_rdata(mem_rdata), .pc(pc), .addr(addr),
                  .wdata(wdata), .mask(mask), .we(we), .re(re), .halt(halt), .stall(stall), .state());
  /* verilator lint_on PINCONNECTEMPTY */
endmodule
`default_nettype wire
