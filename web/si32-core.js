"use strict";
/* =====================================================================
   Si-32 core: a RISC-V (RV32IM) processor described as NAND gates.
   Everything below the Circuit class is built from one primitive:
   c.nand(a, b). Flip-flops are clocked storage cells.
   ===================================================================== */

const ZERO = 0, ONE = 1;            // net 0 is tied low, net 1 is tied high

class Circuit {
  constructor() {
    this.A = []; this.B = []; this.O = []; this.G = [];   // gate inputs, output, block
    this.nNets = 2;
    this.blocks = ["Glue logic"]; this.cur = 0;
    this.dffQ = []; this.dffD = []; this.dffBlk = [];
    this.hash = new Map(); this.notOf = new Map();
  }
  setBlock(name) {
    let i = this.blocks.indexOf(name);
    if (i < 0) { i = this.blocks.length; this.blocks.push(name); }
    this.cur = i;
  }
  input() { return this.nNets++; }
  // The only logic primitive. Constant inputs and duplicate gates are folded
  // away, the way a synthesis tool would.
  nand(a, b) {
    if (a === ZERO || b === ZERO) return ONE;
    if (a === ONE && b === ONE) return ZERO;
    if (a === ONE) a = b;
    if (b === ONE) b = a;
    if (a === b && this.notOf.has(a)) return this.notOf.get(a);   // NOT(NOT x) = x
    if (a > b) { const t = a; a = b; b = t; }
    const key = a * 1048576 + b;
    const hit = this.hash.get(key);
    if (hit !== undefined) return hit;
    const o = this.nNets++;
    this.A.push(a); this.B.push(b); this.O.push(o); this.G.push(this.cur);
    this.hash.set(key, o);
    if (a === b) this.notOf.set(o, a);
    return o;
  }
  dff() {
    const q = this.nNets++;
    this.dffQ.push(q); this.dffD.push(-1); this.dffBlk.push(this.cur);
    return { q, idx: this.dffQ.length - 1 };
  }
  connect(ff, d) { this.dffD[ff.idx] = d; }
  // Dead-gate elimination: keep only gates in the fan-in cone of the given
  // root nets (outputs) and of every flip-flop D input, then renumber nets
  // densely in creation order (which stays topological). Returns old->new map.
  compact(roots) {
    const live = new Uint8Array(this.nNets);
    for (const r of roots) live[r] = 1;
    for (const d of this.dffD) live[d] = 1;
    for (let i = this.O.length - 1; i >= 0; i--) if (live[this.O[i]]) { live[this.A[i]] = 1; live[this.B[i]] = 1; }
    const isGate = new Uint8Array(this.nNets); for (const o of this.O) isGate[o] = 1;
    const map = new Int32Array(this.nNets).fill(-1); let k = 0;
    for (let x = 0; x < this.nNets; x++) if (x < 2 || !isGate[x] || live[x]) map[x] = k++;
    const keep = []; for (let i = 0; i < this.O.length; i++) if (live[this.O[i]]) keep.push(i);
    this.pruned = this.O.length - keep.length;
    this.A = keep.map(i => map[this.A[i]]); this.B = keep.map(i => map[this.B[i]]);
    this.O = keep.map(i => map[this.O[i]]); this.G = keep.map(i => this.G[i]);
    this.dffQ = this.dffQ.map(q => map[q]); this.dffD = this.dffD.map(d => map[d]);
    this.nNets = k; this.hash = null; this.notOf = null;
    return map;
  }
}

/* ---------- gates made of NAND ---------- */
function NOT(c, a) { return c.nand(a, a); }
function AND(c, a, b) { return NOT(c, c.nand(a, b)); }
function OR(c, a, b) { return c.nand(NOT(c, a), NOT(c, b)); }
function XOR(c, a, b) {
  const x = c.nand(a, b);
  return c.nand(c.nand(a, x), c.nand(b, x));
}
// 2-to-1 multiplexer: s ? b : a
function MUX(c, s, a, b, ns = NOT(c, s)) {
  return c.nand(c.nand(a, ns), c.nand(b, s));
}
function muxBus(c, s, A, B) { const ns = NOT(c, s); return A.map((a, i) => MUX(c, s, a, B[i], ns)); }
function andReduce(c, xs) { while (xs.length > 1) { const n = []; for (let i = 0; i < xs.length; i += 2) n.push(i + 1 < xs.length ? AND(c, xs[i], xs[i + 1]) : xs[i]); xs = n; } return xs[0]; }
function orReduce(c, xs) { while (xs.length > 1) { const n = []; for (let i = 0; i < xs.length; i += 2) n.push(i + 1 < xs.length ? OR(c, xs[i], xs[i + 1]) : xs[i]); xs = n; } return xs[0]; }
// true when the bits spell out `value`
function match(c, bits, value) { return andReduce(c, bits.map((b, i) => ((value >> i) & 1) ? b : NOT(c, b))); }

/* ---------- arithmetic ---------- */
function halfAdder(c, a, b) {
  const x = c.nand(a, b);
  return { s: c.nand(c.nand(a, x), c.nand(b, x)), co: NOT(c, x) };
}
// The classic nine-NAND full adder
function fullAdder(c, a, b, ci) {
  const t1 = c.nand(a, b);
  const t2 = c.nand(a, t1), t3 = c.nand(t1, b);
  const s1 = c.nand(t2, t3);                 // a XOR b
  const t4 = c.nand(s1, ci);
  const t5 = c.nand(s1, t4), t6 = c.nand(t4, ci);
  return { s: c.nand(t5, t6), co: c.nand(t1, t4) };
}
// Ripple-carry adder of any width; also reports the carry into the top bit (for overflow)
function rippleAdder(c, A, B, ci) {
  const S = []; let carry = ci, cMsb = ci;
  for (let i = 0; i < A.length; i++) {
    cMsb = carry;
    const r = fullAdder(c, A[i], B[i], carry);
    S.push(r.s); carry = r.co;
  }
  return { S, co: carry, cMsb };
}
// Logarithmic barrel shifter (right). Five stages shift by 1, 2, 4, 8, 16.
function shiftRight(c, X, amount, fill) {
  let cur = X;
  for (let k = 0; k < amount.length; k++) {
    const d = 1 << k, s = amount[k], ns = NOT(c, s);
    cur = cur.map((x, i) => MUX(c, s, x, i + d < cur.length ? cur[i + d] : fill, ns));
  }
  return cur;
}
// Array multiplier, low 32 bits of A*B: AND gates make partial products,
// one row of full adders per multiplier bit.
function multiplier(c, A, B) {
  let acc = A.map(a => AND(c, a, B[0]));
  for (let i = 1; i < B.length; i++) {
    const row = [];
    for (let j = 0; j < A.length - i; j++) row.push(AND(c, A[j], B[i]));
    acc = acc.slice(0, i).concat(rippleAdder(c, acc.slice(i), row, ZERO).S);
  }
  return acc;
}
// Full 32x32 -> 64-bit unsigned array multiplier (one adder row per multiplier bit)
function fullMultiplier(c, A, B) {
  let hi = A.map(a => AND(c, a, B[0])), cy = ZERO; const out = [];
  for (let i = 1; i < B.length; i++) {
    out.push(hi[0]);
    const r = rippleAdder(c, [...hi.slice(1), cy], A.map(a => AND(c, a, B[i])), ZERO);
    hi = r.S; cy = r.co;
  }
  return [...out, ...hi, cy];
}
// Two's-complement negate when en=1 (invert, then add en with a half-adder chain)
function condNeg(c, X, en) {
  let carry = en; const out = [];
  for (const x of X) { const h = halfAdder(c, XOR(c, x, en), carry); out.push(h.s); carry = h.co; }
  return out;
}
// Restoring array divider, unsigned 32/32: one 33-bit subtract-and-select row per
// quotient bit. Division by zero gives quotient all ones, remainder = dividend.
function divider(c, N, D) {
  let R = fill(32, ZERO); const q = fill(32, ZERO); const nD = [...D.map(d => NOT(c, d)), ONE];
  for (let i = 31; i >= 0; i--) {
    const T = [N[i], ...R];                                   // (R << 1) | N[i], 33 bits
    const sub = rippleAdder(c, T, nD, ONE);                     // T - D; carry out = (T >= D)
    q[i] = sub.co;
    R = muxBus(c, sub.co, T.slice(0, 32), sub.S.slice(0, 32));
  }
  return { q, r: R };
}
// N-way bus multiplexer as a binary tree of 2-to-1 muxes
function muxN(c, buses, sel) {
  let cur = buses;
  for (let k = 0; k < sel.length; k++) {
    const s = sel[k], ns = NOT(c, s), next = [];
    for (let i = 0; i < cur.length; i += 2) next.push(cur[i].map((a, j) => MUX(c, s, a, cur[i + 1][j], ns)));
    cur = next;
  }
  return cur[0];
}
// 5-to-32 decoder with enable (one-hot write select for the register file)
function decoder5(c, sel, en) {
  const lo = [0, 1, 2, 3].map(v => match(c, sel.slice(0, 2), v));
  const hi = [0, 1, 2, 3, 4, 5, 6, 7].map(v => AND(c, match(c, sel.slice(2, 5), v), en));
  const out = [];
  for (let r = 0; r < 32; r++) out.push(AND(c, lo[r & 3], hi[r >> 2]));
  return out;
}
const fill = (n, x) => Array(n).fill(x);

