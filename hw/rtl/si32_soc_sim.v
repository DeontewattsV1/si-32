// Behavioral simulation wrapper: the Si-32 gate netlist plus the same
// memory bus as web/si32-core.js (class Bus). RAM and I/O are behavioral,
// not gates. Memory map:
//   0x00000-0x1FFFF RAM (128 KiB, framebuffer at 0x10000, 64x64 bytes)
//   0x1F000 UART (byte store prints a character)
//   0x1F004 PRINT (word store prints a signed decimal)
//   0x1F008 CYCLES (load returns the instruction count)
// Stores at or above 0x1F000 do not reach RAM, as in the JS model.
`include "si32_nff.vh"
`default_nettype none
module si32_soc_sim (
  input  wire clk,
  input  wire rst,
  output wire halt,
  output wire [31:0] pc,
  output wire [`SI32_NFF-1:0] state,
  output wire stall,
  output wire alarm,      // DMR build only (SI32_DMR); 0 otherwise
`ifdef SI32_DMR
  input  wire [`SI32_NFF-1:0] flip,   // fault injection into DMR core B (test only)
`endif
  output reg  [31:0] cycles
);
  localparam SIZE = 32'h20000;
  /* verilator lint_off UNOPTPUBLIC */
  reg [7:0] ram [0:SIZE-1] /*verilator public*/;  // public so the testbench can dump it
  /* verilator lint_on UNOPTPUBLIC */
  integer i;
  reg [1023:0] memfile;
  initial begin
    for (i = 0; i < SIZE; i = i + 1) ram[i] = 8'h00;
    if ($value$plusargs("MEM=%s", memfile)) $readmemh(memfile, ram);
    cycles = 0;
  end
  wire [31:0] addr, wdata, instr, rdata;
  wire [3:0] mask;
  wire we, re;
  function [31:0] rd32(input [31:0] a_in);
    reg [31:0] a;
    begin
      a = {a_in[31:2], 2'b00};
      if (a == 32'h1F008) rd32 = cycles;
      else if (a + 32'd3 >= SIZE) rd32 = 32'h0;
      else rd32 = {ram[a + 3], ram[a + 2], ram[a + 1], ram[a]};
    end
  endfunction
  assign instr = rd32(pc);
  assign rdata = re ? rd32(addr) : 32'h0;
`ifdef SI32_DMR
  si32_dmr core (.clk(clk), .rst(rst), .ce(1'b1), .instr(instr), .mem_rdata(rdata),
                  .pc(pc), .addr(addr), .wdata(wdata), .mask(mask), .we(we), .re(re), .halt(halt), .stall(stall), .state(state), .flip(flip), .alarm(alarm));
`else
  assign alarm = 1'b0;
  si32_core core (.clk(clk), .rst(rst), .ce(1'b1), .instr(instr), .mem_rdata(rdata),
                  .pc(pc), .addr(addr), .wdata(wdata), .mask(mask), .we(we), .re(re), .halt(halt), .stall(stall), .state(state));
`endif
  wire [31:0] wa = {addr[31:2], 2'b00};
  always @(posedge clk) begin
    if (rst) cycles <= 0;
    else begin
      if (!stall) cycles <= cycles + 1;   // CYCLES = retired instructions
      if (we) begin
        if (wa == 32'h1F000) begin
          if (mask[0]) $write("%c", wdata[7:0]);
          else if (mask[1]) $write("%c", wdata[15:8]);
          else if (mask[2]) $write("%c", wdata[23:16]);
          else if (mask[3]) $write("%c", wdata[31:24]);
        end else if (wa == 32'h1F004) begin
          if (mask == 4'hF) $write("%0d", $signed(wdata));
        end else if (!(wa + 32'd3 >= SIZE || wa >= 32'h1F000)) begin
          if (mask[0]) ram[wa]     <= wdata[7:0];
          if (mask[1]) ram[wa + 1] <= wdata[15:8];
          if (mask[2]) ram[wa + 2] <= wdata[23:16];
          if (mask[3]) ram[wa + 3] <= wdata[31:24];
        end
      end
    end
  end
endmodule
`default_nettype wire
