#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"
mkdir -p sim

iverilog -o sim/sim_all.out -s tb_all_programs rtl/*.v tb/top/tb_all_programs.v
vvp sim/sim_all.out
