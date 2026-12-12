#!/usr/bin/env node
"use strict";
// Run the built riscv-tests on three models: the JS reference, the JS gate
// netlist (in lockstep with the reference) and the Verilator build of the
// exported Verilog netlist (in lockstep with the reference trace).
// A test passes on a model only if that model halts at the si32_pass symbol.
const fs = require("fs"), path = require("path"), cp = require("child_process");
const root = path.join(__dirname, "../..");
const { run, makeImage } = require(path.join(root, "tools/lockstep.js"));
const dir = path.join(root, "build/riscv-tests"), sim = path.join(root, "build/obj_sim/si32_sim");
const cases = path.join(root, "build/cases");
const rows = [];
for (const f of fs.readdirSync(dir).filter(x => x.endsWith(".bin")).sort()) {
  const name = f.replace(/\.bin$/, ""), sym = {};
  fs.readFileSync(path.join(dir, name + ".sym"), "utf8").trim().split("\n").forEach(l => { const [k, v] = l.split(" "); sym[k] = parseInt(v, 16); });
  const img = makeImage(fs.readFileSync(path.join(dir, f)));
  const r = run(img, { max: 200000 });
  const verdict = pc => r.refError ? "UNSUPPORTED" : !r.halted ? "TIMEOUT" : sym.tohost !== undefined ? (pc === sym.tohost ? (r.ref.x[3] === 1 ? "PASS" : `FAIL(test ${r.ref.x[3] >> 1})`) : `HALT@${pc.toString(16)}`) : pc === sym.pass ? "PASS" : pc === sym.fail ? `FAIL(test ${r.ref.x[3]})` : `HALT@${pc.toString(16)}`;
  const ref = verdict(r.ref.pc >>> 0);
  const gate = r.refError ? "n/a" : r.mismatch ? "MISMATCH: " + r.mismatch : verdict(r.gate.pcVal);
  let ver = "not run";
  if (fs.existsSync(sim) && !r.refError) {
    cp.execFileSync("node", [path.join(root, "tools/mkcase.js"), "bin:" + path.join(dir, f), cases], { env: { ...process.env, MAXSTEPS: "200000" } });
    const b = path.join(cases, name);
    const p = cp.spawnSync(sim, [b + ".trace", b + ".vmem", "200000", "+MEM=" + b + ".hex"], { encoding: "utf8" });
    const memOk = p.status === 0 && Buffer.compare(fs.readFileSync(b + ".vmem"), fs.readFileSync(b + ".mem")) === 0;
    ver = p.status === 0 && memOk ? ref : "MISMATCH: " + (p.stderr.trim().split("\n")[0] || "memory");
  }
  rows.push({ test: name, instructions: r.n, reference: ref, gateJS: gate, verilator: ver });
}
const pad = (s, n) => String(s).padEnd(n);
const lines = ["test                      instr  reference    gate(JS)     verilator", ...rows.map(x => pad(x.test, 24) + pad(x.instructions, 7) + pad(x.reference, 13) + pad(x.gateJS, 13) + x.verilator)];
const sum = k => rows.filter(x => x[k] === "PASS").length;
lines.push(`PASS counts of ${rows.length}: reference ${sum("reference")}, gate(JS) ${sum("gateJS")}, verilator ${sum("verilator")}`);
for (const suite of ["rv32ui", "rv32um", "rv32mi"]) { const rs = rows.filter(x => x.test.startsWith(suite + "-")), n = k => rs.filter(x => x[k] === "PASS").length; lines.push(`  ${suite}: ${rs.length} tests, PASS reference ${n("reference")}, gate(JS) ${n("gateJS")}, verilator ${n("verilator")}`); }
console.log(lines.join("\n"));
fs.mkdirSync(path.join(root, "results"), { recursive: true });
fs.writeFileSync(path.join(root, "results/riscv-tests.json"), JSON.stringify(rows, null, 2));
// CI gate: every rv32ui test except ma_data (misaligned access; see LIMITATIONS.md) and rv32um mul
// must pass on all three models, and the models must never disagree with each other.
const required = rows.filter(x => x.test.startsWith("rv32ui-") || x.test.startsWith("rv32um-"));   // rv32mi is reported, not required
const bad = required.filter(x => !(x.reference === "PASS" && x.gateJS === "PASS" && x.verilator === "PASS"));
const disagree = rows.filter(x => x.gateJS.startsWith("MISMATCH") || x.verilator.startsWith("MISMATCH"));
if (bad.length || disagree.length) { console.error("REQUIRED FAILURES:", bad.map(x => x.test).join(" "), "DISAGREEMENTS:", disagree.map(x => x.test).join(" ")); process.exit(1); }
