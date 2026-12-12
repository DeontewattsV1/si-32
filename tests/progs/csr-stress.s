# Generated CSR/counter/M-unit stress program for mutant detection (tools: tests/progs/csr-stress.s).
# Every instruction's registers are compared in lockstep; halts on ebreak with mtvec = 0.
  la t6, handler
  csrw mtvec, t6
  li t0, 0
  li t1, 0
  csrw mcycleh, t1
  csrw mcycle, t0
  csrr a0, cycle
  csrr a1, cycleh
  csrr a2, mcycle
  csrr a3, mcycleh
  li t0, 1
  li t1, 0
  csrw mcycleh, t1
  csrw mcycle, t0
  csrr a0, cycle
  csrr a1, cycleh
  csrr a2, mcycle
  csrr a3, mcycleh
  li t0, 3
  li t1, 0
  csrw mcycleh, t1
  csrw mcycle, t0
  csrr a0, cycle
  csrr a1, cycleh
  csrr a2, mcycle
  csrr a3, mcycleh
  li t0, 7
  li t1, 0
  csrw mcycleh, t1
  csrw mcycle, t0
  csrr a0, cycle
  csrr a1, cycleh
  csrr a2, mcycle
  csrr a3, mcycleh
  li t0, 15
  li t1, 0
  csrw mcycleh, t1
  csrw mcycle, t0
  csrr a0, cycle
  csrr a1, cycleh
  csrr a2, mcycle
  csrr a3, mcycleh
  li t0, 31
  li t1, 0
  csrw mcycleh, t1
  csrw mcycle, t0
  csrr a0, cycle
  csrr a1, cycleh
  csrr a2, mcycle
  csrr a3, mcycleh
  li t0, 63
  li t1, 0
  csrw mcycleh, t1
  csrw mcycle, t0
  csrr a0, cycle
  csrr a1, cycleh
  csrr a2, mcycle
  csrr a3, mcycleh
  li t0, 127
  li t1, 0
  csrw mcycleh, t1
  csrw mcycle, t0
  csrr a0, cycle
  csrr a1, cycleh
  csrr a2, mcycle
  csrr a3, mcycleh
  li t0, 255
  li t1, 0
  csrw mcycleh, t1
  csrw mcycle, t0
  csrr a0, cycle
  csrr a1, cycleh
  csrr a2, mcycle
  csrr a3, mcycleh
  li t0, 511
  li t1, 0
  csrw mcycleh, t1
  csrw mcycle, t0
  csrr a0, cycle
  csrr a1, cycleh
  csrr a2, mcycle
  csrr a3, mcycleh
  li t0, 1023
  li t1, 0
  csrw mcycleh, t1
  csrw mcycle, t0
  csrr a0, cycle
  csrr a1, cycleh
  csrr a2, mcycle
  csrr a3, mcycleh
  li t0, 2047
  li t1, 0
  csrw mcycleh, t1
  csrw mcycle, t0
  csrr a0, cycle
  csrr a1, cycleh
  csrr a2, mcycle
  csrr a3, mcycleh
  li t0, 4095
  li t1, 0
  csrw mcycleh, t1
  csrw mcycle, t0
  csrr a0, cycle
  csrr a1, cycleh
  csrr a2, mcycle
  csrr a3, mcycleh
  li t0, 8191
  li t1, 0
  csrw mcycleh, t1
  csrw mcycle, t0
  csrr a0, cycle
  csrr a1, cycleh
  csrr a2, mcycle
  csrr a3, mcycleh
  li t0, 16383
  li t1, 0
  csrw mcycleh, t1
  csrw mcycle, t0
  csrr a0, cycle
  csrr a1, cycleh
  csrr a2, mcycle
  csrr a3, mcycleh
  li t0, 32767
  li t1, 0
  csrw mcycleh, t1
  csrw mcycle, t0
  csrr a0, cycle
  csrr a1, cycleh
  csrr a2, mcycle
  csrr a3, mcycleh
  li t0, 65535
  li t1, 0
  csrw mcycleh, t1
  csrw mcycle, t0
  csrr a0, cycle
  csrr a1, cycleh
  csrr a2, mcycle
  csrr a3, mcycleh
  li t0, 131071
  li t1, 0
  csrw mcycleh, t1
  csrw mcycle, t0
  csrr a0, cycle
  csrr a1, cycleh
  csrr a2, mcycle
  csrr a3, mcycleh
  li t0, 262143
  li t1, 0
  csrw mcycleh, t1
  csrw mcycle, t0
  csrr a0, cycle
  csrr a1, cycleh
  csrr a2, mcycle
  csrr a3, mcycleh
  li t0, 524287
  li t1, 0
  csrw mcycleh, t1
  csrw mcycle, t0
  csrr a0, cycle
  csrr a1, cycleh
  csrr a2, mcycle
  csrr a3, mcycleh
  li t0, 1048575
  li t1, 0
  csrw mcycleh, t1
  csrw mcycle, t0
  csrr a0, cycle
  csrr a1, cycleh
  csrr a2, mcycle
  csrr a3, mcycleh
  li t0, 2097151
  li t1, 0
  csrw mcycleh, t1
  csrw mcycle, t0
  csrr a0, cycle
  csrr a1, cycleh
  csrr a2, mcycle
  csrr a3, mcycleh
  li t0, 4194303
  li t1, 0
  csrw mcycleh, t1
  csrw mcycle, t0
  csrr a0, cycle
  csrr a1, cycleh
  csrr a2, mcycle
  csrr a3, mcycleh
  li t0, 8388607
  li t1, 0
  csrw mcycleh, t1
  csrw mcycle, t0
  csrr a0, cycle
  csrr a1, cycleh
  csrr a2, mcycle
  csrr a3, mcycleh
  li t0, 16777215
  li t1, 0
  csrw mcycleh, t1
  csrw mcycle, t0
  csrr a0, cycle
  csrr a1, cycleh
  csrr a2, mcycle
  csrr a3, mcycleh
  li t0, 33554431
  li t1, 0
  csrw mcycleh, t1
  csrw mcycle, t0
  csrr a0, cycle
  csrr a1, cycleh
  csrr a2, mcycle
  csrr a3, mcycleh
  li t0, 67108863
  li t1, 0
  csrw mcycleh, t1
  csrw mcycle, t0
  csrr a0, cycle
  csrr a1, cycleh
  csrr a2, mcycle
  csrr a3, mcycleh
  li t0, 134217727
  li t1, 0
  csrw mcycleh, t1
  csrw mcycle, t0
  csrr a0, cycle
  csrr a1, cycleh
  csrr a2, mcycle
  csrr a3, mcycleh
  li t0, 268435455
  li t1, 0
  csrw mcycleh, t1
  csrw mcycle, t0
  csrr a0, cycle
  csrr a1, cycleh
  csrr a2, mcycle
  csrr a3, mcycleh
  li t0, 536870911
  li t1, 0
  csrw mcycleh, t1
  csrw mcycle, t0
  csrr a0, cycle
  csrr a1, cycleh
  csrr a2, mcycle
  csrr a3, mcycleh
  li t0, 1073741823
  li t1, 0
  csrw mcycleh, t1
  csrw mcycle, t0
  csrr a0, cycle
  csrr a1, cycleh
  csrr a2, mcycle
  csrr a3, mcycleh
  li t0, 2147483647
  li t1, 0
  csrw mcycleh, t1
  csrw mcycle, t0
  csrr a0, cycle
  csrr a1, cycleh
  csrr a2, mcycle
  csrr a3, mcycleh
  li t0, 4294967295
  li t1, 0
  csrw mcycleh, t1
  csrw mcycle, t0
  csrr a0, cycle
  csrr a1, cycleh
  csrr a2, mcycle
  csrr a3, mcycleh
  li t0, 4294967295
  li t1, 1
  csrw mcycleh, t1
  csrw mcycle, t0
  csrr a0, cycle
  csrr a1, cycleh
  csrr a2, mcycle
  csrr a3, mcycleh
  li t0, 4294967295
  li t1, 3
  csrw mcycleh, t1
  csrw mcycle, t0
  csrr a0, cycle
  csrr a1, cycleh
  csrr a2, mcycle
  csrr a3, mcycleh
  li t0, 4294967295
  li t1, 7
  csrw mcycleh, t1
  csrw mcycle, t0
  csrr a0, cycle
  csrr a1, cycleh
  csrr a2, mcycle
  csrr a3, mcycleh
  li t0, 4294967295
  li t1, 15
  csrw mcycleh, t1
  csrw mcycle, t0
  csrr a0, cycle
  csrr a1, cycleh
  csrr a2, mcycle
  csrr a3, mcycleh
  li t0, 4294967295
  li t1, 31
  csrw mcycleh, t1
  csrw mcycle, t0
  csrr a0, cycle
  csrr a1, cycleh
  csrr a2, mcycle
  csrr a3, mcycleh
  li t0, 4294967295
  li t1, 63
  csrw mcycleh, t1
  csrw mcycle, t0
  csrr a0, cycle
  csrr a1, cycleh
  csrr a2, mcycle
  csrr a3, mcycleh
  li t0, 4294967295
  li t1, 127
  csrw mcycleh, t1
  csrw mcycle, t0
  csrr a0, cycle
  csrr a1, cycleh
  csrr a2, mcycle
  csrr a3, mcycleh
  li t0, 4294967295
  li t1, 255
  csrw mcycleh, t1
  csrw mcycle, t0
  csrr a0, cycle
  csrr a1, cycleh
  csrr a2, mcycle
  csrr a3, mcycleh
  li t0, 4294967295
  li t1, 511
  csrw mcycleh, t1
  csrw mcycle, t0
  csrr a0, cycle
  csrr a1, cycleh
  csrr a2, mcycle
  csrr a3, mcycleh
  li t0, 4294967295
  li t1, 1023
  csrw mcycleh, t1
  csrw mcycle, t0
  csrr a0, cycle
  csrr a1, cycleh
  csrr a2, mcycle
  csrr a3, mcycleh
  li t0, 4294967295
  li t1, 2047
  csrw mcycleh, t1
  csrw mcycle, t0
  csrr a0, cycle
  csrr a1, cycleh
  csrr a2, mcycle
  csrr a3, mcycleh
  li t0, 4294967295
  li t1, 4095
  csrw mcycleh, t1
  csrw mcycle, t0
  csrr a0, cycle
  csrr a1, cycleh
  csrr a2, mcycle
  csrr a3, mcycleh
  li t0, 4294967295
  li t1, 8191
  csrw mcycleh, t1
  csrw mcycle, t0
  csrr a0, cycle
  csrr a1, cycleh
  csrr a2, mcycle
  csrr a3, mcycleh
  li t0, 4294967295
  li t1, 16383
  csrw mcycleh, t1
  csrw mcycle, t0
  csrr a0, cycle
  csrr a1, cycleh
  csrr a2, mcycle
  csrr a3, mcycleh
  li t0, 4294967295
  li t1, 32767
  csrw mcycleh, t1
  csrw mcycle, t0
  csrr a0, cycle
  csrr a1, cycleh
  csrr a2, mcycle
  csrr a3, mcycleh
  li t0, 4294967295
  li t1, 65535
  csrw mcycleh, t1
  csrw mcycle, t0
  csrr a0, cycle
  csrr a1, cycleh
  csrr a2, mcycle
  csrr a3, mcycleh
  li t0, 4294967295
  li t1, 131071
  csrw mcycleh, t1
  csrw mcycle, t0
  csrr a0, cycle
  csrr a1, cycleh
  csrr a2, mcycle
  csrr a3, mcycleh
  li t0, 4294967295
  li t1, 262143
  csrw mcycleh, t1
  csrw mcycle, t0
  csrr a0, cycle
  csrr a1, cycleh
  csrr a2, mcycle
  csrr a3, mcycleh
  li t0, 4294967295
  li t1, 524287
  csrw mcycleh, t1
  csrw mcycle, t0
  csrr a0, cycle
  csrr a1, cycleh
  csrr a2, mcycle
  csrr a3, mcycleh
  li t0, 4294967295
  li t1, 1048575
  csrw mcycleh, t1
  csrw mcycle, t0
  csrr a0, cycle
  csrr a1, cycleh
  csrr a2, mcycle
  csrr a3, mcycleh
  li t0, 4294967295
  li t1, 2097151
  csrw mcycleh, t1
  csrw mcycle, t0
  csrr a0, cycle
  csrr a1, cycleh
  csrr a2, mcycle
  csrr a3, mcycleh
  li t0, 4294967295
  li t1, 4194303
  csrw mcycleh, t1
  csrw mcycle, t0
  csrr a0, cycle
  csrr a1, cycleh
  csrr a2, mcycle
  csrr a3, mcycleh
  li t0, 4294967295
  li t1, 8388607
  csrw mcycleh, t1
  csrw mcycle, t0
  csrr a0, cycle
  csrr a1, cycleh
  csrr a2, mcycle
  csrr a3, mcycleh
  li t0, 4294967295
  li t1, 16777215
  csrw mcycleh, t1
  csrw mcycle, t0
  csrr a0, cycle
  csrr a1, cycleh
  csrr a2, mcycle
  csrr a3, mcycleh
  li t0, 4294967295
  li t1, 33554431
  csrw mcycleh, t1
  csrw mcycle, t0
  csrr a0, cycle
  csrr a1, cycleh
  csrr a2, mcycle
  csrr a3, mcycleh
  li t0, 4294967295
  li t1, 67108863
  csrw mcycleh, t1
  csrw mcycle, t0
  csrr a0, cycle
  csrr a1, cycleh
  csrr a2, mcycle
  csrr a3, mcycleh
  li t0, 4294967295
  li t1, 134217727
  csrw mcycleh, t1
  csrw mcycle, t0
  csrr a0, cycle
  csrr a1, cycleh
  csrr a2, mcycle
  csrr a3, mcycleh
  li t0, 4294967295
  li t1, 268435455
  csrw mcycleh, t1
  csrw mcycle, t0
  csrr a0, cycle
  csrr a1, cycleh
  csrr a2, mcycle
  csrr a3, mcycleh
  li t0, 4294967295
  li t1, 536870911
  csrw mcycleh, t1
  csrw mcycle, t0
  csrr a0, cycle
  csrr a1, cycleh
  csrr a2, mcycle
  csrr a3, mcycleh
  li t0, 4294967295
  li t1, 1073741823
  csrw mcycleh, t1
  csrw mcycle, t0
  csrr a0, cycle
  csrr a1, cycleh
  csrr a2, mcycle
  csrr a3, mcycleh
  li t0, 4294967295
  li t1, 2147483647
  csrw mcycleh, t1
  csrw mcycle, t0
  csrr a0, cycle
  csrr a1, cycleh
  csrr a2, mcycle
  csrr a3, mcycleh
  li t0, 0
  li t1, 0
  csrw minstreth, t1
  csrw minstret, t0
  csrr a0, instret
  csrr a1, instreth
  csrr a2, minstret
  csrr a3, minstreth
  li t0, 1
  li t1, 0
  csrw minstreth, t1
  csrw minstret, t0
  csrr a0, instret
  csrr a1, instreth
  csrr a2, minstret
  csrr a3, minstreth
  li t0, 3
  li t1, 0
  csrw minstreth, t1
  csrw minstret, t0
  csrr a0, instret
  csrr a1, instreth
  csrr a2, minstret
  csrr a3, minstreth
  li t0, 7
  li t1, 0
  csrw minstreth, t1
  csrw minstret, t0
  csrr a0, instret
  csrr a1, instreth
  csrr a2, minstret
  csrr a3, minstreth
  li t0, 15
  li t1, 0
  csrw minstreth, t1
  csrw minstret, t0
  csrr a0, instret
  csrr a1, instreth
  csrr a2, minstret
  csrr a3, minstreth
  li t0, 31
  li t1, 0
  csrw minstreth, t1
  csrw minstret, t0
  csrr a0, instret
  csrr a1, instreth
  csrr a2, minstret
  csrr a3, minstreth
  li t0, 63
  li t1, 0
  csrw minstreth, t1
  csrw minstret, t0
  csrr a0, instret
  csrr a1, instreth
  csrr a2, minstret
  csrr a3, minstreth
  li t0, 127
  li t1, 0
  csrw minstreth, t1
  csrw minstret, t0
  csrr a0, instret
  csrr a1, instreth
  csrr a2, minstret
  csrr a3, minstreth
  li t0, 255
  li t1, 0
  csrw minstreth, t1
  csrw minstret, t0
  csrr a0, instret
  csrr a1, instreth
  csrr a2, minstret
  csrr a3, minstreth
  li t0, 511
  li t1, 0
  csrw minstreth, t1
  csrw minstret, t0
  csrr a0, instret
  csrr a1, instreth
  csrr a2, minstret
  csrr a3, minstreth
  li t0, 1023
  li t1, 0
  csrw minstreth, t1
  csrw minstret, t0
  csrr a0, instret
  csrr a1, instreth
  csrr a2, minstret
  csrr a3, minstreth
  li t0, 2047
  li t1, 0
  csrw minstreth, t1
  csrw minstret, t0
  csrr a0, instret
  csrr a1, instreth
  csrr a2, minstret
  csrr a3, minstreth
  li t0, 4095
  li t1, 0
  csrw minstreth, t1
  csrw minstret, t0
  csrr a0, instret
  csrr a1, instreth
  csrr a2, minstret
  csrr a3, minstreth
  li t0, 8191
  li t1, 0
  csrw minstreth, t1
  csrw minstret, t0
  csrr a0, instret
  csrr a1, instreth
  csrr a2, minstret
  csrr a3, minstreth
  li t0, 16383
  li t1, 0
  csrw minstreth, t1
  csrw minstret, t0
  csrr a0, instret
  csrr a1, instreth
  csrr a2, minstret
  csrr a3, minstreth
  li t0, 32767
  li t1, 0
  csrw minstreth, t1
  csrw minstret, t0
  csrr a0, instret
  csrr a1, instreth
  csrr a2, minstret
  csrr a3, minstreth
  li t0, 65535
  li t1, 0
  csrw minstreth, t1
  csrw minstret, t0
  csrr a0, instret
  csrr a1, instreth
  csrr a2, minstret
  csrr a3, minstreth
  li t0, 131071
  li t1, 0
  csrw minstreth, t1
  csrw minstret, t0
  csrr a0, instret
  csrr a1, instreth
  csrr a2, minstret
  csrr a3, minstreth
  li t0, 262143
  li t1, 0
  csrw minstreth, t1
  csrw minstret, t0
  csrr a0, instret
  csrr a1, instreth
  csrr a2, minstret
  csrr a3, minstreth
  li t0, 524287
  li t1, 0
  csrw minstreth, t1
  csrw minstret, t0
  csrr a0, instret
  csrr a1, instreth
  csrr a2, minstret
  csrr a3, minstreth
  li t0, 1048575
  li t1, 0
  csrw minstreth, t1
  csrw minstret, t0
  csrr a0, instret
  csrr a1, instreth
  csrr a2, minstret
  csrr a3, minstreth
  li t0, 2097151
  li t1, 0
  csrw minstreth, t1
  csrw minstret, t0
  csrr a0, instret
  csrr a1, instreth
  csrr a2, minstret
  csrr a3, minstreth
  li t0, 4194303
  li t1, 0
  csrw minstreth, t1
  csrw minstret, t0
  csrr a0, instret
  csrr a1, instreth
  csrr a2, minstret
  csrr a3, minstreth
  li t0, 8388607
  li t1, 0
  csrw minstreth, t1
  csrw minstret, t0
  csrr a0, instret
  csrr a1, instreth
  csrr a2, minstret
  csrr a3, minstreth
  li t0, 16777215
  li t1, 0
  csrw minstreth, t1
  csrw minstret, t0
  csrr a0, instret
  csrr a1, instreth
  csrr a2, minstret
  csrr a3, minstreth
  li t0, 33554431
  li t1, 0
  csrw minstreth, t1
  csrw minstret, t0
  csrr a0, instret
  csrr a1, instreth
  csrr a2, minstret
  csrr a3, minstreth
  li t0, 67108863
  li t1, 0
  csrw minstreth, t1
  csrw minstret, t0
  csrr a0, instret
  csrr a1, instreth
  csrr a2, minstret
  csrr a3, minstreth
  li t0, 134217727
  li t1, 0
  csrw minstreth, t1
  csrw minstret, t0
  csrr a0, instret
  csrr a1, instreth
  csrr a2, minstret
  csrr a3, minstreth
  li t0, 268435455
  li t1, 0
  csrw minstreth, t1
  csrw minstret, t0
  csrr a0, instret
  csrr a1, instreth
  csrr a2, minstret
  csrr a3, minstreth
  li t0, 536870911
  li t1, 0
  csrw minstreth, t1
  csrw minstret, t0
  csrr a0, instret
  csrr a1, instreth
  csrr a2, minstret
  csrr a3, minstreth
  li t0, 1073741823
  li t1, 0
  csrw minstreth, t1
  csrw minstret, t0
  csrr a0, instret
  csrr a1, instreth
  csrr a2, minstret
  csrr a3, minstreth
  li t0, 2147483647
  li t1, 0
  csrw minstreth, t1
  csrw minstret, t0
  csrr a0, instret
  csrr a1, instreth
  csrr a2, minstret
  csrr a3, minstreth
  li t0, 4294967295
  li t1, 0
  csrw minstreth, t1
  csrw minstret, t0
  csrr a0, instret
  csrr a1, instreth
  csrr a2, minstret
  csrr a3, minstreth
  li t0, 4294967295
  li t1, 1
  csrw minstreth, t1
  csrw minstret, t0
  csrr a0, instret
  csrr a1, instreth
  csrr a2, minstret
  csrr a3, minstreth
  li t0, 4294967295
  li t1, 3
  csrw minstreth, t1
  csrw minstret, t0
  csrr a0, instret
  csrr a1, instreth
  csrr a2, minstret
  csrr a3, minstreth
  li t0, 4294967295
  li t1, 7
  csrw minstreth, t1
  csrw minstret, t0
  csrr a0, instret
  csrr a1, instreth
  csrr a2, minstret
  csrr a3, minstreth
  li t0, 4294967295
  li t1, 15
  csrw minstreth, t1
  csrw minstret, t0
  csrr a0, instret
  csrr a1, instreth
  csrr a2, minstret
  csrr a3, minstreth
  li t0, 4294967295
  li t1, 31
  csrw minstreth, t1
  csrw minstret, t0
  csrr a0, instret
  csrr a1, instreth
  csrr a2, minstret
  csrr a3, minstreth
  li t0, 4294967295
  li t1, 63
  csrw minstreth, t1
  csrw minstret, t0
  csrr a0, instret
  csrr a1, instreth
  csrr a2, minstret
  csrr a3, minstreth
  li t0, 4294967295
  li t1, 127
  csrw minstreth, t1
  csrw minstret, t0
  csrr a0, instret
  csrr a1, instreth
  csrr a2, minstret
  csrr a3, minstreth
  li t0, 4294967295
  li t1, 255
  csrw minstreth, t1
  csrw minstret, t0
  csrr a0, instret
  csrr a1, instreth
  csrr a2, minstret
  csrr a3, minstreth
  li t0, 4294967295
  li t1, 511
  csrw minstreth, t1
  csrw minstret, t0
  csrr a0, instret
  csrr a1, instreth
  csrr a2, minstret
  csrr a3, minstreth
  li t0, 4294967295
  li t1, 1023
  csrw minstreth, t1
  csrw minstret, t0
  csrr a0, instret
  csrr a1, instreth
  csrr a2, minstret
  csrr a3, minstreth
  li t0, 4294967295
  li t1, 2047
  csrw minstreth, t1
  csrw minstret, t0
  csrr a0, instret
  csrr a1, instreth
  csrr a2, minstret
  csrr a3, minstreth
  li t0, 4294967295
  li t1, 4095
  csrw minstreth, t1
  csrw minstret, t0
  csrr a0, instret
  csrr a1, instreth
  csrr a2, minstret
  csrr a3, minstreth
  li t0, 4294967295
  li t1, 8191
  csrw minstreth, t1
  csrw minstret, t0
  csrr a0, instret
  csrr a1, instreth
  csrr a2, minstret
  csrr a3, minstreth
  li t0, 4294967295
  li t1, 16383
  csrw minstreth, t1
  csrw minstret, t0
  csrr a0, instret
  csrr a1, instreth
  csrr a2, minstret
  csrr a3, minstreth
  li t0, 4294967295
  li t1, 32767
  csrw minstreth, t1
  csrw minstret, t0
  csrr a0, instret
  csrr a1, instreth
  csrr a2, minstret
  csrr a3, minstreth
  li t0, 4294967295
  li t1, 65535
  csrw minstreth, t1
  csrw minstret, t0
  csrr a0, instret
  csrr a1, instreth
  csrr a2, minstret
  csrr a3, minstreth
  li t0, 4294967295
  li t1, 131071
  csrw minstreth, t1
  csrw minstret, t0
  csrr a0, instret
  csrr a1, instreth
  csrr a2, minstret
  csrr a3, minstreth
  li t0, 4294967295
  li t1, 262143
  csrw minstreth, t1
  csrw minstret, t0
  csrr a0, instret
  csrr a1, instreth
  csrr a2, minstret
  csrr a3, minstreth
  li t0, 4294967295
  li t1, 524287
  csrw minstreth, t1
  csrw minstret, t0
  csrr a0, instret
  csrr a1, instreth
  csrr a2, minstret
  csrr a3, minstreth
  li t0, 4294967295
  li t1, 1048575
  csrw minstreth, t1
  csrw minstret, t0
  csrr a0, instret
  csrr a1, instreth
  csrr a2, minstret
  csrr a3, minstreth
  li t0, 4294967295
  li t1, 2097151
  csrw minstreth, t1
  csrw minstret, t0
  csrr a0, instret
  csrr a1, instreth
  csrr a2, minstret
  csrr a3, minstreth
  li t0, 4294967295
  li t1, 4194303
  csrw minstreth, t1
  csrw minstret, t0
  csrr a0, instret
  csrr a1, instreth
  csrr a2, minstret
  csrr a3, minstreth
  li t0, 4294967295
  li t1, 8388607
  csrw minstreth, t1
  csrw minstret, t0
  csrr a0, instret
  csrr a1, instreth
  csrr a2, minstret
  csrr a3, minstreth
  li t0, 4294967295
  li t1, 16777215
  csrw minstreth, t1
  csrw minstret, t0
  csrr a0, instret
  csrr a1, instreth
  csrr a2, minstret
  csrr a3, minstreth
  li t0, 4294967295
  li t1, 33554431
  csrw minstreth, t1
  csrw minstret, t0
  csrr a0, instret
  csrr a1, instreth
  csrr a2, minstret
  csrr a3, minstreth
  li t0, 4294967295
  li t1, 67108863
  csrw minstreth, t1
  csrw minstret, t0
  csrr a0, instret
  csrr a1, instreth
  csrr a2, minstret
  csrr a3, minstreth
  li t0, 4294967295
  li t1, 134217727
  csrw minstreth, t1
  csrw minstret, t0
  csrr a0, instret
  csrr a1, instreth
  csrr a2, minstret
  csrr a3, minstreth
  li t0, 4294967295
  li t1, 268435455
  csrw minstreth, t1
  csrw minstret, t0
  csrr a0, instret
  csrr a1, instreth
  csrr a2, minstret
  csrr a3, minstreth
  li t0, 4294967295
  li t1, 536870911
  csrw minstreth, t1
  csrw minstret, t0
  csrr a0, instret
  csrr a1, instreth
  csrr a2, minstret
  csrr a3, minstreth
  li t0, 4294967295
  li t1, 1073741823
  csrw minstreth, t1
  csrw minstret, t0
  csrr a0, instret
  csrr a1, instreth
  csrr a2, minstret
  csrr a3, minstreth
  li t0, 4294967295
  li t1, 2147483647
  csrw minstreth, t1
  csrw minstret, t0
  csrr a0, instret
  csrr a1, instreth
  csrr a2, minstret
  csrr a3, minstreth
  li t0, 0
  li t1, 2863311530
  li t2, 2147483649
  csrrw a0, mscratch, t0
  csrrs a1, mscratch, t1
  csrrc a2, mscratch, t2
  csrrwi a3, mscratch, 0
  csrrsi a4, mscratch, 5
  csrrci a5, mscratch, 3
  csrr a6, mscratch
  li t0, 4294967295
  li t1, 305419896
  li t2, 252645135
  csrrw a0, mscratch, t0
  csrrs a1, mscratch, t1
  csrrc a2, mscratch, t2
  csrrwi a3, mscratch, 7
  csrrsi a4, mscratch, 16
  csrrci a5, mscratch, 16
  csrr a6, mscratch
  li t0, 1431655765
  li t1, 2147483649
  li t2, 4042322160
  csrrw a0, mscratch, t0
  csrrs a1, mscratch, t1
  csrrc a2, mscratch, t2
  csrrwi a3, mscratch, 14
  csrrsi a4, mscratch, 27
  csrrci a5, mscratch, 29
  csrr a6, mscratch
  li t0, 2863311530
  li t1, 252645135
  li t2, 0
  csrrw a0, mscratch, t0
  csrrs a1, mscratch, t1
  csrrc a2, mscratch, t2
  csrrwi a3, mscratch, 21
  csrrsi a4, mscratch, 6
  csrrci a5, mscratch, 10
  csrr a6, mscratch
  li t0, 305419896
  li t1, 4042322160
  li t2, 4294967295
  csrrw a0, mscratch, t0
  csrrs a1, mscratch, t1
  csrrc a2, mscratch, t2
  csrrwi a3, mscratch, 28
  csrrsi a4, mscratch, 17
  csrrci a5, mscratch, 23
  csrr a6, mscratch
  li t0, 2147483649
  li t1, 0
  li t2, 1431655765
  csrrw a0, mscratch, t0
  csrrs a1, mscratch, t1
  csrrc a2, mscratch, t2
  csrrwi a3, mscratch, 3
  csrrsi a4, mscratch, 28
  csrrci a5, mscratch, 4
  csrr a6, mscratch
  li t0, 252645135
  li t1, 4294967295
  li t2, 2863311530
  csrrw a0, mscratch, t0
  csrrs a1, mscratch, t1
  csrrc a2, mscratch, t2
  csrrwi a3, mscratch, 10
  csrrsi a4, mscratch, 7
  csrrci a5, mscratch, 17
  csrr a6, mscratch
  li t0, 4042322160
  li t1, 1431655765
  li t2, 305419896
  csrrw a0, mscratch, t0
  csrrs a1, mscratch, t1
  csrrc a2, mscratch, t2
  csrrwi a3, mscratch, 17
  csrrsi a4, mscratch, 18
  csrrci a5, mscratch, 30
  csrr a6, mscratch
  li t0, 0
  li t1, 2863311530
  li t2, 2147483649
  csrrw a0, mepc, t0
  csrrs a1, mepc, t1
  csrrc a2, mepc, t2
  csrrwi a3, mepc, 0
  csrrsi a4, mepc, 5
  csrrci a5, mepc, 3
  csrr a6, mepc
  li t0, 4294967295
  li t1, 305419896
  li t2, 252645135
  csrrw a0, mepc, t0
  csrrs a1, mepc, t1
  csrrc a2, mepc, t2
  csrrwi a3, mepc, 7
  csrrsi a4, mepc, 16
  csrrci a5, mepc, 16
  csrr a6, mepc
  li t0, 1431655765
  li t1, 2147483649
  li t2, 4042322160
  csrrw a0, mepc, t0
  csrrs a1, mepc, t1
  csrrc a2, mepc, t2
  csrrwi a3, mepc, 14
  csrrsi a4, mepc, 27
  csrrci a5, mepc, 29
  csrr a6, mepc
  li t0, 2863311530
  li t1, 252645135
  li t2, 0
  csrrw a0, mepc, t0
  csrrs a1, mepc, t1
  csrrc a2, mepc, t2
  csrrwi a3, mepc, 21
  csrrsi a4, mepc, 6
  csrrci a5, mepc, 10
  csrr a6, mepc
  li t0, 305419896
  li t1, 4042322160
  li t2, 4294967295
  csrrw a0, mepc, t0
  csrrs a1, mepc, t1
  csrrc a2, mepc, t2
  csrrwi a3, mepc, 28
  csrrsi a4, mepc, 17
  csrrci a5, mepc, 23
  csrr a6, mepc
  li t0, 2147483649
  li t1, 0
  li t2, 1431655765
  csrrw a0, mepc, t0
  csrrs a1, mepc, t1
  csrrc a2, mepc, t2
  csrrwi a3, mepc, 3
  csrrsi a4, mepc, 28
  csrrci a5, mepc, 4
  csrr a6, mepc
  li t0, 252645135
  li t1, 4294967295
  li t2, 2863311530
  csrrw a0, mepc, t0
  csrrs a1, mepc, t1
  csrrc a2, mepc, t2
  csrrwi a3, mepc, 10
  csrrsi a4, mepc, 7
  csrrci a5, mepc, 17
  csrr a6, mepc
  li t0, 4042322160
  li t1, 1431655765
  li t2, 305419896
  csrrw a0, mepc, t0
  csrrs a1, mepc, t1
  csrrc a2, mepc, t2
  csrrwi a3, mepc, 17
  csrrsi a4, mepc, 18
  csrrci a5, mepc, 30
  csrr a6, mepc
  li t0, 0
  li t1, 2863311530
  li t2, 2147483649
  csrrw a0, mcause, t0
  csrrs a1, mcause, t1
  csrrc a2, mcause, t2
  csrrwi a3, mcause, 0
  csrrsi a4, mcause, 5
  csrrci a5, mcause, 3
  csrr a6, mcause
  li t0, 4294967295
  li t1, 305419896
  li t2, 252645135
  csrrw a0, mcause, t0
  csrrs a1, mcause, t1
  csrrc a2, mcause, t2
  csrrwi a3, mcause, 7
  csrrsi a4, mcause, 16
  csrrci a5, mcause, 16
  csrr a6, mcause
  li t0, 1431655765
  li t1, 2147483649
  li t2, 4042322160
  csrrw a0, mcause, t0
  csrrs a1, mcause, t1
  csrrc a2, mcause, t2
  csrrwi a3, mcause, 14
  csrrsi a4, mcause, 27
  csrrci a5, mcause, 29
  csrr a6, mcause
  li t0, 2863311530
  li t1, 252645135
  li t2, 0
  csrrw a0, mcause, t0
  csrrs a1, mcause, t1
  csrrc a2, mcause, t2
  csrrwi a3, mcause, 21
  csrrsi a4, mcause, 6
  csrrci a5, mcause, 10
  csrr a6, mcause
  li t0, 305419896
  li t1, 4042322160
  li t2, 4294967295
  csrrw a0, mcause, t0
  csrrs a1, mcause, t1
  csrrc a2, mcause, t2
  csrrwi a3, mcause, 28
  csrrsi a4, mcause, 17
  csrrci a5, mcause, 23
  csrr a6, mcause
  li t0, 2147483649
  li t1, 0
  li t2, 1431655765
  csrrw a0, mcause, t0
  csrrs a1, mcause, t1
  csrrc a2, mcause, t2
  csrrwi a3, mcause, 3
  csrrsi a4, mcause, 28
  csrrci a5, mcause, 4
  csrr a6, mcause
  li t0, 252645135
  li t1, 4294967295
  li t2, 2863311530
  csrrw a0, mcause, t0
  csrrs a1, mcause, t1
  csrrc a2, mcause, t2
  csrrwi a3, mcause, 10
  csrrsi a4, mcause, 7
  csrrci a5, mcause, 17
  csrr a6, mcause
  li t0, 4042322160
  li t1, 1431655765
  li t2, 305419896
  csrrw a0, mcause, t0
  csrrs a1, mcause, t1
  csrrc a2, mcause, t2
  csrrwi a3, mcause, 17
  csrrsi a4, mcause, 18
  csrrci a5, mcause, 30
  csrr a6, mcause
  li t0, 0
  li t1, 2863311530
  li t2, 2147483649
  csrrw a0, mtval, t0
  csrrs a1, mtval, t1
  csrrc a2, mtval, t2
  csrrwi a3, mtval, 0
  csrrsi a4, mtval, 5
  csrrci a5, mtval, 3
  csrr a6, mtval
  li t0, 4294967295
  li t1, 305419896
  li t2, 252645135
  csrrw a0, mtval, t0
  csrrs a1, mtval, t1
  csrrc a2, mtval, t2
  csrrwi a3, mtval, 7
  csrrsi a4, mtval, 16
  csrrci a5, mtval, 16
  csrr a6, mtval
  li t0, 1431655765
  li t1, 2147483649
  li t2, 4042322160
  csrrw a0, mtval, t0
  csrrs a1, mtval, t1
  csrrc a2, mtval, t2
  csrrwi a3, mtval, 14
  csrrsi a4, mtval, 27
  csrrci a5, mtval, 29
  csrr a6, mtval
  li t0, 2863311530
  li t1, 252645135
  li t2, 0
  csrrw a0, mtval, t0
  csrrs a1, mtval, t1
  csrrc a2, mtval, t2
  csrrwi a3, mtval, 21
  csrrsi a4, mtval, 6
  csrrci a5, mtval, 10
  csrr a6, mtval
  li t0, 305419896
  li t1, 4042322160
  li t2, 4294967295
  csrrw a0, mtval, t0
  csrrs a1, mtval, t1
  csrrc a2, mtval, t2
  csrrwi a3, mtval, 28
  csrrsi a4, mtval, 17
  csrrci a5, mtval, 23
  csrr a6, mtval
  li t0, 2147483649
  li t1, 0
  li t2, 1431655765
  csrrw a0, mtval, t0
  csrrs a1, mtval, t1
  csrrc a2, mtval, t2
  csrrwi a3, mtval, 3
  csrrsi a4, mtval, 28
  csrrci a5, mtval, 4
  csrr a6, mtval
  li t0, 252645135
  li t1, 4294967295
  li t2, 2863311530
  csrrw a0, mtval, t0
  csrrs a1, mtval, t1
  csrrc a2, mtval, t2
  csrrwi a3, mtval, 10
  csrrsi a4, mtval, 7
  csrrci a5, mtval, 17
  csrr a6, mtval
  li t0, 4042322160
  li t1, 1431655765
  li t2, 305419896
  csrrw a0, mtval, t0
  csrrs a1, mtval, t1
  csrrc a2, mtval, t2
  csrrwi a3, mtval, 17
  csrrsi a4, mtval, 18
  csrrci a5, mtval, 30
  csrr a6, mtval
  li t0, 0
  li t1, 2863311530
  li t2, 2147483649
  csrrw a0, mie, t0
  csrrs a1, mie, t1
  csrrc a2, mie, t2
  csrrwi a3, mie, 0
  csrrsi a4, mie, 5
  csrrci a5, mie, 3
  csrr a6, mie
  li t0, 4294967295
  li t1, 305419896
  li t2, 252645135
  csrrw a0, mie, t0
  csrrs a1, mie, t1
  csrrc a2, mie, t2
  csrrwi a3, mie, 7
  csrrsi a4, mie, 16
  csrrci a5, mie, 16
  csrr a6, mie
  li t0, 1431655765
  li t1, 2147483649
  li t2, 4042322160
  csrrw a0, mie, t0
  csrrs a1, mie, t1
  csrrc a2, mie, t2
  csrrwi a3, mie, 14
  csrrsi a4, mie, 27
  csrrci a5, mie, 29
  csrr a6, mie
  li t0, 2863311530
  li t1, 252645135
  li t2, 0
  csrrw a0, mie, t0
  csrrs a1, mie, t1
  csrrc a2, mie, t2
  csrrwi a3, mie, 21
  csrrsi a4, mie, 6
  csrrci a5, mie, 10
  csrr a6, mie
  li t0, 305419896
  li t1, 4042322160
  li t2, 4294967295
  csrrw a0, mie, t0
  csrrs a1, mie, t1
  csrrc a2, mie, t2
  csrrwi a3, mie, 28
  csrrsi a4, mie, 17
  csrrci a5, mie, 23
  csrr a6, mie
  li t0, 2147483649
  li t1, 0
  li t2, 1431655765
  csrrw a0, mie, t0
  csrrs a1, mie, t1
  csrrc a2, mie, t2
  csrrwi a3, mie, 3
  csrrsi a4, mie, 28
  csrrci a5, mie, 4
  csrr a6, mie
  li t0, 252645135
  li t1, 4294967295
  li t2, 2863311530
  csrrw a0, mie, t0
  csrrs a1, mie, t1
  csrrc a2, mie, t2
  csrrwi a3, mie, 10
  csrrsi a4, mie, 7
  csrrci a5, mie, 17
  csrr a6, mie
  li t0, 4042322160
  li t1, 1431655765
  li t2, 305419896
  csrrw a0, mie, t0
  csrrs a1, mie, t1
  csrrc a2, mie, t2
  csrrwi a3, mie, 17
  csrrsi a4, mie, 18
  csrrci a5, mie, 30
  csrr a6, mie
  li t0, 0
  li t1, 2863311530
  li t2, 2147483649
  csrrw a0, pmpaddr0, t0
  csrrs a1, pmpaddr0, t1
  csrrc a2, pmpaddr0, t2
  csrrwi a3, pmpaddr0, 0
  csrrsi a4, pmpaddr0, 5
  csrrci a5, pmpaddr0, 3
  csrr a6, pmpaddr0
  li t0, 4294967295
  li t1, 305419896
  li t2, 252645135
  csrrw a0, pmpaddr0, t0
  csrrs a1, pmpaddr0, t1
  csrrc a2, pmpaddr0, t2
  csrrwi a3, pmpaddr0, 7
  csrrsi a4, pmpaddr0, 16
  csrrci a5, pmpaddr0, 16
  csrr a6, pmpaddr0
  li t0, 1431655765
  li t1, 2147483649
  li t2, 4042322160
  csrrw a0, pmpaddr0, t0
  csrrs a1, pmpaddr0, t1
  csrrc a2, pmpaddr0, t2
  csrrwi a3, pmpaddr0, 14
  csrrsi a4, pmpaddr0, 27
  csrrci a5, pmpaddr0, 29
  csrr a6, pmpaddr0
  li t0, 2863311530
  li t1, 252645135
  li t2, 0
  csrrw a0, pmpaddr0, t0
  csrrs a1, pmpaddr0, t1
  csrrc a2, pmpaddr0, t2
  csrrwi a3, pmpaddr0, 21
  csrrsi a4, pmpaddr0, 6
  csrrci a5, pmpaddr0, 10
  csrr a6, pmpaddr0
  li t0, 305419896
  li t1, 4042322160
  li t2, 4294967295
  csrrw a0, pmpaddr0, t0
  csrrs a1, pmpaddr0, t1
  csrrc a2, pmpaddr0, t2
  csrrwi a3, pmpaddr0, 28
  csrrsi a4, pmpaddr0, 17
  csrrci a5, pmpaddr0, 23
  csrr a6, pmpaddr0
  li t0, 2147483649
  li t1, 0
  li t2, 1431655765
  csrrw a0, pmpaddr0, t0
  csrrs a1, pmpaddr0, t1
  csrrc a2, pmpaddr0, t2
  csrrwi a3, pmpaddr0, 3
  csrrsi a4, pmpaddr0, 28
  csrrci a5, pmpaddr0, 4
  csrr a6, pmpaddr0
  li t0, 252645135
  li t1, 4294967295
  li t2, 2863311530
  csrrw a0, pmpaddr0, t0
  csrrs a1, pmpaddr0, t1
  csrrc a2, pmpaddr0, t2
  csrrwi a3, pmpaddr0, 10
  csrrsi a4, pmpaddr0, 7
  csrrci a5, pmpaddr0, 17
  csrr a6, pmpaddr0
  li t0, 4042322160
  li t1, 1431655765
  li t2, 305419896
  csrrw a0, pmpaddr0, t0
  csrrs a1, pmpaddr0, t1
  csrrc a2, pmpaddr0, t2
  csrrwi a3, pmpaddr0, 17
  csrrsi a4, pmpaddr0, 18
  csrrci a5, pmpaddr0, 30
  csrr a6, pmpaddr0
  li t0, 0
  li t1, 2863311530
  li t2, 2147483649
  csrrw a0, mstatus, t0
  csrrs a1, mstatus, t1
  csrrc a2, mstatus, t2
  csrrwi a3, mstatus, 0
  csrrsi a4, mstatus, 5
  csrrci a5, mstatus, 3
  csrr a6, mstatus
  li t0, 4294967295
  li t1, 305419896
  li t2, 252645135
  csrrw a0, mstatus, t0
  csrrs a1, mstatus, t1
  csrrc a2, mstatus, t2
  csrrwi a3, mstatus, 7
  csrrsi a4, mstatus, 16
  csrrci a5, mstatus, 16
  csrr a6, mstatus
  li t0, 1431655765
  li t1, 2147483649
  li t2, 4042322160
  csrrw a0, mstatus, t0
  csrrs a1, mstatus, t1
  csrrc a2, mstatus, t2
  csrrwi a3, mstatus, 14
  csrrsi a4, mstatus, 27
  csrrci a5, mstatus, 29
  csrr a6, mstatus
  li t0, 2863311530
  li t1, 252645135
  li t2, 0
  csrrw a0, mstatus, t0
  csrrs a1, mstatus, t1
  csrrc a2, mstatus, t2
  csrrwi a3, mstatus, 21
  csrrsi a4, mstatus, 6
  csrrci a5, mstatus, 10
  csrr a6, mstatus
  li t0, 305419896
  li t1, 4042322160
  li t2, 4294967295
  csrrw a0, mstatus, t0
  csrrs a1, mstatus, t1
  csrrc a2, mstatus, t2
  csrrwi a3, mstatus, 28
  csrrsi a4, mstatus, 17
  csrrci a5, mstatus, 23
  csrr a6, mstatus
  li t0, 2147483649
  li t1, 0
  li t2, 1431655765
  csrrw a0, mstatus, t0
  csrrs a1, mstatus, t1
  csrrc a2, mstatus, t2
  csrrwi a3, mstatus, 3
  csrrsi a4, mstatus, 28
  csrrci a5, mstatus, 4
  csrr a6, mstatus
  li t0, 252645135
  li t1, 4294967295
  li t2, 2863311530
  csrrw a0, mstatus, t0
  csrrs a1, mstatus, t1
  csrrc a2, mstatus, t2
  csrrwi a3, mstatus, 10
  csrrsi a4, mstatus, 7
  csrrci a5, mstatus, 17
  csrr a6, mstatus
  li t0, 4042322160
  li t1, 1431655765
  li t2, 305419896
  csrrw a0, mstatus, t0
  csrrs a1, mstatus, t1
  csrrc a2, mstatus, t2
  csrrwi a3, mstatus, 17
  csrrsi a4, mstatus, 18
  csrrci a5, mstatus, 30
  csrr a6, mstatus
  li t0, 0
  li t1, 2863311530
  li t2, 2147483649
  csrrw a0, mcycle, t0
  csrrs a1, mcycle, t1
  csrrc a2, mcycle, t2
  csrrwi a3, mcycle, 0
  csrrsi a4, mcycle, 5
  csrrci a5, mcycle, 3
  csrr a6, mcycle
  li t0, 4294967295
  li t1, 305419896
  li t2, 252645135
  csrrw a0, mcycle, t0
  csrrs a1, mcycle, t1
  csrrc a2, mcycle, t2
  csrrwi a3, mcycle, 7
  csrrsi a4, mcycle, 16
  csrrci a5, mcycle, 16
  csrr a6, mcycle
  li t0, 1431655765
  li t1, 2147483649
  li t2, 4042322160
  csrrw a0, mcycle, t0
  csrrs a1, mcycle, t1
  csrrc a2, mcycle, t2
  csrrwi a3, mcycle, 14
  csrrsi a4, mcycle, 27
  csrrci a5, mcycle, 29
  csrr a6, mcycle
  li t0, 2863311530
  li t1, 252645135
  li t2, 0
  csrrw a0, mcycle, t0
  csrrs a1, mcycle, t1
  csrrc a2, mcycle, t2
  csrrwi a3, mcycle, 21
  csrrsi a4, mcycle, 6
  csrrci a5, mcycle, 10
  csrr a6, mcycle
  li t0, 305419896
  li t1, 4042322160
  li t2, 4294967295
  csrrw a0, mcycle, t0
  csrrs a1, mcycle, t1
  csrrc a2, mcycle, t2
  csrrwi a3, mcycle, 28
  csrrsi a4, mcycle, 17
  csrrci a5, mcycle, 23
  csrr a6, mcycle
  li t0, 2147483649
  li t1, 0
  li t2, 1431655765
  csrrw a0, mcycle, t0
  csrrs a1, mcycle, t1
  csrrc a2, mcycle, t2
  csrrwi a3, mcycle, 3
  csrrsi a4, mcycle, 28
  csrrci a5, mcycle, 4
  csrr a6, mcycle
  li t0, 252645135
  li t1, 4294967295
  li t2, 2863311530
  csrrw a0, mcycle, t0
  csrrs a1, mcycle, t1
  csrrc a2, mcycle, t2
  csrrwi a3, mcycle, 10
  csrrsi a4, mcycle, 7
  csrrci a5, mcycle, 17
  csrr a6, mcycle
  li t0, 4042322160
  li t1, 1431655765
  li t2, 305419896
  csrrw a0, mcycle, t0
  csrrs a1, mcycle, t1
  csrrc a2, mcycle, t2
  csrrwi a3, mcycle, 17
  csrrsi a4, mcycle, 18
  csrrci a5, mcycle, 30
  csrr a6, mcycle
  li t0, 0
  li t1, 2863311530
  li t2, 2147483649
  csrrw a0, minstret, t0
  csrrs a1, minstret, t1
  csrrc a2, minstret, t2
  csrrwi a3, minstret, 0
  csrrsi a4, minstret, 5
  csrrci a5, minstret, 3
  csrr a6, minstret
  li t0, 4294967295
  li t1, 305419896
  li t2, 252645135
  csrrw a0, minstret, t0
  csrrs a1, minstret, t1
  csrrc a2, minstret, t2
  csrrwi a3, minstret, 7
  csrrsi a4, minstret, 16
  csrrci a5, minstret, 16
  csrr a6, minstret
  li t0, 1431655765
  li t1, 2147483649
  li t2, 4042322160
  csrrw a0, minstret, t0
  csrrs a1, minstret, t1
  csrrc a2, minstret, t2
  csrrwi a3, minstret, 14
  csrrsi a4, minstret, 27
  csrrci a5, minstret, 29
  csrr a6, minstret
  li t0, 2863311530
  li t1, 252645135
  li t2, 0
  csrrw a0, minstret, t0
  csrrs a1, minstret, t1
  csrrc a2, minstret, t2
  csrrwi a3, minstret, 21
  csrrsi a4, minstret, 6
  csrrci a5, minstret, 10
  csrr a6, minstret
  li t0, 305419896
  li t1, 4042322160
  li t2, 4294967295
  csrrw a0, minstret, t0
  csrrs a1, minstret, t1
  csrrc a2, minstret, t2
  csrrwi a3, minstret, 28
  csrrsi a4, minstret, 17
  csrrci a5, minstret, 23
  csrr a6, minstret
  li t0, 2147483649
  li t1, 0
  li t2, 1431655765
  csrrw a0, minstret, t0
  csrrs a1, minstret, t1
  csrrc a2, minstret, t2
  csrrwi a3, minstret, 3
  csrrsi a4, minstret, 28
  csrrci a5, minstret, 4
  csrr a6, minstret
  li t0, 252645135
  li t1, 4294967295
  li t2, 2863311530
  csrrw a0, minstret, t0
  csrrs a1, minstret, t1
  csrrc a2, minstret, t2
  csrrwi a3, minstret, 10
  csrrsi a4, minstret, 7
  csrrci a5, minstret, 17
  csrr a6, minstret
  li t0, 4042322160
  li t1, 1431655765
  li t2, 305419896
  csrrw a0, minstret, t0
  csrrs a1, minstret, t1
  csrrc a2, minstret, t2
  csrrwi a3, minstret, 17
  csrrsi a4, minstret, 18
  csrrci a5, minstret, 30
  csrr a6, minstret
  li t0, 0
  li t1, 2863311530
  li t2, 2147483649
  csrrw a0, mcycleh, t0
  csrrs a1, mcycleh, t1
  csrrc a2, mcycleh, t2
  csrrwi a3, mcycleh, 0
  csrrsi a4, mcycleh, 5
  csrrci a5, mcycleh, 3
  csrr a6, mcycleh
  li t0, 4294967295
  li t1, 305419896
  li t2, 252645135
  csrrw a0, mcycleh, t0
  csrrs a1, mcycleh, t1
  csrrc a2, mcycleh, t2
  csrrwi a3, mcycleh, 7
  csrrsi a4, mcycleh, 16
  csrrci a5, mcycleh, 16
  csrr a6, mcycleh
  li t0, 1431655765
  li t1, 2147483649
  li t2, 4042322160
  csrrw a0, mcycleh, t0
  csrrs a1, mcycleh, t1
  csrrc a2, mcycleh, t2
  csrrwi a3, mcycleh, 14
  csrrsi a4, mcycleh, 27
  csrrci a5, mcycleh, 29
  csrr a6, mcycleh
  li t0, 2863311530
  li t1, 252645135
  li t2, 0
  csrrw a0, mcycleh, t0
  csrrs a1, mcycleh, t1
  csrrc a2, mcycleh, t2
  csrrwi a3, mcycleh, 21
  csrrsi a4, mcycleh, 6
  csrrci a5, mcycleh, 10
  csrr a6, mcycleh
  li t0, 305419896
  li t1, 4042322160
  li t2, 4294967295
  csrrw a0, mcycleh, t0
  csrrs a1, mcycleh, t1
  csrrc a2, mcycleh, t2
  csrrwi a3, mcycleh, 28
  csrrsi a4, mcycleh, 17
  csrrci a5, mcycleh, 23
  csrr a6, mcycleh
  li t0, 2147483649
  li t1, 0
  li t2, 1431655765
  csrrw a0, mcycleh, t0
  csrrs a1, mcycleh, t1
  csrrc a2, mcycleh, t2
  csrrwi a3, mcycleh, 3
  csrrsi a4, mcycleh, 28
  csrrci a5, mcycleh, 4
  csrr a6, mcycleh
  li t0, 252645135
  li t1, 4294967295
  li t2, 2863311530
  csrrw a0, mcycleh, t0
  csrrs a1, mcycleh, t1
  csrrc a2, mcycleh, t2
  csrrwi a3, mcycleh, 10
  csrrsi a4, mcycleh, 7
  csrrci a5, mcycleh, 17
  csrr a6, mcycleh
  li t0, 4042322160
  li t1, 1431655765
  li t2, 305419896
  csrrw a0, mcycleh, t0
  csrrs a1, mcycleh, t1
  csrrc a2, mcycleh, t2
  csrrwi a3, mcycleh, 17
  csrrsi a4, mcycleh, 18
  csrrci a5, mcycleh, 30
  csrr a6, mcycleh
  li t0, 0
  li t1, 2863311530
  li t2, 2147483649
  csrrw a0, minstreth, t0
  csrrs a1, minstreth, t1
  csrrc a2, minstreth, t2
  csrrwi a3, minstreth, 0
  csrrsi a4, minstreth, 5
  csrrci a5, minstreth, 3
  csrr a6, minstreth
  li t0, 4294967295
  li t1, 305419896
  li t2, 252645135
  csrrw a0, minstreth, t0
  csrrs a1, minstreth, t1
  csrrc a2, minstreth, t2
  csrrwi a3, minstreth, 7
  csrrsi a4, minstreth, 16
  csrrci a5, minstreth, 16
  csrr a6, minstreth
  li t0, 1431655765
  li t1, 2147483649
  li t2, 4042322160
  csrrw a0, minstreth, t0
  csrrs a1, minstreth, t1
  csrrc a2, minstreth, t2
  csrrwi a3, minstreth, 14
  csrrsi a4, minstreth, 27
  csrrci a5, minstreth, 29
  csrr a6, minstreth
  li t0, 2863311530
  li t1, 252645135
  li t2, 0
  csrrw a0, minstreth, t0
  csrrs a1, minstreth, t1
  csrrc a2, minstreth, t2
  csrrwi a3, minstreth, 21
  csrrsi a4, minstreth, 6
  csrrci a5, minstreth, 10
  csrr a6, minstreth
  li t0, 305419896
  li t1, 4042322160
  li t2, 4294967295
  csrrw a0, minstreth, t0
  csrrs a1, minstreth, t1
  csrrc a2, minstreth, t2
  csrrwi a3, minstreth, 28
  csrrsi a4, minstreth, 17
  csrrci a5, minstreth, 23
  csrr a6, minstreth
  li t0, 2147483649
  li t1, 0
  li t2, 1431655765
  csrrw a0, minstreth, t0
  csrrs a1, minstreth, t1
  csrrc a2, minstreth, t2
  csrrwi a3, minstreth, 3
  csrrsi a4, minstreth, 28
  csrrci a5, minstreth, 4
  csrr a6, minstreth
  li t0, 252645135
  li t1, 4294967295
  li t2, 2863311530
  csrrw a0, minstreth, t0
  csrrs a1, minstreth, t1
  csrrc a2, minstreth, t2
  csrrwi a3, minstreth, 10
  csrrsi a4, minstreth, 7
  csrrci a5, minstreth, 17
  csrr a6, minstreth
  li t0, 4042322160
  li t1, 1431655765
  li t2, 305419896
  csrrw a0, minstreth, t0
  csrrs a1, minstreth, t1
  csrrc a2, minstreth, t2
  csrrwi a3, minstreth, 17
  csrrsi a4, minstreth, 18
  csrrci a5, minstreth, 30
  csrr a6, minstreth
  csrw mstatus, x0
  csrr a0, misa
  csrr a0, mhartid
  csrr a0, mip
  csrr a0, pmpcfg0
  csrr a0, tselect
  csrr a0, tdata1
  csrr a0, tdata2
  csrr a0, tdata3
  csrr a0, 0xF11
  csrr a0, 0xF12
  csrr a0, 0xF13
  csrr a0, 0xF15
  csrr a0, 0x3A3
  csrr a0, 0x3BF
  csrr a0, mie
  li t0, -1
  csrrw a0, mip, t0
  csrr a1, mip
  li t0, -1
  csrrw a0, pmpcfg0, t0
  csrr a1, pmpcfg0
  li t0, -1
  csrrw a0, tselect, t0
  csrr a1, tselect
  li t0, -1
  csrrw a0, tdata1, t0
  csrr a1, tdata1
  li t0, -1
  csrrw a0, tdata2, t0
  csrr a1, tdata2
  li t0, -1
  csrrw a0, 0x3A1, t0
  csrr a1, 0x3A1
  li t0, -1
  csrrw a0, 0x3B5, t0
  csrr a1, 0x3B5
  ecall
  ebreak
  li t0, 5
  csrw cycle, t0
  csrr a0, 0x7A5
  csrw mhartid, t0
  .word 0
  .word 0xFFFFFFFF
  csrsi mstatus, 8
  ecall
  csrr a0, mstatus
  csrci mstatus, 8
  li s1, 0
  li s2, 1
  mul a0, s1, s2
  mul a1, s2, s1
  mulh a0, s1, s2
  mulh a1, s2, s1
  mulhsu a0, s1, s2
  mulhsu a1, s2, s1
  mulhu a0, s1, s2
  mulhu a1, s2, s1
  div a0, s1, s2
  div a1, s2, s1
  divu a0, s1, s2
  divu a1, s2, s1
  rem a0, s1, s2
  rem a1, s2, s1
  remu a0, s1, s2
  remu a1, s2, s1
  csrr a2, mcycle
  csrr a3, minstret
  li s1, 1
  li s2, 2147483647
  mul a0, s1, s2
  mul a1, s2, s1
  mulh a0, s1, s2
  mulh a1, s2, s1
  mulhsu a0, s1, s2
  mulhsu a1, s2, s1
  mulhu a0, s1, s2
  mulhu a1, s2, s1
  div a0, s1, s2
  div a1, s2, s1
  divu a0, s1, s2
  divu a1, s2, s1
  rem a0, s1, s2
  rem a1, s2, s1
  remu a0, s1, s2
  remu a1, s2, s1
  csrr a2, mcycle
  csrr a3, minstret
  li s1, 4294967295
  li s2, 3
  mul a0, s1, s2
  mul a1, s2, s1
  mulh a0, s1, s2
  mulh a1, s2, s1
  mulhsu a0, s1, s2
  mulhsu a1, s2, s1
  mulhu a0, s1, s2
  mulhu a1, s2, s1
  div a0, s1, s2
  div a1, s2, s1
  divu a0, s1, s2
  divu a1, s2, s1
  rem a0, s1, s2
  rem a1, s2, s1
  remu a0, s1, s2
  remu a1, s2, s1
  csrr a2, mcycle
  csrr a3, minstret
  li s1, 2147483648
  li s2, 0
  mul a0, s1, s2
  mul a1, s2, s1
  mulh a0, s1, s2
  mulh a1, s2, s1
  mulhsu a0, s1, s2
  mulhsu a1, s2, s1
  mulhu a0, s1, s2
  mulhu a1, s2, s1
  div a0, s1, s2
  div a1, s2, s1
  divu a0, s1, s2
  divu a1, s2, s1
  rem a0, s1, s2
  rem a1, s2, s1
  remu a0, s1, s2
  remu a1, s2, s1
  csrr a2, mcycle
  csrr a3, minstret
  li s1, 2147483647
  li s2, 2147483648
  mul a0, s1, s2
  mul a1, s2, s1
  mulh a0, s1, s2
  mulh a1, s2, s1
  mulhsu a0, s1, s2
  mulhsu a1, s2, s1
  mulhu a0, s1, s2
  mulhu a1, s2, s1
  div a0, s1, s2
  div a1, s2, s1
  divu a0, s1, s2
  divu a1, s2, s1
  rem a0, s1, s2
  rem a1, s2, s1
  remu a0, s1, s2
  remu a1, s2, s1
  csrr a2, mcycle
  csrr a3, minstret
  li s1, 305419896
  li s2, 4275878552
  mul a0, s1, s2
  mul a1, s2, s1
  mulh a0, s1, s2
  mulh a1, s2, s1
  mulhsu a0, s1, s2
  mulhsu a1, s2, s1
  mulhu a0, s1, s2
  mulhu a1, s2, s1
  div a0, s1, s2
  div a1, s2, s1
  divu a0, s1, s2
  divu a1, s2, s1
  rem a0, s1, s2
  rem a1, s2, s1
  remu a0, s1, s2
  remu a1, s2, s1
  csrr a2, mcycle
  csrr a3, minstret
  li s1, 4275878552
  li s2, 1431655765
  mul a0, s1, s2
  mul a1, s2, s1
  mulh a0, s1, s2
  mulh a1, s2, s1
  mulhsu a0, s1, s2
  mulhsu a1, s2, s1
  mulhu a0, s1, s2
  mulhu a1, s2, s1
  div a0, s1, s2
  div a1, s2, s1
  divu a0, s1, s2
  divu a1, s2, s1
  rem a0, s1, s2
  rem a1, s2, s1
  remu a0, s1, s2
  remu a1, s2, s1
  csrr a2, mcycle
  csrr a3, minstret
  li s1, 3
  li s2, 4294967295
  mul a0, s1, s2
  mul a1, s2, s1
  mulh a0, s1, s2
  mulh a1, s2, s1
  mulhsu a0, s1, s2
  mulhsu a1, s2, s1
  mulhu a0, s1, s2
  mulhu a1, s2, s1
  div a0, s1, s2
  div a1, s2, s1
  divu a0, s1, s2
  divu a1, s2, s1
  rem a0, s1, s2
  rem a1, s2, s1
  remu a0, s1, s2
  remu a1, s2, s1
  csrr a2, mcycle
  csrr a3, minstret
  li s1, 4294967293
  li s2, 305419896
  mul a0, s1, s2
  mul a1, s2, s1
  mulh a0, s1, s2
  mulh a1, s2, s1
  mulhsu a0, s1, s2
  mulhsu a1, s2, s1
  mulhu a0, s1, s2
  mulhu a1, s2, s1
  div a0, s1, s2
  div a1, s2, s1
  divu a0, s1, s2
  divu a1, s2, s1
  rem a0, s1, s2
  rem a1, s2, s1
  remu a0, s1, s2
  remu a1, s2, s1
  csrr a2, mcycle
  csrr a3, minstret
  li s1, 1431655765
  li s2, 4294967293
  mul a0, s1, s2
  mul a1, s2, s1
  mulh a0, s1, s2
  mulh a1, s2, s1
  mulhsu a0, s1, s2
  mulhsu a1, s2, s1
  mulhu a0, s1, s2
  mulhu a1, s2, s1
  div a0, s1, s2
  div a1, s2, s1
  divu a0, s1, s2
  divu a1, s2, s1
  rem a0, s1, s2
  rem a1, s2, s1
  remu a0, s1, s2
  remu a1, s2, s1
  csrr a2, mcycle
  csrr a3, minstret
  la s3, buf
  li t0, 287454020
  sw t0, 0(s3)
  lw a0, 0(s3)
  lh a1, 0(s3)
  lhu a2, 0(s3)
  sh t0, 1(s3)
  lw a3, 0(s3)
  lw a4, 4(s3)
  li t0, 270742085
  sw t0, 1(s3)
  lw a0, 1(s3)
  lh a1, 1(s3)
  lhu a2, 1(s3)
  sh t0, 2(s3)
  lw a3, 0(s3)
  lw a4, 4(s3)
  li t0, 320876870
  sw t0, 2(s3)
  lw a0, 2(s3)
  lh a1, 2(s3)
  lhu a2, 2(s3)
  sh t0, 3(s3)
  lw a3, 0(s3)
  lw a4, 4(s3)
  li t0, 304164935
  sw t0, 3(s3)
  lw a0, 3(s3)
  lh a1, 3(s3)
  lhu a2, 3(s3)
  sh t0, 4(s3)
  lw a3, 0(s3)
  lw a4, 4(s3)
  li t0, 354826048
  sw t0, 4(s3)
  lw a0, 4(s3)
  lh a1, 4(s3)
  lhu a2, 4(s3)
  sh t0, 5(s3)
  lw a3, 0(s3)
  lw a4, 4(s3)
  li t0, 338114113
  sw t0, 5(s3)
  lw a0, 5(s3)
  lh a1, 5(s3)
  lhu a2, 5(s3)
  sh t0, 6(s3)
  lw a3, 0(s3)
  lw a4, 4(s3)
  li t0, 388248898
  sw t0, 6(s3)
  lw a0, 6(s3)
  lh a1, 6(s3)
  lhu a2, 6(s3)
  sh t0, 7(s3)
  lw a3, 0(s3)
  lw a4, 4(s3)
  li t0, 371536963
  sw t0, 7(s3)
  lw a0, 7(s3)
  lh a1, 7(s3)
  lhu a2, 7(s3)
  sh t0, 8(s3)
  lw a3, 0(s3)
  lw a4, 4(s3)
  csrr a0, mcycle
  csrr a1, minstret