/* =====================================================================
   The processor: RV32IM + minimal M-mode Zicsr. One instruction per clock,
   except: a load/store that crosses a word boundary takes 2 clocks (two bus
   accesses), and every RV32M instruction takes 34 clocks in a shared
   sequential shift-add multiplier / restoring divider. 'stall' = the current
   clock does not retire the instruction (PC and registers hold).
   ===================================================================== */
function buildCPU() {
  const c = new Circuit();
  const ffs = n => Array.from({ length: n }, () => c.dff());
  const qs = a => a.map(f => f.q);

  // ---- state (pc and x1..x31 first: the 'state' port order starts pc, x1..x31) ----
  c.setBlock("Program counter");
  const pcFF = ffs(32), pc = qs(pcFF);
  c.setBlock("Register file");
  const regFF = [null], Q = [fill(32, ZERO)];
  for (let r = 1; r < 32; r++) { const f = ffs(32); regFF.push(f); Q.push(qs(f)); }
  c.setBlock("Multiply/divide unit");
  const busyFF = c.dff(), cntFF = ffs(6), hFF = ffs(32), lFF = ffs(32);
  c.setBlock("Load/store unit");
  const maFF = c.dff(), savFF = ffs(32);
  c.setBlock("CSR file");
  const mieFF = c.dff(), mpieFF = c.dff(), tvecFF = ffs(30), epcFF = ffs(30), causeFF = ffs(32), tvalFF = ffs(32), scrFF = ffs(32);
  const cycFF = ffs(64), insFF = ffs(64), mieRFF = ffs(3), pmpFF = ffs(32);   // pmpFF = pmpaddr0          // mcycle, minstret, mie.{MSIE,MTIE,MEIE}
  const mtvecQ = [ZERO, ZERO, ...qs(tvecFF)], mepcQ = [ZERO, ZERO, ...qs(epcFF)];

  // ---- pins ----
  const instr = Array.from({ length: 32 }, () => c.input());
  const memR = Array.from({ length: 32 }, () => c.input());

  // ---- decode ----
  c.setBlock("Instruction decoder");
  const op = instr.slice(0, 7), rd = instr.slice(7, 12), f3 = instr.slice(12, 15);
  const rs1 = instr.slice(15, 20), f7 = instr.slice(25, 32);
  const isLUI = match(c, op, 0x37), isAUIPC = match(c, op, 0x17), isJAL = match(c, op, 0x6F);
  const isJALR = match(c, op, 0x67), isBR = match(c, op, 0x63), isLD = match(c, op, 0x03);
  const isST = match(c, op, 0x23), isOPI = match(c, op, 0x13), isOP = match(c, op, 0x33);
  const isSYS = match(c, op, 0x73), isFENCE = match(c, op, 0x0F);
  const f3v = v => match(c, f3, v);
  const f7z = match(c, f7, 0), f7alt = match(c, f7, 0x20), f7m = match(c, f7, 1);
  const f7lo0 = NOT(c, orReduce(c, [f7[0], f7[1], f7[2], f7[3], f7[4], f7[6]]));
  const isArith = OR(c, isOP, isOPI);
  const g = f3.map(b => AND(c, b, isArith));
  const g000 = match(c, g, 0), isSLT = match(c, g, 2), isSLTU = match(c, g, 3);
  const isLeft = match(c, g, 1), isSRx = match(c, g, 5);
  const isM = AND(c, isOP, f7m);
  const doSub = OR(c, OR(c, isBR, AND(c, AND(c, isOP, instr[30]), g000)), OR(c, isSLT, isSLTU));
  // privileged / CSR decode
  const isECALL = AND(c, isSYS, match(c, instr, 0x00000073)), isEBREAK = AND(c, isSYS, match(c, instr, 0x00100073));
  const isMRET = AND(c, isSYS, match(c, instr, 0x30200073)), isWFI = AND(c, isSYS, match(c, instr, 0x10500073));
  const isCSR = AND(c, isSYS, OR(c, f3[0], f3[1]));
  const csrA = instr.slice(20, 32), cs = v => match(c, csrA, v);
  const sMST = cs(0x300), sISA = cs(0x301), sTVEC = cs(0x305), sSCR = cs(0x340), sEPC = cs(0x341), sCAU = cs(0x342), sTVAL = cs(0x343), sHART = cs(0xF14);
  const sMIE = cs(0x304), sMIP = cs(0x344), sMCYC = cs(0xB00), sMINS = cs(0xB02), sMCYCH = cs(0xB80), sMINSH = cs(0xB82);
  const sCYC = cs(0xC00), sINS = cs(0xC02), sCYCH = cs(0xC80), sINSH = cs(0xC82);
  const sID = orReduce(c, [cs(0xF11), cs(0xF12), cs(0xF13), cs(0xF15)]);   // mvendorid marchid mimpid mconfigptr: read-only 0
  // pmpaddr0 (32-bit WARL storage, G=0); pmpcfg0-3, pmpaddr1-15 and trigger CSRs tselect/tdata1-3:
  // read 0, writes ignored (PMP entries hard-wired OFF; tdata1 type 0 = no trigger implemented)
  const sPMPA0 = cs(0x3B0);
  const sZW = orReduce(c, [match(c, csrA.slice(2), 0x3A0 >> 2), AND(c, match(c, csrA.slice(4), 0x3B), NOT(c, sPMPA0)), match(c, csrA.slice(2), 0x7A0 >> 2)]);
  const known = orReduce(c, [sPMPA0, sZW, sMST, sISA, sTVEC, sSCR, sEPC, sCAU, sTVAL, sHART, sMIE, sMIP, sMCYC, sMINS, sMCYCH, sMINSH, sCYC, sINS, sCYCH, sINSH, sID]);
  const readOnly = orReduce(c, [sHART, sCYC, sINS, sCYCH, sINSH, sID]);
  const csrWr = OR(c, match(c, f3.slice(0, 2), 1), orReduce(c, rs1));
  const bad = [
    AND(c, isJALR, orReduce(c, f3)),
    AND(c, isBR, AND(c, f3[1], NOT(c, f3[2]))),
    AND(c, isLD, AND(c, f3[1], OR(c, f3[0], f3[2]))),
    AND(c, isST, OR(c, f3[2], AND(c, f3[0], f3[1]))),
    AND(c, isOPI, AND(c, f3v(1), NOT(c, f7z))),
    AND(c, isOPI, AND(c, f3v(5), NOT(c, f7lo0))),
    AND(c, isOP, NOT(c, orReduce(c, [f7z, f7m, AND(c, f7alt, OR(c, f3v(0), f3v(5)))]))),
    AND(c, isFENCE, OR(c, f3[1], f3[2])),
    AND(c, AND(c, isSYS, NOT(c, isCSR)), NOT(c, orReduce(c, [isECALL, isEBREAK, isMRET, isWFI]))),
    AND(c, isCSR, OR(c, NOT(c, known), AND(c, readOnly, csrWr))),
  ];
  const opValid = orReduce(c, [isLUI, isAUIPC, isJAL, isJALR, isBR, isLD, isST, isOPI, isOP, isSYS, isFENCE]);
  const illegal = OR(c, NOT(c, opValid), orReduce(c, bad));

  // ---- immediates ----
  c.setBlock("Immediate generator");
  const sgn = instr[31];
  const immI = [...instr.slice(20, 32), ...fill(20, sgn)];
  const immS = [...instr.slice(7, 12), ...instr.slice(25, 32), ...fill(20, sgn)];
  const immB = [ZERO, ...instr.slice(8, 12), ...instr.slice(25, 31), instr[7], ...fill(20, sgn)];
  const immU = [...fill(12, ZERO), ...instr.slice(12, 32)];
  const immJ = [ZERO, ...instr.slice(21, 31), instr[20], ...instr.slice(12, 20), ...fill(12, sgn)];
  let imm = muxBus(c, isST, immI, immS);
  imm = muxBus(c, isBR, imm, immB);
  imm = muxBus(c, OR(c, isLUI, isAUIPC), imm, immU);
  imm = muxBus(c, isJAL, imm, immJ);

  c.setBlock("Register file");
  const rv1 = muxN(c, Q, rs1), rv2 = muxN(c, Q, instr.slice(20, 25));

  c.setBlock("ALU operand select");
  const notLUI = NOT(c, isLUI);
  const opA = muxBus(c, isAUIPC, rv1, pc).map(a => AND(c, a, notLUI));
  const opB = muxBus(c, OR(c, isOP, isBR), imm, rv2);

  c.setBlock("Adder & comparator");
  const add = rippleAdder(c, opA, opB.map(b => XOR(c, b, doSub)), doSub);
  const S = add.S;
  const V = XOR(c, add.co, add.cMsb);
  const Z = NOT(c, orReduce(c, S));
  const lt = XOR(c, S[31], V), ltu = NOT(c, add.co);

  c.setBlock("Barrel shifter");
  const arith = AND(c, instr[30], isSRx);
  const shIn = muxBus(c, isLeft, opA, [...opA].reverse());
  const shR = shiftRight(c, shIn, opB.slice(0, 5), AND(c, arith, shIn[31]));
  const shOut = muxBus(c, isLeft, shR, [...shR].reverse());

  c.setBlock("Logic unit");
  const andB = opA.map((a, i) => AND(c, a, opB[i]));
  const orB = opA.map((a, i) => OR(c, a, opB[i]));
  const xorB = opA.map((a, i) => XOR(c, a, opB[i]));
  c.setBlock("ALU result mux");
  const aluBase = muxN(c, [S, shOut, [lt, ...fill(31, ZERO)], [ltu, ...fill(31, ZERO)], xorB, shOut, orB, andB], g);

  // ---- RV32M: sequential unit, 1 load + 32 steps + 1 writeback clock ----
  c.setBlock("Multiply/divide unit");
  const busy = busyFF.q, cnt = qs(cntFF), H = qs(hFF), L = qs(lFF);
  const m0 = f3[0], m1 = f3[1], m2 = f3[2], nm0 = NOT(c, m0);
  const sgnA = AND(c, rv1[31], MUX(c, m2, XOR(c, m0, m1), nm0));
  const sgnB = AND(c, rv2[31], MUX(c, m2, AND(c, m0, NOT(c, m1)), nm0));
  const magA = condNeg(c, rv1, sgnA), magB = condNeg(c, rv2, sgnB);
  const isDiv = m2;
  const T = [L[31], ...H];                                         // (H << 1) | L[31]
  const X = muxBus(c, isDiv, [...H, ZERO], T);
  const Y = muxBus(c, isDiv, [...magA.map(a => AND(c, a, L[0])), ZERO], [...magB.map(b => NOT(c, b)), ONE]);
  const sum = rippleAdder(c, X, Y, isDiv), ge = sum.co;
  const stepH = muxBus(c, isDiv, sum.S.slice(1, 33), muxBus(c, ge, T.slice(0, 32), sum.S.slice(0, 32)));
  const stepL = muxBus(c, isDiv, [...L.slice(1), sum.S[0]], [ge, ...L.slice(0, 31)]);
  const done = AND(c, busy, cnt[5]), stallM = AND(c, isM, NOT(c, done));
  const start = AND(c, isM, NOT(c, busy)), nstart = NOT(c, start), stepping = AND(c, busy, NOT(c, cnt[5]));
  const hNext = muxBus(c, stepping, H, stepH).map(x => AND(c, x, nstart));
  const lNext = muxBus(c, start, muxBus(c, stepping, L, stepL), muxBus(c, isDiv, magB, magA));
  const cntInc = []; { let cy = ONE; for (const b of cnt) { const h = halfAdder(c, b, cy); cntInc.push(AND(c, h.s, stepping)); cy = h.co; } }
  const bZero = NOT(c, orReduce(c, rv2));
  const prod = condNeg(c, [...L, ...H], XOR(c, sgnA, sgnB));
  const quot = condNeg(c, L, AND(c, XOR(c, sgnA, sgnB), NOT(c, bZero)));
  const rem = condNeg(c, H, sgnA);
  const hi = prod.slice(32);
  const mOut = muxN(c, [prod.slice(0, 32), hi, hi, hi, quot, quot, rem, rem], f3);
  const aluOut = muxBus(c, isM, aluBase, mOut);

  // ---- load / store, with two-access misaligned support ----
  c.setBlock("Load/store unit");
  const maPh = maFF.q, sav = qs(savFF);
  const o0 = S[0], o1 = S[1];
  const isB = match(c, f3.slice(0, 2), 0), isW = f3[1], isH = AND(c, f3[0], NOT(c, f3[1]));
  const cross = AND(c, OR(c, isLD, isST), OR(c, AND(c, isH, AND(c, o0, o1)), AND(c, isW, OR(c, o0, o1))));
  const stallMA = AND(c, cross, AND(c, NOT(c, maPh), NOT(c, illegal)));
  const W = [...muxBus(c, maPh, memR, sav), ...memR];
  const V1 = muxBus(c, o1, W.slice(0, 48), W.slice(16, 64));
  const R = muxBus(c, o0, V1.slice(0, 32), V1.slice(8, 40));
  const ext = AND(c, NOT(c, f3[2]), MUX(c, isB, R[15], R[7]));
  const ld = R.map((b, i) => i < 8 ? b : i < 16 ? MUX(c, isB, b, ext) : MUX(c, isW, ext, b));
  const X0 = [...rv2, ...fill(32, ZERO)];
  const X1 = muxBus(c, o0, X0, [...fill(8, ZERO), ...X0.slice(0, 56)]);
  const X2 = muxBus(c, o1, X1, [...fill(16, ZERO), ...X1.slice(0, 48)]);
  const M0 = [ONE, OR(c, isH, isW), isW, isW, ZERO, ZERO, ZERO, ZERO];
  const M1 = muxBus(c, o0, M0, [ZERO, ...M0.slice(0, 7)]);
  const M2 = muxBus(c, o1, M1, [ZERO, ZERO, ...M1.slice(0, 6)]);
  const wd = muxBus(c, maPh, X2.slice(0, 32), X2.slice(32));
  const mask = muxBus(c, maPh, M2.slice(0, 4), M2.slice(4));
  const inc = []; { let cy = ONE; for (let i = 2; i < 32; i++) { const h = halfAdder(c, S[i], cy); inc.push(h.s); cy = h.co; } }
  const addrOut = muxBus(c, maPh, S, [ZERO, ZERO, ...inc]);
  const we = AND(c, isST, NOT(c, illegal)), re = AND(c, isLD, NOT(c, illegal));

  // ---- CSRs ----
  c.setBlock("CSR file");
  const mie = mieFF.q, mpie = mpieFF.q;
  const mst = fill(32, ZERO); mst[3] = mie; mst[7] = mpie; mst[11] = ONE; mst[12] = ONE;
  const misa = Array.from({ length: 32 }, (_, i) => (0x40001100 >>> i) & 1 ? ONE : ZERO);
  const cyc = qs(cycFF), ins = qs(insFF), mieV = fill(32, ZERO);
  mieV[3] = mieRFF[0].q; mieV[7] = mieRFF[1].q; mieV[11] = mieRFF[2].q;
  const srcs = [[sMIE, mieV], [OR(c, sMCYC, sCYC), cyc.slice(0, 32)], [OR(c, sMCYCH, sCYCH), cyc.slice(32)],
    [OR(c, sMINS, sINS), ins.slice(0, 32)], [OR(c, sMINSH, sINSH), ins.slice(32)], [sMST, mst], [sISA, misa], [sTVEC, mtvecQ], [sSCR, qs(scrFF)], [sEPC, mepcQ], [sCAU, qs(causeFF)], [sTVAL, qs(tvalFF)], [sPMPA0, qs(pmpFF)]];
  const old = Array.from({ length: 32 }, (_, i) => orReduce(c, srcs.map(([s, v]) => AND(c, s, v[i]))));
  const src = muxBus(c, f3[2], rv1, [...rs1, ...fill(27, ZERO)]);
  const isRW = match(c, f3.slice(0, 2), 1);
  const nv = old.map((o, i) => MUX(c, isRW, MUX(c, f3[0], OR(c, o, src[i]), AND(c, o, NOT(c, src[i]))), src[i]));
  const csrWE = AND(c, isCSR, AND(c, csrWr, NOT(c, illegal)));
  const wr = s => AND(c, csrWE, s);

  // ---- next PC, traps ----
  c.setBlock("PC & branch unit");
  const pc4 = [pc[0], pc[1]];
  { let carry = ONE; for (let i = 2; i < 32; i++) { const h = halfAdder(c, pc[i], carry); pc4.push(h.s); carry = h.co; } }
  const target = rippleAdder(c, pc, imm, ZERO).S;
  const base = MUX(c, f3[2], Z, MUX(c, f3[1], lt, ltu));
  const taken = AND(c, isBR, XOR(c, base, f3[0]));
  let nx = muxBus(c, OR(c, taken, isJAL), pc4, target);
  nx = muxBus(c, isJALR, nx, [ZERO, ...S.slice(1)]);
  const tgtMis = AND(c, AND(c, nx[1], orReduce(c, [taken, isJAL, isJALR])), NOT(c, illegal));
  const trap = orReduce(c, [illegal, isECALL, isEBREAK, tgtMis]);
  const tvZero = NOT(c, orReduce(c, qs(tvecFF)));
  const halt = AND(c, trap, tvZero), takeTrap = AND(c, trap, NOT(c, tvZero));
  const stall = OR(c, stallM, stallMA);
  const cause = fill(32, ZERO);
  cause[0] = OR(c, isECALL, isEBREAK); cause[1] = orReduce(c, [illegal, isECALL, isEBREAK]); cause[3] = isECALL;
  const tval = instr.map((b, i) => OR(c, AND(c, illegal, b), AND(c, tgtMis, nx[i])));
  let next = muxBus(c, isMRET, nx, mepcQ);
  next = muxBus(c, trap, next, muxBus(c, tvZero, mtvecQ, pc));
  next = muxBus(c, stall, next, pc);
  pcFF.forEach((f, i) => c.connect(f, next[i]));

  c.setBlock("CSR file");
  tvecFF.forEach((f, k) => c.connect(f, MUX(c, wr(sTVEC), f.q, nv[k + 2])));
  epcFF.forEach((f, k) => c.connect(f, MUX(c, takeTrap, MUX(c, wr(sEPC), f.q, nv[k + 2]), pc[k + 2])));
  causeFF.forEach((f, k) => c.connect(f, MUX(c, takeTrap, MUX(c, wr(sCAU), f.q, nv[k]), cause[k])));
  tvalFF.forEach((f, k) => c.connect(f, MUX(c, takeTrap, MUX(c, wr(sTVAL), f.q, nv[k]), tval[k])));
  scrFF.forEach((f, k) => c.connect(f, MUX(c, wr(sSCR), f.q, nv[k])));
  pmpFF.forEach((f, k) => c.connect(f, MUX(c, wr(sPMPA0), f.q, nv[k])));
  [3, 7, 11].forEach((b, k) => c.connect(mieRFF[k], MUX(c, wr(sMIE), mieRFF[k].q, nv[b])));
  // mcycle counts every clock, minstret every retired instruction; a CSR write wins
  const inc64 = (X, en) => { let cy = en; return X.map(x => { const h = halfAdder(c, x, cy); cy = h.co; return h.s; }); };
  const retire = NOT(c, OR(c, stall, trap));
  const counter = (F, Q, en, sLo, sHi) => {
    const nx = inc64(Q, en), wl = wr(sLo), wh = wr(sHi);
    F.forEach((f, k) => c.connect(f, k < 32 ? MUX(c, wl, MUX(c, wh, nx[k], Q[k]), nv[k]) : MUX(c, wh, MUX(c, wl, nx[k], Q[k]), nv[k - 32])));
  };
  counter(cycFF, cyc, ONE, sMCYC, sMCYCH);
  counter(insFF, ins, retire, sMINS, sMINSH);
  c.connect(mieFF, MUX(c, takeTrap, MUX(c, isMRET, MUX(c, wr(sMST), mie, nv[3]), mpie), ZERO));
  c.connect(mpieFF, MUX(c, takeTrap, MUX(c, isMRET, MUX(c, wr(sMST), mpie, nv[7]), ONE), mie));
  c.setBlock("Multiply/divide unit");
  c.connect(busyFF, stallM);
  cntFF.forEach((f, i) => c.connect(f, cntInc[i]));
  hFF.forEach((f, i) => c.connect(f, hNext[i]));
  lFF.forEach((f, i) => c.connect(f, lNext[i]));
  c.setBlock("Load/store unit");
  c.connect(maFF, stallMA);
  savFF.forEach((f, i) => c.connect(f, memR[i]));

  // ---- write back ----
  c.setBlock("Writeback");
  const regWrite = AND(c, orReduce(c, [isLUI, isAUIPC, isOP, isOPI, isLD, isJAL, isJALR, isCSR]), NOT(c, OR(c, trap, stall)));
  let wb = muxBus(c, isLD, aluOut, ld);
  wb = muxBus(c, OR(c, isJAL, isJALR), wb, pc4);
  wb = muxBus(c, isCSR, wb, old);
  c.setBlock("Register file");
  const wen = decoder5(c, rd, regWrite);
  for (let r = 1; r < 32; r++) {
    const D = muxBus(c, wen[r], Q[r], wb);
    regFF[r].forEach((f, i) => c.connect(f, D[i]));
  }

  const out = { c, pc, Q, instr, memR, addr: addrOut, wdata: wd, mask, we, re, halt, stall };
  const roots = [...addrOut, ...wd, ...mask, we, re, halt, stall];
  const Mp = c.compact(roots), m = x => Mp[x];
  for (const key of ["pc", "instr", "memR", "addr", "wdata", "mask"]) out[key] = out[key].map(m);
  out.Q = Q.map(bus => bus.map(m));
  for (const key of ["we", "re", "halt", "stall"]) out[key] = m(out[key]);
  return out;
}

