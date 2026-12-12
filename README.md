# Si-32

A 32-bit RISC-V processor (RV32IM + machine-mode Zicsr, traps and counters) built from one primitive, the NAND gate, and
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

## Measured (2026-12-11, local CPU-only run; details in EVIDENCE.md)

| | |
|---|---|
| NAND gates / flip-flops | 21,874 / 1,449 (466 dead gates pruned, 0 remaining) |
| Lockstep, JS gates vs reference | 4 demos + 60 random RV32IM programs (73,066 instr), all pass |
| Lockstep, Verilator netlist vs reference | 66/66 programs (4 demos, traps.s, csr-stress.s, 60 random), 460,211 instructions |
| riscv-tests | rv32ui 42/42, rv32um 8/8, rv32mi 16/16 (66/66) on reference, JS gates and Verilator |
| Unicorn (QEMU) oracle | 114/114 cases agree per instruction |
| Formal (SymbiYosys, k-induction) | core: reset clears all state, PC word-aligned, never read+write together; DMR: no false alarm with identical inputs (proved, k-induction); a single flip-flop upset in core B raises alarm within 2 clocks (bounded, BMC 4 clocks from reset) |
| DMR fault detection (simulation) | 300/300 single flip-flop upsets detected, 2-clock latency |
| Mutant detection | 241/300 (80.3%) with 10 programs (was 210/300); 85% target not reached |
| ECP5-85F | 7,922 TRELLIS_COMB (9%), 1,811 FF, 64 DP16KD; routed Fmax 30.26 MHz, run at 12.5 MHz |
| ECP5 post-synthesis sim | synth_ecp5 netlist + DP16KD model in Verilator: PASS (3,643 clocks) |
| sky130_fd_sc_hd (synthesis) | 11,541 cells, 94,083.98 µm² cell area, 1,449 dfrtp; pre-layout STA worst path 28.712 ns (slack +21.198 ns at 50 ns) |
| sky130 physical design (LibreLane in GitHub Actions) | GitHub Actions run 48930171770 (LibreLane 3.0.17) got through synthesis, floorplan, placement and CTS, then failed global routing (GRT-0116 congestion). Retried with a pin-light top and 30% utilization (run 48932439640). No die area, DRC, LVS or GDSII result yet |
| Equivalence | exported netlist ≡ sky130 netlist, ≡ ECP5 core netlist (ABC dsec) |
| Reproducible bitstream | two clean builds identical, sha256 eb1601dc…5cb8 |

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
make traps-test oracle dmr-test fpga-post-synth-sim
make fpga repro sky130 sta equiv formal
npm ci && npx playwright install chromium && node tests/web/pages.test.js
```

Open `web/index.html` directly or serve `web/` with any static server.

## ULX3S

`build/fpga/si32_ulx3s.bit` (also on the release) runs the Hello + Fibonacci demo from
block RAM and prints on the FTDI serial port at 115200 8N1. LED 0 = halted, LED 1 =
running, LEDs 2-7 = PC bits. Button F1 resets. Not yet tested on a physical board.
