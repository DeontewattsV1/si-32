// DMR fault-injection test: fault-free run (alarm must stay 0), then N runs that
// each flip one random flip-flop of core B at one random clock (single-event upset).
#include "Vsi32_soc_sim.h"
#include "verilated.h"
#include <cstdio>
#include <cstdlib>
#include <cstdint>
struct Res { long clocks; int halted, alarm; long alarmAt; };
static Res runOnce(int argc, char **argv, long injAt, int ff, long maxc) {
  auto *t = new Vsi32_soc_sim;
  for (int w = 0; w < (int)(sizeof(t->flip) / 4); w++) t->flip[w] = 0;
  t->clk = 0; t->rst = 1; t->eval(); t->clk = 1; t->eval(); t->clk = 0; t->rst = 0; t->eval();
  Res r{0, 0, 0, -1}; long extra = -1;
  while (r.clocks < maxc) {
    if (r.clocks == injAt) t->flip[ff / 32] ^= 1u << (ff % 32);
    int h = t->halt;
    t->clk = 1; t->eval(); t->clk = 0; t->eval(); r.clocks++;
    if (r.clocks == injAt + 1) t->flip[ff / 32] ^= 1u << (ff % 32);
    if (t->alarm && r.alarmAt < 0) r.alarmAt = r.clocks;
    if (h && extra < 0) { r.halted = 1; extra = 3; }
    if (extra >= 0 && extra-- == 0) break;
  }
  r.alarm = t->alarm; t->final(); delete t; return r;
}
int main(int argc, char **argv) {
  Verilated::commandArgs(argc, argv);
  int N = argc > 1 ? atoi(argv[1]) : 100;
  const int NFF = argc > 2 ? atoi(argv[2]) : 1;   // number of flip-flops (SI32_NFF)
  Res g = runOnce(argc, argv, -10, 0, 5000000);
  printf("fault-free: halted=%d alarm=%d clocks=%ld\n", g.halted, g.alarm, g.clocks);
  srand(12345); int det = 0; double lat = 0; long maxLat = 0;
  for (int i = 0; i < N; i++) {
    int ff = rand() % NFF; long at = 1 + rand() % (g.clocks - 1);
    Res r = runOnce(argc, argv, at, ff, 2 * g.clocks + 1000);
    if (r.alarm) { det++; long l = r.alarmAt - at; lat += l; if (l > maxLat) maxLat = l; }
    else printf("UNDETECTED ff=%d at=%ld\n", ff, at);
  }
  printf("SEU injections into core B: %d, detected %d (%.1f%%), mean latency %.2f clocks, max %ld (flip-flops %d)\n", N, det, 100.0 * det / N, det ? lat / det : 0, maxLat, NFF);
  int ok = g.halted && !g.alarm && det == N;
  printf("%s\n", ok ? "DMR_TEST PASS" : "DMR_TEST FAIL");
  return ok ? 0 : 1;
}
