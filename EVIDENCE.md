# Evidence

Every claim below is labelled with what kind of evidence it is, following the framework
this project was started from:

- **identity**: these exact bytes were present (a digest, a reproducible build). Says
  nothing about what the bytes do.
- **behavior**: what the artifact does (co-simulation, conformance tests, formal
  equivalence). Says nothing about which bytes you are holding unless tied to identity.
- **neither**: a structural or physical estimate (counts, area, timing, speed). Useful,
  but not evidence of identity or behaviour.

A line that does not declare its kind should be rejected. Each claim lists the command
that reproduces it. All numbers are measured outputs of those commands; none are copied
from the original write-up. Where the original claim differs, both are shown.

**Scope, stated up front:** this is an FPGA and standard-cell *proxy*, not fabricated
silicon. No side-channel or fault-injection hardening is claimed or tested. RAM is not
built from gates. See [LIMITATIONS.md](LIMITATIONS.md).

## The chain

```
web/si32-core.js ──buildCPU()──> NAND netlist (in memory)
   │  RefCPU (same file)            │ tools/export-verilog.js
   │                                v
   │                        hw/rtl/si32_core.v  (18,237 si32_nand2 + 1,024 si32_dff)
   │                                │ Yosys synth_ecp5 ──> nextpnr-ecp5 ──> ecppack ──> si32_ulx3s.bit
   │                                │ Yosys + ABC ──> sky130_fd_sc_hd netlist
   └── lockstep (JS, Verilator) ────┘ ABC dsec: exported == sky130 mapped; exported == ECP5 mapped (core only)
```

Open links in the chain: the flattened bitstream netlist (core + wrapper + block RAM) is not
formally checked against the exported netlist, and nothing checks netlist to bitstream.
The reference model is not independent of the netlist author, so the official riscv-tests
are the independent oracle.

## Claims

| # | Claim | Kind | Mechanism | Result | Reproduce |
|---|---|---|---|---|---|
| 1 | The gate generator and reference model are the file with sha256 `f6efbd65…cb5d` | identity | sha256 of `web/si32-core.js` | recorded in `SHA256SUMS` of the release | `sha256sum web/si32-core.js` |
| 2 | `hw/rtl/si32_core.v` is exactly what `buildCPU()` produces | identity | regenerate and byte-compare; header carries the source sha256 | identical (CI `check-export`) | `make check-export` |
| 3 | The bitstream is a function of source + pinned toolchain + seed | identity | two clean builds, compare sha256 of `.bit`, synthesized JSON and nextpnr config | identical: `.bit` sha256 `b8152753…28cb` on both local builds | `make repro` |
| 4 | Same bitstream on a different machine | identity | GitHub Actions runner build compared with `hw/fpga/bitstream.sha256` | see "Cross-machine" below | CI job `synth` |
| 5 | 18,237 NAND gates, 1,024 flip-flops | neither | count `c.A`, `c.dffQ` after `buildCPU()` | 18,237 and 1,024, matching the original claim. 79 gates drive nothing; 18,158 are live | `node tools/si32.js stats` |
| 6 | ≈ 97,500 transistors | neither | arithmetic: 4 per NAND2 + 6 NANDs per flip-flop | 97,524. An estimate, not a layout count | same |
| 7 | 4 demos run identically on gates and reference | behavior | per instruction: PC + x1..x31; at halt: all 128 KiB RAM + console | hello 495, primes 13,036, fact 401, mandel 368,470 instructions: all PASS | `node tools/si32.js demos` |
| 8 | 60 random programs agree | behavior | same lockstep, programs from `tools/randprog.js` seeds 1-60 | 60/60 PASS, 73,208 instructions (original claim: 60 programs, 28,492 instructions, from a generator not in the sources) | `node tools/si32.js random 60 1` |
| 9 | The lockstep stimulus would notice a wrong gate | behavior (of the test, not the chip) | 300 single stuck-input faults injected into the netlist | 267 detected (89.0%) | `node tools/mutants.js 300 7` |
| 10 | The exported Verilog behaves like the reference | behavior | Verilator build of `si32_soc_sim` (netlist + behavioural RAM/UART); per instruction pc + x1..x31 hash vs JS trace; at halt RAM + console | 64/64 PASS (4 demos + 60 random), 455,610 instructions | `make lockstep` |
| 11 | Official RISC-V conformance, rv32ui | behavior | riscv-tests @3df703c with a minimal Si-32 env, on reference, JS gates and Verilator netlist | 41/42 PASS on all three. `ma_data` FAILS (misaligned access unsupported) | `make riscv-tests` |
| 12 | Official RISC-V conformance, rv32um `mul` | behavior | same | `mul` PASS on all three. `mulh/mulhsu/mulhu/div/divu/rem/remu`: unsupported, not run on the netlist | same |
| 13 | Verilog lint | behavior (weak) | Verilator `-Wall` | clean except `UNUSEDSIGNAL` on the dead gates (listed in `results/lint-unused.txt`) | `make lint` |
| 14 | Exported netlist ≡ sky130-mapped netlist | behavior | ABC `dsec` sequential equivalence (k-induction) on a miter; negative control (one mutated gate) reports NOT EQUIVALENT | "Networks are equivalent" | `make equiv` |
| 15 | Exported netlist ≡ ECP5-mapped netlist (core only) | behavior | same, against `synth_ecp5 -top si32_core`, using Yosys ECP5 sim models | "Networks are equivalent" | `make equiv` |
| 16 | FPGA wrapper (5-phase, block RAM, serial TX) runs programs correctly | behavior | Verilator RTL sim, serial line decoded bit by bit, compared with the reference console | hello + print-edge-case program: identical output | `make fpga-sim` |
| 17 | Fits and closes timing on ECP5-85F (ULX3S) | neither | nextpnr-ecp5 `--85k --package CABGA381 --seed 1 --threads 1` | 8,897 / 83,640 LUT4-slices (TRELLIS_COMB, 10.6%), 1,386 / 83,640 FF (1.7%), 64 / 208 DP16KD, 1 PLL. Fmax 17.36 MHz vs 12.5 MHz constraint: PASS | `make fpga` |
| 18 | sky130 cell area | neither | Yosys `synth` + `dfflibmap` + `abc` to `sky130_fd_sc_hd__tt_025C_1v80` | 8,231 cells, 73,272.8 µm² summed cell area (27.95% sequential). No placement or routing | `make sky130` |
| 19 | ~20,000 instructions/s in a desktop browser | neither | timing | Node 24 (box CPU), gate netlist only: 36,281 instr/s, 662 M gate evaluations/s. Headless Chromium on the same box, gates + reference in lockstep: Mandelbrot (368,470 instr) in 12.4 s ≈ 29,600 instr/s | `node tools/si32.js bench`, `node tests/web/pages.test.js` |
| 20 | The page loads and its demos pass their live lockstep | behavior | Playwright, headless Chromium, local server and the deployed Pages URL | all 4 demos halt with expected output; pill reports registers, RAM and console match at halt; custom program `6*7` prints 42 | `node tests/web/pages.test.js [url]` |

