(() => {
"use strict";
const $ = id => document.getElementById(id);
const fmt = n => Math.round(n).toLocaleString("en-US");
const hex = (x, w = 8) => "0x" + (x >>> 0).toString(16).padStart(w, "0");
const reduceMotion = window.matchMedia("(prefers-reduced-motion: reduce)").matches;
const dprOf = () => Math.min(window.devicePixelRatio || 1, 2);

/* ---------------- machine ---------------- */
let consoleText = "", conDirty = true;
const bus = new Bus(s => { gateOut += s; consoleText += s; if (consoleText.length > 24000) consoleText = consoleText.slice(-18000); conDirty = true; });
const cpu = new GateCPU(bus);
bus.cycles = () => cpu.cycles;
let gateOut = "", refOut = "";
const refBus = new Bus(s => { refOut += s; });
const ref = new RefCPU(refBus);
let refCount = 0;
refBus.cycles = () => refCount;

const C = cpu.net.c;
const NG = cpu.n, NF = cpu.Q.length;
const TRANSISTORS = 4 * (NG + 6 * NF);

let asm = null, running = false, rate = Infinity, acc = 0;
let verify = { state: "idle", checked: 0, msg: "" };
let progId = "hello";

function failVerify(msg) { verify.state = "bad"; verify.msg = msg; running = false; }
function checkRegs() {
  for (let r = 1; r < 32; r++) {
    if ((cpu.reg(r) | 0) !== ref.x[r]) { failVerify(`x${r} differs at cycle ${cpu.cycles}`); return; }
  }
}
function tick() {
  cpu.step(); ref.step(); refCount++;
  if (verify.state === "bad") return;
  if (cpu.pcVal !== (ref.pc >>> 0)) { failVerify(`PC differs at cycle ${cpu.cycles}`); return; }
  if ((cpu.cycles & 63) === 0 || cpu.halted) checkRegs();
  if (verify.state !== "bad") { verify.state = "ok"; verify.checked = cpu.cycles; }
  if (cpu.halted) {
    running = false;
    if (verify.state === "bad") return;
    // at halt: every register, every byte of RAM and the console must match too
    checkRegs();
    if (verify.state === "bad") return;
    const a = bus.mem, b = refBus.mem;
    for (let i = 0; i < a.length; i++) if (a[i] !== b[i]) { failVerify(`memory differs at ${hex(i, 5)}`); return; }
    if (gateOut !== refOut) { failVerify("console output differs"); return; }
    verify.final = true;
  }
}

function load(src) {
  const a = assemble(src);
  const errs = $("errs");
  errs.innerHTML = "";
  if (a.errors.length) {
    a.errors.slice(0, 8).forEach(e => { const li = document.createElement("li"); li.textContent = `line ${e.line}: ${e.msg}`; errs.appendChild(li); });
    return false;
  }
  asm = a;
  bus.load(a.bytes); refBus.load(a.bytes);
  cpu.reset(); ref.reset(); refCount = 0;
  consoleText = ""; conDirty = true; gateOut = ""; refOut = "";
  verify = { state: "idle", checked: 0, msg: "" };
  lastRegs.fill(-1);
  dieDirtyAll = true;
  return true;
}
function resetMachine() {
  if (!asm) return;
  bus.load(asm.bytes); refBus.load(asm.bytes);
  cpu.reset(); ref.reset(); refCount = 0;
  consoleText = ""; conDirty = true; gateOut = ""; refOut = "";
  verify = { state: "idle", checked: 0, msg: "" };
  running = false; dieDirtyAll = true;
}

/* ---------------- die map ---------------- */
const die = { cv: $("die") };
const pack = (r, g, b) => ((255 << 24) | (b << 16) | (g << 8) | r) >>> 0;
const COL = {
  bg: pack(11, 14, 18), blk: pack(18, 23, 30),
  off: pack(35, 44, 55), on: pack(242, 182, 50),
  ffOff: pack(28, 44, 58), ffOn: pack(111, 200, 255)
};
const DISPLAY_NAME = { "Program counter": "PC & branch unit" };
const groups = [];
(function makeGroups() {
  const byName = new Map();
  const get = name => {
    name = DISPLAY_NAME[name] || name;
    if (!byName.has(name)) { const g = { name, gates: [], ffs: [] }; byName.set(name, g); groups.push(g); }
    return byName.get(name);
  };
  for (let i = 0; i < NG; i++) get(cpu.blocks[cpu.Gb[i]]).gates.push(i);
  for (let k = 0; k < NF; k++) get(C.blocks[C.dffBlk[k]]).ffs.push(k);
  for (let i = groups.length - 1; i >= 0; i--) if (!groups[i].gates.length && !groups[i].ffs.length) groups.splice(i, 1);
  groups.sort((a, b) => (b.gates.length + b.ffs.length) - (a.gates.length + a.ffs.length));
  groups.forEach((g, i) => { g.id = i; g.act = 0; });
})();
const gateGroup = new Uint8Array(NG);
groups.forEach(g => g.gates.forEach(i => { gateGroup[i] = g.id; }));

function treemap(items, x, y, w, h, out) {
  if (items.length === 1) { out.push({ g: items[0], x, y, w, h }); return; }
  const size = it => it.gates.length + it.ffs.length;
  const total = items.reduce((s, it) => s + size(it), 0);
  let accu = 0, k = 0;
  while (k < items.length - 1 && accu + size(items[k]) / 2 < total / 2) { accu += size(items[k]); k++; }
  if (k === 0) { accu = size(items[0]); k = 1; }
  const A = items.slice(0, k), B = items.slice(k), f = accu / total;
  if (w >= h) { treemap(A, x, y, w * f, h, out); treemap(B, x + w * f, y, w * (1 - f), h, out); }
  else { treemap(A, x, y, w, h * f, out); treemap(B, x, y + h * f, w, h * (1 - f), out); }
}

let dieDirtyAll = true;
function buildDie() {
  const cv = die.cv, w = Math.max(200, Math.round(cv.clientWidth)), h = Math.max(160, Math.round(cv.clientHeight));
  const dpr = dprOf();
  cv.width = Math.round(w * dpr); cv.height = Math.round(h * dpr);
  die.ctx = cv.getContext("2d"); die.w = w; die.h = h; die.dpr = dpr;
  die.off = document.createElement("canvas"); die.off.width = w; die.off.height = h;
  die.octx = die.off.getContext("2d");
  die.img = die.octx.createImageData(w, h);
  die.u32 = new Uint32Array(die.img.data.buffer);
  die.u32.fill(COL.bg);
  const rects = [];
  treemap(groups, 2, 2, w - 4, h - 4, rects);
  die.rects = rects;
    die.gStart = new Int32Array(NG); die.gW = new Uint8Array(NG); die.gH = new Uint8Array(NG);
  die.fStart = new Int32Array(NF); die.fW = new Uint8Array(NF); die.fH = new Uint8Array(NF);
  for (const r of rects) {
    const x0 = Math.round(r.x) + 2, y0 = Math.round(r.y) + 2;
    const rw = Math.max(1, Math.round(r.x + r.w) - 2 - x0), rh = Math.max(1, Math.round(r.y + r.h) - 2 - y0);
    for (let yy = 0; yy < rh; yy++) die.u32.fill(COL.blk, (y0 + yy) * w + x0, (y0 + yy) * w + x0 + rw);
    const n = r.g.gates.length + r.g.ffs.length;
    const cols = Math.min(rw, Math.max(1, Math.round(Math.sqrt(n * rw / rh))));
    const rows = Math.ceil(n / cols);
    const cw = rw / cols, chh = rh / rows;
    const gap = cw >= 3 && chh >= 3 ? 1 : 0;
    let idx = 0;
    const place = (S, W, H, e) => {
      const k = idx++, c0 = k % cols, r0 = Math.floor(k / cols);
      const px = x0 + Math.floor(c0 * cw), py = y0 + Math.min(rh - 1, Math.floor(r0 * chh));
      S[e] = py * w + px;
      W[e] = Math.max(1, x0 + Math.floor((c0 + 1) * cw) - px - gap);
      H[e] = Math.max(1, Math.min(y0 + rh, y0 + Math.floor((r0 + 1) * chh)) - py - gap);
    };
    for (const f of r.g.ffs) place(die.fStart, die.fW, die.fH, f);
    for (const gi of r.g.gates) place(die.gStart, die.gW, die.gH, gi);
    r.ix = x0; r.iy = y0; r.iw = rw; r.ih = rh;
  }
  die.lastG = new Uint8Array(NG).fill(2);
  die.lastF = new Uint8Array(NF).fill(2);
  dieDirtyAll = true;
}
function paintCell(u32, start, cw, chh, col, w) {
  for (let yy = 0; yy < chh; yy++) { const row = start + yy * w; for (let xx = 0; xx < cw; xx++) u32[row + xx] = col; }
}
function renderDie() {
  if (!die.ctx) return;
  const v = cpu.v, base = cpu.base, u32 = die.u32, w = die.w;
  const all = dieDirtyAll; dieDirtyAll = false;
  for (let i = 0; i < NG; i++) {
    const s = v[base + i];
    if (!all && s === die.lastG[i]) continue;
    die.lastG[i] = s;
    paintCell(u32, die.gStart[i], die.gW[i], die.gH[i], s ? COL.on : COL.off, w);
  }
  const Q = cpu.Q;
  for (let k = 0; k < NF; k++) {
    const s = v[Q[k]];
    if (!all && s === die.lastF[k]) continue;
    die.lastF[k] = s;
    paintCell(u32, die.fStart[k], die.fW[k], die.fH[k], s ? COL.ffOn : COL.ffOff, w);
  }
  die.octx.putImageData(die.img, 0, 0);
  const ctx = die.ctx, dpr = die.dpr;
  ctx.setTransform(1, 0, 0, 1, 0, 0);
  ctx.imageSmoothingEnabled = false;
  ctx.drawImage(die.off, 0, 0, die.cv.width, die.cv.height);
  ctx.setTransform(dpr, 0, 0, dpr, 0, 0);
  ctx.font = "500 10.5px 'JetBrains Mono', ui-monospace, monospace";
  ctx.textBaseline = "top";
  for (const r of die.rects) {
    const a = Math.min(1, r.g.act * 2);
    ctx.strokeStyle = `rgba(242,182,50,${0.18 + 0.7 * a})`;
    ctx.lineWidth = 1;
    ctx.strokeRect(r.ix - 0.5, r.iy - 0.5, r.iw + 1, r.ih + 1);
    const label = r.g.name, sub = fmt(r.g.gates.length) + (r.g.ffs.length ? ` + ${fmt(r.g.ffs.length)} ff` : "");
    const tw = Math.max(ctx.measureText(label).width, ctx.measureText(sub).width) + 10;
    if (r.iw < 46 || r.ih < 18) continue;
    const two = r.ih >= 34 && tw <= r.iw;
    const lw = Math.min(tw, r.iw);
    ctx.fillStyle = "rgba(9,12,16,0.82)";
    ctx.fillRect(r.ix, r.iy, lw, two ? 28 : 15);
    ctx.save(); ctx.beginPath(); ctx.rect(r.ix, r.iy, lw, 30); ctx.clip();
    ctx.fillStyle = "#e6ebf1"; ctx.fillText(label, r.ix + 5, r.iy + 2);
    if (two) { ctx.fillStyle = "#8f9bab"; ctx.fillText(sub, r.ix + 5, r.iy + 15); }
    ctx.restore();
  }
}
let prevV = new Uint8Array(cpu.v.length);
function measureActivity() {
  const v = cpu.v, base = cpu.base;
  const tog = new Float64Array(groups.length);
  for (let i = 0; i < NG; i++) if (v[base + i] !== prevV[base + i]) tog[gateGroup[i]]++;
  groups.forEach(g => { g.act = g.gates.length ? tog[g.id] / g.gates.length : 0; });
}

/* ---------------- framebuffer ---------------- */
const fbCtx = $("fb").getContext("2d");
const fbImg = fbCtx.createImageData(64, 64);
const PAL = ["#0b1020", "#13224a", "#1b3470", "#1f4a94", "#1f63b0", "#1a7fc0", "#1f9bbf", "#39b5b0", "#6cc79a", "#a5d47f", "#d8d86a", "#f2c14e", "#f59f3a", "#f07a2e", "#000000", "#ffffff"]
  .map(h => [parseInt(h.slice(1, 3), 16), parseInt(h.slice(3, 5), 16), parseInt(h.slice(5, 7), 16)]);
function renderFB() {
  if (!bus.fbDirty) return;
  bus.fbDirty = false;
  const m = bus.mem, d = fbImg.data;
  for (let i = 0; i < 4096; i++) { const c = PAL[m[MEM.FB + i] & 15]; d[i * 4] = c[0]; d[i * 4 + 1] = c[1]; d[i * 4 + 2] = c[2]; d[i * 4 + 3] = 255; }
  fbCtx.putImageData(fbImg, 0, 0);
}

/* ---------------- bench UI ---------------- */
PROGRAMS.forEach(p => {
  const b = document.createElement("button");
  b.className = "chip"; b.textContent = p.name; b.dataset.id = p.id;
  b.addEventListener("click", () => {
    progId = p.id; $("src").value = p.src; markProg();
    if (load(p.src)) { running = true; updateRun(); }
  });
  $("progs").appendChild(b);
});
function markProg() { [...$("progs").children].forEach(b => b.setAttribute("aria-pressed", b.dataset.id === progId ? "true" : "false")); }

const CLOCKS = [["2 Hz", 2], ["30 Hz", 30], ["1 kHz", 1000], ["Max", Infinity]];
CLOCKS.forEach(([label, r]) => {
  const b = document.createElement("button");
  b.textContent = label; b.setAttribute("aria-pressed", r === rate ? "true" : "false");
  b.addEventListener("click", () => { rate = r; acc = 0; [...$("clock").children].forEach(x => x.setAttribute("aria-pressed", x === b ? "true" : "false")); });
  $("clock").appendChild(b);
});
function updateRun() {
  $("run").textContent = cpu.halted ? "Run again" : running ? "Pause" : "Run";
  $("step").disabled = cpu.halted;
}
$("run").addEventListener("click", () => {
  if (cpu.halted) { resetMachine(); running = true; }
  else running = !running;
  updateRun();
});
$("step").addEventListener("click", () => {
  running = false;
  prevV.set(cpu.v);
  if (!cpu.halted) tick();
  measureActivity();
  updateRun(); renderAll(true);
});
$("reset").addEventListener("click", () => { resetMachine(); updateRun(); renderAll(true); });
$("asm").addEventListener("click", () => {
  progId = null; markProg();
  if (load($("src").value)) { running = true; updateRun(); }
});
let radix = "hex";
$("radix").addEventListener("click", e => {
  const b = e.target.closest("button"); if (!b) return;
  radix = b.dataset.r; [...$("radix").children].forEach(x => x.setAttribute("aria-pressed", x === b ? "true" : "false"));
  lastRegs.fill(-1); renderRegs(true);
});

// registers
const regEls = [];
for (let r = 0; r < 32; r++) {
  const d = document.createElement("div"); d.className = "reg";
  d.innerHTML = `<span class="n">x${r} ${REGNAMES[r]}</span><span class="val"></span>`;
  $("regs").appendChild(d); regEls.push({ d, val: d.lastChild });
}
const lastRegs = new Float64Array(32).fill(-1);
function renderRegs(force) {
  for (let r = 0; r < 32; r++) {
    const x = cpu.reg(r) >>> 0;
    if (x === lastRegs[r]) { if (!force) regEls[r].d.classList.remove("hot"); continue; }
    const first = lastRegs[r] === -1;
    lastRegs[r] = x;
    regEls[r].val.textContent = radix === "hex" ? hex(x) : String(x | 0);
    if (!first && !reduceMotion) regEls[r].d.classList.add("hot");
  }
}
function esc(s) { return s.replace(/[&<>]/g, ch => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;" }[ch])); }
function renderListing() {
  const el = $("listing");
  if (!asm) { el.innerHTML = ""; return; }
  const pc = cpu.pcVal;
  let ln = asm.lineOf.get(pc);
  if (ln === undefined) ln = 0;
  const lo = Math.max(0, ln - 3), hi = Math.min(asm.lines.length, lo + 7);
  let h = "";
  for (let i = lo; i < hi; i++) h += `<div class="${i === ln ? "cur" : ""}"><span class="ln">${i + 1}</span>${esc(asm.lines[i].replace(/\t/g, "    ")) || " "}</div>`;
  el.innerHTML = h;
}
let measured = 0, lastMeasureT = performance.now(), lastMeasureC = 0;
function renderStatus() {
  const pc = cpu.pcVal, ins = bus.read32(pc);
  const state = cpu.halted ? "halted (ebreak)" : running ? "running" : "paused";
  $("now").innerHTML = `<span>PC <b>${hex(pc, 5)}</b></span><span>instr <b>${hex(ins)}</b></span><span>cycle <b>${fmt(cpu.cycles)}</b></span><span><b>${state}</b></span>`;
  const v = $("verify");
  if (verify.state === "ok") { v.className = "pill ok"; v.textContent = `${fmt(verify.checked)} cycles match the reference model` + (verify.final ? "; registers, RAM and console match at halt" : ""); }
  else if (verify.state === "bad") { v.className = "pill bad"; v.textContent = "mismatch: " + verify.msg; }
  else { v.className = "pill idle"; v.textContent = "lockstep check waiting"; }
}
function renderStats() {
  const clk = running ? measured : 0;
  const clkTxt = clk >= 1000 ? (clk / 1000).toFixed(1) + " kHz" : Math.round(clk) + " Hz";
  const tiles = [
    ["NAND gates", fmt(NG), "after constant folding"],
    ["Flip-flops", fmt(NF), "31 registers + PC"],
    ["Transistors", "≈ " + fmt(TRANSISTORS), "CMOS equivalent"],
    ["Clock", running ? clkTxt : "stopped", "one instruction per cycle"],
    ["Gate evaluations", running ? fmt(clk * NG / 1e6) + " M/s" : "—", "every gate, every cycle"],
    ["Instructions run", fmt(cpu.cycles), cpu.halted ? "program finished" : "this program"]
  ];
  $("stats").innerHTML = tiles.map(([k, v, s]) => `<div class="stat"><span class="k">${k}</span><span class="v">${v}</span><span class="s">${s}</span></div>`).join("");
}
function renderConsole() {
  if (!conDirty) return; conDirty = false;
  const el = $("console");
  el.textContent = consoleText;
  const c = document.createElement("span"); c.className = "cursor"; el.appendChild(c);
  el.scrollTop = el.scrollHeight;
}
// block table
const blockRows = groups.map(g => {
  const tr = document.createElement("tr");
  tr.innerHTML = `<td>${g.name}</td><td class="num">${fmt(g.gates.length)}</td><td class="num">${g.ffs.length ? fmt(g.ffs.length) : "—"}</td><td><div class="bar"><i></i></div></td>`;
  $("blocks").appendChild(tr);
  return tr.querySelector("i");
});
function renderBlocks() { groups.forEach((g, i) => { blockRows[i].style.width = Math.min(100, g.act * 100) + "%"; }); }

let lastPanel = 0;
function renderAll(force) {
  const now = performance.now();
  renderDie(); renderFB(); renderConsole();
  const fast = running && rate > 200;
  if (force || !fast || now - lastPanel > 120) {
    lastPanel = now;
    renderRegs(force); renderListing(); renderStatus(); renderStats(); renderBlocks(); updateRun();
  }
}

/* ---------------- main loop ---------------- */
let lastT = performance.now();
function frame(now) {
  const dt = Math.min((now - lastT) / 1000, 0.1); lastT = now;
  let stepped = 0;
  if (running && !cpu.halted) {
    prevV.set(cpu.v);
    if (rate === Infinity) {
      const t0 = performance.now();
      do { for (let k = 0; k < 64 && running; k++) { tick(); stepped++; } } while (running && performance.now() - t0 < 12);
    } else {
      acc += rate * dt;
      let n = Math.min(Math.floor(acc), 6000); acc -= n;
      if (acc > 6000) acc = 0;
      while (n-- > 0 && running) { tick(); stepped++; }
    }
    if (stepped) measureActivity();
  }
  if (now - lastMeasureT > 500) {
    measured = (cpu.cycles - lastMeasureC) / ((now - lastMeasureT) / 1000);
    lastMeasureT = now; lastMeasureC = cpu.cycles;
  }
  if (stepped || dieDirtyAll) renderAll(false);
  else if (now - lastPanel > 400) renderAll(false);
  requestAnimationFrame(frame);
}

/* ---------------- ladder ---------------- */
function isolated(build) { const c = new Circuit(); build(c); return c.A.length; }
const ins = (c, n) => Array.from({ length: n }, () => c.input());
const LADDER = [
  { nm: "NAND", ds: "The one primitive: output is 0 only when both inputs are 1", n: 1, code: "nand" },
  { nm: "NOT · AND · OR", ds: "Inverter, then AND and OR from NANDs and inverters", n: "1 · 2 · 3", code: "gates" },
  { nm: "XOR", ds: "Four NANDs; the heart of every adder", n: 4, code: "gates" },
  { nm: "2-to-1 mux", ds: "Chooses between two signals; 3 NANDs plus a shared inverter", n: 4, code: "gates" },
  { nm: "Full adder", ds: "Adds three bits; drawn live below", n: isolated(c => { const [a, b, x] = ins(c, 3); fullAdder(c, a, b, x); }), code: "fullAdder" },
  { nm: "32-bit adder", ds: "32 full adders in a ripple-carry chain", n: isolated(c => rippleAdder(c, ins(c, 32), ins(c, 32), c.input())), code: "rippleAdder" },
  { nm: "Barrel shifter", ds: "Shifts 0–31 places in five mux stages", n: isolated(c => shiftRight(c, ins(c, 32), ins(c, 5), c.input())), code: "shiftRight" },
  { nm: "Register read port", ds: "Picks 1 of 32 registers with a 31-mux tree per bit", n: isolated(c => { const regs = Array.from({ length: 32 }, () => ins(c, 32)); muxN(c, regs, ins(c, 5)); }), code: "muxN" },
  { nm: "32 × 32 multiplier", ds: "528 AND gates plus 31 rows of adders", n: isolated(c => multiplier(c, ins(c, 32), ins(c, 32))), code: "multiplier" },
  { nm: "Si-32 CPU", ds: "Decoder, registers, ALU, multiplier, load/store, branch unit", n: NG, code: "buildCPU", top: true }
];
LADDER.forEach(r => {
  const d = document.createElement("div"); d.className = "rung" + (r.top ? " top" : "");
  d.innerHTML = `<span class="nm">${r.nm}</span><span class="ds">${r.ds}</span><span class="ct">${typeof r.n === "number" ? fmt(r.n) : r.n} NAND</span><button>code</button>`;
  d.querySelector("button").addEventListener("click", () => { showCode(r.code); $("code-h").scrollIntoView({ behavior: reduceMotion ? "auto" : "smooth", block: "start" }); });
  $("ladder").appendChild(d);
});

/* ---------------- full adder schematic ---------------- */
const fa = { cv: $("fa"), a: 1, b: 0, c: 1 };
const FA_GATES = [
  { id: "t1", x: 130, y: 90, in: ["A", "B"], ch: [100, 100] },
  { id: "t2", x: 230, y: 50, in: ["A", "t1"], ch: [200, 185] },
  { id: "t3", x: 230, y: 130, in: ["t1", "B"], ch: [185, 200] },
  { id: "s1", x: 330, y: 90, in: ["t2", "t3"], ch: [295, 295] },
  { id: "t4", x: 430, y: 155, in: ["s1", "Cin"], ch: [395, 380] },
  { id: "t5", x: 530, y: 110, in: ["s1", "t4"], ch: [395, 480] },
  { id: "t6", x: 530, y: 200, in: ["t4", "Cin"], ch: [480, 470] },
  { id: "sum", x: 630, y: 155, in: ["t5", "t6"], ch: [590, 590] },
  { id: "cout", x: 630, y: 240, in: ["t1", "t4"], ch: [165, 480] }
];
const FA_IN = { A: { x: 40, y: 50 }, B: { x: 40, y: 130 }, Cin: { x: 40, y: 215 } };
function faEval() {
  const c = new Circuit();
  const a = c.input(), b = c.input(), ci = c.input();
  fullAdder(c, a, b, ci);
  const v = new Uint8Array(c.nNets); v[1] = 1; v[a] = fa.a; v[b] = fa.b; v[ci] = fa.c;
  for (let i = 0; i < c.A.length; i++) v[c.O[i]] = 1 ^ (v[c.A[i]] & v[c.B[i]]);
  const val = { A: fa.a, B: fa.b, Cin: fa.c };
  FA_GATES.forEach((g, i) => { val[g.id] = v[c.O[i]]; });
  return val;
}
function cssColor(name) { return getComputedStyle(document.documentElement).getPropertyValue(name).trim(); }
function drawFA() {
  const cv = fa.cv, w = cv.clientWidth, h = cv.clientHeight, dpr = dprOf();
  cv.width = Math.round(w * dpr); cv.height = Math.round(h * dpr);
  const ctx = cv.getContext("2d"); const s = w / 730;
  ctx.setTransform(dpr * s, 0, 0, dpr * s, 0, 0);
  ctx.clearRect(0, 0, 730, 262);
  const val = faEval();
  const hi = cssColor("--accent"), lo = cssColor("--line"), ink = cssColor("--ink"), muted = cssColor("--muted"), surf = cssColor("--surface");
  const src = id => FA_IN[id] ? FA_IN[id] : (g => ({ x: g.x + 20, y: g.y }))(FA_GATES.find(g => g.id === id));
  ctx.lineCap = "round"; ctx.lineJoin = "round";
  // wires: draw low first, then high on top
  for (const pass of [0, 1]) {
    for (const g of FA_GATES) {
      g.in.forEach((sid, k) => {
        if (val[sid] !== pass) return;
        const p = src(sid), py = g.y + (k ? 7 : -7), cx = g.ch[k];
        ctx.strokeStyle = pass ? hi : lo; ctx.lineWidth = pass ? 2.2 : 1.6;
        ctx.beginPath(); ctx.moveTo(p.x, p.y); ctx.lineTo(cx, p.y); ctx.lineTo(cx, py); ctx.lineTo(g.x - 14, py); ctx.stroke();
      });
    }
    ["sum", "cout"].forEach(id => {
      const g = FA_GATES.find(x => x.id === id);
      if (val[id] !== pass) return;
      ctx.strokeStyle = pass ? hi : lo; ctx.lineWidth = pass ? 2.2 : 1.6;
      ctx.beginPath(); ctx.moveTo(g.x + 20, g.y); ctx.lineTo(684, g.y); ctx.stroke();
    });
  }
  ctx.font = "600 12px 'JetBrains Mono', monospace"; ctx.textBaseline = "middle";
  for (const g of FA_GATES) {
    ctx.beginPath();
    ctx.moveTo(g.x - 14, g.y - 14); ctx.lineTo(g.x, g.y - 14);
    ctx.arc(g.x, g.y, 14, -Math.PI / 2, Math.PI / 2);
    ctx.lineTo(g.x - 14, g.y + 14); ctx.closePath();
    ctx.fillStyle = val[g.id] ? hi : surf; ctx.globalAlpha = val[g.id] ? 0.28 : 1; ctx.fill(); ctx.globalAlpha = 1;
    ctx.strokeStyle = ink; ctx.lineWidth = 1.4; ctx.stroke();
    ctx.beginPath(); ctx.arc(g.x + 17, g.y, 3, 0, Math.PI * 2); ctx.fillStyle = surf; ctx.fill(); ctx.stroke();
    ctx.fillStyle = muted; ctx.font = "10px 'JetBrains Mono', monospace"; ctx.textAlign = "center";
    ctx.fillText(g.id, g.x - 2, g.y - 22);
  }
  ctx.textAlign = "left"; ctx.font = "600 12px 'JetBrains Mono', monospace";
  for (const [k, p] of Object.entries(FA_IN)) {
    ctx.fillStyle = val[k] ? hi : muted; ctx.fillText(`${k} ${val[k]}`, 2, p.y - 11);
    ctx.beginPath(); ctx.arc(p.x, p.y, 3.5, 0, Math.PI * 2); ctx.fill();
  }
  ctx.fillStyle = val.sum ? hi : muted; ctx.fillText(`Sum ${val.sum}`, 664, 140);
  ctx.fillStyle = val.cout ? hi : muted; ctx.fillText(`Cout ${val.cout}`, 664, 225);
  const total = fa.a + fa.b + fa.c;
  $("fa-out").innerHTML = `<span>${fa.a} + ${fa.b} + ${fa.c} = <b>${total}</b> = binary <b>${val.cout}${val.sum}</b></span>`;
}
$("fa-tg").addEventListener("click", e => {
  const b = e.target.closest("button.tg"); if (!b) return;
  const k = b.dataset.k; fa[k] ^= 1;
  b.setAttribute("aria-pressed", fa[k] ? "true" : "false");
  b.textContent = `${k === "c" ? "Cin" : k.toUpperCase()} = ${fa[k]}`;
  drawFA();
});

/* ---------------- source viewer ---------------- */
const SOURCES = {
  nand: ["nand()", () => Circuit.prototype.nand.toString()],
  gates: ["NOT · AND · OR · XOR · MUX", () => [NOT, AND, OR, XOR, MUX].map(f => f.toString()).join("\n\n")],
  fullAdder: ["fullAdder", () => fullAdder.toString()],
  rippleAdder: ["rippleAdder", () => rippleAdder.toString()],
  shiftRight: ["shiftRight", () => shiftRight.toString()],
  muxN: ["muxN", () => muxN.toString()],
  multiplier: ["multiplier", () => multiplier.toString()],
  buildCPU: ["buildCPU (whole chip)", () => buildCPU.toString()],
  sim: ["simulator clock step", () => "// GateCPU.prototype.run\n" + GateCPU.prototype.run.toString() + "\n\n// GateCPU.prototype.step\n" + GateCPU.prototype.step.toString()]
};
let codeKey = "fullAdder";
Object.entries(SOURCES).forEach(([k, [label]]) => {
  const b = document.createElement("button"); b.className = "chip"; b.textContent = label; b.dataset.k = k;
  b.addEventListener("click", () => showCode(k));
  $("code-tabs").appendChild(b);
});
function showCode(k) {
  codeKey = k;
  [...$("code-tabs").children].forEach(b => b.setAttribute("aria-pressed", b.dataset.k === k ? "true" : "false"));
  const raw = SOURCES[k][1]();
  // re-indent methods that were nested inside the class body
  const lines = raw.split("\n");
  const ind = Math.min(...lines.slice(1).filter(l => l.trim()).map(l => l.match(/^ */)[0].length), 99);
  $("code").textContent = lines.map((l, i) => i && ind > 0 && ind < 99 ? l.slice(ind) : l).join("\n");
}

/* ---------------- boot ---------------- */
$("h-gates").textContent = fmt(NG);
$("h-ffs").textContent = fmt(NF);
$("scale").textContent = `At 4 transistors per CMOS NAND and 6 NANDs per flip-flop, this is about ${fmt(TRANSISTORS)} transistors: more than an Intel 8086 (about 29,000) and less than an 80386 (about 275,000).`;
showCode("fullAdder");
const first = PROGRAMS[0];
$("src").value = first.src; markProg();
load(first.src);
buildDie();
drawFA();
// run the first program to completion synchronously so the page opens in a finished, real state
running = true;
let guard = 0; while (running && guard++ < 100000) tick();
measureActivity(); running = false;
renderAll(true);
let rz;
const ro = new ResizeObserver(() => { clearTimeout(rz); rz = setTimeout(() => { buildDie(); drawFA(); renderAll(true); }, 100); });
ro.observe(die.cv); ro.observe(fa.cv);
const onTheme = () => drawFA();
window.matchMedia("(prefers-color-scheme: dark)").addEventListener?.("change", onTheme);
new MutationObserver(onTheme).observe(document.documentElement, { attributes: true, attributeFilter: ["data-theme"] });
if (document.fonts && document.fonts.ready) document.fonts.ready.then(() => { drawFA(); dieDirtyAll = true; renderAll(true); });
requestAnimationFrame(frame);
})();
