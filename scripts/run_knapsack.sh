#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"
mkdir -p sim

iverilog -o sim/sim_knapsack.out -s tb_knapsack rtl/*.v tb/top/tb_knapsack.v

if [ "${1:-}" != "" ]; then
  vvp sim/sim_knapsack.out "+INPUT=$1"
else
  vvp sim/sim_knapsack.out
fi
