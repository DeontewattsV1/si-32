"use strict";
// Lockstep harness: gate-level Si-32 vs the software reference model.
// Every instruction: PC and all 31 registers must match. At halt: every byte
// of RAM and the console output must match.
const S = require("../web/si32-core.js");

function makeImage(bytes, extra) {
  const img = new Uint8Array(S.MEM.SIZE);
  img.set(bytes, 0);
  if (extra) img.set(extra.data, extra.dataAt);
  return img;
}
function loadBus(bus, img) { bus.mem.set(img); bus.fbDirty = true; }

// Step-hash of architectural state (pc + x1..x31), FNV-1a 32-bit over LE words.
function stateHash(pc, regs) {
  let h = 0x811c9dc5;
  const mix = w => { for (let k = 0; k < 4; k++) { h ^= (w >>> (8 * k)) & 255; h = Math.imul(h, 0x01000193) >>> 0; } };
  mix(pc >>> 0); for (let r = 1; r < 32; r++) mix(regs[r] >>> 0);
  return h >>> 0;
}

function run(img, opts = {}) {
  const max = opts.max || 5e6;
  let outG = "", outR = "";
  const bg = new S.Bus(s => { outG += s; }), br = new S.Bus(s => { outR += s; });
  loadBus(bg, img); loadBus(br, img);
  const G = new S.GateCPU(bg), R = new S.RefCPU(br);
  if (opts.mutate) opts.mutate(G);
  let n = 0; bg.cycles = () => G.cycles; br.cycles = () => n;
  const trace = opts.trace ? [] : null;
  let mismatch = null, refError = null;
  const t0 = process.hrtime.bigint();
  while (!R.halted && n < max) {
    if (!opts.refOnly) G.step();
    try { R.step(); } catch (e) { refError = e.message; break; }
    n++;
    if (trace) { const regs = Array.from(R.x); trace.push(R.pc >>> 0, stateHash(R.pc, regs)); }
    if (opts.refOnly) continue;
    if (G.pcVal !== (R.pc >>> 0)) { mismatch = `PC differs after ${n} instructions: gate ${G.pcVal.toString(16)} ref ${(R.pc >>> 0).toString(16)}`; break; }
    for (let r = 1; r < 32; r++) if ((G.reg(r) | 0) !== R.x[r]) { mismatch = `x${r} differs after ${n} instructions`; break; }
    if (mismatch) break;
  }
  const ms = Number(process.hrtime.bigint() - t0) / 1e6;
  if (refError) mismatch = "reference model stopped: " + refError;
  else if (!mismatch && !opts.refOnly) {
    if (G.halted !== R.halted) mismatch = "halt state differs";
    else if (Buffer.compare(Buffer.from(bg.mem), Buffer.from(br.mem)) !== 0) {
      let i = 0; while (bg.mem[i] === br.mem[i]) i++; mismatch = `memory differs at 0x${i.toString(16)}`;
    } else if (outG !== outR) mismatch = "console output differs";
  }
  return { n, refError, halted: R.halted, mismatch, ms, out: outR, ref: R, refBus: br, gate: opts.refOnly ? null : G, trace };
}
module.exports = { run, makeImage, stateHash, S };
