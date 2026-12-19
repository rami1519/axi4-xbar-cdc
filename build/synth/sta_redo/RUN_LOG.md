# axi4_xbar_cdc Checkpoint (2026-12-19)

## Timing (Pre-CTS, Unpipelined)
- Netlist: `./build/synth/sta_redo/fullslice_buf_hi_sta.v` (35,681.51 um^2, 42.04% seq)
- SDC: `./build/synth/sta_redo/axi4_xbar_cdc_top_baseline_8p5ns.sdc` (`clk_core=8.5ns` / ~117.6 MHz, `clk_m0=6.0ns` / 166.7 MHz)
- Setup (slow): WNS 0.00 ns, TNS 0.00 ns
- Hold (fast): WNS 0.00 ns, TNS 0.00 ns (-0.001 ns sub-ps rounding on self-loop/CDC flops)
- Note: OpenROAD + Nangate45 LEF/RC not installed in WSL2 tools dir; PnR deferred.

## Verification
- Suite: `./build/sim_rand_dbg/Vtb_axi4_xbar_rand` (Verilator 5.055, `--binary --timing -Wall --assert`)
- Result: PASSED (199 B-resps, 640 R-beats checked across Phases A, B, C)
- Mutation gate (`scripts/run_bug_injection.py`): 4/4 caught in sim (MUT-1..MUT-4)
