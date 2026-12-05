#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"
mkdir -p sim/integracao

RTL=(rtl/*.v)
TBS=(tb/integracao/tb_int_*.v)

ok=0
falha=0

for tb in "${TBS[@]}"; do
  nome="$(basename "$tb" .v)"
  out="sim/integracao/${nome}.vvp"

  if ! iverilog -g2012 -Wall -Wno-timescale -s "$nome" -o "$out" "${RTL[@]}" "$tb"; then
    echo "[ NAO COMPILOU ] $nome"
    falha=$((falha + 1))
    continue
  fi

  saida="$(vvp "$out" | grep -v '\$finish called' || true)"
  printf '%s\n' "$saida"

  if printf '%s\n' "$saida" | grep -q "FALHOU" || ! printf '%s\n' "$saida" | grep -q "TESTE OK"; then
    falha=$((falha + 1))
  else
    ok=$((ok + 1))
  fi
done

echo ""
echo "Resultado integracao: $ok OK, $falha com falha."
[ "$falha" -eq 0 ]
