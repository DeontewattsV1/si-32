# Directed CSR / trap / misaligned-access test. Expected console output is
# hand-derived from the RISC-V spec (not from the reference model): traps.expected
    li   s0, 0x1F004          # PRINT port
    li   s1, 0x1F000          # UART port
    la   t0, handler
    csrw mtvec, t0
    csrr a0, misa             # 0x40001100 = 1073746176
    call show
    csrr a0, mhartid          # 0
    call show
    li   a1, 0x12345678
    csrw mscratch, a1
    csrrs a0, mscratch, x0    # 305419896
    call show
    csrsi mstatus, 8          # MIE=1, MPP=3 -> 0x1808 = 6152
    csrr a0, mstatus
    call show
    ecall                     # handler prints: 11 0 6272 (MIE=0, MPIE=1)
    csrr a0, mstatus          # after mret: MIE=MPIE=1 -> 0x1888 = 6280
    call show
    .word 0xFFFFFFFF          # illegal opcode: 2 -1 6272
    ebreak                    # breakpoint: 3 0 6272
    .word 0x00009033          # sll x0, x1, x0 (legal, no output)
    .word 0x40001033          # OP funct7=0x20 funct3=1 is illegal: 2 1073745971 6272
    li   t2, 0x8001
    li   t3, 0x11223344
    sw   t3, 0(t2)            # misaligned store across 0x8004 (two bus accesses)
    lw   a0, 0(t2)            # 0x11223344 = 287454020
    call show
    lhu  a0, 2(t2)            # bytes 0x8003=0x22, 0x8004=0x11 -> 0x1122 = 4386
    call show
    lh   a0, 3(t2)            # 0x8004=0x11, 0x8005=0 -> 17
    call show
    li   t4, 7
    li   t5, -2
    div  a0, t4, t5           # -3
    call show
    rem  a0, t4, t5           # 1
    call show
    csrw mtvec, x0            # mtvec = 0: the next trap halts the clock
    ebreak
show:
    sw   a0, 0(s0)
    li   t6, 32
    sb   t6, 0(s1)
    ret
handler:
    csrr t6, mcause
    sw   t6, 0(s0)
    li   t6, 32
    sb   t6, 0(s1)
    csrr t6, mtval
    sw   t6, 0(s0)
    li   t6, 32
    sb   t6, 0(s1)
    csrr t6, mstatus
    sw   t6, 0(s0)
    li   t6, 32
    sb   t6, 0(s1)
    csrr t6, mepc
    addi t6, t6, 4
    csrw mepc, t6
    mret
