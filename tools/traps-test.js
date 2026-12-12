#!/usr/bin/env node
"use strict";
// Directed CSR/trap/misaligned test: tests/progs/traps.s on the gate netlist in
// lockstep with RefCPU; the console must equal the hand-written expected output.
const fs = require("fs");
const { run, makeImage, S } = require("./lockstep.js");
const a = S.assemble(fs.readFileSync("tests/progs/traps.s", "utf8"));
if (a.errors.length) { console.log("ASSEMBLY ERRORS", JSON.stringify(a.errors)); process.exit(1); }
const r = run(makeImage(a.bytes));
const exp = fs.readFileSync("tests/progs/traps.expected", "utf8");
console.log("instructions", r.n, "halted", r.halted, "gate clocks", r.gate.clocks, "lockstep", r.mismatch || "PASS");
console.log("output   :", JSON.stringify(r.out));
console.log("expected :", JSON.stringify(exp));
const ok = !r.mismatch && r.halted && r.out === exp;
console.log(ok ? "TRAPS_TEST PASS" : "TRAPS_TEST FAIL");
process.exit(ok ? 0 : 1);
