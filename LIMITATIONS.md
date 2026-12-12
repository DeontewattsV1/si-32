# Limitations

Read this before citing any number from this repository. Numbers are from the
2026-12-11 local run (EVIDENCE.md, "Hardening pass 4").

## What Si-32 is not

- **Not fabricated silicon.** Nothing has been taped out or measured on a die. The sky130
  numbers are a Yosys/ABC standard-cell mapping of the core (typical-corner liberty) plus a
  pre-layout OpenSTA run with no wire parasitics. There is no floorplan, placement, clock tree,
  routing, parasitic extraction, DRC, LVS, GDSII or power analysis has been run: no prebuilt
  OpenROAD/Magic was available locally and they were not compiled from source. A ready-to-run
  LibreLane (OpenLane 2) config (hw/openlane/config.json) and a manual GitHub Actions workflow
  (.github/workflows/openlane.yml) now run in GitHub Actions (free CPU runner). The first run
  (48930171770) placed the design and built the clock tree but failed global routing (GRT-0116
  congestion); a retry with a pin-light top (hw/openlane/si32_core_top.v) and 30% utilization is
  run 48932439640. There is no recorded die area, DRC, LVS or GDSII result yet. Real die area would be larger than the summed cell area.
- **Not run on a board.** The ULX3S (ECP5-85F) bitstream is built and routed (nextpnr timing
  passes at 12.5 MHz), but no one has loaded it onto hardware.
- **Post-synthesis FPGA simulation uses a home-made block-RAM model.** Yosys' ECP5 cells_sim.v
  has no DP16KD behaviour, so tools/mk_dp16kd_sim.py adds one (INITVAL layout, registered read).
  With it the synth_ecp5 netlist passes in Verilator; the model itself is not vendor-verified.
- **Fault detection, but no side-channel hardening.** `hw/rtl/si32_dmr.v` (two cores, comparator,
  sticky alarm) detects 300/300 injected single flip-flop upsets in simulation. There is still no
  masking, no coded logic (AN/residue, SEC-DED), no TRNG, no key storage, and no TVLA/CPA or
  physical fault-injection (laser/EM/glitch) campaign; those need a lab and hardware.
- **RAM is not built from gates.** Memory, UART, PRINT and CYCLES are behavioural models.

## ISA and micro-architecture

- RV32IM plus a minimal machine-mode Zicsr subset: mstatus (MIE, MPIE; MPP reads as 3), misa
  (0x40001100, writes ignored), mtvec (direct mode only), mepc, mcause, mtval, mscratch,
  mhartid/mvendorid/marchid/mimpid/mconfigptr (read-only, 0), 64-bit mcycle/minstret (+h halves,
  writable) and read-only cycle/instret/cycleh/instreth, mie (MSIE/MTIE/MEIE storage), mip (reads 0),
  pmpaddr0 (32-bit storage, G=0) with pmpcfg0-3 / pmpaddr1-15 reading 0 (every PMP entry hard-wired OFF,
  so nothing is enforced), and trigger CSRs tselect/tdata1-3 reading 0 (tdata1 type 0: no hardware
  breakpoints implemented); csrrw/csrrs/csrrc and the immediate forms; mret; ecall (cause 11),
  ebreak (cause 3), illegal instruction (cause 2, mtval = the instruction), and misaligned
  jump/branch target (cause 0, mtval = target). Accessing any other CSR is illegal.
- **Halt convention:** a trap taken while mtvec = 0 stops the clock with the PC on the
  trapping instruction (no CSR update). This keeps the demos and riscv-tests halting on ebreak.
- **No interrupts are ever taken:** mie is stored but there is no timer, software or external
  interrupt source (mip is 0). No U/S modes, no PMP enforcement, no hardware breakpoints. wfi is a no-op.
  rv32mi passes 16/16: breakpoint.S accepts "no trigger implemented", pmpaddr.S accepts G=0 storage.
- Misaligned loads/stores are done in hardware: an access crossing a word boundary takes two
  bus accesses (one extra stall clock). `rv32ui-p-ma_data` passes.
- RV32M runs in a shared sequential unit (shift-add multiply, restoring divide): every M
  instruction takes 34 clocks. All other instructions take one clock. CYCLES (0x1F008) counts
  retired instructions, not clocks. mcycle counts every core clock (including stall clocks),
  minstret counts retired instructions; a CSR write wins over that clock's increment.
- `fence`/`fence.i` are no-ops (no caches).
- The FPGA wrapper needs 5 clocks per core clock because block RAM reads are registered.

## Verification gaps

- **Oracle:** RefCPU and buildCPU share a file and author. Independent checks: the official
  riscv-tests (50/50) and Unicorn (QEMU RISC-V CPU) per-instruction replay of 114/114 cases.
  The CSR/trap program (tests/progs/traps.s) is checked against hand-derived expected output,
  not against Unicorn; the official rv32mi suite (16/16) runs on all three models but not in
  Unicorn (the oracle skips CSR/trap programs).
- **Stimulus strength:** 300 single stuck-input faults, 241 detected (80.3%) by 10 programs (incl. tests/progs/csr-stress.s).
  Undetected faults were not proven redundant.
- **Formal properties (SymbiYosys):** k-induction proofs on the netlist cover only the listed
  properties (reset clears state, PC alignment, no simultaneous read/write, DMR no-false-alarm and
  single-upset detection). They are not an ISA-level proof (no riscv-formal / Sail model).
- **Formal equivalence:** ABC dsec of the exported netlist vs its sky130 mapping (with dfrtp
  reset flops, after Yosys async2sync on both sides) is proven, and so is the exported netlist vs a core-only
  synth_ecp5 run (Yosys ECP5 cell models). Nothing covers the flattened bitstream netlist
  (core+wrapper+RAM) or netlist-to-bitstream.
- **DMR test scope:** faults are single flip-flop upsets in core B, injected through a test-only
  netlist variant (si32_core_inj). Gate-level faults inside the DMR and faults in the
  comparator itself were not injected.
- **Reproducibility** is two clean builds on one machine with the pinned toolchain; the new
  hash is checked against hw/fpga/bitstream.sha256 by the CI synth job, but a passing CI run
  for this exact commit is not part of this evidence.
- **Timing:** nextpnr Fmax is for the default -6 speed grade; it treats core paths as single-cycle
  although core flip-flops are enabled every fifth clock. sky130 STA is pre-layout, typical corner,
  ideal clock, rst set as a false path.
