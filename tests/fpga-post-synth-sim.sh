#!/usr/bin/env bash
# Post-synthesis gate-level simulation of the FPGA SoC: Yosys synth_ecp5 netlist
# (LUT4/CCU2C/TRELLIS_FF/DP16KD cells, block-RAM INITVALs holding the program)
# simulated in Verilator with Yosys' ECP5 cell models (cells_sim.v), UART decoded
# bit by bit and compared with the JS reference console output.
set -euo pipefail
cd "$(dirname "$0")/.."
D=build/fpga-post-synth; mkdir -p "$D" results; LOG=results/fpga-post-synth-sim.log; : > "$LOG"
for prog in tests/progs/print.s; do   # short smoke program: post-synth cell-level sim is slow
  n=$(basename "$prog" .s); d=$D/$n; mkdir -p "$d"
  node tools/mkhex32.js "$prog" "$d/prog.hex32"
  node -e '
    const fs=require("fs"),{run,makeImage,S}=require("./tools/lockstep.js"),{PROGRAMS}=require("./web/programs.js");
    const p=PROGRAMS.find(x=>x.id===process.argv[1]); const src=p?p.src:fs.readFileSync(process.argv[1],"utf8");
    fs.writeFileSync(process.argv[2], run(makeImage(S.assemble(src).bytes)).out);' "$prog" "$d/ref.out"
  yosys -q -l "$d/yosys.log" -p "read_verilog -defer -Ihw/rtl hw/rtl/si32_cells.v hw/rtl/si32_core.v hw/fpga/si32_fpga_soc.v; chparam -set CLK_HZ 8 -set BAUD 1 -set INIT \"$d/prog.hex32\" si32_fpga_soc; synth_ecp5 -top si32_fpga_soc; tee -o $d/stat.txt stat; write_verilog -noattr $d/soc_ecp5.v" > /dev/null
  CS=$d/cells_sim_dp16kd.v; python3 tools/mk_dp16kd_sim.py "$(yosys-config --datdir)/ecp5/cells_sim.v" "$CS"
  verilator --cc --exe --build -O1 -j 8 -Wno-fatal -Wno-lint -Wno-style --top-module si32_fpga_soc -I$(yosys-config --datdir)/ecp5 \
    "$CS" "$d/soc_ecp5.v" hw/sim/tb_fpga.cpp -o tb --Mdir "$d/obj" > "$d/verilate.log" 2>&1
  "$d/obj/tb" > "$d/uart.out" 2> "$d/tb.log"
  if cmp -s "$d/uart.out" "$d/ref.out"; then echo "PASS $n post-synth-ecp5 $(grep -E 'LUT4|TRELLIS_FF|DP16KD|CCU2C' $d/stat.txt | tr -s ' ' | tr '\n' ' ') $(cat "$d/tb.log")" | tee -a "$LOG"; else echo "FAIL $n $(cat $d/tb.log)" | tee -a "$LOG"; exit 1; fi
done
