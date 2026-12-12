#!/usr/bin/env bash
# Lockstep: Verilator simulation of the exported gate netlist vs the JS reference
# model on the 4 demos and 60 random programs. Per instruction: pc + x1..x31.
# At halt: all 128 KiB of RAM and the console output.
set -euo pipefail
cd "$(dirname "$0")/.."
SIM=build/obj_sim/si32_sim; OUT=build/cases; LOG=results/verilator-lockstep.log
mkdir -p "$OUT" results; : > "$LOG"
cases="demo:hello demo:primes demo:fact demo:mandel asm:tests/progs/traps.s asm:tests/progs/csr-stress.s"
for s in $(seq 1 60); do cases="$cases random:$s"; done
pass=0; fail=0; steps=0
for c in $cases; do
  name=$(node tools/mkcase.js "$c" "$OUT" | node -e 'let s="";process.stdin.on("data",d=>s+=d).on("end",()=>console.log(JSON.parse(s).name))')
  b="$OUT/$name"
  if res=$("$SIM" "$b.trace" "$b.vmem" 5000000 +MEM="$b.hex" 2>&1 >"$b.vout") && cmp -s "$b.vmem" "$b.mem" && cmp -s "$b.vout" "$b.out"; then
    pass=$((pass+1)); st="PASS"
  else
    fail=$((fail+1)); st="FAIL"
  fi
  n=$(echo "$res" | sed -n 's/.*steps=\([0-9]*\) .*/\1/p' | tail -1); steps=$((steps+${n:-0}))
  echo "$st $name $res" | tee -a "$LOG"
done
echo "SUMMARY pass=$pass fail=$fail instructions=$steps" | tee -a "$LOG"
[ "$fail" -eq 0 ]
