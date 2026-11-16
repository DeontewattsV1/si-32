# Si-32 build and verification. Tools: see TOOLCHAIN and scripts/setup-tools.sh.
SHELL := /bin/bash
.PHONY: all node mutants verilog check-export lint sim lockstep riscv-tests fpga-sim fpga repro sky130 equiv web-test clean

all: node verilog lint lockstep riscv-tests fpga-sim fpga repro sky130 equiv

node:                       ## headless counts, 4 demos, 60 random programs, speed
	@mkdir -p results
	node tools/si32.js all > results/node-all.json
	@node -e 'const d=require("./results/node-all.json");console.log("gates",d.stats.nand2,"ffs",d.stats.dff,"demos",d.demos.map(x=>x.id+":"+x.lockstep).join(" "),"random",d.random.passed+"/"+d.random.programs,"("+d.random.totalInstructions+" instr)","bench",d.bench.instrPerSec,"instr/s")'

mutants:                    ## fault-injection strength of the lockstep stimulus
	node tools/mutants.js 300 7 > results/mutants.json

verilog: hw/rtl/si32_core.v
hw/rtl/si32_core.v: web/si32-core.js tools/export-verilog.js
	node tools/export-verilog.js > $@

check-export:               ## the committed netlist must equal a fresh export
	node tools/export-verilog.js | cmp - hw/rtl/si32_core.v

lint: verilog
	@mkdir -p results
	verilator --lint-only -Wall -Wno-DECLFILENAME -Wno-UNUSEDSIGNAL --top-module si32_soc_sim hw/rtl/si32_cells.v hw/rtl/si32_core.v hw/rtl/si32_soc_sim.v
	verilator --lint-only -Wall -Wno-DECLFILENAME -Wno-UNUSEDSIGNAL --top-module si32_fpga_soc hw/rtl/si32_cells.v hw/rtl/si32_core.v hw/fpga/si32_fpga_soc.v
	-verilator --lint-only -Wall -Wno-DECLFILENAME --top-module si32_core hw/rtl/si32_cells.v hw/rtl/si32_core.v 2> results/lint-unused.txt; grep -c UNUSEDSIGNAL results/lint-unused.txt || true
	@echo "lint OK (UNUSEDSIGNAL list for dead gates in results/lint-unused.txt)"

build/obj_sim/si32_sim: hw/rtl/si32_core.v hw/rtl/si32_cells.v hw/rtl/si32_soc_sim.v hw/sim/tb.cpp
	verilator --cc --exe --build -O3 -j 8 --x-assign 0 --x-initial 0 -Wno-UNUSEDSIGNAL -Wno-UNOPTPUBLIC \
	  --Mdir build/obj_sim --top-module si32_soc_sim hw/rtl/si32_cells.v hw/rtl/si32_core.v hw/rtl/si32_soc_sim.v hw/sim/tb.cpp -o si32_sim > build/verilate.log
sim: build/obj_sim/si32_sim

lockstep: sim
	tests/verilator-lockstep.sh

riscv-tests: sim
	tests/riscv/build.sh
	node tests/riscv/run.js | tee results/riscv-tests.txt

fpga-sim: verilog
	tests/fpga-sim.sh

fpga: verilog
	hw/fpga/build.sh build/fpga
	@grep -E "Max frequency" build/fpga/nextpnr.log | tail -1

repro: verilog               ## build the bitstream twice from scratch and compare
	rm -rf build/repro-a build/repro-b
	hw/fpga/build.sh build/repro-a > build/repro-a.sha
	hw/fpga/build.sh build/repro-b > build/repro-b.sha
	@cat build/repro-a.sha; diff build/repro-a.sha build/repro-b.sha && echo "REPRODUCIBLE: bitstream, netlist and config identical across two builds"

sky130: verilog
	@mkdir -p build/sky130 results
	yosys -q -l build/sky130/yosys-sky130.log hw/synth/sky130.ys > /dev/null
	@grep -E "cells$$|Chip area|sequential" build/sky130/sky130-area.txt

equiv: sky130
	@mkdir -p build/equiv results
	yosys -q -l build/equiv/prep.log hw/synth/equiv-prep.ys > /dev/null
	sed -i 's/ re clk 2$$/ re clk 0/' build/equiv/gate_sky130.blif
	yosys-abc -c "dsec -v build/equiv/gold.blif build/equiv/gate_sky130.blif" | tee results/equiv-sky130.txt | tail -1
	grep -q "Networks are equivalent" results/equiv-sky130.txt
	yosys -q -l build/equiv/prep-ecp5.log hw/synth/equiv-ecp5-prep.ys > /dev/null
	yosys-abc -c "dsec -v build/equiv/gold.blif build/equiv/gate_ecp5.blif" | tee results/equiv-ecp5.txt | tail -1
	grep -q "Networks are equivalent" results/equiv-ecp5.txt

web-test:
	node tests/web/pages.test.js > results/web-test.json

clean:
	rm -rf build
