#!/usr/bin/env bash
# Roda no servidor. Compara páginas normais (4 KB) e grandes (2 MB) no pointer chasing.
# Saída: resultados/tlb.csv (tamanho_kb,paginas,repeticao,ns_por_acesso,tlb_misses_por_acesso,huge_kb)
# tlb_misses_por_acesso = (misses da execução completa − misses só da montagem do vetor) ÷ passos
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p resultados
CORE=2
REP=3
PASSOS=50000000

{
  echo "data: $(date -Is)"
  echo "kernel: $(uname -r)"
  echo "gcc: $(gcc --version | head -1)"
  echo "governor: $(sort -u /sys/devices/system/cpu/cpu*/cpufreq/scaling_governor | tr '\n' ' ')"
  echo "thp: $(cat /sys/kernel/mm/transparent_hugepage/enabled)"
} > resultados/ambiente.txt

gcc -O2 cache_tlb.c -o cache_tlb

medir() {   # $1=kb $2=modo $3=passos -> imprime "ns huge_kb misses"
  local saida
  saida=$(taskset -c "$CORE" perf stat -x, -e dTLB-load-misses ./cache_tlb "$1" "$2" "$3" 2>&1)
  local ns huge miss
  ns=$(echo "$saida"   | sed -nE 's/.*: ([0-9.]+) ns\/acesso.*/\1/p')
  huge=$(echo "$saida" | sed -nE 's/.*huge_kb=(-?[0-9]+).*/\1/p')
  miss=$(echo "$saida" | grep dTLB-load-misses | cut -d, -f1)
  echo "$ns $huge $miss"
}

echo "tamanho_kb,paginas,repeticao,ns_por_acesso,tlb_misses_por_acesso,huge_kb" > resultados/tlb.csv
for kb in 2048 4096 8192 16384 32768 65536 131072 262144; do
  for modo in normal grande; do
    base=$(medir "$kb" "$modo" 0 | cut -d' ' -f3)           # só a montagem do vetor
    for r in $(seq 1 $REP); do
      read -r ns huge miss < <(medir "$kb" "$modo" "$PASSOS")
      por_acesso=$(awk -v m="$miss" -v b="$base" -v p="$PASSOS" 'BEGIN{printf "%.4f", (m-b)/p}')
      echo "$kb,$modo,$r,$ns,$por_acesso,$huge" | tee -a resultados/tlb.csv
    done
  done
done
