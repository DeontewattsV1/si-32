"use strict";
// Seeded random RV32IM program generator. Output is assembly text for the
// Si-32 assembler, so the assembler is exercised too. Programs always halt:
// branches/jumps only go forward, loops are counted by a reserved register.
function rng(seed) {
  let a = seed >>> 0;
  return () => { a = (a + 0x6D2B79F5) >>> 0; let t = a; t = Math.imul(t ^ (t >>> 15), t | 1); t ^= t + Math.imul(t ^ (t >>> 7), t | 61); return ((t ^ (t >>> 14)) >>> 0) / 4294967296; };
}
const BASE = 0x8000;          // data region base, held in x8 (never written)
const LOOP = 9;               // x9: loop counter (only written by loop scaffolding)
function gen(seed, n = 400) {
  const r = rng(seed), ri = k => Math.floor(r() * k), pick = a => a[ri(a.length)];
  const free = []; for (let i = 1; i < 32; i++) if (i !== 8 && i !== LOOP) free.push(i);
  const rd = () => pick(free), rs = () => ri(32);
  const R = ["add", "sub", "sll", "slt", "sltu", "xor", "srl", "sra", "or", "and", "mul", "mulh", "mulhsu", "mulhu", "div", "divu", "rem", "remu"];
  const I = ["addi", "slti", "sltiu", "xori", "ori", "andi"];
  const SH = ["slli", "srli", "srai"];
  const BR = ["beq", "bne", "blt", "bge", "bltu", "bgeu"];
  const simm = () => pick([ri(4096) - 2048, ri(16) - 8, pick([-2048, 2047, -1, 0, 1])]);
  const word = () => pick([(r() * 4294967296) >>> 0, ri(256), 0xFFFFFFFF, 0x80000000, 0x7FFFFFFF, 0]);
  const L = [];
  L.push(`# random program seed=${seed}`);
  L.push(`    li x8, ${BASE}`);
  for (const x of free) L.push(`    li x${x}, ${word() | 0}`);
  let lab = 0, inLoop = 0;
  const one = (depth) => {
    const k = ri(100);
    if (k < 30) L.push(`    ${pick(R)} x${rd()}, x${rs()}, x${rs()}`);
    else if (k < 45) L.push(`    ${pick(I)} x${rd()}, x${rs()}, ${simm()}`);
    else if (k < 52) L.push(`    ${pick(SH)} x${rd()}, x${rs()}, ${ri(32)}`);
    else if (k < 55) L.push(`    lui x${rd()}, ${ri(1 << 20)}`);
    else if (k < 57) L.push(`    auipc x${rd()}, ${ri(1 << 20)}`);
    else if (k < 67) { // load
      const m = pick(["lb", "lbu", "lh", "lhu", "lw"]), al = m === "lw" ? 4 : m.startsWith("lh") ? 2 : 1;
      const off = Math.floor((ri(4096) - 2048) / al) * al;
      L.push(`    ${m} x${rd()}, ${off}(x8)`);
    } else if (k < 77) {
      const m = pick(["sb", "sh", "sw"]), al = m === "sw" ? 4 : m === "sh" ? 2 : 1;
      const off = Math.floor((ri(4096) - 2048) / al) * al;
      L.push(`    ${m} x${rs()}, ${off}(x8)`);
    } else if (k < 87) { // forward branch over 1..4 instructions
      const l = `f${lab++}`; L.push(`    ${pick(BR)} x${rs()}, x${rs()}, ${l}`);
      const m = 1 + ri(4); for (let i = 0; i < m; i++) one(depth + 1);
      L.push(`${l}:`);
    } else if (k < 90) { // jal forward, link in a random register
      const l = `j${lab++}`; L.push(`    jal x${rd()}, ${l}`); one(depth + 1); L.push(`${l}:`);
    } else if (k < 92) { // jalr forward via auipc
      const l = `r${lab++}`, t = rd();
      L.push(`    auipc x${t}, 0`); L.push(`    jalr x${rd()}, 12(x${t})`); L.push(`    addi x${rd()}, x0, 1`); L.push(`${l}:`);
    } else if (k < 95 && !inLoop && depth === 0) { // counted loop
      const l = `l${lab++}`; inLoop = 1;
      L.push(`    li x${LOOP}, ${2 + ri(8)}`); L.push(`${l}:`);
      const m = 3 + ri(10); for (let i = 0; i < m; i++) one(depth + 1);
      L.push(`    addi x${LOOP}, x${LOOP}, -1`); L.push(`    bnez x${LOOP}, ${l}`);
      inLoop = 0;
    } else L.push(`    ${pick(R)} x${rd()}, x${rs()}, x${rs()}`);
  };
  for (let i = 0; i < n; i++) one(0);
  L.push(`    ebreak`);
  // random initial contents for the data window x8-2048 .. x8+2047
  const data = new Uint8Array(4096); for (let i = 0; i < 4096; i++) data[i] = ri(256);
  return { src: L.join("\n"), data, dataAt: BASE - 2048 };
}
module.exports = { gen, rng, BASE };