# mtvec patterns (no trap is taken while mtvec holds a pattern)
  li t0, 0
  csrrw a0, mtvec, t0
  csrrs a1, mtvec, t0
  csrrc a2, mtvec, t0
  csrrwi a3, mtvec, 1
  csrr a4, mtvec
  li t0, 4294967295
  csrrw a0, mtvec, t0
  csrrs a1, mtvec, t0
  csrrc a2, mtvec, t0
  csrrwi a3, mtvec, 10
  csrr a4, mtvec
  li t0, 1431655765
  csrrw a0, mtvec, t0
  csrrs a1, mtvec, t0
  csrrc a2, mtvec, t0
  csrrwi a3, mtvec, 19
  csrr a4, mtvec
  li t0, 2863311530
  csrrw a0, mtvec, t0
  csrrs a1, mtvec, t0
  csrrc a2, mtvec, t0
  csrrwi a3, mtvec, 28
  csrr a4, mtvec
  li t0, 305419896
  csrrw a0, mtvec, t0
  csrrs a1, mtvec, t0
  csrrc a2, mtvec, t0
  csrrwi a3, mtvec, 5
  csrr a4, mtvec
  li t0, 2147483649
  csrrw a0, mtvec, t0
  csrrs a1, mtvec, t0
  csrrc a2, mtvec, t0
  csrrwi a3, mtvec, 14
  csrr a4, mtvec
  li t0, 252645135
  csrrw a0, mtvec, t0
  csrrs a1, mtvec, t0
  csrrc a2, mtvec, t0
  csrrwi a3, mtvec, 23
  csrr a4, mtvec
  li t0, 4042322160
  csrrw a0, mtvec, t0
  csrrs a1, mtvec, t0
  csrrc a2, mtvec, t0
  csrrwi a3, mtvec, 0
  csrr a4, mtvec
  li t0, 65540
  csrrw a0, mtvec, t0
  csrrs a1, mtvec, t0
  csrrc a2, mtvec, t0
  csrrwi a3, mtvec, 9
  csrr a4, mtvec
  la t6, handler
  csrw mtvec, t6
