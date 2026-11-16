#!/usr/bin/env node
"use strict";
// Headless Chromium check of the Si-32 page (and the Digital Silicone page).
//   node tests/web/pages.test.js [baseURL]
// Without a URL it serves ./web on a local port. Fails on any page error, any
// failed lockstep check, or a demo that does not halt with the expected output.
const http = require("http"), fs = require("fs"), path = require("path");
const { chromium } = require("playwright");
const root = path.join(__dirname, "../../web");
const TYPES = { ".html": "text/html", ".js": "text/javascript", ".css": "text/css", ".png": "image/png", ".svg": "image/svg+xml" };
function serve() {
  return new Promise(res => {
    const srv = http.createServer((q, r) => {
      let p = decodeURIComponent(q.url.split("?")[0]); if (p.endsWith("/")) p += "index.html";
      const f = path.join(root, path.normalize(p));
      if (!f.startsWith(root) || !fs.existsSync(f)) { r.writeHead(404); r.end(); return; }
      r.writeHead(200, { "content-type": TYPES[path.extname(f)] || "application/octet-stream" }); fs.createReadStream(f).pipe(r);
    }).listen(0, "127.0.0.1", () => res(srv));
  });
}
const EXPECT = {
  hello: ["Hello from a CPU made of NAND gates.", "514229"],
  primes: ["Primes below 1000: 168"],
  fact: ["12! = 479001600"],
  mandel: []
};
(async () => {
  let base = process.argv[2], srv = null;
  if (!base) { srv = await serve(); base = `http://127.0.0.1:${srv.address().port}/`; }
  if (!base.endsWith("/")) base += "/";
  const browser = await chromium.launch();
  const page = await browser.newPage({ viewport: { width: 1280, height: 900 } });
  const errors = [];
  page.on("pageerror", e => errors.push("pageerror: " + e.message));
  page.on("console", m => { if (m.type() === "error" && !/fonts\.(googleapis|gstatic)/.test(m.text()) && !/Failed to load resource/.test(m.text())) errors.push("console: " + m.text()); });
  const results = { base, demos: {}, errors };
  const t0 = Date.now();
  await page.goto(base, { waitUntil: "load" });
  await page.waitForFunction(() => /match the reference model/.test(document.getElementById("verify").textContent), null, { timeout: 30000 });
  results.loadMs = Date.now() - t0;
  results.title = await page.title();
  results.gates = await page.textContent("#h-gates"); results.ffs = await page.textContent("#h-ffs");
  await page.click("#clock button:has-text('Max')");
  fs.mkdirSync("results", { recursive: true });
  for (const id of Object.keys(EXPECT)) {
    const t = Date.now();
    await page.click(`#progs button[data-id="${id}"]`);
    await page.waitForFunction(() => document.getElementById("run").textContent === "Run again" || /mismatch/.test(document.getElementById("verify").textContent), null, { timeout: 180000 });
    const verify = await page.textContent("#verify"), cls = await page.getAttribute("#verify", "class");
    const out = await page.textContent("#console");
    const ok = /pill ok/.test(cls) && /registers, RAM and console match at halt/.test(verify) && EXPECT[id].every(s => out.includes(s));
    results.demos[id] = { ok, seconds: (Date.now() - t) / 1000, verify };
    if (id === "mandel") {
      // the framebuffer canvas must not be blank: count distinct colours
      results.demos[id].colours = await page.evaluate(() => { const c = document.getElementById("fb"); const d = c.getContext("2d").getImageData(0, 0, c.width, c.height).data; const s = new Set(); for (let i = 0; i < d.length; i += 4) s.add(d[i] << 16 | d[i + 1] << 8 | d[i + 2]); return s.size; });
      results.demos[id].ok = results.demos[id].ok && results.demos[id].colours > 4;
      await page.screenshot({ path: "results/page-mandel.png", fullPage: false });
    }
  }
  // the built-in assembler: a user program
  await page.fill("#src", "li a0, 6\nli a1, 7\nmul a2, a0, a1\nli s0, 0x1F000\nsw a2, 4(s0)\nebreak\n");
  await page.click("#asm");
  await page.waitForFunction(() => document.getElementById("run").textContent === "Run again", null, { timeout: 30000 });
  const cOut = await page.textContent("#console"), cVer = await page.textContent("#verify");
  results.custom = { ok: cOut.includes("42") && /match at halt/.test(cVer), out: cOut.trim() };
  // Digital Silicone page
  const p2 = await browser.newPage();
  const e2 = []; p2.on("pageerror", e => e2.push(e.message));
  await p2.goto(base + "silicone/", { waitUntil: "load" });
  await p2.waitForTimeout(1500);
  results.silicone = { title: await p2.title(), h1: (await p2.textContent("h1")).trim(), errors: e2 };
  results.silicone.ok = e2.length === 0 && /Digital Silicone/.test(results.silicone.h1);
  await p2.screenshot({ path: "results/page-silicone.png" });
  await browser.close(); if (srv) srv.close();
  const pass = errors.length === 0 && Object.values(results.demos).every(d => d.ok) && results.custom.ok && results.silicone.ok;
  results.pass = pass;
  console.log(JSON.stringify(results, null, 2));
  process.exit(pass ? 0 : 1);
})().catch(e => { console.error(e); process.exit(1); });
