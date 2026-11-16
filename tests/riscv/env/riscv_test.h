// Minimal riscv-tests environment for Si-32 (no CSRs, no traps, no privilege).
// Si-32 halts its clock on any SYSTEM-opcode instruction, so the pass and fail
// paths each end in an ebreak at a known symbol; the runner reads the halted PC.
#ifndef _ENV_SI32_H
#define _ENV_SI32_H

#define RVTEST_RV32U .macro init; .endm
#define RVTEST_RV64U RVTEST_RV32U
#define RVTEST_RV32M RVTEST_RV32U
#define RVTEST_RV64M RVTEST_RV32U
#define TESTNUM gp

#define RVTEST_CODE_BEGIN \
        .section .text.init; \
        .align 2; \
        .globl _start; \
_start: \
        init;

#define RVTEST_CODE_END unimp

#define RVTEST_PASS \
        fence; \
        li a0, 0; \
        .globl si32_pass; \
si32_pass: \
        ebreak;

#define RVTEST_FAIL \
        fence; \
        mv a0, TESTNUM; \
        .globl si32_fail; \
si32_fail: \
        ebreak;

#define EXTRA_DATA
#define RVTEST_DATA_BEGIN EXTRA_DATA .align 4; .global begin_signature; begin_signature:
#define RVTEST_DATA_END .align 4; .global end_signature; end_signature:
#endif
