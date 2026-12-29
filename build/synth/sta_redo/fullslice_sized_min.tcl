read_liberty /home/vatsaram/vlsi/axi4_xbar_cdc/synth/lib/nangate45_fast.lib
read_verilog ./build/synth/sta_redo/fullslice_sized_sta.v
link_design axi4_xbar_cdc_top
read_sdc ./synth/sdc/axi4_xbar_cdc_top.sdc
report_checks -path_delay min -group_count 3 -format summary -digits 3
report_checks -path_delay min -endpoint_count 1 -format full_clock_expanded -digits 3
report_tns
report_wns
