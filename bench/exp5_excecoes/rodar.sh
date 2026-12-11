#!/usr/bin/env bash
# Roda no servidor. Conta traps, exceções e interrupções durante a leitura de um arquivo.
#   traps (chamadas de sistema): strace -c
#   exceções (page faults):      perf stat -e page-faults,major-faults
#   interrupções:                diferença do /proc/interrupts antes e depois
# Dois cenários:
#   cache:  leitura normal, arquivo já no cache de página (não toca no disco)
#   direto: O_DIRECT, ignora o cache e lê do disco a cada read()
# Saídas: resultados/contagens.csv e resultados/syscalls.csv
# (tempo_real_s inclui a espera pelo disco; tempo_cpu_s não)
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p resultados
CORE=2
REP=${REP:-3}
MB=${MB:-100}
ARQ=arquivo_teste.bin

{
  echo "data: $(date -Is)"
  echo "kernel: $(uname -r)"
  echo "arquivo: ${MB} MB, leitura de 4 KB em 4 KB"
  echo "CONFIG_HZ: $(grep -h '^CONFIG_HZ=' /boot/config-"$(uname -r)" 2>/dev/null || echo desconhecido)"
  echo "nucleos: $(nproc)"
  echo "disco: $(lsblk -d -o NAME,ROTA,SIZE,TYPE | sed -n '2p')"
} > resultados/ambiente.txt

gcc -O2 leitor.c -o leitor
[ -f "$ARQ" ] || dd if=/dev/urandom of="$ARQ" bs=1M count="$MB" status=none
sync
cat "$ARQ" > /dev/null          # deixa o arquivo no cache de página

# "total_interrupcoes timer_LOC ahci" (somando todos os núcleos)
snap() {
  awk 'NR==1{n=NF;next}
       {s=0; for(i=2;i<=n+1;i++) s+=$i; t+=s; if($1=="LOC:") l=s; if($0 ~ /ahci/) a=s}
       END{printf "%d %d %d\n", t, l, a}' /proc/interrupts
}

echo "cenario,repeticao,tempo_real_s,tempo_cpu_s,page_faults,major_faults,interrupcoes_total,timer_loc,disco_ahci" > resultados/contagens.csv
echo "cenario,chamadas_total,chamadas_read" > resultados/syscalls.csv

for cenario in cache direto; do
  arg=""; [ "$cenario" = "direto" ] && arg="direto"
  for r in $(seq 1 "$REP"); do
    read -r t0 l0 a0 < <(snap)
    perf_out=$(taskset -c "$CORE" perf stat -x, -e duration_time,page-faults,major-faults,task-clock ./leitor "$ARQ" $arg 2>&1 >/dev/null)
    read -r t1 l1 a1 < <(snap)
    pf=$(echo "$perf_out" | awk -F, '$3=="page-faults"{print $1}')
    mf=$(echo "$perf_out" | awk -F, '$3=="major-faults"{print $1}')
    ms=$(echo "$perf_out" | awk -F, '$3=="task-clock"{print $1}')          # tempo de CPU (ms): não conta a espera pelo disco
    dur=$(echo "$perf_out" | awk -F, '$3=="duration_time"{print $1}')       # tempo real (ns)
    echo "$cenario,$r,$(awk -v d="$dur" 'BEGIN{printf "%.4f", d/1e9}'),$(awk -v m="$ms" 'BEGIN{printf "%.4f", m/1000}'),$pf,$mf,$((t1-t0)),$((l1-l0)),$((a1-a0))" | tee -a resultados/contagens.csv
  done
  # chamadas de sistema (uma execução com strace, só para contar)
  strace -c -f -o "resultados/strace_${cenario}.txt" ./leitor "$ARQ" $arg > /dev/null
  total=$(awk '$NF=="total"{print $4}' "resultados/strace_${cenario}.txt")
  reads=$(awk '$NF=="read"{print $4}' "resultados/strace_${cenario}.txt")
  echo "$cenario,$total,$reads" | tee -a resultados/syscalls.csv
done