# misaligned jump targets: jalr to label+2 traps with cause 0, mtval = target
  la t0, mj0
  jalr ra, 2(t0)
  csrr a0, mtval
  csrr a1, mcause
mj0:
  nop
  nop
  nop
  nop
  nop
  la t0, mj1
  jalr ra, 6(t0)
  csrr a0, mtval
  csrr a1, mcause
mj1:
  nop
  nop
  nop
  nop
  nop
  la t0, mj2
  jalr ra, 10(t0)
  csrr a0, mtval
  csrr a1, mcause
mj2:
  nop
  nop
  nop
  nop
  nop
  la t0, mj3
  jalr ra, 14(t0)
  csrr a0, mtval
  csrr a1, mcause
mj3:
  nop
  nop
  nop
  nop
  nop
# jal/jalr link and offsets
  jal ra, jf0
  addi s4, s4, 1
  j jd0
jf0:
  addi s5, ra, 0
  jalr x0, 0(ra)
jd0:
  jal ra, jf1
  addi s4, s4, 2
  j jd1
jf1:
  addi s5, ra, 1
  jalr x0, 0(ra)
jd1:
  jal ra, jf2
  addi s4, s4, 3
  j jd2
jf2:
  addi s5, ra, 2
  jalr x0, 0(ra)
