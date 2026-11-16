# Exercises the PRINT port edge cases and a CYCLES read.
.equ UART, 0x1F000
    li  s0, UART
    li  t0, 0
    sw  t0, 4(s0)
    li  t1, ' '
    sb  t1, 0(s0)
    li  t0, -5
    sw  t0, 4(s0)
    sb  t1, 0(s0)
    li  t0, 0x80000000
    sw  t0, 4(s0)
    sb  t1, 0(s0)
    li  t0, 2147483647
    sw  t0, 4(s0)
    sb  t1, 0(s0)
    li  t0, 1000000000
    sw  t0, 4(s0)
    sb  t1, 0(s0)
    lw  t0, 8(s0)          # CYCLES: instructions retired so far
    sw  t0, 4(s0)
    li  t1, '\n'
    sb  t1, 0(s0)
    ebreak
