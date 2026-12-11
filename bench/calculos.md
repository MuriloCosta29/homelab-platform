# Cálculos do baseline de desempenho de `star-platinum`

Só as contas, na ordem do [relatorio.md](relatorio.md). Os números brutos vêm dos arquivos em `exp*/resultados/`. A interpretação está no relatório.

**Fórmulas usadas**

- CPI = ciclos ÷ instruções · IPC = instruções ÷ ciclos = 1 ÷ CPI
- tempo = ciclos ÷ frequência · frequência = ciclos ÷ tempo · ciclos = ns × GHz
- speedup = tempo antes ÷ tempo depois
- vazão (MB/s) = bytes ÷ tempo

Frequência real usada para converter ns em ciclos: **≈ 3,97 GHz** (turbo; a base é 2,80 GHz).

---

## Experimento 1: `-O0` vs `-O2`

Elementos processados: 32.768 × 20.000 repetições = **655.360.000**.

| | `-O0` | `-O2` |
|---|---|---|
| CPI = ciclos ÷ instruções | 4.788.533.083 ÷ 7.217.777.313 = **0,66** | 299.229.296 ÷ 1.148.470.872 = **0,26** |
| IPC = instruções ÷ ciclos | 7.217.777.313 ÷ 4.788.533.083 = **1,51** | 1.148.470.872 ÷ 299.229.296 = **3,84** |
| Instruções por elemento | 7.217.777.313 ÷ 655.360.000 = **11,0** | 1.148.470.872 ÷ 655.360.000 = **1,75** |
| Frequência = ciclos ÷ tempo | 4.788.533.083 ÷ 1,205 s ≈ **3,97 GHz** | 299.229.296 ÷ 0,0761 s ≈ **3,93 GHz** |

- **Ganho de tempo:** 1,205 ÷ 0,0761 = **15,8×**
- **Redução de instruções:** 7.217.777.313 ÷ 1.148.470.872 = **6,3×**
- **Ganho de IPC:** 3,84 ÷ 1,51 = **2,5×**
- **Conferência:** 6,3 × 2,5 ≈ 16 = razão entre os ciclos (4.788.533.083 ÷ 299.229.296 = 16,0)

---

## Experimento 2: previsão de desvio

Elementos processados: 655.360.000 (mesmo vetor e repetições do Experimento 1).

| | IPC = instruções ÷ ciclos | `branch-misses` por elemento |
|---|---|---|
| A (ordenado + `if`) | 4.935.501.926 ÷ 1.002.284.592 = **4,92** | 335.233 ÷ 655.360.000 = **0,05%** |
| B (aleatório + `if`) | 4.934.128.687 ÷ 8.766.142.535 = **0,56** | 325.993.943 ÷ 655.360.000 = **49,7%** |
| C (aleatório + máscara) | 5.248.456.615 ÷ 1.503.394.458 = **3,49** | 36.812 ÷ 655.360.000 = **0,006%** |
| D (ordenado + máscara) | 5.261.634.515 ÷ 1.510.885.209 = **3,48** | 208.971 ÷ 655.360.000 = **0,03%** |

- **Custo de cada erro de previsão:**
  (8.766.142.535 − 1.002.284.592) ÷ (325.993.943 − 335.233) = 7.763.857.943 ÷ 325.658.710 ≈ **23,8 ciclos**
- **B contra A:** 2,2021 ÷ 0,2526 = **8,7× mais lento**, com praticamente as mesmas instruções (4.934.128.687 ÷ 4.935.501.926 ≈ 1,00)
- **A contra C:** 0,3799 ÷ 0,2526 = **1,5× mais lento** (a máscara executa mais instruções: 5.248.456.615 ÷ 4.935.501.926 ≈ 1,06)

---

## Experimento 3: hierarquia de memória

Conversão para ciclos: ns × 3,97.

| Nível | ns | Ciclos |
|---|---|---|
| L1 | 1,30 | 1,30 × 3,97 ≈ **5,2** |
| L2 | 3,24 (calculado abaixo) | 3,24 × 3,97 ≈ **12,9** |
| L3 | ≈ 11 (platô de 2 a 4 MB) | 11 × 3,97 ≈ **44** |
| RAM | 79,66 (256 MB) | 79,66 × 3,97 ≈ **316** |

**Latência pura do L2** (vetor de 64 KB, L1 de 32 KB: metade dos acessos no L1, metade no L2):

- 2,27 = 0,5 × 1,30 + 0,5 × x
- x = (2,27 − 0,65) ÷ 0,5 = **3,24 ns**

---

## Experimento 4: TLB e páginas grandes

- **Economia em 256 MB:** 79,68 − 65,42 = **14,26 ns**
- **Fração do tempo que era tradução de endereços:** 14,26 ÷ 79,68 = **17,9%**
- **Cobertura da TLB** (fração de faltas = 1 − cobertura ÷ tamanho):
  - 8 MB: cobertura = (1 − 0,252) × 8 = **5,98 MB**
  - 16 MB: cobertura = (1 − 0,628) × 16 = **5,95 MB**
  - ≈ **6 MB**
