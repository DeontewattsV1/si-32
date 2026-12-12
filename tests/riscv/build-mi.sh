#!/usr/bin/env bash
# Build the official rv32mi (machine-mode) riscv-tests for Si-32 with the official
# env/p/riscv_test.h, changed in one place only: write_tohost (reached through the
# env's trap vector on the final ecall) clears mtvec and executes ebreak at the
# symbol si32_tohost, which halts Si-32. The runner reads TESTNUM (gp): 1 = pass.
set -euo pipefail
cd "$(dirname "$0")"
RT=${RISCV_TESTS:?set RISCV_TESTS to a riscv-tests checkout}
[ -f "$RT/env/p/riscv_test.h" ] || git -C "$RT" submodule update --init env
CC=${RV_CC:-riscv-none-elf-gcc}
OUT=../../build/riscv-tests; E=../../build/riscv-mi-env; mkdir -p "$OUT" "$E/p"
cp "$RT/env/encoding.h" "$E/encoding.h"
python3 - "$RT/env/p/riscv_test.h" "$E/p/riscv_test.h" <<'PY'
import sys, re
s = open(sys.argv[1]).read()
pat = re.compile(r"(  write_tohost:\s*\\\n)(\s*sw TESTNUM, tohost, t5;\s*\\\n\s*sw zero, tohost \+ 4, t5;\s*\\\n\s*j write_tohost;\s*\\\n)")
assert pat.search(s), "write_tohost block not found"
s = pat.sub(lambda m: m.group(1) + "        csrw mtvec, x0; \\\n        .globl si32_tohost; \\\n  si32_tohost: \\\n        ebreak; \\\n", s)
open(sys.argv[2], "w").write(s)
PY
tests=$(sed -n "/^rv32mi_sc_tests = /,/^$/p" "$RT/isa/rv32mi/Makefrag" | tr -d '\\' | sed "s/rv32mi_sc_tests =//")
for t in $tests; do
  elf="$OUT/rv32mi-p-$t.elf"
  if ! $CC -march=rv32im_zicsr_zifencei -mabi=ilp32 -static -mcmodel=medany -fvisibility=hidden -nostdlib -nostartfiles \
      -I"$E/p" -I"$RT/isa/macros/scalar" -Tenv/link.ld "$RT/isa/rv32mi/$t.S" -o "$elf" 2> "$OUT/rv32mi-p-$t.buildlog"; then
    echo "build failed: $t"; continue
  fi
  ${CC%gcc}objcopy -O binary "$elf" "${elf%.elf}.bin"
  ${CC%gcc}nm "$elf" | awk '/ si32_tohost$/{print "tohost",$1}' > "${elf%.elf}.sym"
done
ls "$OUT"/rv32mi-*.bin | wc -l
