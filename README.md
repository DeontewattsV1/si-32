# Si-32

A 32-bit RISC-V processor (RV32I + `mul`) built from one primitive, the NAND gate, and
simulated gate by gate in the browser. This repo turns the page into a checkable
chip-design project: a headless CLI, a structural Verilog export of the exact netlist,
Verilator co-simulation against the software reference, the official riscv-tests, an
ECP5 (ULX3S) bitstream, a sky130 standard-cell mapping, formal equivalence between
them, and a reproducible build.

- **Live page:** https://deontewattsv1.github.io/si-32/
- **Digital Silicone** (separate PDMS polymer page): https://deontewattsv1.github.io/si-32/silicone/
- **What is proven and what is not:** [EVIDENCE.md](EVIDENCE.md), [LIMITATIONS.md](LIMITATIONS.md)

This is an FPGA and standard-cell proxy, not fabricated silicon. No side-channel or
fault-injection hardening is claimed. RAM is not built from gates.

## Measured

| | |
|---|---|
| NAND gates / flip-flops | 18,237 / 1,024 (79 gates drive nothing) |
| Lockstep, JS gates vs reference | 4 demos (382,402 instructions) + 60 random programs (73,208), all pass |
| Lockstep, Verilator netlist vs reference | 64/64 programs, 455,610 instructions |
| riscv-tests | rv32ui 41/42 (`ma_data` fails: no misaligned access), rv32um `mul` pass |
| ECP5-85F | 8,897 LUT slices (10.6%), 1,386 FF, 64 DP16KD; Fmax 17.36 MHz, run at 12.5 MHz |
| sky130_fd_sc_hd | 8,231 cells, 73,273 µm² cell area (no place and route) |
| Equivalence | exported netlist ≡ sky130 netlist ≡ ECP5 netlist (ABC `dsec`) |
| Reproducible bitstream | two clean builds identical |
| Node speed | ~36,000 instructions/s (gate netlist only, Node 24) |

## Layout

```
web/                 the page: index.html, si32-core.js (Circuit, buildCPU, GateCPU, Bus, RefCPU,
                     assembler), programs.js, ui.js; web/silicone/ the Digital Silicone page
tools/si32.js        headless CLI: stats | demos | random [N] [seed] | bench | all
tools/lockstep.js    gate-vs-reference lockstep harness
tools/randprog.js    seeded random program generator
tools/mutants.js     fault injection to measure stimulus strength
tools/export-verilog.js  NAND netlist -> hw/rtl/si32_core.v
hw/rtl/              si32_cells.v (si32_nand2, si32_dff), si32_core.v (generated), si32_soc_sim.v
hw/sim/              Verilator testbenches
hw/fpga/             ULX3S wrapper, PLL, pin constraints, build.sh, expected bitstream hash
hw/synth/            Yosys scripts: ECP5, sky130, equivalence
tests/               Verilator lockstep, riscv-tests env + runner, FPGA sim, Playwright page test
TOOLCHAIN            pinned tool versions and sha256s; scripts/setup-tools.sh fetches them
```

## Run it

```sh
node tools/si32.js all             # counts, demos, 60 random programs, speed (Node 24, no deps)
eval "$(scripts/setup-tools.sh)"   # pinned OSS CAD Suite, RISC-V GCC, riscv-tests, sky130 lib
make lint lockstep riscv-tests fpga-sim
make fpga repro sky130 equiv
npm ci && npx playwright install chromium && node tests/web/pages.test.js
```

Open `web/index.html` directly or serve `web/` with any static server.

## ULX3S

`build/fpga/si32_ulx3s.bit` (also on the release) runs the Hello + Fibonacci demo from
block RAM and prints on the FTDI serial port at 115200 8N1. LED 0 = halted, LED 1 =
running, LEDs 2-7 = PC bits. Button F1 resets. Not yet tested on a physical board.
