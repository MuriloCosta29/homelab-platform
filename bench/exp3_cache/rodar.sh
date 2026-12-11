#!/usr/bin/env bash
# Roda no servidor. Mede ns por acesso para vetores de 16 KB a 256 MB.
# Saída: resultados/cache.csv (tamanho_kb,repeticao,ns_por_acesso)
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p resultados
CORE=2
REP=3

{
  echo "data: $(date -Is)"
  echo "kernel: $(uname -r)"
  echo "gcc: $(gcc --version | head -1)"
  echo "governor: $(sort -u /sys/devices/system/cpu/cpu*/cpufreq/scaling_governor | tr '\n' ' ')"
  lscpu | grep -E "Model name|L1d|L2|L3"
} > resultados/ambiente.txt

gcc -O2 cache.c -o cache

echo "tamanho_kb,repeticao,ns_por_acesso" > resultados/cache.csv
for kb in 16 32 64 128 256 512 1024 2048 4096 8192 12288 16384 32768 65536 131072 262144; do
  for r in $(seq 1 $REP); do
    ns=$(taskset -c "$CORE" ./cache "$kb" | sed -E 's/.*: ([0-9.]+) ns.*/\1/')
    echo "$kb,$r,$ns" | tee -a resultados/cache.csv
  done
done
