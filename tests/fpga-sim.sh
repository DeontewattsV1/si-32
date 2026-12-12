#!/usr/bin/env bash
# Simulate the FPGA wrapper (5-phase block-RAM SoC + serial transmitter) with
# Verilator, decode the serial line bit by bit, and compare with the JS reference
# console output. Programs: the hello demo and tests/progs/print.s.
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p build/fpga-sim results; LOG=results/fpga-sim.log; : > "$LOG"
for prog in hello tests/progs/print.s; do
  n=$(basename "$prog" .s); d=build/fpga-sim/$n; mkdir -p "$d"
  node tools/mkhex32.js "$prog" "$d/prog.hex32"
  node -e '
    const fs=require("fs"),{run,makeImage,S}=require("./tools/lockstep.js"),{PROGRAMS}=require("./web/programs.js");
    const p=PROGRAMS.find(x=>x.id===process.argv[1]); const src=p?p.src:fs.readFileSync(process.argv[1],"utf8");
    fs.writeFileSync(process.argv[2], run(makeImage(S.assemble(src).bytes)).out);' "$prog" "$d/ref.out"
  verilator --cc --exe --build -O2 -j 4 -Wall -Wno-SYNCASYNCNET -Ihw/rtl -Wno-DECLFILENAME -Wno-UNUSEDSIGNAL -GCLK_HZ=8 -GBAUD=1 \
    -GINIT="\"$d/prog.hex32\"" --Mdir "$d/obj" --top-module si32_fpga_soc \
    hw/rtl/si32_cells.v hw/rtl/si32_core.v hw/fpga/si32_fpga_soc.v hw/sim/tb_fpga.cpp -o tb_fpga > "$d/verilate.log" 2>&1
  "$d/obj/tb_fpga" > "$d/uart.out" 2> "$d/tb.log"
  if cmp -s "$d/uart.out" "$d/ref.out"; then echo "PASS $n $(cat "$d/tb.log")" | tee -a "$LOG"; else echo "FAIL $n" | tee -a "$LOG"; exit 1; fi
done
