read_liberty /home/vatsaram/vlsi/axi4_xbar_cdc/synth/lib/nangate45_fast.lib
read_verilog build/synth/axi4_xbar_cdc_top_sta_clean.v
link_design axi4_xbar_cdc_top
read_sdc ./synth/sdc/axi4_xbar_cdc_top.sdc
set_clock_groups -asynchronous -group {clk_core} -group {clk_m0}
report_checks -path_delay min -group_count 5 -format summary -digits 3
report_tns
report_wns
