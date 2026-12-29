read_liberty synth/lib/nangate45_typ.lib
read_verilog build/p0_xbar_synth/axi_xbar_3x3_netlist.v
link_design axi_xbar_3x3_wrap
create_clock -name clk_i -period 5.0 [get_ports clk_i]
set_input_delay 0.5 -clock clk_i [remove_from_collection [all_inputs] [get_ports clk_i]]
set_output_delay 0.5 -clock clk_i [all_outputs]
report_checks -path_delay max -group_count 3 -fields {slew cap input_pins nets fanout}
report_tns
report_wns
exit