/* =====================================================================
   Levelized simulator: gates were created in dependency order, so one
   pass evaluates the whole combinational network each clock. step()
   clocks until one instruction retires (or the clock halts); 'cycles'
   counts retired instructions, 'clocks' counts clock edges.
   ===================================================================== */
class GateCPU {
  constructor(bus) {
    this.bus = bus;
    this.net = buildCPU();
    const c = this.net.c;
    const n = c.A.length;
    const late = new Uint8Array(c.nNets);
    this.net.memR.forEach(x => { late[x] = 1; });
    const pre = [], post = [];
    for (let i = 0; i < n; i++) {
      if (late[c.A[i]] || late[c.B[i]]) { late[c.O[i]] = 1; post.push(i); } else pre.push(i);
    }
    if (this.net.addr.some(x => late[x])) throw new Error("address depends on memory data");
    const order = pre.concat(post);
    this.split = pre.length; this.n = n;
    const map = new Int32Array(c.nNets).fill(-1);
    map[0] = 0; map[1] = 1; let k = 2;
    for (const q of c.dffQ) map[q] = k++;
    for (const x of this.net.instr.concat(this.net.memR)) map[x] = k++;
    this.base = k;
    order.forEach((gi, i) => { map[c.O[gi]] = k + i; });
    const M = x => map[x];
    this.A = Int32Array.from(order, i => map[c.A[i]]);
    this.B = Int32Array.from(order, i => map[c.B[i]]);
    this.Gb = Uint8Array.from(order, i => c.G[i]);
    this.Q = Int32Array.from(c.dffQ, M); this.D = Int32Array.from(c.dffD, M);
    const N = this.net;
    for (const key of ["pc", "instr", "memR", "addr", "wdata", "mask"]) N[key] = N[key].map(M);
    N.Q = N.Q.map(bus => bus.map(M));
    for (const key of ["we", "re", "halt", "stall"]) N[key] = M(N[key]);
    this.nNets = k + n;
    this.tmp = new Uint8Array(this.Q.length);
    this.v = new Uint8Array(this.nNets);
    this.blocks = c.blocks;
    this.reset();
  }
  reset() { this.v.fill(0); this.v[1] = 1; this.halted = false; this.cycles = 0; this.clocks = 0; }
  get(nets) { let x = 0; const v = this.v; for (let i = nets.length - 1; i >= 0; i--) x = (x << 1) | v[nets[i]]; return x >>> 0; }
  set(nets, x) { const v = this.v; for (let i = 0; i < nets.length; i++) v[nets[i]] = (x >>> i) & 1; }
  run(lo, hi) {
    const v = this.v, A = this.A, B = this.B, base = this.base;
    for (let i = lo; i < hi; i++) v[base + i] = 1 ^ (v[A[i]] & v[B[i]]);
  }
  get pcVal() { return this.get(this.net.pc); }
  reg(r) { return r === 0 ? 0 : this.get(this.net.Q[r]); }
  clock() {
    const N = this.net, v = this.v, bus = this.bus;
    this.set(N.instr, bus.read32(this.get(N.pc)));
    this.run(0, this.split);
    const addr = this.get(N.addr);
    this.set(N.memR, v[N.re] ? bus.read32(addr) : 0);
    this.run(this.split, this.n);
    if (v[N.we]) bus.write(addr, this.get(N.wdata), this.get(N.mask));
    if (v[N.halt]) this.halted = true;
    const stall = v[N.stall];
    // rising clock edge: every flip-flop captures its D input at once
    const Qa = this.Q, Da = this.D, t = this.tmp;
    for (let k = 0; k < Qa.length; k++) t[k] = v[Da[k]];
    for (let k = 0; k < Qa.length; k++) v[Qa[k]] = t[k];
    this.clocks++;
    return stall;
  }
  step() {
    if (this.halted) return false;
    for (let k = 0; k < 64 && this.clock(); k++);    // 64: guard against a faulty netlist that never retires
    this.cycles++;
    return true;
  }
}
/* =====================================================================
   Memory bus (outside the chip): RAM, framebuffer and I/O ports
   ===================================================================== */
