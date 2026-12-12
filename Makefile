# Si-32 build and verification. Tools: see TOOLCHAIN and scripts/setup-tools.sh.
SHELL := /bin/bash
.PHONY: formal dmr-test traps-test oracle fpga-post-synth-sim sta all node mutants verilog check-export lint sim lockstep riscv-tests fpga-sim fpga repro sky130 equiv web-test clean

all: node verilog lint lockstep riscv-tests traps-test oracle fpga-sim fpga-post-synth-sim fpga repro sky130 sta equiv dmr-test formal

node:                       ## headless counts, 4 demos, 60 random programs, speed
	@mkdir -p results
	node tools/si32.js all > results/node-all.json
	@node -e 'const d=require("./results/node-all.json");console.log("gates",d.stats.nand2,"ffs",d.stats.dff,"demos",d.demos.map(x=>x.id+":"+x.lockstep).join(" "),"random",d.random.passed+"/"+d.random.programs,"("+d.random.totalInstructions+" instr)","bench",d.bench.instrPerSec,"instr/s")'

mutants:                    ## fault-injection strength of the lockstep stimulus
	node tools/mutants.js 300 7 > results/mutants.json

verilog: hw/rtl/si32_core.v
hw/rtl/si32_core.v: web/si32-core.js tools/export-verilog.js
	node tools/export-verilog.js > $@
	node tools/export-verilog.js --nff > hw/rtl/si32_nff.vh

check-export:               ## the committed netlist must equal a fresh export
	node tools/export-verilog.js | cmp - hw/rtl/si32_core.v

lint: verilog
	@mkdir -p results
	verilator --lint-only -Ihw/rtl -Wall -Wno-SYNCASYNCNET -Wno-DECLFILENAME -Wno-UNUSEDSIGNAL --top-module si32_soc_sim hw/rtl/si32_cells.v hw/rtl/si32_core.v hw/rtl/si32_soc_sim.v
	verilator --lint-only -Ihw/rtl -Wall -Wno-SYNCASYNCNET -Wno-DECLFILENAME -Wno-UNUSEDSIGNAL --top-module si32_fpga_soc hw/rtl/si32_cells.v hw/rtl/si32_core.v hw/fpga/si32_fpga_soc.v
	-verilator --lint-only -Ihw/rtl -Wall -Wno-SYNCASYNCNET -Wno-DECLFILENAME --top-module si32_core hw/rtl/si32_cells.v hw/rtl/si32_core.v 2> results/lint-unused.txt; grep -c UNUSEDSIGNAL results/lint-unused.txt || true
	@echo "lint OK (UNUSEDSIGNAL list for dead gates in results/lint-unused.txt)"

build/obj_sim/si32_sim: hw/rtl/si32_core.v hw/rtl/si32_cells.v hw/rtl/si32_soc_sim.v hw/sim/tb.cpp
	@mkdir -p build
	verilator --cc --exe --build -O3 -j 8 --x-assign 0 --x-initial 0 -Wno-UNUSEDSIGNAL -Wno-UNOPTPUBLIC -Ihw/rtl \
	  --Mdir build/obj_sim --top-module si32_soc_sim hw/rtl/si32_cells.v hw/rtl/si32_core.v hw/rtl/si32_soc_sim.v hw/sim/tb.cpp -o si32_sim > build/verilate.log
sim: build/obj_sim/si32_sim

lockstep: sim
	tests/verilator-lockstep.sh

riscv-tests: sim
	tests/riscv/build.sh
	tests/riscv/build-mi.sh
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

oracle: lockstep riscv-tests  ## independent oracle: Unicorn (QEMU RISC-V CPU) replays every case
	tools-cache/pyenv/bin/python tools/oracle_unicorn.py build/cases | tee results/oracle-unicorn.txt | tail -1

fpga-post-synth-sim: verilog  ## gate-level sim of the synth_ecp5 netlist with Yosys ECP5 cell models
	tests/fpga-post-synth-sim.sh

sta: sky130                 ## OpenSTA pre-layout timing of the sky130 netlist (apt package opensta)
	sta -no_splash hw/synth/sta-sky130.tcl > results/sta-sky130.txt 2>&1
	@grep -E "slack|^wns|^tns" results/sta-sky130.txt

traps-test:                 ## CSR/trap/misaligned directed program: gates vs reference vs hand-written expected output
	node tools/traps-test.js | tee results/traps-test.txt

dmr-test: verilog           ## DMR wrapper: fault-free run + single flip-flop upsets injected into core B
	node tools/export-verilog.js --inject > build/si32_core_inj.v
	verilator --cc --exe --build -O2 -j 8 -Ihw/rtl -Wno-UNUSEDSIGNAL -Wno-UNOPTPUBLIC -DSI32_DMR -DSI32_DMR_INJECT --Mdir build/obj_dmr --top-module si32_soc_sim \
	  hw/rtl/si32_cells.v hw/rtl/si32_core.v build/si32_core_inj.v hw/rtl/si32_dmr.v hw/rtl/si32_soc_sim.v hw/sim/tb_dmr.cpp -o tb_dmr > build/verilate-dmr.log
	node tools/mkcase.js demo:fact build/cases > /dev/null
	set -o pipefail; build/obj_dmr/tb_dmr 300 $$(sed -n "s/.define SI32_NFF //p" hw/rtl/si32_nff.vh) +MEM=build/cases/demo-fact.hex | tee results/dmr-test.txt

formal: verilog          ## SymbiYosys k-induction proofs on the core netlist and the DMR wrapper
	@mkdir -p build/formal results
	node tools/export-verilog.js --inject > build/formal/si32_core_inj.v
	cd hw/formal && sby -f -d ../../build/formal/core core.sby > ../../results/formal-core.log
	cd hw/formal && sby -f --prefix ../../build/formal/dmr dmr.sby nofalse > ../../results/formal-dmr-nofalse.log
	cd hw/formal && sby -f --prefix ../../build/formal/dmr dmr.sby detect > ../../results/formal-dmr-detect.log
	@grep -h "DONE" results/formal-*.log
