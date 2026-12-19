read_liberty synth/lib/nangate45_slow.lib
read_verilog build/synth/axi4_xbar_cdc_top_fullslice_sized.v
link_design axi4_xbar_cdc_top
read_sdc synth/sdc/axi4_xbar_cdc_top.sdc

puts "=== SETUP TIMING SUMMARY (SLOW CORNER) ==="
report_tns
report_wns
report_checks -path_delay max -group_count 5 -fields {slew cap input_pins nets fanout} -digits 3

puts "=== HOLD TIMING SUMMARY (SLOW CORNER) ==="
report_checks -path_delay min -group_count 3 -digits 3
exit