const MEM = { SIZE: 0x20000, FB: 0x10000, FBW: 64, FBH: 64, UART: 0x1F000, PRINT: 0x1F004, CYCLES: 0x1F008 };
class Bus {
  constructor(out) { this.mem = new Uint8Array(MEM.SIZE); this.out = out || (() => {}); this.cycles = () => 0; this.fbDirty = true; }
  load(bytes) { this.mem.fill(0); this.mem.set(bytes, 0); this.fbDirty = true; }
  read32(addr) {
    const a = (addr >>> 0) & ~3;
    if (a === MEM.CYCLES) return this.cycles() >>> 0;
    if (a + 3 >= MEM.SIZE) return 0;
    const m = this.mem;
    return (m[a] | (m[a + 1] << 8) | (m[a + 2] << 16) | (m[a + 3] << 24)) >>> 0;
  }
  write(addr, data, mask) {
    const a = (addr >>> 0) & ~3;
    if (a === MEM.UART) { for (let k = 0; k < 4; k++) if (mask & (1 << k)) { this.out(String.fromCharCode((data >>> (8 * k)) & 255)); break; } return; }
    if (a === MEM.PRINT) { if (mask === 15) this.out(String(data | 0)); return; }
    if (a + 3 >= MEM.SIZE || a >= 0x1F000) return;
    for (let k = 0; k < 4; k++) if (mask & (1 << k)) this.mem[a + k] = (data >>> (8 * k)) & 255;
    if (a >= MEM.FB && a < MEM.FB + MEM.FBW * MEM.FBH) this.fbDirty = true;
  }
}

