#!/usr/bin/env node
"use strict";
// Stimulus-strength check: inject single stuck-input faults into the gate
// netlist (one NAND input tied to logic 1, so the gate becomes NOT of the other
// input) and count how many the lockstep check detects.
const { run, makeImage, S } = require("./lockstep.js");
const { gen, rng } = require("./randprog.js");
const { PROGRAMS } = require("../web/programs.js");
const M = +(process.argv[2] || 200), seed = +(process.argv[3] || 7);
const r = rng(seed);
const progs = [];
for (let i = 0; i < 6; i++) { const p = gen(1000 + i, 400); progs.push(makeImage(S.assemble(p.src).bytes, p)); }
for (const id of ["hello", "fact"]) progs.push(makeImage(S.assemble(PROGRAMS.find(p => p.id === id).src).bytes));
progs.push(makeImage(S.assemble(require("fs").readFileSync(__dirname + "/../tests/progs/traps.s", "utf8")).bytes));   // CSR/trap/misaligned/M coverage
progs.push(makeImage(S.assemble(require("fs").readFileSync(__dirname + "/../tests/progs/csr-stress.s", "utf8")).bytes));   // counters carry chains, every CSR, M-unit edges
const nGates = new S.GateCPU(new S.Bus()).n;
let detected = 0; const missed = [];
for (let m = 0; m < M; m++) {
  const gi = Math.floor(r() * nGates), side = r() < 0.5 ? "A" : "B";
  let hit = false;
  for (const img of progs) {
    const res = run(img, { max: 40000, mutate: G => { G[side][gi] = 1; } });
    if (res.mismatch || !res.halted) { hit = true; break; }
  }
  if (hit) detected++; else missed.push({ gate: gi, side });
}
console.log(JSON.stringify({ mutants: M, detected, rate: +(detected / M).toFixed(4), programsPerMutant: progs.length, missedSample: missed.slice(0, 20) }, null, 2));
