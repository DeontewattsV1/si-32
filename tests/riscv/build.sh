#!/usr/bin/env bash
# Build riscv-tests rv32ui + rv32um for Si-32. Needs riscv-none-elf-gcc (xPack)
# and a riscv-tests checkout in $RISCV_TESTS.
set -euo pipefail
cd "$(dirname "$0")"
RT=${RISCV_TESTS:?set RISCV_TESTS to a riscv-tests checkout}
CC=${RV_CC:-riscv-none-elf-gcc}
OUT=../../build/riscv-tests; mkdir -p "$OUT"
for suite in rv32ui rv32um; do
  tests=$(sed -n "/^${suite}_sc_tests = /,/^\$/p" "$RT/isa/$suite/Makefrag" | tr -d '\\' | sed "s/${suite}_sc_tests =//")
  for t in $tests; do
    elf="$OUT/$suite-p-$t.elf"
    $CC -march=rv32im_zifencei -mabi=ilp32 -static -mcmodel=medany -fvisibility=hidden -nostdlib -nostartfiles \
      -Ienv -I"$RT/isa/macros/scalar" -Tenv/link.ld "$RT/isa/$suite/$t.S" -o "$elf"
    ${CC%gcc}objcopy -O binary "$elf" "${elf%.elf}.bin"
    ${CC%gcc}nm "$elf" | awk '/ si32_pass$/{print "pass",$1} / si32_fail$/{print "fail",$1}' > "${elf%.elf}.sym"
  done
done
ls "$OUT"/*.bin | wc -l
