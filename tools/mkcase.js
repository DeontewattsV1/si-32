#!/usr/bin/env node
"use strict";
// Build a test case for the Verilator lockstep:  node tools/mkcase.js <case> <outdir>
//   <case> = demo:<id> | random:<seed> | bin:<file.bin>
// Writes <outdir>/<name>.hex (RAM image for $readmemh), .trace (u32 pc, u32 state
// hash per retired instruction, from the JS reference model), .mem (final RAM
// from the reference model), .out (reference console output).
const fs = require("fs"), path = require("path");
const { run, makeImage, S } = require("./lockstep.js");
const { PROGRAMS } = require("../web/programs.js");
const { gen } = require("./randprog.js");
const [spec, outdir] = process.argv.slice(2);
const [kind, arg] = spec.split(":");
let img, name;
if (kind === "demo") { const p = PROGRAMS.find(x => x.id === arg); img = makeImage(S.assemble(p.src).bytes); name = "demo-" + arg; }
else if (kind === "random") { const p = gen(+arg, 400), a = S.assemble(p.src); img = makeImage(a.bytes, p); name = "random-" + arg; }
else if (kind === "asm") { img = makeImage(S.assemble(fs.readFileSync(arg, "utf8")).bytes); name = "asm-" + path.basename(arg, ".s"); }
else if (kind === "bin") { img = makeImage(fs.readFileSync(arg)); name = path.basename(arg, ".bin"); }
else throw new Error("bad case " + spec);
fs.mkdirSync(outdir, { recursive: true });
const r = run(img, { refOnly: true, trace: true, max: +(process.env.MAXSTEPS || 5e6) });
const base = path.join(outdir, name);
const lines = []; let last = img.length; while (last > 0 && img[last - 1] === 0) last--;
for (let i = 0; i < last; i++) lines.push(img[i].toString(16).padStart(2, "0"));
fs.writeFileSync(base + ".hex", lines.join("\n") + "\n");
fs.writeFileSync(base + ".trace", Buffer.from(Uint32Array.from(r.trace).buffer));
fs.writeFileSync(base + ".mem", Buffer.from(r.refBus.mem));
fs.writeFileSync(base + ".out", r.out);
console.log(JSON.stringify({ name, steps: r.n, halted: r.halted }));
