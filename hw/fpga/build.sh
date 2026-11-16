#!/usr/bin/env bash
# Build the ULX3S (ECP5-85F) bitstream: Yosys synth_ecp5 -> nextpnr-ecp5 -> ecppack.
# Deterministic settings: fixed --seed, single-threaded nextpnr, pinned toolchain
# (see TOOLCHAIN). Usage: hw/fpga/build.sh [outdir]   (run from anywhere)
set -euo pipefail
cd "$(dirname "$0")/../.."
OUT=${1:-build/fpga}; SEED=${SI32_SEED:-1}
mkdir -p "$OUT" build/fpga
node tools/mkhex32.js hello build/fpga/hello.hex32
sed "s|build/fpga/si32_ulx3s.json|$OUT/si32_ulx3s.json|; s|build/fpga/yosys-ecp5-stat.txt|$OUT/yosys-ecp5-stat.txt|" hw/synth/ecp5.ys > "$OUT/ecp5.ys"
yosys -q -l "$OUT/yosys-ecp5.log" "$OUT/ecp5.ys" > /dev/null
nextpnr-ecp5 --85k --package CABGA381 --json "$OUT/si32_ulx3s.json" --lpf hw/fpga/ulx3s.lpf \
  --textcfg "$OUT/si32_ulx3s.config" --seed "$SEED" --threads 1 --report "$OUT/nextpnr-report.json" \
  -l "$OUT/nextpnr.log" 2> /dev/null
ecppack --compress "$OUT/si32_ulx3s.config" "$OUT/si32_ulx3s.bit"
sha256sum "$OUT/si32_ulx3s.bit" "$OUT/si32_ulx3s.json" "$OUT/si32_ulx3s.config" | sed "s|$OUT/||"
