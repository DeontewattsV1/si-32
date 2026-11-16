// Verilator test of the FPGA wrapper: run a program from block-RAM init, decode
// the serial TX line bit by bit (8N1), print what the board would send.
#include "Vsi32_fpga_soc.h"
#include "verilated.h"
#include <cstdio>
#include <cstdlib>
int main(int argc, char **argv) {
  Verilated::commandArgs(argc, argv);
  const int DIV = 8;   // must match -GCLK_HZ / -GBAUD at verilate time
  long maxc = argc > 1 ? atol(argv[1]) : 50000000;
  auto *t = new Vsi32_fpga_soc;
  t->rst = 1;
  for (int i = 0; i < 4; i++) { t->clk = 0; t->eval(); t->clk = 1; t->eval(); }
  t->rst = 0;
  long c = 0, start = -1; int bits = 0, byte = 0, prev = 1;
  while (c < maxc && !t->halted) {
    t->clk = 0; t->eval(); t->clk = 1; t->eval(); c++;
    int tx = t->tx;
    if (start < 0 && prev == 1 && tx == 0) { start = c; bits = 0; byte = 0; }
    else if (start >= 0) {
      long k = c - start;                       // sample in the middle of each bit
      if (k % DIV == DIV / 2 && k / DIV >= 1 && k / DIV <= 8) { byte |= tx << (k / DIV - 1); bits++; }
      if (k == 9 * DIV + DIV / 2) { if (!tx) fprintf(stderr, "framing error\n"); putchar(byte); start = -1; }
    }
    prev = tx;
  }
  // let the last character drain
  for (int i = 0; i < 20 * DIV && start >= 0; i++) { t->clk = 0; t->eval(); t->clk = 1; t->eval(); c++; long k = c - start; int tx = t->tx;
    if (k % DIV == DIV / 2 && k / DIV >= 1 && k / DIV <= 8) byte |= tx << (k / DIV - 1);
    if (k == 9 * DIV + DIV / 2) { putchar(byte); start = -1; } }
  fflush(stdout);
  fprintf(stderr, "%s clocks=%ld\n", t->halted ? "HALTED" : "TIMEOUT", c);
  int ok = t->halted; delete t; return ok ? 0 : 1;
}
