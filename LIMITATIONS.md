# Limitations

Read this before citing any number from this repository.

## What Si-32 is not

- **Not fabricated silicon.** Nothing here has been taped out or measured on a die. The
  sky130 numbers are a Yosys/ABC standard-cell mapping of the core with the typical-corner
  liberty file: cell count and summed cell area only. There is no floorplan, placement,
  clock tree, routing, parasitic extraction, static timing, DRC, LVS or power analysis.
  Real die area would be larger (placement utilisation, power grid, I/O ring, memory macro).
- **Not run on a board.** A ULX3S (ECP5-85F) bitstream is built and nextpnr reports timing,
  but no one has loaded it onto hardware for this release. The FPGA wrapper is checked only
  in Verilator simulation (RTL, not post-synthesis netlist).
- **No side-channel or fault-injection hardening, and none is claimed.** There is no
  masking, no coded/redundant logic (AN/residue, Berger, SEC-DED, encoded FSM), no alarm
  path, no TRNG, no key storage. No TVLA, CPA or fault-injection campaign has been run.
  The essay that motivated EVIDENCE.md describes those layers; this repo does not build them.
- **RAM is not built from gates.** The core is gates plus 1,024 flip-flops (PC and x1-x31).
  Memory, the UART, the decimal PRINT port and the CYCLES counter are behavioural models
  (JavaScript `Bus`, Verilog `si32_soc_sim`, and FPGA block RAM in `si32_fpga_soc`).

## ISA and micro-architecture

- RV32I base integer instructions plus `mul` only. `mulh`, `mulhsu`, `mulhu`, `div`, `divu`,
  `rem`, `remu` are not implemented. The gate netlist does not trap on them: with
  funct7=1 and funct3!=0 it executes the ordinary ALU operation for that funct3 instead.
  The reference model throws, so the lockstep check stops rather than silently agreeing.
- No CSRs, no privilege modes, no traps or interrupts. **Any SYSTEM-opcode instruction
  (`ecall`, `ebreak`, every `csr*`) halts the clock.** Illegal or unknown opcodes execute
  as no-ops (no register or memory write, PC+4).
- Misaligned loads and stores are not supported: the low address bits select byte lanes
  within the aligned word, and anything that would cross a word boundary is wrong. The
  official `rv32ui-p-ma_data` test therefore fails (at test 3), on all three models.
- `fence` and `fence.i` are no-ops (there are no caches; self-modifying code works, and
  `rv32ui-p-fence_i` passes).
- Single-cycle: one instruction per clock with combinational instruction and data reads.
  The FPGA wrapper needs 5 clocks per instruction because block RAM reads are registered.
- 79 of the 18,237 NAND gates drive nothing (mostly the unused carry-outs of the
  multiplier's adder rows). They are counted, because `buildCPU()` creates them, but
  synthesis removes them. 18,158 gates are live.

## Verification gaps

- **Common-mode risk in the oracle.** The reference model (`RefCPU`) and the gate netlist
  (`buildCPU`) are in the same file by the same author. Lockstep agreement shows they agree,
  not that both are right. The official riscv-tests are the independent oracle, and they
  cover only what they cover.
- The random programs come from this repo's own generator (`tools/randprog.js`), not the
  one used for the original "60 programs, 28,492 instructions" claim, which was not in the
  source files. Same count of programs, different programs and instruction total.
- Stimulus strength is measured, not assumed: 300 single stuck-input faults injected into
  the gate netlist, 267 detected (89%) by 8 programs. Some undetected faults may be
  logically redundant, but this was not proven per fault.
- Formal equivalence (ABC `dsec`) covers the exported netlist against (a) its sky130 mapping
  and (b) a core-only `synth_ecp5` run. It does **not** cover the flattened netlist inside the
  bitstream (core + wrapper + block RAM), and nothing covers netlist-to-bitstream
  (no vendor equivalence, no readback). The ECP5 check relies on Yosys' own cell simulation
  models. The sky130 check relies on Yosys' import of the liberty `function` attributes.
- The sky130 equivalence assumes flip-flops start at 0 (the netlist's own `rst` input zeroes
  them; real sky130 `dfxtp` cells power up unknown).
- The web page's live lockstep compares the PC every cycle, all registers every 64 cycles,
  and registers, all of RAM and the console at halt. The CLI and Verilator checks compare
  PC and all registers on every instruction.
- Reproducibility was checked by two clean builds on one machine and against the hash from
  a GitHub Actions runner (see EVIDENCE.md). It depends on the exact pinned toolchain;
  any other Yosys or nextpnr build may produce a different bitstream.
- Fmax is nextpnr's estimate for one speed grade (the default, -6) and the default ECP5-85F
  device; it treats every flip-flop path as single-cycle even though the core's flip-flops
  are only enabled every fifth clock, so it is conservative for this wrapper.