- **Entradas da TLB:** 6 MB ÷ 4 KB = 6144 KB ÷ 4 KB = **1536 entradas**
- **Custo de uma falta na TLB:** 14,26 ÷ 0,981 = 14,5 ns; 14,5 × 3,97 ≈ **58 ciclos**
- **RAM "pura" (páginas grandes):** 65,42 × 3,97 ≈ **260 ciclos** (contra 316 com páginas de 4 KB)
- **Traduções com páginas de 2 MB em 256 MB:** 256 ÷ 2 = **128**
- **Cobertura da mesma TLB com páginas de 2 MB:** 1536 × 2 MB = 3072 MB ≈ **3 GB**
- **Diferença em 2 MB (sem faltas contadas):** 11,11 − 9,12 = 1,99 ns ≈ 8 ciclos

**Prática de memória virtual (Aula 13):** acesso ao swap ≈ 50.000 ns ÷ acesso à RAM ≈ 80 ns = **≈ 625×** (≈ 600× na tabela da aula).

---

## Experimento 5: traps, exceções e interrupções

- **Leituras esperadas:** 100 MB ÷ 4 KB = 104.857.600 ÷ 4096 = **25.600**
- **Chamadas `read` contadas pelo `strace`:** 25.602 (25.600 + 1 de fim de arquivo + 1 do carregador)
- **Interrupções do disco por `read` (direto):** 25.604 ÷ 25.602 ≈ **1,0**
- **Outras interrupções** = total − timer − disco:
  - cache: 240 − 177 − 0 = **63**
  - direto: 34.695 − 8.955 − 25.604 = **136**
- **Tempo real por `read`:**
  - cache: 0,026 s ÷ 25.602 ≈ **1 µs**
  - direto: 7,33 s ÷ 25.602 ≈ **286 µs**
- **Diferença de tempo real:** 7,33 ÷ 0,026 ≈ **280×**
- **Fração do tempo bloqueado no disco (direto):** 1 − 0,207 ÷ 7,33 = 1 − 0,028 ≈ **97%**
- **Vazão do direto com blocos de 4 KB:** 104,9 MB ÷ 7,33 s ≈ **14 MB/s**

---

## Experimento 6: E/S, disco e vazão por bloco

- **Limite do SATA III:** 6 Gbit/s × 0,8 (codificação 8b/10b) ÷ 8 = **600 MB/s**
- **Uso do SATA com blocos de 4 MB:** 525,5 ÷ 600 = **87,6%**
- **Uso do SATA com blocos de 4 KB:** 14,4 ÷ 600 = **2,4%**
- **Ganho de 4 KB para 1 MB:** 470,6 ÷ 14,4 ≈ **33×**
- **Ganho de 1 MB para 4 MB:** 525,5 ÷ 470,6 = 1,117 → **12%**
- **Tamanho de cada requisição ao disco:** 104.857.600 B ÷ 200 = 524.288 B = **512 KB**
- **Tempo por requisição:**
  - 4 KB: 7,30 s ÷ 25.604 ≈ **285 µs**
  - 4 MB: 0,1995 s ÷ 200 ≈ **1,0 ms** (para 512 KB)
- **Cache contra disco:**
  - 4 KB: 4.077 ÷ 14,4 ≈ **283×**
  - 1 MB: 14.151 ÷ 470,6 ≈ **30×**
- **Limite da rede de 1 Gb/s:** 1000 Mbit/s ÷ 8 = **125 MB/s**

---

## Parte 7: monociclo, multiciclo e pipeline

Programa: soma de 1 a 10 (7 instruções, sendo 3 no loop).

**Instruções executadas**

- Total: 3 (início) + 3 × 10 (loop) + 1 (`sw`) = **34**
- `add` = 10 · `addi` = 3 + 10 = **13** · `bne` = 10 · `sw` = 1 · conferência: 10 + 13 + 10 + 1 = 34

**Tempos por etapa (valores de exemplo):** IF 200, ID 100, EX 200, MEM 200, WB 100 ns.

**Monociclo**

- Ciclo: 200 + 100 + 200 + 200 + 100 = **800 ns**
- Tempo: 34 × 800 = **27.200 ns**

**Multiciclo** (ciclo = etapa mais lenta = 200 ns)

- Ciclos: `add` 10 × 4 = 40 · `addi` 13 × 4 = 52 · `bne` 10 × 3 = 30 · `sw` 1 × 4 = 4 → 40 + 52 + 30 + 4 = **126**
- Tempo: 126 × 200 = **25.200 ns**
- CPI: 126 ÷ 34 = **3,71**
- Tempo médio por instrução: 3,71 × 200 ≈ **741 ns** (contra 800 ns no monociclo)
- Speedup: 27.200 ÷ 25.200 = **1,08**

**Pipeline ideal**

- Ciclos: 34 + 4 = **38**
- Tempo: 38 × 200 = **7.600 ns**
- Speedup: 27.200 ÷ 7.600 = **3,58**

**Pipeline com desvios** (2 ciclos perdidos por desvio tomado)

- Desvios tomados: 10 − 1 = **9**
- Ciclos perdidos: 9 × 2 = **18**
- Ciclos: 38 + 18 = **56**
- Tempo: 56 × 200 = **11.200 ns**
- CPI: 56 ÷ 34 = **1,65**
- Speedup: 27.200 ÷ 11.200 = **2,43**
- Aumento de tempo por causa dos desvios: 11.200 ÷ 7.600 = 1,47 → **+47%**
- Parcela dos ciclos que a previsão perfeita eliminaria: 18 ÷ 56 = **32%**