/* =====================================================================
   Reference model: the same ISA written as ordinary software.
   The gate-level chip is checked against it, instruction by instruction.
   ===================================================================== */
class RefCPU {
  constructor(bus) { this.bus = bus; this.x = new Int32Array(32); this.reset(); }
  reset() { this.x.fill(0); this.pc = 0; this.halted = false; this.csr = { mie: 0, mpie: 0, mtvec: 0, mepc: 0, mcause: 0, mtval: 0, mscratch: 0, mieR: 0, cyc: 0n, ins: 0n, pmp: 0 }; }
  step() {
    if (this.halted) return false;
    const bus = this.bus, x = this.x, K = this.csr, pc = this.pc, ins = bus.read32(pc);
    const op = ins & 0x7F, rd = (ins >>> 7) & 31, f3 = (ins >>> 12) & 7, r1 = (ins >>> 15) & 31, r2 = (ins >>> 20) & 31, f7 = ins >>> 25;
    const a = x[r1], b = x[r2];
    const iI = ins >> 20;
    const iS = ((ins >> 25) << 5) | ((ins >>> 7) & 31);
    const iB = ((ins >> 31) << 12) | (((ins >>> 7) & 1) << 11) | (((ins >>> 25) & 63) << 5) | (((ins >>> 8) & 15) << 1);
    const iU = ins & 0xFFFFF000;
    const iJ = ((ins >> 31) << 20) | (ins & 0xFF000) | (((ins >>> 20) & 1) << 11) | (((ins >>> 21) & 1023) << 1);
    let next = (pc + 4) >>> 0, w = null, trap = null, clk = 1, wCyc = false, wIns = false;
    const ill = () => { trap = [2, ins >>> 0]; };
    const jump = t => { t >>>= 0; if (t & 2) trap = [0, t]; else next = t; };
    const alu = (f, p, q, alt) => {
      switch (f) {
        case 0: return alt ? (p - q) | 0 : (p + q) | 0;
        case 1: return p << (q & 31);
        case 2: return p < q ? 1 : 0;
        case 3: return (p >>> 0) < (q >>> 0) ? 1 : 0;
        case 4: return p ^ q;
        case 5: return alt ? p >> (q & 31) : (p >>> (q & 31)) | 0;
        case 6: return p | q;
        default: return p & q;
      }
    };
    const CSRS = [0x300, 0x301, 0x305, 0x340, 0x341, 0x342, 0x343, 0xF14, 0x304, 0x344, 0xB00, 0xB02, 0xB80, 0xB82, 0xC00, 0xC02, 0xC80, 0xC82, 0xF11, 0xF12, 0xF13, 0xF15,
      0x3A0, 0x3A1, 0x3A2, 0x3A3, 0x7A0, 0x7A1, 0x7A2, 0x7A3, ...Array.from({ length: 16 }, (_, i) => 0x3B0 + i)];
    const RO = [0xF14, 0xC00, 0xC02, 0xC80, 0xC82, 0xF11, 0xF12, 0xF13, 0xF15];
    const lo32 = v => Number(v & 0xFFFFFFFFn), hi32 = v => Number((v >> 32n) & 0xFFFFFFFFn);
    const rdCsr = n => n === 0x300 ? (K.mie << 3) | (K.mpie << 7) | 0x1800 : n === 0x301 ? 0x40001100 : n === 0x305 ? K.mtvec : n === 0x340 ? K.mscratch
      : n === 0x341 ? K.mepc : n === 0x342 ? K.mcause : n === 0x343 ? K.mtval : n === 0x304 ? K.mieR : n === 0x3B0 ? K.pmp
      : n === 0xB00 || n === 0xC00 ? lo32(K.cyc) : n === 0xB80 || n === 0xC80 ? hi32(K.cyc)
      : n === 0xB02 || n === 0xC02 ? lo32(K.ins) : n === 0xB82 || n === 0xC82 ? hi32(K.ins) : 0;
    switch (op) {
      case 0x37: w = iU | 0; break;
      case 0x17: w = (pc + iU) | 0; break;
      case 0x6F: jump(pc + iJ); if (!trap) w = (pc + 4) | 0; break;
      case 0x67: if (f3) { ill(); break; } jump((a + iI) & ~1); if (!trap) w = (pc + 4) | 0; break;
      case 0x63: {
        if (f3 === 2 || f3 === 3) { ill(); break; }
        const c = [a === b, a !== b, false, false, a < b, a >= b, (a >>> 0) < (b >>> 0), (a >>> 0) >= (b >>> 0)][f3];
        if (c) jump(pc + iB); break;
      }
      case 0x03: {
        if (f3 === 3 || f3 >= 6) { ill(); break; }
        const ad = (a + iI) >>> 0, o = ad & 3, sz = f3 & 3, sx = !(f3 & 4);
        const cross = (sz === 1 && o === 3) || (sz === 2 && o !== 0);
        if (cross) clk = 2;
        const lo = bus.read32(ad);
        const v = cross ? Number(((BigInt(bus.read32(((ad & ~3) + 4) >>> 0)) << 32n) | BigInt(lo)) >> BigInt(8 * o) & 0xFFFFFFFFn) : lo >>> (8 * o);
        if (sz === 0) w = sx ? (v << 24) >> 24 : v & 255;
        else if (sz === 1) w = sx ? (v << 16) >> 16 : v & 0xFFFF;
        else w = v | 0;
        break;
      }
      case 0x23: {
        if (f3 >= 3) { ill(); break; }
        const ad = (a + iS) >>> 0, o = ad & 3, sz = f3 & 3;
        const m = [1, 3, 15][sz] << o, d = BigInt(b >>> 0) << BigInt(8 * o);
        bus.write(ad, Number(d & 0xFFFFFFFFn), m & 15);
        if (m > 15) clk = 2;
        if (m > 15) bus.write(((ad & ~3) + 4) >>> 0, Number(d >> 32n), m >> 4);
        break;
      }
      case 0x13:
        if ((f3 === 1 && f7 !== 0) || (f3 === 5 && (f7 & ~0x20) !== 0)) { ill(); break; }
        w = alu(f3, a, f3 === 1 || f3 === 5 ? iI & 31 : iI, f3 === 5 && (ins >>> 30) & 1); break;
      case 0x33:
        if (f7 === 1) {
          clk = 34;
          const ua = BigInt(a >>> 0), ub = BigInt(b >>> 0), sa = BigInt(a), sb = BigInt(b);
          const hi = v => Number(BigInt.asIntN(32, v >> 32n));
          switch (f3) {
            case 0: w = Math.imul(a, b); break;
            case 1: w = hi(sa * sb); break;
            case 2: w = hi(sa * ub); break;
            case 3: w = hi(ua * ub); break;
            case 4: w = b === 0 ? -1 : (a === -2147483648 && b === -1) ? a : Number(sa / sb) | 0; break;
            case 5: w = b === 0 ? -1 : ((a >>> 0) / (b >>> 0)) | 0; break;
            case 6: w = b === 0 ? a : (a === -2147483648 && b === -1) ? 0 : Number(sa % sb) | 0; break;
            default: w = b === 0 ? a : ((a >>> 0) % (b >>> 0)) | 0; break;
          }
        } else if (f7 === 0 || (f7 === 0x20 && (f3 === 0 || f3 === 5))) w = alu(f3, a, b, (ins >>> 30) & 1);
        else ill();
        break;
      case 0x0F: if (f3 > 1) ill(); break;
      case 0x73: {
        if ((f3 & 3) === 0) {
          const u = ins >>> 0;
          if (u === 0x00000073) trap = [11, 0];
          else if (u === 0x00100073) trap = [3, 0];
          else if (u === 0x30200073) { next = K.mepc >>> 0; K.mie = K.mpie; K.mpie = 1; }
          else if (u !== 0x10500073) ill();
          break;
        }
        const n = ins >>> 20, wr = (f3 & 3) === 1 || r1 !== 0;
        if (!CSRS.includes(n) || (RO.includes(n) && wr)) { ill(); break; }
        const old = rdCsr(n) | 0, src = f3 & 4 ? r1 : a;
        const nv = ((f3 & 3) === 1 ? src : (f3 & 3) === 2 ? old | src : old & ~src) >>> 0;
        if (wr) {
          if (n === 0x300) { K.mie = (nv >>> 3) & 1; K.mpie = (nv >>> 7) & 1; }
          else if (n === 0x305) K.mtvec = (nv & ~3) >>> 0;
          else if (n === 0x341) K.mepc = (nv & ~3) >>> 0;
          else if (n === 0x304) K.mieR = nv & 0x888;
          else if (n === 0x3B0) K.pmp = nv >>> 0;
          else if (n === 0xB00) { K.cyc = (K.cyc & 0xFFFFFFFF00000000n) | BigInt(nv); wCyc = true; }
          else if (n === 0xB80) { K.cyc = (K.cyc & 0xFFFFFFFFn) | (BigInt(nv) << 32n); wCyc = true; }
          else if (n === 0xB02) { K.ins = (K.ins & 0xFFFFFFFF00000000n) | BigInt(nv); wIns = true; }
          else if (n === 0xB82) { K.ins = (K.ins & 0xFFFFFFFFn) | (BigInt(nv) << 32n); wIns = true; }
          else if (n === 0x340) K.mscratch = nv; else if (n === 0x342) K.mcause = nv; else if (n === 0x343) K.mtval = nv;
        }
        w = old; break;
      }
      default: ill(); break;
    }
    if (trap) {
      w = null;
      if (K.mtvec === 0) { this.halted = true; next = pc; }
      else { K.mepc = pc; K.mcause = trap[0] >>> 0; K.mtval = trap[1] >>> 0; K.mpie = K.mie; K.mie = 0; next = K.mtvec; }
    }
    if (!wCyc) K.cyc = (K.cyc + BigInt(clk)) & 0xFFFFFFFFFFFFFFFFn;
    if (!wIns && !trap) K.ins = (K.ins + 1n) & 0xFFFFFFFFFFFFFFFFn;
    if (w !== null && rd) x[rd] = w;
    this.pc = next;
    return true;
  }
}
/* =====================================================================
   Assembler (RV32I + MUL, common pseudo-instructions)
   ===================================================================== */
