read_liberty ./synth/lib/nangate45_slow.lib
read_verilog ./build/synth/sta_redo/fullslice_buf_hi_sta.v
link_design axi4_xbar_cdc_top
read_sdc ./synth/sdc/axi4_xbar_cdc_top.sdc
report_checks -path_delay max -group_count 5 -format summary -digits 3
report_checks -path_delay max -endpoint_count 1 -format full_clock_expanded -digits 3
report_tns
report_wns
