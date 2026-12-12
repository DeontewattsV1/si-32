// Verilator lockstep testbench for the exported Si-32 gate netlist.
// After every clock edge the architectural state (pc, x1..x31) read from the
// netlist's flip-flops is hashed and compared with the JS reference trace.
#include "Vsi32_soc_sim.h"
#include "Vsi32_soc_sim___024root.h"
#include "Vsi32_soc_sim_si32_soc_sim.h"
#include "verilated.h"
#include <cstdio>
#include <cstdint>
#include <cstring>
#include <vector>
#include <chrono>
static uint32_t fnv(uint32_t pc, const uint32_t *x) {
  uint32_t h = 0x811c9dc5u;
  auto mix = [&](uint32_t w) { for (int k = 0; k < 4; k++) { h ^= (w >> (8 * k)) & 255u; h *= 0x01000193u; } };
  mix(pc); for (int r = 1; r < 32; r++) mix(x[r]);
  return h;
}
int main(int argc, char **argv) {
  if (argc < 4) { fprintf(stderr, "usage: tb <trace> <mem-out> <max> +MEMFILE...\n"); return 2; }
  Verilated::commandArgs(argc, argv);
  FILE *tf = fopen(argv[1], "rb");
  if (!tf) { perror(argv[1]); return 2; }
  std::vector<uint32_t> tr; uint32_t buf[2];
  while (fread(buf, 4, 2, tf) == 2) { tr.push_back(buf[0]); tr.push_back(buf[1]); }
  fclose(tf);
  size_t expected = tr.size() / 2, maxc = strtoul(argv[3], 0, 10);
  auto *top = new Vsi32_soc_sim;
  top->clk = 0; top->rst = 1; top->eval(); top->clk = 1; top->eval(); top->clk = 0; top->rst = 0; top->eval();
  size_t n = 0; int bad = 0;
  auto t0 = std::chrono::steady_clock::now();
  size_t clocks = 0;
  while (n < maxc && clocks < 40 * maxc + 100) {
    int halting = top->halt, stalled = top->stall;
    top->clk = 1; top->eval(); top->clk = 0; top->eval(); clocks++;
    if (stalled) continue;            // this clock did not retire an instruction
    uint32_t x[32] = {0};
    for (int r = 1; r < 32; r++) x[r] = top->state[r];
    uint32_t pc = top->state[0];
    if (n >= expected) { fprintf(stderr, "FAIL: netlist ran past the reference (%zu steps)\n", expected); bad = 1; break; }
    if (pc != tr[2 * n] || fnv(pc, x) != tr[2 * n + 1]) {
      fprintf(stderr, "FAIL: state differs after %zu instructions (pc %08x ref %08x)\n", n + 1, pc, tr[2 * n]); bad = 1; n++; break;
    }
    n++;
    if (halting) break;
  }
  double s = std::chrono::duration<double>(std::chrono::steady_clock::now() - t0).count();
  fflush(stdout);
  if (!bad && n != expected) { fprintf(stderr, "FAIL: netlist stopped after %zu of %zu instructions\n", n, expected); bad = 1; }
  FILE *mf = fopen(argv[2], "wb");
  auto &ram = top->rootp->si32_soc_sim->ram;
  for (int i = 0; i < 0x20000; i++) { uint8_t b = ram[i]; fwrite(&b, 1, 1, mf); }
  fclose(mf);
  fprintf(stderr, "%s steps=%zu ref_steps=%zu seconds=%.3f ips=%.0f\n", bad ? "FAIL" : "LOCKSTEP_OK", n, expected, s, n / (s > 0 ? s : 1e-9));
  top->final(); delete top;
  return bad;
}