const REGNAMES = ["zero", "ra", "sp", "gp", "tp", "t0", "t1", "t2", "s0", "s1", "a0", "a1", "a2", "a3", "a4", "a5", "a6", "a7", "s2", "s3", "s4", "s5", "s6", "s7", "s8", "s9", "s10", "s11", "t3", "t4", "t5", "t6"];
function assemble(src) {
  const lines = src.split("\n");
  const errors = [], syms = Object.create(null), out = [];
  const lineOf = new Map();
  const R = { add: [0, 0], sub: [0, 32], sll: [1, 0], slt: [2, 0], sltu: [3, 0], xor: [4, 0], srl: [5, 0], sra: [5, 32], or: [6, 0], and: [7, 0], mul: [0, 1], mulh: [1, 1], mulhsu: [2, 1], mulhu: [3, 1], div: [4, 1], divu: [5, 1], rem: [6, 1], remu: [7, 1] };
  const I = { addi: 0, slti: 2, sltiu: 3, xori: 4, ori: 6, andi: 7 };
  const SH = { slli: [1, 0], srli: [5, 0], srai: [5, 32] };
  const LD = { lb: 0, lh: 1, lw: 2, lbu: 4, lhu: 5 }, ST = { sb: 0, sh: 1, sw: 2 };
  const BR = { beq: 0, bne: 1, blt: 4, bge: 5, bltu: 6, bgeu: 7 };
  const BRSWAP = { bgt: "blt", ble: "bge", bgtu: "bltu", bleu: "bgeu" };
  const BRZ = { beqz: ["beq", 0], bnez: ["bne", 0], bltz: ["blt", 0], bgez: ["bge", 0], blez: ["bge", 1], bgtz: ["blt", 1] };

  function stripComment(s) {
    let q = null;
    for (let i = 0; i < s.length; i++) {
      const ch = s[i];
      if (q) { if (ch === "\\") i++; else if (ch === q) q = null; continue; }
      if (ch === '"' || ch === "'") q = ch;
      else if (ch === "#" || (ch === "/" && s[i + 1] === "/")) return s.slice(0, i);
    }
    return s;
  }
  function splitArgs(s) {
    const r = []; let cur = "", q = null;
    for (let i = 0; i < s.length; i++) {
      const ch = s[i];
      if (q) { cur += ch; if (ch === "\\") { cur += s[++i] || ""; } else if (ch === q) q = null; continue; }
      if (ch === '"' || ch === "'") { q = ch; cur += ch; continue; }
      if (ch === ",") { r.push(cur.trim()); cur = ""; continue; }
      cur += ch;
    }
    if (cur.trim() !== "" || r.length) r.push(cur.trim());
    return r;
  }
  const unesc = s => s.replace(/\\(.)/g, (m, ch) => ({ n: "\n", t: "\t", "0": "\0", r: "\r" }[ch] ?? ch));
  function reg(t) {
    t = t.trim().toLowerCase();
    if (t === "fp") return 8;
    let i = REGNAMES.indexOf(t);
    if (i >= 0) return i;
    const m = /^x(\d+)$/.exec(t);
    if (m && +m[1] < 32) return +m[1];
    throw new Error(`unknown register "${t}"`);
  }
  function value(t, strict) {
    t = t.trim();
    if (!t) throw new Error("missing value");
    if (/^'(\\.|.)'$/.test(t)) return unesc(t.slice(1, -1)).charCodeAt(0);
    const parts = t.replace(/\s+/g, "").match(/[+-]?[^+-]+/g);
    if (!parts) throw new Error(`bad expression "${t}"`);
    let total = 0;
    for (let p of parts) {
      let sign = 1;
      if (p[0] === "-") { sign = -1; p = p.slice(1); } else if (p[0] === "+") p = p.slice(1);
      let v;
      if (/^0x[0-9a-f]+$/i.test(p)) v = parseInt(p.slice(2), 16);
      else if (/^0b[01]+$/i.test(p)) v = parseInt(p.slice(2), 2);
      else if (/^\d+$/.test(p)) v = parseInt(p, 10);
      else if (/^'(\\.|.)'$/.test(p)) v = unesc(p.slice(1, -1)).charCodeAt(0);
      else if (/^[A-Za-z_.][\w.]*$/.test(p)) {
        if (p in syms) v = syms[p];
        else if (strict) throw new Error(`undefined symbol "${p}"`);
        else return null;
      } else throw new Error(`bad value "${p}"`);
      total += sign * v;
    }
    return total;
  }
  let FINAL = false;
  const val = t => { const v = value(t, FINAL); return v === null ? 0 : v; };
  const fitsI = v => v >= -2048 && v <= 2047;
  function liParts(v) {
    v |= 0;
    if (fitsI(v)) return [null, v];
    const lo = ((v & 0xFFF) ^ 0x800) - 0x800;
    return [((v - lo) >>> 12) & 0xFFFFF, lo];
  }
  // encoders
  const encR = (f7, r2, r1, f3, rd, op) => ((f7 << 25) | (r2 << 20) | (r1 << 15) | (f3 << 12) | (rd << 7) | op) >>> 0;
  const encI = (imm, r1, f3, rd, op) => { if (!fitsI(imm)) throw new Error(`immediate ${imm} out of range (−2048…2047)`); return (((imm & 0xFFF) << 20) | (r1 << 15) | (f3 << 12) | (rd << 7) | op) >>> 0; };
  const encS = (imm, r2, r1, f3) => { if (!fitsI(imm)) throw new Error(`offset ${imm} out of range`); return ((((imm >> 5) & 127) << 25) | (r2 << 20) | (r1 << 15) | (f3 << 12) | ((imm & 31) << 7) | 0x23) >>> 0; };
  const encB = (off, r1, r2, f3) => {
    if (off & 1 || off < -4096 || off > 4094) throw new Error(`branch target out of range (${off} bytes)`);
    return ((((off >> 12) & 1) << 31) | (((off >> 5) & 63) << 25) | (r2 << 20) | (r1 << 15) | (f3 << 12) | (((off >> 1) & 15) << 8) | (((off >> 11) & 1) << 7) | 0x63) >>> 0;
  };
  const encU = (imm, rd, op) => (((imm & 0xFFFFF) << 12) | (rd << 7) | op) >>> 0;
  const encJ = (off, rd) => {
    if (off & 1 || off < -(1 << 20) || off >= (1 << 20)) throw new Error("jump target out of range");
    return ((((off >> 20) & 1) << 31) | (((off >> 1) & 1023) << 21) | (((off >> 11) & 1) << 20) | (((off >> 12) & 255) << 12) | (rd << 7) | 0x6F) >>> 0;
  };
  const CSRN = { mie: 0x304, mip: 0x344, mcycle: 0xB00, minstret: 0xB02, mcycleh: 0xB80, minstreth: 0xB82, cycle: 0xC00, instret: 0xC02, cycleh: 0xC80, instreth: 0xC82, mstatus: 0x300, misa: 0x301, mtvec: 0x305, mscratch: 0x340, mepc: 0x341, mcause: 0x342, mtval: 0x343, mhartid: 0xF14, pmpcfg0: 0x3A0, pmpaddr0: 0x3B0, tselect: 0x7A0, tdata1: 0x7A1, tdata2: 0x7A2, tdata3: 0x7A3 };
  const CSRI = { csrrw: 1, csrrs: 2, csrrc: 3, csrrwi: 5, csrrsi: 6, csrrci: 7 };
  const csrNum = t => { t = t.trim().toLowerCase(); return t in CSRN ? CSRN[t] : val(t) & 0xFFF; };
  const encCSR = (f3, rd, csr, s) => ((csr << 20) | (s << 15) | (f3 << 12) | (rd << 7) | 0x73) >>> 0;
  function memArg(t) {
    const m = /^(.*)\((\s*\w+\s*)\)$/.exec(t.trim());
    if (!m) throw new Error(`expected offset(register), got "${t}"`);
    return [m[1].trim() === "" ? 0 : val(m[1]), reg(m[2])];
  }

  // returns list of words (pass 2) or count (pass 1)
  function instr(mn, a, pc, final) {
    const need = n => { if (a.length !== n) throw new Error(`${mn} takes ${n} operand${n === 1 ? "" : "s"}`); };
    const tgt = t => { const v = value(t, final); return v === null ? 0 : v - pc; };
    if (mn in CSRI) { need(3); const f = CSRI[mn]; return [encCSR(f, reg(a[0]), csrNum(a[1]), f & 4 ? val(a[2]) & 31 : reg(a[2]))]; }
    if (mn in R) { need(3); const [f3, f7] = R[mn]; return [encR(f7, reg(a[2]), reg(a[1]), f3, reg(a[0]), 0x33)]; }
    if (mn in I) { need(3); return [encI(val(a[2]), reg(a[1]), I[mn], reg(a[0]), 0x13)]; }
    if (mn in SH) { need(3); const s = val(a[2]); if (s < 0 || s > 31) throw new Error("shift amount must be 0…31"); return [encI(s | (SH[mn][1] << 5), reg(a[1]), SH[mn][0], reg(a[0]), 0x13)]; }
    if (mn in LD) { need(2); const [o, r] = memArg(a[1]); return [encI(o, r, LD[mn], reg(a[0]), 0x03)]; }
    if (mn in ST) { need(2); const [o, r] = memArg(a[1]); return [encS(o, reg(a[0]), r, ST[mn])]; }
    if (mn in BR) { need(3); return [encB(final ? tgt(a[2]) : 0, reg(a[0]), reg(a[1]), BR[mn])]; }
    if (mn in BRSWAP) { need(3); return [encB(final ? tgt(a[2]) : 0, reg(a[1]), reg(a[0]), BR[BRSWAP[mn]])]; }
    if (mn in BRZ) { need(2); const [b, swap] = BRZ[mn]; const r = reg(a[0]); return [encB(final ? tgt(a[1]) : 0, swap ? 0 : r, swap ? r : 0, BR[b])]; }
    switch (mn) {
      case "lui": need(2); return [encU(val(a[1]), reg(a[0]), 0x37)];
      case "auipc": need(2); return [encU(val(a[1]), reg(a[0]), 0x17)];
      case "jal": if (a.length === 1) return [encJ(final ? tgt(a[0]) : 0, 1)]; need(2); return [encJ(final ? tgt(a[1]) : 0, reg(a[0]))];
      case "jalr":
        if (a.length === 1) return [encI(0, reg(a[0]), 0, 1, 0x67)];
        if (a.length === 2) { const [o, r] = memArg(a[1]); return [encI(o, r, 0, reg(a[0]), 0x67)]; }
        need(3); return [encI(val(a[2]), reg(a[1]), 0, reg(a[0]), 0x67)];
      case "j": need(1); return [encJ(final ? tgt(a[0]) : 0, 0)];
      case "call": need(1); return [encJ(final ? tgt(a[0]) : 0, 1)];
      case "jr": need(1); return [encI(0, reg(a[0]), 0, 0, 0x67)];
      case "ret": need(0); return [encI(0, 1, 0, 0, 0x67)];
      case "nop": need(0); return [encI(0, 0, 0, 0, 0x13)];
      case "mv": need(2); return [encI(0, reg(a[1]), 0, reg(a[0]), 0x13)];
      case "not": need(2); return [encI(-1, reg(a[1]), 4, reg(a[0]), 0x13)];
      case "neg": need(2); return [encR(32, reg(a[1]), 0, 0, reg(a[0]), 0x33)];
      case "seqz": need(2); return [encI(1, reg(a[1]), 3, reg(a[0]), 0x13)];
      case "snez": need(2); return [encR(0, reg(a[1]), 0, 3, reg(a[0]), 0x33)];
      case "li": {
        need(2);
        let v;
        try { v = value(a[1], true); } catch (e) { throw new Error(/undefined/.test(e.message) ? e.message + " (li needs a constant defined above it; use la for labels)" : e.message); }
        const rd = reg(a[0]);
        if (v < -2147483648 || v > 4294967295) throw new Error("value does not fit in 32 bits");
        const [hi, lo] = liParts(v);
        if (hi === null) return [encI(lo, 0, 0, rd, 0x13)];
        return lo ? [encU(hi, rd, 0x37), encI(lo, rd, 0, rd, 0x13)] : [encU(hi, rd, 0x37)];
      }
      case "la": {
        need(2);
        const v = value(a[1], final), rd = reg(a[0]);
        const [hi, lo] = liParts(v === null ? 0 : v);
        return [encU(hi === null ? 0 : hi, rd, 0x37), encI(lo, rd, 0, rd, 0x13)];
      }
      case "mret": need(0); return [0x30200073];
      case "wfi": need(0); return [0x10500073];
      case "csrr": need(2); return [encCSR(2, reg(a[0]), csrNum(a[1]), 0)];
      case "csrw": need(2); return [encCSR(1, 0, csrNum(a[0]), reg(a[1]))];
      case "csrs": need(2); return [encCSR(2, 0, csrNum(a[0]), reg(a[1]))];
      case "csrc": need(2); return [encCSR(3, 0, csrNum(a[0]), reg(a[1]))];
      case "csrwi": need(2); return [encCSR(5, 0, csrNum(a[0]), val(a[1]) & 31)];
      case "csrsi": need(2); return [encCSR(6, 0, csrNum(a[0]), val(a[1]) & 31)];
      case "csrci": need(2); return [encCSR(7, 0, csrNum(a[0]), val(a[1]) & 31)];
      case "ecall": need(0); return [0x00000073];
      case "ebreak": need(0); return [0x00100073];
      case "fence": return [0x0FF0000F];
    }
    throw new Error(`unknown instruction "${mn}"`);
  }

  function passes(final) {
    FINAL = final;
    let pc = 0; const bytes = [];
    const emit8 = b => { bytes[pc] = b & 255; pc++; };
    for (let ln = 0; ln < lines.length; ln++) {
      let s = stripComment(lines[ln]).trim();
      try {
        let m;
        while ((m = /^([A-Za-z_.][\w.]*)\s*:/.exec(s))) {
          if (!final) { if (m[1] in syms) throw new Error(`label "${m[1]}" defined twice`); syms[m[1]] = pc; }
          s = s.slice(m[0].length).trim();
        }
        if (!s) continue;
        const sp = s.search(/\s/);
        const mn = (sp < 0 ? s : s.slice(0, sp)).toLowerCase();
        const rest = sp < 0 ? "" : s.slice(sp + 1).trim();
        const args = rest ? splitArgs(rest) : [];
        if (mn[0] === ".") {
          switch (mn) {
            case ".equ": case ".set": if (!final) syms[args[0]] = value(args[1], true); break;
            case ".text": case ".data": case ".globl": case ".global": case ".section": break;
            case ".word": args.forEach(t => { const v = final ? value(t, true) : 0; for (let k = 0; k < 4; k++) emit8(v >>> (8 * k)); }); break;
            case ".half": args.forEach(t => { const v = final ? value(t, true) : 0; emit8(v); emit8(v >>> 8); }); break;
            case ".byte": args.forEach(t => emit8(final ? value(t, true) : 0)); break;
            case ".string": case ".asciz": case ".ascii": {
              const mm = /^"((?:\\.|[^"\\])*)"$/.exec(rest);
              if (!mm) throw new Error("expected a quoted string");
              for (const ch of unesc(mm[1])) emit8(ch.charCodeAt(0));
              if (mn !== ".ascii") emit8(0);
              break;
            }
            case ".zero": case ".space": { const n = value(args[0], true); for (let k = 0; k < n; k++) emit8(0); break; }
            case ".align": { const n = 1 << value(args[0], true); while (pc % n) emit8(0); break; }
            default: throw new Error(`unknown directive "${mn}"`);
          }
          continue;
        }
        if (pc & 3) throw new Error("instruction is not word-aligned (add .align 2)");
        const words = instr(mn, args, pc, final);
        for (const w of words) { if (final) lineOf.set(pc, ln); for (let k = 0; k < 4; k++) emit8(w >>> (8 * k)); }
      } catch (e) {
        errors.push({ line: ln + 1, msg: e.message });
      }
      if (pc > 0xF000) { errors.push({ line: ln + 1, msg: "program is larger than 60 KiB" }); break; }
    }
    return bytes;
  }
  passes(false);
  if (errors.length) return { errors, bytes: null };
  const bytes = passes(true);
  const img = new Uint8Array(bytes.length);
  bytes.forEach((b, i) => { img[i] = b || 0; });
  return { errors, bytes: img, lineOf, syms, lines };
}

if (typeof module !== "undefined") module.exports = { Circuit, buildCPU, GateCPU, Bus, RefCPU, assemble, MEM, REGNAMES, fullAdder, rippleAdder, shiftRight, multiplier, fullMultiplier, divider, condNeg, muxN, NOT, AND, OR, XOR, MUX };
