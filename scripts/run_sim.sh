#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"
mkdir -p sim

iverilog -o sim/sim_riscv.out -s testbench rtl/*.v tb/top/testbench.v
vvp sim/sim_riscv.out

if [ -f sim/riscvtest.vcd ] && command -v gtkwave >/dev/null 2>&1; then
  gtkwave sim/riscvtest.vcd &
fi
