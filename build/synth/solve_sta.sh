#!/usr/bin/env bash
set -euo pipefail

SRC="build/synth/axi4_xbar_cdc_top_mask_abc4500.v"
STA_V="build/synth/axi4_xbar_cdc_top_sta_clean.v"
SDC="./synth/sdc/axi4_xbar_cdc_top.sdc"
LIB_MAX="/home/vatsaram/vlsi/axi4_xbar_cdc/synth/lib/nangate45_slow.lib"
LIB_MIN="/home/vatsaram/vlsi/axi4_xbar_cdc/synth/lib/nangate45_fast.lib"

# 1. Rewrite LHS concat/slice assigns into scalar assigns (STA-only copy)
python3 - "$SRC" "$STA_V" << 'PY'
import re, sys

src, dst = sys.argv[1], sys.argv[2]
with open(src, "r", errors="replace") as f:
    text = f.read()

# Expand simple LHS part-selects: assign lhs[hi:lo] = rhs[hi:lo];
def repl_slice(m):
    lhs, hi, lo, rhs = m.group(1).strip(), int(m.group(2)), int(m.group(3)), m.group(4).strip()
    rhs_m = re.match(r'^(.+?)\[(\d+):(\d+)\]$', rhs)
    if rhs_m and int(rhs_m.group(2)) - int(rhs_m.group(3)) == hi - lo:
        rbase, rhi, rlo = rhs_m.group(1).strip(), int(rhs_m.group(2)), int(rhs_m.group(3))
        step = -1 if hi >= lo else 1
        lines = [f"  assign {lhs}[{i}] = {rbase}[{rhi - (hi - i)}];" for i in range(hi, lo + step, step)]
        return "\n".join(lines)
    return m.group(0)

text = re.sub(r'^\s*assign\s+([^\s;]+)\[(\d+):(\d+)\]\s*=\s*([^;]+);', repl_slice, text, flags=re.M)

# Expand LHS concatenations: assign {a, b} = {x, y};
def repl_concat(m):
    lhs_items = [x.strip() for x in m.group(1).split(",")]
    rhs = m.group(2).strip()
    rm = re.match(r'^\{(.+)\}$', rhs)
    if not rm:
        return m.group(0)
    rhs_items = [x.strip() for x in rm.group(1).split(",")]
    if len(lhs_items) == len(rhs_items):
        return "\n".join(f"  assign {l} = {r};" for l, r in zip(lhs_items, rhs_items))
    return m.group(0)

text = re.sub(r'^\s*assign\s+\{([^}]+)\}\s*=\s*([^;]+);', repl_concat, text, flags=re.M)

with open(dst, "w") as f:
    f.write(text)
print("Wrote", dst)
