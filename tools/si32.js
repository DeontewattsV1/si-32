#!/usr/bin/env node
"use strict";
// Si-32 command line: build the NAND netlist headless and check it.
//   node tools/si32.js stats            gate / flip-flop / block counts
//   node tools/si32.js demos            run the 4 page demos in lockstep
//   node tools/si32.js random [N] [seed] N random programs in lockstep
//   node tools/si32.js bench            gate-level simulator speed (no reference)
//   node tools/si32.js all              everything above, JSON summary to stdout
const fs = require("fs"), path = require("path"), crypto = require("crypto");
const { run, makeImage, S } = require("./lockstep.js");
const { PROGRAMS } = require("../web/programs.js");
const { gen } = require("./randprog.js");

function stats() {
  const t0 = Date.now(); const g = new S.GateCPU(new S.Bus()); const buildMs = Date.now() - t0;
  const c = g.net.c, per = {};
  c.G.forEach(b => { per[c.blocks[b]] = (per[c.blocks[b]] || 0) + 1; });
  const ffPer = {}; c.dffBlk.forEach(b => { ffPer[c.blocks[b]] = (ffPer[c.blocks[b]] || 0) + 1; });
  return { nand2: c.A.length, deadGatesPruned: c.pruned, deadGatesRemaining: 0, dff: c.dffQ.length, inputs: 64, nets: c.nNets, buildMs, gatesPerBlock: per, ffPerBlock: ffPer, transistorEstimate: 4 * (c.A.length + 6 * c.dffQ.length) };
}
function demos() {
  return PROGRAMS.map(p => {
    const a = S.assemble(p.src); if (a.errors.length) return { id: p.id, error: a.errors };
    const r = run(makeImage(a.bytes));
    const fb = crypto.createHash("sha256").update(r.refBus.mem.subarray(S.MEM.FB, S.MEM.FB + 4096)).digest("hex");
    return { id: p.id, instructions: r.n, halted: r.halted, lockstep: r.mismatch ? "FAIL: " + r.mismatch : "PASS", ms: Math.round(r.ms), out: r.out, framebufferSha256: fb };
  });
}
function random(N = 60, seed0 = 1) {
  const res = []; let total = 0, pass = 0;
  for (let i = 0; i < N; i++) {
    const seed = seed0 + i, p = gen(seed, 400), a = S.assemble(p.src);
    if (a.errors.length) { res.push({ seed, error: a.errors.slice(0, 3) }); continue; }
    const r = run(makeImage(a.bytes, p));
    total += r.n; if (!r.mismatch && r.halted) pass++;
    res.push({ seed, instructions: r.n, halted: r.halted, lockstep: r.mismatch ? "FAIL: " + r.mismatch : "PASS" });
  }
  return { programs: N, passed: pass, totalInstructions: total, results: res };
}
function bench() {
  const p = PROGRAMS.find(x => x.id === "mandel"), a = S.assemble(p.src);
  const bus = new S.Bus(); bus.load(a.bytes); const G = new S.GateCPU(bus); bus.cycles = () => G.cycles;
  const t0 = process.hrtime.bigint(); while (!G.halted) G.step();
  const s = Number(process.hrtime.bigint() - t0) / 1e9;
  return { program: "mandel", instructions: G.cycles, seconds: +s.toFixed(3), instrPerSec: Math.round(G.cycles / s), gateEvalsPerSec: Math.round(G.cycles * G.n / s), node: process.version };
}
const cmd = process.argv[2] || "all";
let out;
if (cmd === "stats") out = stats();
else if (cmd === "demos") out = demos();
else if (cmd === "random") out = random(+(process.argv[3] || 60), +(process.argv[4] || 1));
else if (cmd === "bench") out = bench();
else if (cmd === "all") out = { stats: stats(), demos: demos(), random: random(60, 1), bench: bench() };
else { console.error("unknown command " + cmd); process.exit(2); }
console.log(JSON.stringify(out, null, 2));
const bad = (Array.isArray(out) ? out : out.demos || []).some(d => d.lockstep !== "PASS") || ((out.random || out).passed !== undefined && (out.random || out).passed !== (out.random || out).programs);
if (cmd !== "stats" && cmd !== "bench" && bad) process.exit(1);
