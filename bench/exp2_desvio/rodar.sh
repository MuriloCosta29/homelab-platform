#!/usr/bin/env bash
# Roda no servidor. Compila desvio.c e mede 4 combinações com perf stat.
# -fno-if-conversion*: impede o gcc de trocar o `if` por cmov (queremos o desvio de verdade).
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p resultados
CORE=2
REP=5

{
  echo "data: $(date -Is)"
  echo "kernel: $(uname -r)"
  echo "gcc: $(gcc --version | head -1)"
  echo "governor: $(sort -u /sys/devices/system/cpu/cpu*/cpufreq/scaling_governor | tr '\n' ' ')"
  echo "flags: -O1 -fno-if-conversion -fno-if-conversion2"
} > resultados/ambiente.txt

gcc -O1 -fno-if-conversion -fno-if-conversion2 desvio.c -o desvio
gcc -O1 -fno-if-conversion -fno-if-conversion2 -S desvio.c -o resultados/desvio.s   # evidência: assembly gerado

for combo in "ordenado if" "aleatorio if" "aleatorio mascara" "ordenado mascara"; do
  set -- $combo
  nome="${1}_${2}"
  echo ">>> medindo $nome"
  taskset -c "$CORE" perf stat -r "$REP" -e cycles,instructions,branches,branch-misses,task-clock \
      ./desvio "$1" "$2" > /dev/null 2> "resultados/perf_${nome}.txt"
  cat "resultados/perf_${nome}.txt"
done