## Cross-machine

Filled in from the CI run that built the release; see the release notes.

## What would be needed for stronger claims

- Formal equivalence of the flattened bitstream netlist (with block-RAM models) and a
  bitstream readback or vendor-equivalence step: closes netlist→bitstream.
- An independent reference model (Spike, Sail) in the lockstep: removes the common-mode risk.
- Board runs with the serial log captured, and the bitstream digest bound into that log.
- Everything in the original essay about coded logic, alarms, TVLA and CPA: not started.

## Hardening pass 4, 2026-12-11 (local, CPU-only; current)

Adds pmpaddr0 + hard-wired-OFF PMP config, zero-trigger debug CSRs (rv32mi 16/16), a CSR/counter/
M-unit stress program (tests/progs/csr-stress.s) for lockstep and mutants, SymbiYosys proofs
(make formal), and the LibreLane physical flow in GitHub Actions. All numbers re-measured.

| Check | Result | Artifact |
|---|---|---|
| Gate netlist | 21,874 NAND2, 0 dead (466 pruned), 1,449 DFF; ~122,272 transistors (estimate) | results/node-all.json |
| `node tools/si32.js all` | 4/4 demos, 60/60 random (73,066 instr) PASS; mandel 4,012 instr/s (CPU shared with other jobs) | results/node-all.json |
| `make lint` | clean; 0 UNUSEDSIGNAL | results/lint-unused.txt |
| `make traps-test` | PASS | results/traps-test.txt |
| `make riscv-tests` | rv32ui 42/42, rv32um 8/8, rv32mi **16/16** = **66/66** on RefCPU, JS gates and Verilator | results/riscv-tests.txt |
| `make lockstep` | 66/66 programs (4 demos, traps.s, csr-stress.s, 60 random), 460,211 instructions | results/verilator-lockstep.log |
| `make oracle` (Unicorn) | 114/114 (CSR/trap programs skipped) | results/oracle-unicorn.txt |
| `make formal` core | PASS by k-induction (depth 3, yices): reset clears all 1,449 FFs and pc; pc[1:0]==0 always; never we && re | results/formal-core.log |
| `make formal` DMR | no-false-alarm (alarm stays 0 with identical inputs): PASS by k-induction (depth 3, ~11.6 min). Single-upset detection within 2 clocks: BMC from reset to depth 4 PASS; k-induction FAILED on an unreachable start state, so this one is bounded only | results/formal-dmr-*.log |
| `make dmr-test` | 300/300 single-FF upsets detected, latency 2 clocks | results/dmr-test.txt |
| `tools/mutants.js 300 7` | 241/300 stuck-input faults detected (80.33%), 10 programs incl. csr-stress.s; was 210/300 (70.0%) | results/mutants.json |
| `make fpga-sim` | hello + print PASS | results/fpga-sim.log |
| `make fpga-post-synth-sim` | PASS (80 CCU2C, 64 DP16KD, 7,260 LUT4, 1,803 TRELLIS_FF), 3,643 clocks | results/fpga-post-synth-sim.log |
| `make fpga` | routed Fmax 30.26 MHz, PASS at 12.5 MHz; TRELLIS_COMB 7,922/83,640 (9%), TRELLIS_FF 1,811, DP16KD 64/208 | results/nextpnr-report.json |
| `make repro` | identical; si32_ulx3s.bit sha256 eb1601dcb745430b64981a3ec9afce10ffbaa3d6c9dffde86689354e0cd05cb8 | results/repro-local.txt |
| `make sky130` | 11,541 cells, 94,083.98 um^2 (38.54% sequential), 1,449 dfrtp_1 | results/sky130-area.txt |
| `make sta` | worst path 28.712 ns (instr[21] -> FF), slack +21.198 ns at 50 ns | results/sta-sky130.txt |
| `make equiv` sky130 | Networks are equivalent (319.09 s) | results/equiv-sky130.txt |
| `make equiv` ECP5 core | Networks are equivalent (477.57 s) | results/equiv-ecp5.txt |
| LibreLane (GitHub Actions) | GitHub Actions run 48930171770 (LibreLane 3.0.17) got through synthesis, floorplan, placement and CTS, then failed global routing (GRT-0116 congestion). Retried with a pin-light top and 30% utilization (run 48932439640). No die area, DRC, LVS or GDSII result yet | results/openlane-metrics.txt |
| Tools checked but not used | spike: not installed; NVIDIA DREAMPlace: needs a source build (PyTorch/CMake, CUDA optional), pip name is an empty 0.0.0 placeholder; NVDLA is accelerator RTL, not a verification tool; no GPU on this box | - |