jd2:
  jal ra, jf3
  addi s4, s4, 4
  j jd3
jf3:
  addi s5, ra, 3
  jalr x0, 0(ra)
jd3:
  jal ra, jf4
  addi s4, s4, 5
  j jd4
jf4:
  addi s5, ra, 4
  jalr x0, 0(ra)
jd4:
  jal ra, jf5
  addi s4, s4, 6
  j jd5
jf5:
  addi s5, ra, 5
  jalr x0, 0(ra)
jd5:
# branches both ways on edge operands
  li s1, 0
  li s2, 0
  beq s1, s2, bt0
  addi s6, s6, 1
bt0:
  bne s1, s2, bt1
  addi s6, s6, 1
bt1:
  blt s1, s2, bt2
  addi s6, s6, 1
bt2:
  bge s1, s2, bt3
  addi s6, s6, 1
bt3:
  bltu s1, s2, bt4
  addi s6, s6, 1
bt4:
  bgeu s1, s2, bt5
  addi s6, s6, 1
bt5:
  li s1, 0
  li s2, 1
  beq s1, s2, bt6
  addi s6, s6, 1
bt6:
  bne s1, s2, bt7
  addi s6, s6, 1
bt7:
  blt s1, s2, bt8
  addi s6, s6, 1
bt8:
  bge s1, s2, bt9
  addi s6, s6, 1
