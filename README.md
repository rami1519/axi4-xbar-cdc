# axi4-xbar-cdc

A cozy 3x3 AXI4 crossbar that keeps its cool across clock domains—and drains mid-burst resets cleanly.

Frozen at **v1.2-freeze** (`eb3b093`) with `rst_sync_2ff` wired across the CDC FIFOs, Verilator 5.054+ reproducibility, and an 8.5 ns (~118 MHz) OpenSTA baseline (restricted Nangate `.lib` files excluded).

## Layout

| Path | Purpose |
|---|---|
| `rtl/axi4_xbar_cdc_top.sv` | Top-level integration of CDC bridge and 3x3 AXI4 crossbar |
| `rtl/cdc/` | Async Gray-code FIFOs, holding registers, `WSTRB=0` dummy padding, and drain FSM |
| `rtl/xbar/` | Crossbar top, address decode, arbitration, ID hazard table, W-order FIFO, and DECERR slave |
| `rtl/common/`, `rtl/pkg/` | Shared types, register slices, and synchronous FIFOs |
| `tb/` | Unit and randomized Verilator testbenches (`tb_axi4_xbar_rand.sv`) |
| `scripts/` | Filelist (`rtl.f`) and mutation runner (`run_bug_injection.py`) |
| `synth/`, `build/synth/sta_redo/` | Nangate45 libs, SDC/TCL scripts, `BASELINE_SUMMARY.txt`, and `RUN_LOG.md` |

## Checkpoint Summary

- **Pre-CTS STA (unpipelined):** `0.00 ns` setup/hold WNS & TNS at `clk_core = 8.5 ns` (~117.6 MHz), `clk_m0 = 6.0 ns` (166.7 MHz) on `fullslice_buf_hi_sta.v` (`35,681.51 um^2`, `42.04%` seq). PnR is deferred.
- **Randomized CDC + Xbar (`Vtb_axi4_xbar_rand`):** 1,000-seed sweep passed on Verilator 5.054+ (`199 B-resps`, `640 R-beats` per run across Phases A, B, and C), plus `4/4` seeded bug-injection runtime catches.
- **Mutation gate (`scripts/run_bug_injection.py`):** `4/4` seeded faults caught in simulation (`MUT-1`..`MUT-4`).

## Reproduce

```bash
verilator --binary --timing --timescale 1ns/1ps -Wall --assert \
  -Wno-DECLFILENAME \
  --Mdir ./build/sim_rand_dbg \
  -f scripts/rtl.f \
  tb/sv/tb_axi4_xbar_rand.sv \
  --top-module tb_axi4_xbar_rand

./build/sim_rand_dbg/Vtb_axi4_xbar_rand
python3 scripts/run_bug_injection.py
```

## Deferred / Next

* Add runtime `+SEED` sweeps and differential checks against a reference crossbar (e.g., PULP `axi_xbar`).
* Evaluate an RTL pipeline cut on `u_ar_dec` -> `u_ar_id_tbl` if a `200 MHz` target is needed.
* Run PnR once OpenROAD and Nangate45 LEF/RC assets are available.

## Notes & Caveats

- **Reset drain semantics:** Beats still buffered in the CDC FIFO when M0 asserts reset are dropped during domain drain.
- **Seed sweeps:** Verified 100/100 seeds (`+verilator+seed+1`..`100`) on Verilator 5.055 after fixing the mid-burst reset race.
- **STA baseline:** Reproducible via `build/synth/sta_redo/baseline_max.tcl` and `baseline_min.tcl` against `axi4_xbar_cdc_top_baseline_8p5ns.sdc`. Restricted Nangate `.lib` files are excluded from version control.

## Formal Verification

- **Scopes & bounds:** Bounded model checking (BMC) via SymbiYosys + `boolector` (`formal/async_gray_fifo.sby` at depth 20 with cover at 32; `formal/axi4_cdc_bridge.sby` at depth 22 with cover at 28), using `slang` to elaborate `rst_sync_2ff.sv` alongside the CDC FIFOs.
- **Bridge caveat:** The `axi4_cdc_bridge` formal check assumes downstream is always ready; backpressure/stall corner cases are covered by the randomized Verilator sweep (`tb/sv/tb_axi4_xbar_rand.sv`) and mutation suite.
