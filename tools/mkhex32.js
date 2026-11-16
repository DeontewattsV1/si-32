#!/usr/bin/env node
"use strict";
// Assemble a demo and write a 32-bit-word hex file for $readmemh (FPGA RAM init).
// node tools/mkhex32.js <demo-id | file.s> <out.hex32>
const fs = require("fs");
const S = require("../web/si32-core.js"), { PROGRAMS } = require("../web/programs.js");
const [id, out] = process.argv.slice(2);
const prog = PROGRAMS.find(p => p.id === id);
const a = S.assemble(prog ? prog.src : fs.readFileSync(id, "utf8"));
if (a.errors.length) throw new Error(JSON.stringify(a.errors));
const words = [];
for (let i = 0; i < a.bytes.length; i += 4) words.push(((a.bytes[i] | (a.bytes[i + 1] << 8) | (a.bytes[i + 2] << 16) | ((a.bytes[i + 3] || 0) << 24)) >>> 0).toString(16).padStart(8, "0"));
fs.writeFileSync(out, words.join("\n") + "\n");