## Hardening pass 3, 2026-12-11 (superseded by pass 4)

Adds 64-bit mcycle/minstret (+ read-only cycle/instret aliases), mie/mip, read-only ID CSRs, the
official rv32mi suite, and a passing ECP5 post-synthesis simulation. Every hardware number was
re-measured on the new core.

| Check | Result | Artifact |
|---|---|---|
| Gate netlist | 21,649 NAND2, 0 dead (431 pruned), 1,417 DFF; ~120,604 transistors (estimate) | results/node-all.json |
| `node tools/si32.js all` | 4/4 demos PASS, 60/60 random programs PASS (73,066 instr); mandel bench 4,121 instr/s (measured while other jobs loaded the CPU) | results/node-all.json |
| `make lint` | clean; 0 UNUSEDSIGNAL | results/lint-unused.txt |
| `make traps-test` | lockstep PASS, console = hand-derived expected output | results/traps-test.txt |
| `make riscv-tests` | rv32ui 42/42 + rv32um 8/8 = **50/50** on RefCPU, JS gates, Verilator; rv32mi **14/16** on all three (FAIL: breakpoint, pmpaddr) | results/riscv-tests.txt |
| `make lockstep` | 65/65 PASS, 455,616 instructions | results/verilator-lockstep.log |
| `make oracle` (Unicorn) | **114/114** (rv32mi and asm-* CSR/trap cases skipped) | results/oracle-unicorn.txt |
| `make dmr-test` | 300/300 single-FF upsets detected (100%), latency 2 clocks, 1,417 FFs | results/dmr-test.txt |
| `tools/mutants.js 300 7` | 210/300 stuck-input faults detected (70.0%; was 228/300 before the counter CSRs added gates the programs barely exercise) | results/mutants.json |
| `make fpga-sim` | hello (17,003 clocks) and print (3,643 clocks) PASS | results/fpga-sim.log |
| `make fpga-post-synth-sim` | **PASS**: synth_ecp5 netlist (80 CCU2C, 64 DP16KD, 7,234 LUT4, 1,771 TRELLIS_FF) + behavioural DP16KD (tools/mk_dp16kd_sim.py) in Verilator, print program, 3,643 clocks | results/fpga-post-synth-sim.log |
| `make fpga` | routed Fmax 31.52 MHz, PASS at 12.50 MHz; TRELLIS_COMB 7,710/83,640 (9%), TRELLIS_FF 1,779, DP16KD 64/208 | results/nextpnr-report.json |
| `make repro` | two clean builds identical; si32_ulx3s.bit sha256 0a6fc9200ed09b9b19cb2219da73e2271007d0f059f3de22acd31cc181ca9ba4 | results/repro-local.txt, hw/fpga/bitstream.sha256 |
| `make sky130` | 11,381 cells, 92,454.92 um^2 summed cell area (38.33% sequential), 1,416 dfrtp_1 | results/sky130-area.txt |
| `make sta` | worst path 30.106 ns (instr[21] -> FF), slack +19.800 ns at 50 ns | results/sta-sky130.txt |
| `make equiv` sky130 | ABC dsec: Networks are equivalent (325.26 s) | results/equiv-sky130.txt |
| `make equiv` ECP5 core | ABC dsec: Networks are equivalent (371.48 s) | results/equiv-ecp5.txt |
| Physical design | not run locally; hw/openlane/config.json + .github/workflows/openlane.yml (manual dispatch) are CI-ready | - |

