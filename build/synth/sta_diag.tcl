read_liberty -max 
read_liberty -min 
read_verilog 
link_design axi4_xbar_cdc_top
read_sdc 

puts "=== CLOCKS ==="
foreach clk [all_clocks] { puts "[get_name $clk] period=[get_property $clk period]" }

puts "=== WORST MAX PATHS ==="
report_checks -path_delay max -group_count 5 -format summary -digits 3

puts "=== TOP 5 FULL MAX PATHS ==="
report_checks -path_delay max -endpoint_count 5 -format full_clock_expanded -digits 3

puts "=== NEAR-ZERO (-0.05 to 0) COUNT ==="
set near_zero [llength [find_timing_paths -path_delay max -slack_max 0.0 -slack_min -0.05]]
puts "near_zero_count=$near_zero"

puts "=== TNS / WNS ==="
report_tns
report_wns
