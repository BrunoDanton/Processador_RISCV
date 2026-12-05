#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"
mkdir -p sim/unit

RTL=(rtl/*.v)

if [ "${1:-}" != "" ]; then
  TBS=("tb/unidade/tb_${1}.v")
else
  TBS=(tb/unidade/tb_*.v)
fi

ok=0
falha=0

for tb in "${TBS[@]}"; do
  nome="$(basename "$tb" .v)"
  out="sim/unit/${nome}.vvp"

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
echo "Resultado unitarios: $ok OK, $falha com falha."
[ "$falha" -eq 0 ]