## Hardening pass 2, 2026-12-11 (superseded by pass 3)

Core: RV32IM + minimal M-mode Zicsr/traps, two-access misaligned load/store, sequential
34-clock RV32M unit, asynchronous-reset flip-flops. All numbers measured on this box with the
pinned toolchain (TOOLCHAIN) plus Debian `opensta` and `unicorn` 2.1.4 (pip, tools-cache/pyenv).

| Check | Result | Artifact |
|---|---|---|
| Gate netlist | 19,744 NAND2, 0 dead (288 pruned by Circuit.compact()), 1,286 DFF | results/node-all.json |
| `node tools/si32.js all` | 4/4 demos PASS, 60/60 random RV32IM programs PASS (73,066 instr); mandel bench 4,387 instr/s (M ops take 34 clocks) | results/node-all.json |
| `make lint` | clean; 0 UNUSEDSIGNAL on si32_core with -Wall | results/lint-unused.txt |
| `make traps-test` | CSR/ecall/ebreak/illegal/mret/misaligned/div program: 148 instr, 217 clocks, lockstep PASS, console = hand-derived expected output | results/traps-test.txt |
| `make riscv-tests` | **50/50** on RefCPU, JS gates and Verilator (incl. rv32ui-p-ma_data and all 8 rv32um) | results/riscv-tests.txt |
| `make lockstep` | 65/65 PASS (4 demos, traps.s, 60 random), 455,616 instructions | results/verilator-lockstep.log |
| `make oracle` (Unicorn = QEMU RISC-V TCG) | **114/114** cases agree per instruction + final RAM (469,776 instr) | results/oracle-unicorn.txt |
| `make dmr-test` | fault-free run: halted, alarm 0; 300 single-FF upsets in core B: 300 detected (100%), latency 2 clocks | results/dmr-test.txt |
| `tools/mutants.js 300 7` | 228/300 stuck-input faults detected (76.0%), 9 programs incl. traps.s | results/mutants.json |
| `make fpga-sim` (RTL wrapper) | hello and print PASS | results/fpga-sim.log |
| `make fpga-post-synth-sim` | **FAIL**: post-synth ECP5 netlist halts after 5 clocks in Verilator (bad instruction word from simulated DP16KD); iverilog run gave no output in 6 min 40 s | results/fpga-post-synth-sim.log |
| `make fpga` (ULX3S, 12.5 MHz PLL clock restored, 115200 baud) | routed Fmax 31.56 MHz, PASS at 12.50 MHz; TRELLIS_COMB 7,948/83,640 (9%), DP16KD 64/208 (30%) | build/fpga/nextpnr.log |
| `make repro` | two clean builds identical; si32_ulx3s.bit sha256 3975ba9a2b91861f183644a5c7d946e3af1db96ce5869228e8a7c0c87f8f299f (hw/fpga/bitstream.sha256) | build/repro-*.sha |
| `make sky130` | 9,423 cells, 87,024.71 um^2 summed cell area (36.98% sequential); 1,286 x sky130_fd_sc_hd__dfrtp_1 (resettable), 0 dfxtp | build/sky130/sky130-area.txt |
| `make sta` (OpenSTA, pre-layout, tt, no parasitics, rst false path) | worst path 31.055 ns (instr[20] -> FF); slack +18.822 ns at 50 ns; was 211.409 ns with the combinational divider | results/sta-sky130.txt |
| `make equiv` sky130 | ABC dsec: Networks are equivalent (381.6 s) | results/equiv-sky130.txt |
| `make equiv` ECP5 core | ABC dsec: Networks are equivalent (401.75 s) | results/equiv-ecp5.txt |

Earlier pass (RV32IM with combinational divider): its ECP5 dsec never finished; superseded by this run.
Not verifiable without hardware or unavailable tools: tapeout, ULX3S board run, physical
side-channel/fault-injection measurements, placement/routing/DRC/LVS (OpenROAD/Magic).
