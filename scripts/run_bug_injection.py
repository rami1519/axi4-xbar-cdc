#!/usr/bin/env python3
import subprocess
import sys

MUTATIONS = [
    {
        "name": "MUT-1: ID Table Same-ID Hazard Bypass",
        "file": "rtl/xbar/axi4_id_table.sv",
        "old":  "assign can_issue_o  = tot_has_room && id_has_room && (id_unused || id_same_slv);",
        "new":  "assign can_issue_o  = tot_has_room && id_has_room && (id_unused || id_same_slv || 1'b1);",
    },
    {
        "name": "MUT-2: Premature W-Order FIFO Pop Before WLAST",
        "file": "rtl/xbar/axi4_xbar_top.sv",
        "old":  "assign s_w_last_fire[s] = s_w_valid[s] && s_w_ready[s] && s_w_pay[s].last;",
        "new":  "assign s_w_last_fire[s] = s_w_valid[s] && s_w_ready[s];",
    },
    {
        "name": "MUT-3: Raw Binary Pointer Crossing in Async FIFO",
        "file": "rtl/cdc/async_gray_fifo.sv",
        "old":  "assign wptr_gray_next = (wptr_bin_next >> 1) ^ wptr_bin_next;",
        "new":  "assign wptr_gray_next = wptr_bin_next;",
    },
    {
        "name": "MUT-4: Non-Zero WSTRB During Mid-Burst Reset Drain",
        "file": "rtl/cdc/axi4_cdc_bridge.sv",
        "old":  "m_axi_wstrb_o  = '0;",
        "new":  "m_axi_wstrb_o  = 4'hF;",
    },
]

def run_cmd(cmd, timeout=60):
    try:
        return subprocess.run(cmd, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, timeout=timeout)
    except subprocess.TimeoutExpired:
        return subprocess.CompletedProcess(cmd, returncode=124, stdout="TIMEOUT (Deadlock detected)")

def main():
    ver = run_cmd(["verilator", "--version"], timeout=15)
    print(f"Toolchain: {(ver.stdout or '').strip()}")

    caught = 0
    build_errors = 0
    for mut in MUTATIONS:
        path = mut["file"]
        with open(path, "r") as f:
            orig = f.read()
        assert mut["old"] in orig, f"Anchor not found in {path} for {mut['name']}"

        try:
            with open(path, "w") as f:
                f.write(orig.replace(mut["old"], mut["new"], 1))

            bld = run_cmd([
                "verilator", "--binary", "--timing", "--timescale", "1ns/1ps",
                "-Wall", "--assert", "-Wno-DECLFILENAME", "--top-module", "tb_axi4_xbar_rand",
                "-Mdir", "build/sim_mut", "-f", "scripts/rtl.f", "tb/sv/tb_axi4_xbar_rand.sv"
            ])
            if bld.returncode != 0:
                build_errors += 1
                print(f"[BUILD_ERROR]       {mut['name']} (rc={bld.returncode})")
                print(bld.stdout.strip())
                continue

            sim = run_cmd(["./build/sim_mut/Vtb_axi4_xbar_rand"], timeout=20)
            if sim.returncode != 0:
                first_err = next((ln for ln in sim.stdout.splitlines() if "Fatal" in ln or "Error" in ln or "TIMEOUT" in ln), "Assertion failed")
                print(f"[CAUGHT in sim]     {mut['name']} -> {first_err.strip()}")
                caught += 1
            else:
                print(f"[MISSED]            {mut['name']} (TESTBENCH DID NOT CATCH BUG!)")
        finally:
            with open(path, "w") as f:
                f.write(orig)

    print(f"\nBug-Injection Summary: {caught}/{len(MUTATIONS)} runtime-caught, {build_errors} build errors.")
    if build_errors != 0 or caught != len(MUTATIONS):
        sys.exit(1)

if __name__ == "__main__":
    main()
