#!/usr/bin/env python3
"""Independent-oracle lockstep: replay each build/cases/<name> program in the
Unicorn engine (QEMU's RISC-V TCG CPU, RV32IM, code not written in this repo) and
compare pc + x1..x31 (FNV hash, as in the .trace files from the JS reference)
after every instruction, then the final RAM below the I/O page.
Usage: tools-cache/pyenv/bin/python tools/oracle_unicorn.py build/cases [names...]"""
import sys, os, struct, json
from unicorn import Uc, UC_ARCH_RISCV, UC_MODE_RISCV32, UcError
from unicorn.riscv_const import UC_RISCV_REG_PC, UC_RISCV_REG_X1
SIZE = 0x20000
def fnv(pc, x):
    h = 0x811c9dc5
    for w in [pc] + x:
        for k in range(4):
            h ^= (w >> (8 * k)) & 255; h = (h * 0x01000193) & 0xffffffff
    return h
def run(base):
    img = bytes(int(l, 16) for l in open(base + ".hex").read().split())
    tr = open(base + ".trace", "rb").read(); n = len(tr) // 8
    trace = struct.unpack("<%dI" % (2 * n), tr)
    uc = Uc(UC_ARCH_RISCV, UC_MODE_RISCV32)
    uc.mem_map(0, SIZE); uc.mem_write(0, img)
    regs = [UC_RISCV_REG_X1 + i for i in range(31)]
    pc = 0
    for k in range(n):
        uc.mem_write(0x1F008, struct.pack("<I", k))
        ins = struct.unpack("<I", uc.mem_read(pc, 4))[0]
        if ins & 0x7f != 0x73:                       # SYSTEM halts Si-32 (pc unchanged)
            try: uc.emu_start(pc, 0xffffffff, count=1)
            except UcError as e: return {"case": os.path.basename(base), "result": "UNICORN_ERROR %s at step %d pc %x" % (e, k, pc)}
            pc = uc.reg_read(UC_RISCV_REG_PC)
            uc.mem_write(0x1F000, bytes(12))           # I/O page is not RAM
        x = [uc.reg_read(r) & 0xffffffff for r in regs]
        if pc != trace[2 * k] or fnv(pc, x) != trace[2 * k + 1]:
            return {"case": os.path.basename(base), "result": "MISMATCH at step %d (unicorn pc %x, ref pc %x)" % (k + 1, pc, trace[2 * k])}
    ref = open(base + ".mem", "rb").read()
    if bytes(uc.mem_read(0, 0x1F000)) != ref[:0x1F000]:
        return {"case": os.path.basename(base), "result": "RAM MISMATCH"}
    return {"case": os.path.basename(base), "result": "PASS", "instructions": n}
d = sys.argv[1]
names = sys.argv[2:] or sorted(f[:-6] for f in os.listdir(d) if f.endswith(".trace") and not f.startswith(("asm-", "rv32mi-")))  # asm-* use CSRs/traps: covered by traps-test
rows = [run(os.path.join(d, nm)) for nm in names]
for r in rows: print(r["result"], r["case"], r.get("instructions", ""))
ok = sum(r["result"] == "PASS" for r in rows)
print("SUMMARY unicorn-oracle pass=%d of %d instructions=%d" % (ok, len(rows), sum(r.get("instructions", 0) for r in rows)))
sys.exit(0 if ok == len(rows) else 1)
