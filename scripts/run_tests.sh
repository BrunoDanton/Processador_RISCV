#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"
mkdir -p sim/unit sim/integracao

RTL=(rtl/*.v)
total_ok=0
total_falha=0

run_suite() {
  local title="$1"
  local out_dir="$2"
  shift 2
  local tbs=("$@")

  echo ""
  echo "==================== [ $title ] ===================="
  local ok=0
  local falha=0

  for tb in "${tbs[@]}"; do
    local nome
    nome="$(basename "$tb" .v)"
    local out="${out_dir}/${nome}.vvp"

    if ! iverilog -g2012 -Wall -Wno-timescale -s "$nome" -o "$out" "${RTL[@]}" "$tb"; then
      echo "[ NAO COMPILOU ] $nome"
      falha=$((falha + 1))
      continue
    fi

    local saida
    saida="$(vvp "$out" | grep -v '\$finish called' || true)"
    printf '%s\n' "$saida"

    if printf '%s\n' "$saida" | grep -q "FALHOU" || ! printf '%s\n' "$saida" | grep -q "TESTE OK"; then
      falha=$((falha + 1))
    else
      ok=$((ok + 1))
    fi
  done

  echo "Resultado ${title}: $ok OK, $falha com falha."
  total_ok=$((total_ok + ok))
  total_falha=$((total_falha + falha))
}

if [ "${1:-}" != "" ]; then
  run_suite "TESTES UNITARIOS" "sim/unit" "tb/unidade/tb_${1}.v"
else
  run_suite "TESTES UNITARIOS" "sim/unit" tb/unidade/tb_*.v
  run_suite "TESTES DE INTEGRACAO" "sim/integracao" tb/integracao/tb_int_*.v
fi

echo ""
echo "==================== [ RESUMO GERAL ] ===================="
echo "Total: $total_ok OK, $total_falha com falha."
[ "$total_falha" -eq 0 ]
