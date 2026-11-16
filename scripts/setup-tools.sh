#!/usr/bin/env bash
# Download the pinned toolchain into $TOOLS (default ./tools-cache) and verify
# every archive against TOOLCHAIN. Prints the PATH additions to stdout.
#   eval "$(scripts/setup-tools.sh)"
set -euo pipefail
cd "$(dirname "$0")/.."
source TOOLCHAIN
T=${TOOLS:-$PWD/tools-cache}; mkdir -p "$T"
fetch() { # url file sha256
  if [ ! -f "$T/$2" ] || ! echo "$3  $T/$2" | sha256sum -c --quiet - >&2; then
    curl -fsSL --retry 3 -o "$T/$2" "$1" >&2
    echo "$3  $T/$2" | sha256sum -c - >&2
  fi
}
want=${1:-all}
if [ "$want" = all ] || [ "$want" = cad ]; then
  if [ ! -x "$T/oss-cad-suite/bin/yosys" ]; then
    fetch "https://github.com/YosysHQ/oss-cad-suite-build/releases/download/$OSS_CAD_SUITE_TAG/$OSS_CAD_SUITE_FILE" "$OSS_CAD_SUITE_FILE" "$OSS_CAD_SUITE_SHA256"
    tar -xzf "$T/$OSS_CAD_SUITE_FILE" -C "$T" >&2 && rm -f "$T/$OSS_CAD_SUITE_FILE"
  fi
  echo "export PATH=\"$T/oss-cad-suite/bin:\$PATH\""
fi
if [ "$want" = all ] || [ "$want" = riscv ]; then
  if [ ! -x "$T/xpack-riscv-none-elf-gcc-15.2.0-1/bin/riscv-none-elf-gcc" ]; then
    fetch "https://github.com/xpack-dev-tools/riscv-none-elf-gcc-xpack/releases/download/$XPACK_RISCV_GCC_TAG/$XPACK_RISCV_GCC_FILE" "$XPACK_RISCV_GCC_FILE" "$XPACK_RISCV_GCC_SHA256"
    tar -xzf "$T/$XPACK_RISCV_GCC_FILE" -C "$T" >&2
  fi
  if [ ! -d "$T/riscv-tests/.git" ]; then
    git clone -q https://github.com/riscv-software-src/riscv-tests "$T/riscv-tests" >&2
  fi
  git -C "$T/riscv-tests" checkout -q "$RISCV_TESTS_COMMIT" >&2
  echo "export PATH=\"$T/xpack-riscv-none-elf-gcc-15.2.0-1/bin:\$PATH\""
  echo "export RISCV_TESTS=\"$T/riscv-tests\""
fi
if [ "$want" = all ] || [ "$want" = sky130 ]; then
  mkdir -p build/sky130
  L=build/sky130/sky130_fd_sc_hd__tt_025C_1v80.lib
  if [ ! -f "$L" ] || ! echo "$SKY130_HD_LIB_SHA256  $L" | sha256sum -c --quiet - >&2; then
    curl -fsSL --retry 3 -o "$L" "https://raw.githubusercontent.com/The-OpenROAD-Project/OpenROAD-flow-scripts/$ORFS_COMMIT/flow/platforms/sky130hd/lib/sky130_fd_sc_hd__tt_025C_1v80.lib" >&2
    echo "$SKY130_HD_LIB_SHA256  $L" | sha256sum -c - >&2
  fi
fi
