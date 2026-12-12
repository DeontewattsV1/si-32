#!/usr/bin/env python3
"""Make a simulation copy of Yosys' ECP5 cells_sim.v whose DP16KD has behaviour.
The DP16KD in this Yosys build's cells_sim.v (and lattice/cells_sim_ecp5.v) declares
ports and parameters only: no memory, outputs undriven. That made the post-synthesis
netlist read every instruction as 0 (illegal) and halt. This script inserts a
behavioural model: 18,432-bit array initialised from INITVAL_00..3F (16 x 18 data bits
per 320-bit row, the packing Yosys' brams_map_16kd.v init_slice() uses), bit addressing
addr*width+k (x1/x2/x4: 8 data bits per 9-bit group; x9/x18 linear), address taken from AD13..AD(shift),
one registered read per port (REGMODE NOREG), READBEFOREWRITE/NORMAL write, CS ignored.
usage: mk_dp16kd_sim.py <cells_sim.v> <out.v>"""
import sys, re
src = open(sys.argv[1]).read()
m = re.search(r'module DP16KD\(.*?endmodule', src, re.S)
assert m, "DP16KD not found"
body = m.group(0)
assert 'always' not in body, "DP16KD already has behaviour"
case = "\n".join("      %d: iv = INITVAL_%02X;" % (i, i) for i in range(64))
beh = '''
  // ---- behaviour added by tools/mk_dp16kd_sim.py (simulation only) ----
  reg mem [0:18431];
  function [319:0] iv_of(input integer idx);
    reg [319:0] iv;
    begin
      iv = 320'h0;
      case (idx)
%s
      endcase
      iv_of = iv;
    end
  endfunction
  integer i, k;
  reg [319:0] row;
  initial begin
    for (i = 0; i < 64; i = i + 1) begin
      row = iv_of(i);
      for (k = 0; k < 288; k = k + 1) mem[i * 288 + k] = row[(k / 18) * 20 + (k %% 18)];
    end
  end
  // x1/x2/x4 data occupies 8 of every 9 bits (the 9th of each group is the parity bit
  // used only by x9/x18); found from the INITVAL Yosys writes for this design.
  function integer phys(input integer b, input integer w);
    phys = (w >= 9) ? b : (b / 8) * 9 + (b %% 8);
  endfunction
  function integer shamt(input integer w);
    shamt = (w == 1) ? 0 : (w == 2) ? 1 : (w == 4) ? 2 : (w == 9) ? 3 : 4;
  endfunction
  wire [13:0] ada = {ADA13, ADA12, ADA11, ADA10, ADA9, ADA8, ADA7, ADA6, ADA5, ADA4, ADA3, ADA2, ADA1, ADA0};
  wire [13:0] adb = {ADB13, ADB12, ADB11, ADB10, ADB9, ADB8, ADB7, ADB6, ADB5, ADB4, ADB3, ADB2, ADB1, ADB0};
  wire [17:0] dia = {DIA17, DIA16, DIA15, DIA14, DIA13, DIA12, DIA11, DIA10, DIA9, DIA8, DIA7, DIA6, DIA5, DIA4, DIA3, DIA2, DIA1, DIA0};
  wire [17:0] dib = {DIB17, DIB16, DIB15, DIB14, DIB13, DIB12, DIB11, DIB10, DIB9, DIB8, DIB7, DIB6, DIB5, DIB4, DIB3, DIB2, DIB1, DIB0};
  reg [17:0] doa = 18'h0, dob = 18'h0;
  integer ba, bb, j;
  always @(posedge CLKA) if (CEA) begin
    ba = (ada >> shamt(DATA_WIDTH_A)) * DATA_WIDTH_A;
    for (j = 0; j < 18; j = j + 1) doa[j] <= (j < DATA_WIDTH_A) ? mem[phys(ba + j, DATA_WIDTH_A)] : 1'b0;
    if (WEA) for (j = 0; j < DATA_WIDTH_A; j = j + 1) mem[phys(ba + j, DATA_WIDTH_A)] <= dia[j];
  end
  always @(posedge CLKB) if (CEB) begin
    bb = (adb >> shamt(DATA_WIDTH_B)) * DATA_WIDTH_B;
    for (j = 0; j < 18; j = j + 1) dob[j] <= (j < DATA_WIDTH_B) ? mem[phys(bb + j, DATA_WIDTH_B)] : 1'b0;
    if (WEB) for (j = 0; j < DATA_WIDTH_B; j = j + 1) mem[phys(bb + j, DATA_WIDTH_B)] <= dib[j];
  end
  assign {DOA17, DOA16, DOA15, DOA14, DOA13, DOA12, DOA11, DOA10, DOA9, DOA8, DOA7, DOA6, DOA5, DOA4, DOA3, DOA2, DOA1, DOA0} = doa;
  assign {DOB17, DOB16, DOB15, DOB14, DOB13, DOB12, DOB11, DOB10, DOB9, DOB8, DOB7, DOB6, DOB5, DOB4, DOB3, DOB2, DOB1, DOB0} = dob;
endmodule''' % case
new = body[:-len('endmodule')] + beh
open(sys.argv[2], 'w').write(src.replace(body, new))