bt9:
  bltu s1, s2, bt10
  addi s6, s6, 1
bt10:
  bgeu s1, s2, bt11
  addi s6, s6, 1
bt11:
  li s1, 0
  li s2, 4294967295
  beq s1, s2, bt12
  addi s6, s6, 1
bt12:
  bne s1, s2, bt13
  addi s6, s6, 1
bt13:
  blt s1, s2, bt14
  addi s6, s6, 1
bt14:
  bge s1, s2, bt15
  addi s6, s6, 1
bt15:
  bltu s1, s2, bt16
  addi s6, s6, 1
bt16:
  bgeu s1, s2, bt17
  addi s6, s6, 1
bt17:
  li s1, 0
  li s2, 2147483648
  beq s1, s2, bt18
  addi s6, s6, 1
bt18:
  bne s1, s2, bt19
  addi s6, s6, 1
bt19:
  blt s1, s2, bt20
  addi s6, s6, 1
bt20:
  bge s1, s2, bt21
  addi s6, s6, 1
bt21:
  bltu s1, s2, bt22
  addi s6, s6, 1
bt22:
  bgeu s1, s2, bt23
  addi s6, s6, 1
bt23:
  li s1, 0
  li s2, 2147483647
  beq s1, s2, bt24
  addi s6, s6, 1
