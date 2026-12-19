# Multi-clock SDC for axi4_xbar_cdc_top (Nangate45)
# Core crossbar clock: 200 MHz (5.0 ns)
# Async Master 0 clock: 166.7 MHz (6.0 ns)

create_clock -name clk_core -period 5.0 [get_ports clk_i]
create_clock -name clk_m0   -period 6.0 [get_ports m0_clk_i]

set_clock_groups -asynchronous -group {clk_core} -group {clk_m0}

set_clock_uncertainty -setup 0.15 [all_clocks]
set_clock_uncertainty -hold  0.05 [all_clocks]

# Constrain Master 0 domain I/Os against clk_m0
set m0_inputs  [get_ports {m0_rst_ni m0_axi_*} -filter "direction == in"]
set m0_outputs [get_ports {m0_axi_*} -filter "direction == out"]
set_input_delay  -clock clk_m0 1.2 $m0_inputs
set_output_delay -clock clk_m0 1.2 $m0_outputs

# Constrain Core domain I/Os against clk_core
set core_inputs  [get_ports {rst_ni addr_map_i* m0_quiesce_req_i m12_axi_* s_axi_*} -filter "direction == in"]
set core_outputs [get_ports {m0_quiesced_o m0_watchdog_err_o m12_axi_* s_axi_*} -filter "direction == out"]
set_input_delay  -clock clk_core 1.0 $core_inputs
set_output_delay -clock clk_core 1.0 $core_outputs
