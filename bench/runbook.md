# Runbook: repetir o baseline de desempenho do `star-platinum`

## Objetivo

Repetir do zero os experimentos 1 (`-O0` vs `-O2`) e 2 (previsão de desvio) e chegar aos mesmos tipos de resultado do `relatorio.md`.

## Pré-requisitos

- Acesso por SSH ao servidor (Ubuntu Server com `gcc` e `perf` instalados).
- Um usuário com `sudo` no servidor.
- Os arquivos desta pasta `bench/` no computador de onde você vai conectar.

Conferir as ferramentas:

```bash
gcc --version
perf --version
```

Se faltar o `perf`:

```bash
sudo apt install linux-tools-common linux-tools-generic
```

## Passos

### 1. Liberar a leitura dos contadores de hardware

Por padrão, o `perf` não deixa um usuário comum ler ciclos e instruções (`perf_event_paranoid = 4`). Para a medição, baixar para 1:

```bash
sudo sysctl -w kernel.perf_event_paranoid=1
```

A mudança **volta ao padrão quando o servidor reinicia**.

### 2. Fixar a frequência (governor `performance`)

No governor `powersave`, a frequência varia e deixa a medição instável:

```bash
echo performance | sudo tee /sys/devices/system/cpu/cpu*/cpufreq/scaling_governor
```

Também volta ao padrão no reinício.

### 3. Confirmar que o `perf` funciona

```bash
perf stat -e cycles,instructions true
```

Deve aparecer o número de `cycles` e `instructions`. Se aparecer `No supported events found`, repetir o passo 1.

### 4. Copiar os experimentos para o servidor

No computador de origem, dentro de `bench/`:

```bash
ssh SERVIDOR 'mkdir -p ~/bench'
scp -r exp1_otimizacao exp2_desvio SERVIDOR:bench/
```

### 5. Rodar o Experimento 1

```bash
ssh SERVIDOR 'cd ~/bench/exp1_otimizacao && ./rodar.sh'
```

O script compila `soma.c` com `-O0` e `-O2`, fixa o programa no núcleo 2 (`taskset -c 2`) e roda `perf stat -r 5`. Leva menos de 1 minuto. Saídas em `resultados/`: `ambiente.txt`, `perf_O0.txt`, `perf_O2.txt`.

### 6. Rodar o Experimento 2

```bash
ssh SERVIDOR 'cd ~/bench/exp2_desvio && ./rodar.sh'
```

Mede 4 combinações (ordenado/aleatório × `if`/máscara). Leva cerca de 1 minuto. Saídas em `resultados/`: `ambiente.txt`, `desvio.s` (assembly gerado) e um `perf_*.txt` por combinação.

### 7. Trazer os resultados de volta

```bash
scp -r SERVIDOR:bench/exp1_otimizacao/resultados/. exp1_otimizacao/resultados/
scp -r SERVIDOR:bench/exp2_desvio/resultados/. exp2_desvio/resultados/
```

### 8. Calcular as métricas

Com os números de cada `perf_*.txt`:

| Métrica | Fórmula |
|---|---|
| CPI | ciclos ÷ instruções |
| IPC | instruções ÷ ciclos (= 1 ÷ CPI) |
| Frequência real | ciclos ÷ tempo |
| `branch-misses` por elemento | `branch-misses` ÷ 655.360.000 |
| Custo de cada erro de desvio | (ciclos B − ciclos A) ÷ (misses B − misses A) |

### 9. Conferir o assembly (opcional, mas recomendado)

```bash
gcc -O2 -S exp1_otimizacao/soma.c -o /tmp/soma_O2.s && grep paddd /tmp/soma_O2.s
```

Deve aparecer `paddd` (soma vetorial) no `-O2`. No Experimento 2, `exp2_desvio/resultados/desvio.s` deve ter um `jbe` no laço do `if` (desvio real).

### 10. Desfazer as mudanças do servidor (opcional)

Voltam sozinhas ao reiniciar. Para desfazer na hora:

```bash
sudo sysctl -w kernel.perf_event_paranoid=4
echo powersave | sudo tee /sys/devices/system/cpu/cpu*/cpufreq/scaling_governor
```

## Resultado esperado

Valores de referência da execução registrada em `relatorio.md` (podem variar um pouco entre execuções):

| Medição | Referência |
|---|---|
| Exp. 1, `-O0` | IPC ≈ 1,5; tempo ≈ 1,2 s |
| Exp. 1, `-O2` | IPC ≈ 3,8; tempo ≈ 0,076 s |
| Exp. 2, A (ordenado + `if`) | `branch-misses` ≈ 0,05% dos elementos |
| Exp. 2, B (aleatório + `if`) | `branch-misses` ≈ 50% dos elementos; ≈ 8,7× mais lento que A |

A variação entre as 5 repetições de uma mesma medição deve ficar abaixo de 2% (aparece no `+- x%` do `perf`).

## Problemas comuns

- **`No supported events found` no `perf stat`:** o `perf_event_paranoid` está alto. Repetir o passo 1.
- **Tempos muito diferentes dos de referência:** conferir se o governor está em `performance` (`cat /sys/devices/system/cpu/cpu0/cpufreq/scaling_governor`) e se não há outro processo pesado rodando (`top`).
- **O `-O2` roda em 0 segundos ou o `perf` mostra poucas instruções:** o compilador pode ter apagado o laço. O programa precisa imprimir o resultado (`soma`) no final.
- **No Experimento 2, o `if` ficou rápido com dados aleatórios:** o compilador pode ter trocado o `if` por `cmov`. Conferir o `desvio.s` e manter as flags `-fno-if-conversion -fno-if-conversion2`.
- **`ssh: connect to host ... Connection refused`:** o servidor não está acessível por aquele endereço. Testar outro caminho de acesso (por exemplo, a rede privada do Tailscale) ou conferir se o serviço SSH está ativo no servidor.