bt24:
  bne s1, s2, bt25
  addi s6, s6, 1
bt25:
  blt s1, s2, bt26
  addi s6, s6, 1
bt26:
  bge s1, s2, bt27
  addi s6, s6, 1
bt27:
  bltu s1, s2, bt28
  addi s6, s6, 1
bt28:
  bgeu s1, s2, bt29
  addi s6, s6, 1
bt29:
  li s1, 1
  li s2, 0
  beq s1, s2, bt30
  addi s6, s6, 1
bt30:
  bne s1, s2, bt31
  addi s6, s6, 1
bt31:
  blt s1, s2, bt32
  addi s6, s6, 1
bt32:
  bge s1, s2, bt33
  addi s6, s6, 1
bt33:
  bltu s1, s2, bt34
  addi s6, s6, 1
bt34:
  bgeu s1, s2, bt35
  addi s6, s6, 1
bt35:
  li s1, 1
  li s2, 1
  beq s1, s2, bt36
  addi s6, s6, 1
bt36:
  bne s1, s2, bt37
  addi s6, s6, 1
bt37:
  blt s1, s2, bt38
  addi s6, s6, 1
bt38:
  bge s1, s2, bt39
  addi s6, s6, 1
bt39:
  bltu s1, s2, bt40
  addi s6, s6, 1
