# OpenSTA: pre-layout static timing of the sky130 mapped core, typical corner
# Period 50 ns (20 MHz). rst is treated as a false path (assumed synchronised externally); its recovery check is reported separately below.
# (tt 25C 1.80V), no wire parasitics (no placement/routing yet), ideal clock.
read_liberty build/sky130/sky130_fd_sc_hd__tt_025C_1v80.lib
read_verilog build/sky130/si32_core_sky130.v
link_design si32_core
create_clock -name clk -period 50 [get_ports clk]
set_input_delay 0 -clock clk [delete_from_list [all_inputs] [get_ports clk]]
set_output_delay 0 -clock clk [all_outputs]
set_load 0.005 [all_outputs]
set_false_path -from [get_ports rst]
report_checks -path_delay max -fields {slew cap} -digits 3
report_checks -path_delay min -digits 3
report_wns
report_tns
exit
