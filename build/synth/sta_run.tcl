read_liberty ./synth/lib/nangate45_slow.lib
read_verilog ./build/synth/axi4_xbar_cdc_top_sta.v
link_design axi4_xbar_cdc_top
read_sdc ./synth/sdc/axi4_xbar_cdc_top.sdc
report_checks -path_delay max -group_count 5 -format summary -digits 3
report_checks -path_delay min -group_count 5 -format summary -digits 3
report_tns
report_wns