bt40:
  bgeu s1, s2, bt41
  addi s6, s6, 1
bt41:
  li s1, 1
  li s2, 4294967295
  beq s1, s2, bt42
  addi s6, s6, 1
bt42:
  bne s1, s2, bt43
  addi s6, s6, 1
bt43:
  blt s1, s2, bt44
  addi s6, s6, 1
bt44:
  bge s1, s2, bt45
  addi s6, s6, 1
bt45:
  bltu s1, s2, bt46
  addi s6, s6, 1
bt46:
  bgeu s1, s2, bt47
  addi s6, s6, 1
bt47:
  li s1, 1
  li s2, 2147483648
  beq s1, s2, bt48
  addi s6, s6, 1
bt48:
  bne s1, s2, bt49
  addi s6, s6, 1
bt49:
  blt s1, s2, bt50
  addi s6, s6, 1
bt50:
  bge s1, s2, bt51
  addi s6, s6, 1
bt51:
  bltu s1, s2, bt52
  addi s6, s6, 1
bt52:
  bgeu s1, s2, bt53
  addi s6, s6, 1
bt53:
  li s1, 1
  li s2, 2147483647
  beq s1, s2, bt54
  addi s6, s6, 1
bt54:
  bne s1, s2, bt55
  addi s6, s6, 1
bt55:
  blt s1, s2, bt56
  addi s6, s6, 1
bt56:
  bge s1, s2, bt57
  addi s6, s6, 1
bt57:
  bltu s1, s2, bt58
  addi s6, s6, 1
bt58:
  bgeu s1, s2, bt59
  addi s6, s6, 1
bt59:
  li s1, 4294967295
  li s2, 0
  beq s1, s2, bt60
  addi s6, s6, 1
bt60:
  bne s1, s2, bt61
  addi s6, s6, 1
bt61:
  blt s1, s2, bt62
  addi s6, s6, 1
bt62:
  bge s1, s2, bt63
  addi s6, s6, 1
bt63:
  bltu s1, s2, bt64
  addi s6, s6, 1
bt64:
  bgeu s1, s2, bt65
  addi s6, s6, 1
bt65:
  li s1, 4294967295
  li s2, 1
  beq s1, s2, bt66
  addi s6, s6, 1
bt66:
  bne s1, s2, bt67
  addi s6, s6, 1
bt67:
  blt s1, s2, bt68
  addi s6, s6, 1
bt68:
  bge s1, s2, bt69
  addi s6, s6, 1
bt69:
  bltu s1, s2, bt70
  addi s6, s6, 1
bt70:
  bgeu s1, s2, bt71
  addi s6, s6, 1
bt71:
  li s1, 4294967295
  li s2, 4294967295
  beq s1, s2, bt72
  addi s6, s6, 1
bt72:
  bne s1, s2, bt73
  addi s6, s6, 1
bt73:
  blt s1, s2, bt74
  addi s6, s6, 1
bt74:
  bge s1, s2, bt75
  addi s6, s6, 1
bt75:
  bltu s1, s2, bt76
  addi s6, s6, 1
bt76:
  bgeu s1, s2, bt77
  addi s6, s6, 1
bt77:
  li s1, 4294967295
  li s2, 2147483648
  beq s1, s2, bt78
  addi s6, s6, 1
bt78:
  bne s1, s2, bt79
  addi s6, s6, 1
bt79:
  blt s1, s2, bt80
  addi s6, s6, 1
bt80:
  bge s1, s2, bt81
  addi s6, s6, 1
bt81:
  bltu s1, s2, bt82
  addi s6, s6, 1
bt82:
  bgeu s1, s2, bt83
  addi s6, s6, 1
bt83:
  li s1, 4294967295
  li s2, 2147483647
  beq s1, s2, bt84
  addi s6, s6, 1
bt84:
  bne s1, s2, bt85
  addi s6, s6, 1
bt85:
  blt s1, s2, bt86
  addi s6, s6, 1
bt86:
  bge s1, s2, bt87
  addi s6, s6, 1
bt87:
  bltu s1, s2, bt88
  addi s6, s6, 1
