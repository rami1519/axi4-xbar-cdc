read_liberty ./synth/lib/nangate45_fast.lib
read_verilog ./build/synth/sta_redo/fullslice_buf_hi_sta.v
link_design axi4_xbar_cdc_top
read_sdc ./build/synth/sta_redo/axi4_xbar_cdc_top_baseline_8p5ns.sdc
report_checks -path_delay min -group_count 5 -format summary -digits 3
report_tns
report_wns
