#!/usr/bin/env bash
# Roda no servidor. Mede a vazão de leitura (MB/s) para blocos de 4 KB a 4 MB,
# com O_DIRECT (disco) e com cache de página (RAM).
# Saídas: resultados/vazao.csv e resultados/ambiente.txt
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
  echo "arquivo: ${MB} MB"
  echo "--- disco"
  lsblk -d -o NAME,MODEL,ROTA,SIZE,TRAN | sed -n '1,2p'
  for f in max_sectors_kb read_ahead_kb nr_requests; do echo "$f=$(cat /sys/block/sda/queue/$f)"; done
  echo "queue_depth=$(cat /sys/block/sda/device/queue_depth 2>/dev/null)"
  echo "sata_link: $(cat /sys/class/ata_link/link1/sata_spd 2>/dev/null)"
  echo "--- rede"
  echo "enp2s0 velocidade (Mb/s): $(cat /sys/class/net/enp2s0/speed 2>/dev/null)"
  echo "--- controladores (lspci)"
  lspci | grep -iE "sata|ahci|ethernet" || true
} > resultados/ambiente.txt

gcc -O2 leitor_bloco.c -o leitor_bloco
[ -f "$ARQ" ] || dd if=/dev/urandom of="$ARQ" bs=1M count="$MB" status=none
sync
cat "$ARQ" > /dev/null

snap_ahci() { awk 'NR==1{n=NF;next} $0 ~ /ahci/ {s=0; for(i=2;i<=n+1;i++) s+=$i; print s}' /proc/interrupts; }

echo "bloco_kb,modo,repeticao,tempo_s,mb_por_s,interrupcoes_disco" > resultados/vazao.csv
for modo in direto cache; do
  for kb in 4 16 64 256 1024 4096; do
    for r in $(seq 1 "$REP"); do
      cat "$ARQ" > /dev/null                       # garante o arquivo no cache para o modo "cache"
      a0=$(snap_ahci)
      saida=$(taskset -c "$CORE" ./leitor_bloco "$ARQ" "$kb" "$modo")
      a1=$(snap_ahci)
      tempo=$(echo "$saida" | awk '{print $1}')
      mbs=$(echo "$saida" | awk '{print $2}')
      echo "$kb,$modo,$r,$tempo,$mbs,$((a1-a0))" | tee -a resultados/vazao.csv
    done
  done
done