bt88:
  bgeu s1, s2, bt89
  addi s6, s6, 1
bt89:
  li s1, 2147483648
  li s2, 0
  beq s1, s2, bt90
  addi s6, s6, 1
bt90:
  bne s1, s2, bt91
  addi s6, s6, 1
bt91:
  blt s1, s2, bt92
  addi s6, s6, 1
bt92:
  bge s1, s2, bt93
  addi s6, s6, 1
bt93:
  bltu s1, s2, bt94
  addi s6, s6, 1
bt94:
  bgeu s1, s2, bt95
  addi s6, s6, 1
bt95:
  li s1, 2147483648
  li s2, 1
  beq s1, s2, bt96
  addi s6, s6, 1
bt96:
  bne s1, s2, bt97
  addi s6, s6, 1
bt97:
  blt s1, s2, bt98
  addi s6, s6, 1
bt98:
  bge s1, s2, bt99
  addi s6, s6, 1
bt99:
  bltu s1, s2, bt100
  addi s6, s6, 1
bt100:
  bgeu s1, s2, bt101
  addi s6, s6, 1
bt101:
  li s1, 2147483648
  li s2, 4294967295
  beq s1, s2, bt102
  addi s6, s6, 1
bt102:
  bne s1, s2, bt103
  addi s6, s6, 1
bt103:
  blt s1, s2, bt104
  addi s6, s6, 1
bt104:
  bge s1, s2, bt105
  addi s6, s6, 1
bt105:
  bltu s1, s2, bt106
  addi s6, s6, 1
bt106:
  bgeu s1, s2, bt107
  addi s6, s6, 1
bt107:
  li s1, 2147483648
  li s2, 2147483648
  beq s1, s2, bt108
  addi s6, s6, 1
bt108:
  bne s1, s2, bt109
  addi s6, s6, 1
bt109:
  blt s1, s2, bt110
  addi s6, s6, 1
bt110:
  bge s1, s2, bt111
  addi s6, s6, 1
bt111:
  bltu s1, s2, bt112
  addi s6, s6, 1
bt112:
  bgeu s1, s2, bt113
  addi s6, s6, 1
bt113:
  li s1, 2147483648
  li s2, 2147483647
  beq s1, s2, bt114
  addi s6, s6, 1
bt114:
  bne s1, s2, bt115
  addi s6, s6, 1
bt115:
  blt s1, s2, bt116
  addi s6, s6, 1
bt116:
  bge s1, s2, bt117
  addi s6, s6, 1
bt117:
  bltu s1, s2, bt118
  addi s6, s6, 1
bt118:
  bgeu s1, s2, bt119
  addi s6, s6, 1
bt119:
  li s1, 2147483647
  li s2, 0
  beq s1, s2, bt120
  addi s6, s6, 1
bt120:
  bne s1, s2, bt121
  addi s6, s6, 1
bt121:
  blt s1, s2, bt122
  addi s6, s6, 1
bt122:
  bge s1, s2, bt123
  addi s6, s6, 1
bt123:
  bltu s1, s2, bt124
  addi s6, s6, 1
bt124:
  bgeu s1, s2, bt125
  addi s6, s6, 1
bt125:
  li s1, 2147483647
  li s2, 1
  beq s1, s2, bt126
  addi s6, s6, 1
bt126:
  bne s1, s2, bt127
  addi s6, s6, 1
bt127:
  blt s1, s2, bt128
  addi s6, s6, 1
bt128:
  bge s1, s2, bt129
  addi s6, s6, 1
bt129:
  bltu s1, s2, bt130
  addi s6, s6, 1
bt130:
  bgeu s1, s2, bt131
  addi s6, s6, 1
bt131:
  li s1, 2147483647
  li s2, 4294967295
  beq s1, s2, bt132
  addi s6, s6, 1
bt132:
  bne s1, s2, bt133
  addi s6, s6, 1
bt133:
  blt s1, s2, bt134
  addi s6, s6, 1
bt134:
  bge s1, s2, bt135
  addi s6, s6, 1
bt135:
  bltu s1, s2, bt136
  addi s6, s6, 1
bt136:
  bgeu s1, s2, bt137
  addi s6, s6, 1
bt137:
  li s1, 2147483647
  li s2, 2147483648
  beq s1, s2, bt138
  addi s6, s6, 1
bt138:
  bne s1, s2, bt139
  addi s6, s6, 1
bt139:
  blt s1, s2, bt140
  addi s6, s6, 1
bt140:
  bge s1, s2, bt141
  addi s6, s6, 1
bt141:
  bltu s1, s2, bt142
  addi s6, s6, 1
bt142:
  bgeu s1, s2, bt143
  addi s6, s6, 1
bt143:
  li s1, 2147483647
  li s2, 2147483647
  beq s1, s2, bt144
  addi s6, s6, 1
bt144:
  bne s1, s2, bt145
  addi s6, s6, 1
bt145:
  blt s1, s2, bt146
  addi s6, s6, 1
bt146:
  bge s1, s2, bt147
  addi s6, s6, 1
bt147:
  bltu s1, s2, bt148
  addi s6, s6, 1
bt148:
  bgeu s1, s2, bt149
  addi s6, s6, 1
bt149:
# M unit: full cross product of edge operands
  li s1, 0
  li s2, 0
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 0
  li s2, 1
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 0
  li s2, 4294967295
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 0
  li s2, 2147483648
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 0
  li s2, 2147483647
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 0
  li s2, 305419896
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 0
  li s2, 4275878552
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 0
  li s2, 3
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 0
  li s2, 4294967293
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 0
  li s2, 1431655765
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 0
  li s2, 2863311530
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 0
  li s2, 65535
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 1
  li s2, 0
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 1
  li s2, 1
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 1
  li s2, 4294967295
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 1
  li s2, 2147483648
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 1
  li s2, 2147483647
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 1
  li s2, 305419896
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 1
  li s2, 4275878552
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 1
  li s2, 3
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 1
  li s2, 4294967293
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 1
  li s2, 1431655765
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 1
  li s2, 2863311530
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 1
  li s2, 65535
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 4294967295
  li s2, 0
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 4294967295
  li s2, 1
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 4294967295
  li s2, 4294967295
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 4294967295
  li s2, 2147483648
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 4294967295
  li s2, 2147483647
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 4294967295
  li s2, 305419896
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 4294967295
  li s2, 4275878552
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 4294967295
  li s2, 3
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 4294967295
  li s2, 4294967293
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 4294967295
  li s2, 1431655765
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 4294967295
  li s2, 2863311530
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 4294967295
  li s2, 65535
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 2147483648
  li s2, 0
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 2147483648
  li s2, 1
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 2147483648
  li s2, 4294967295
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 2147483648
  li s2, 2147483648
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 2147483648
  li s2, 2147483647
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 2147483648
  li s2, 305419896
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 2147483648
  li s2, 4275878552
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 2147483648
  li s2, 3
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 2147483648
  li s2, 4294967293
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 2147483648
  li s2, 1431655765
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 2147483648
  li s2, 2863311530
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 2147483648
  li s2, 65535
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 2147483647
  li s2, 0
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 2147483647
  li s2, 1
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 2147483647
  li s2, 4294967295
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 2147483647
  li s2, 2147483648
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 2147483647
  li s2, 2147483647
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 2147483647
  li s2, 305419896
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 2147483647
  li s2, 4275878552
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 2147483647
  li s2, 3
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 2147483647
  li s2, 4294967293
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 2147483647
  li s2, 1431655765
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 2147483647
  li s2, 2863311530
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 2147483647
  li s2, 65535
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 305419896
  li s2, 0
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 305419896
  li s2, 1
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 305419896
  li s2, 4294967295
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 305419896
  li s2, 2147483648
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 305419896
  li s2, 2147483647
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 305419896
  li s2, 305419896
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 305419896
  li s2, 4275878552
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 305419896
  li s2, 3
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 305419896
  li s2, 4294967293
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 305419896
  li s2, 1431655765
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 305419896
  li s2, 2863311530
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 305419896
  li s2, 65535
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 4275878552
  li s2, 0
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 4275878552
  li s2, 1
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 4275878552
  li s2, 4294967295
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 4275878552
  li s2, 2147483648
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 4275878552
  li s2, 2147483647
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 4275878552
  li s2, 305419896
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 4275878552
  li s2, 4275878552
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 4275878552
  li s2, 3
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 4275878552
  li s2, 4294967293
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 4275878552
  li s2, 1431655765
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 4275878552
  li s2, 2863311530
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 4275878552
  li s2, 65535
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 3
  li s2, 0
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 3
  li s2, 1
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 3
  li s2, 4294967295
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 3
  li s2, 2147483648
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 3
  li s2, 2147483647
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 3
  li s2, 305419896
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 3
  li s2, 4275878552
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 3
  li s2, 3
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 3
  li s2, 4294967293
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 3
  li s2, 1431655765
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 3
  li s2, 2863311530
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 3
  li s2, 65535
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 4294967293
  li s2, 0
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 4294967293
  li s2, 1
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 4294967293
  li s2, 4294967295
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 4294967293
  li s2, 2147483648
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 4294967293
  li s2, 2147483647
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 4294967293
  li s2, 305419896
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 4294967293
  li s2, 4275878552
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 4294967293
  li s2, 3
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 4294967293
  li s2, 4294967293
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 4294967293
  li s2, 1431655765
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 4294967293
  li s2, 2863311530
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 4294967293
  li s2, 65535
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 1431655765
  li s2, 0
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 1431655765
  li s2, 1
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 1431655765
  li s2, 4294967295
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 1431655765
  li s2, 2147483648
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 1431655765
  li s2, 2147483647
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 1431655765
  li s2, 305419896
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 1431655765
  li s2, 4275878552
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 1431655765
  li s2, 3
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 1431655765
  li s2, 4294967293
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 1431655765
  li s2, 1431655765
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 1431655765
  li s2, 2863311530
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 1431655765
  li s2, 65535
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 2863311530
  li s2, 0
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 2863311530
  li s2, 1
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 2863311530
  li s2, 4294967295
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 2863311530
  li s2, 2147483648
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 2863311530
  li s2, 2147483647
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 2863311530
  li s2, 305419896
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 2863311530
  li s2, 4275878552
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 2863311530
  li s2, 3
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 2863311530
  li s2, 4294967293
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 2863311530
  li s2, 1431655765
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 2863311530
  li s2, 2863311530
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 2863311530
  li s2, 65535
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 65535
  li s2, 0
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 65535
  li s2, 1
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 65535
  li s2, 4294967295
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 65535
  li s2, 2147483648
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 65535
  li s2, 2147483647
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 65535
  li s2, 305419896
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 65535
  li s2, 4275878552
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 65535
  li s2, 3
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 65535
  li s2, 4294967293
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 65535
  li s2, 1431655765
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 65535
  li s2, 2863311530
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  li s1, 65535
  li s2, 65535
  mul a0, s1, s2
  mulh a0, s1, s2
  mulhsu a0, s1, s2
  mulhu a0, s1, s2
  div a0, s1, s2
  divu a0, s1, s2
  rem a0, s1, s2
  remu a0, s1, s2
  csrw mtvec, x0
  ebreak
handler:
  csrr t3, mcause
  csrr t4, mtval
  csrr t5, mepc
  addi t5, t5, 4
  csrw mepc, t5
  mret
  .align 2
buf:
  .word 0, 0, 0, 0
