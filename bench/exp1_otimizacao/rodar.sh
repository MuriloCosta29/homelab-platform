#!/usr/bin/env bash
# Roda no servidor. Compila soma.c com -O0 e -O2 e mede com perf stat.
# Uso: ./rodar.sh
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p resultados
CORE=2
REP=5

# Ambiente, para o resultado ser reproduzível
{
  echo "data: $(date -Is)"
  echo "kernel: $(uname -r)"
  echo "gcc: $(gcc --version | head -1)"
  echo "governor: $(sort -u /sys/devices/system/cpu/cpu*/cpufreq/scaling_governor | tr '\n' ' ')"
  echo "perf_event_paranoid: $(cat /proc/sys/kernel/perf_event_paranoid)"
  lscpu | grep -E "Model name|^CPU\(s\)|L1d|L2|L3"
} > resultados/ambiente.txt

gcc -O0 soma.c -o soma_O0
gcc -O2 soma.c -o soma_O2

for otim in O0 O2; do
  echo ">>> medindo -$otim"
  taskset -c "$CORE" perf stat -r "$REP" -e cycles,instructions,task-clock \
      ./soma_"$otim" > /dev/null 2> resultados/perf_"$otim".txt
  cat resultados/perf_"$otim".txt
done
