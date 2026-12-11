# Baseline de desempenho do servidor `star-platinum`

> **Relatório das partes 1 a 7.** A parte 7 é uma análise por cálculo, sem medição no servidor.

**Disciplina:** Infraestrutura de Hardware · **Aluno:** Carlos Murilo de Oliveira Costa Filho · Turma 3A

## Ambiente

Registrado automaticamente em `exp1_otimizacao/resultados/ambiente.txt`.

| Item                  | Valor                                                      |
| --------------------- | ---------------------------------------------------------- |
| CPU                   | Intel Core i5-8400, 6 núcleos, 2,80 GHz de frequência base |
| Caches                | L1d 32 KB e L2 256 KB por núcleo; L3 9 MB compartilhado    |
| RAM                   | 8 GB                                                       |
| Sistema               | Ubuntu Server, kernel 7.0.0-44-generic                     |
| Compilador            | gcc 15.2.0                                                 |
| Governor              | `performance`                                              |
| `perf_event_paranoid` | 1 (alterado para permitir a leitura dos contadores)        |

Notas: Um pouco fora do escopo da matéria, mas achei bem interessante e queria compartilhar.
O `perf_event_paranoid`, é um parametro do kernel do linux que controla quem pode coletar eventos
de desempenho! Por padrão no Ubuntu esse parametro vem no número 4, podendo coletar dados somente
quem é root! Mas para deixar o fluxo melhor, eu alterei para:
`sudo sysctl -w kernel.perf_event_paranoid=1` -> Assim liberando a medição para usuário comum.

OBS: Mudança some ao reiniciar servidor! Então o certo é voltar ao 4, porque o perf pode expor informações
do kernel.

## Método

- Execução direto no servidor, sem máquina virtual.
- Programa fixado no núcleo 2 (`taskset -c 2`).
- `perf stat -r 5 -e cycles,instructions,task-clock`: 5 repetições, com a média e a variação reportadas pelo `perf`.
- Script: `exp1_otimizacao/rodar.sh`. Dados brutos: `exp1_otimizacao/resultados/`.

## Experimento 1: `-O0` vs `-O2`

### Hipótese (escrita antes de medir)

O `-O2` executa **menos instruções** e tem **IPC maior** que o `-O0`.

### Experimento

`soma.c` soma um vetor de 32.768 inteiros (128 KB, cabe no L2) 20.000 vezes, ou seja, **655.360.000 elementos**. O resultado é impresso para o compilador não eliminar o laço. Compilado com `gcc -O0` e `gcc -O2`.

### Medição

|       | Ciclos        | Instruções    | Tempo    |
| ----- | ------------- | ------------- | -------- |
| `-O0` | 4.788.533.083 | 7.217.777.313 | 1,205 s  |
| `-O2` | 299.229.296   | 1.148.470.872 | 0,0761 s |

Variação entre as 5 execuções: no máximo ±0,5% (a dos ciclos e das instruções ficou em ±0,05%).

### Cálculos

|       | CPI = ciclos ÷ instruções | IPC = instruções ÷ ciclos | Instruções por elemento | Frequência = ciclos ÷ tempo |
| ----- | ------------------------- | ------------------------- | ----------------------- | --------------------------- |
| `-O0` | 0,66                      | 1,51                      | 11,0                    | ≈ 3,97 GHz                  |
| `-O2` | 0,26                      | 3,84                      | 1,75                    | ≈ 3,93 GHz                  |

- **Ganho de tempo:** 1,205 ÷ 0,0761 ≈ **15,8×**.
- **Decomposição do ganho:** as instruções caíram **6,3×** (7,22 bi ÷ 1,15 bi) e o IPC subiu **2,5×** (3,84 ÷ 1,51). 6,3 × 2,5 ≈ 16, que é a razão entre os ciclos. O pequeno desvio para 15,8× vem de a frequência ter sido um pouco menor no `-O2`.

### Interpretação

1. **A hipótese acertou nos dois pontos:** o `-O2` executou menos instruções (11,0 por elemento contra 1,75) e teve IPC maior (3,84 contra 1,51).
2. **Por que menos instruções?** O assembly (`gcc -S`) mostra duas diferenças.
   - No `-O0`, as variáveis ficam na pilha (`-12(%rbp)`, `-16(%rbp)`...), e cada volta do laço lê e escreve na memória, para um elemento por vez.
   - No `-O2`, as variáveis ficam em registradores e o compilador **vetoriza** o laço: a instrução `paddd` soma **4 inteiros de uma vez** (registradores `xmm` de 128 bits).
3. **Por que o IPC subiu?** Com menos acessos à memória no corpo do laço e instruções independentes entre si, o processador **superescalar** consegue terminar mais instruções por ciclo.
4. **CPI menor que 1 em ambos:** o i5-8400 termina mais de uma instrução por ciclo, característica dos processadores superescalares.
5. **A frequência real foi ≈ 3,97 GHz, e não os 2,8 GHz do nome da CPU.** O 2,8 GHz é a frequência base; com o governor `performance`, o processador usou o turbo (máximo de 4,0 GHz). Por isso o relatório usa **ciclos e instruções**, e não só o tempo, para comparar.

### Conexão com a disciplina

- CPI, IPC e tempo de execução = ciclos ÷ frequência (conteúdo da AV1).
- Processadores superescalares e paralelismo no nível de instrução (Aula 11).

## Experimento 2: previsão de desvio

### Hipótese (escrita antes de medir)

- Com dados aleatórios (B), o `if` terá **mais `branch-misses`** e será **mais lento** que com dados ordenados (A).
- A versão sem desvio com dados aleatórios (C) terá tempo **parecido com o de A**.

### Experimento

`desvio.c` soma só os valores `>= 128` de um vetor de 32.768 inteiros (valores de 0 a 255, 128 KB, cabe no L2), 20.000 vezes (**655.360.000 elementos**). Quatro combinações:

|     | Dados                     | Versão               |
| --- | ------------------------- | -------------------- |
| A   | ordenados                 | com `if`             |
| B   | aleatórios (semente fixa) | com `if`             |
| C   | aleatórios                | sem desvio (máscara) |
| D   | ordenados                 | sem desvio (máscara) |

Compilado com `gcc -O1 -fno-if-conversion -fno-if-conversion2`, para o compilador **manter** o desvio nas versões com `if` (conferido no assembly: `jbe`). Na versão da máscara o gcc gerou `cmov`, que também **não tem desvio**. O assembly está em `exp2_desvio/resultados/desvio.s`.

### Medição

|                       | Ciclos        | Instruções    | Desvios       | `branch-misses` | Tempo    |
| --------------------- | ------------- | ------------- | ------------- | --------------- | -------- |
| A ordenado + `if`     | 1.002.284.592 | 4.935.501.926 | 1.642.896.712 | 335.233         | 0,2526 s |
| B aleatório + `if`    | 8.766.142.535 | 4.934.128.687 | 1.642.098.792 | 325.993.943     | 2,2021 s |
| C aleatório + máscara | 1.503.394.458 | 5.248.456.615 | 656.472.669   | 36.812          | 0,3799 s |
| D ordenado + máscara  | 1.510.885.209 | 5.261.634.515 | 659.200.303   | 208.971         | 0,3804 s |

### Cálculos

|     | IPC  | `branch-misses` por elemento |
| --- | ---- | ---------------------------- |
| A   | 4,92 | 0,05%                        |
| B   | 0,56 | **49,7%**                    |
| C   | 3,49 | 0,006%                       |
| D   | 3,48 | 0,03%                        |

- **Custo de cada erro do preditor:** (8.766.142.535 − 1.002.284.592) ÷ (325.993.943 − 335.233) ≈ **23,8 ciclos**.
- **B é 8,7× mais lento que A** (2,2021 ÷ 0,2526), executando praticamente o **mesmo número de instruções** (~4,93 bilhões). A diferença é só de IPC (0,56 contra 4,92).

### Interpretação

1. **A hipótese sobre B vs A acertou.** Com dados ordenados o `if` segue um padrão fácil (primeiro só "não", depois só "sim"), e o preditor quase não erra (0,05%). Com dados aleatórios, metade dos valores é `>= 128` e metade não, como cara ou coroa: o preditor erra em **49,7%** dos elementos.
2. **Cada erro custa ~24 ciclos**, porque o processador descarta as instruções que já entraram no pipeline e busca as corretas. Com 326 milhões de erros, isso explica os ~7,8 bilhões de ciclos a mais de B.
3. **A hipótese sobre C acertou em parte.** O C (0,38 s) ficou **muito mais perto do A** (0,25 s) do que do B (2,20 s): é **5,8× mais rápido que B**. Mas não é igual ao A, é **1,5× mais lento**: executa mais instruções por elemento (8,0 contra 7,5) e faz a soma para **todos** os elementos, em vez de pular a metade.
4. **A versão sem desvio não depende da ordem dos dados.** C (aleatório) e D (ordenado) levaram o mesmo tempo (0,3799 s e 0,3804 s), porque não há desvio para o preditor errar.
5. **Sem desvio nem sempre é melhor.** Com dados **ordenados**, o `if` (A, 0,25 s) ganha da máscara (D, 0,38 s): quando o desvio é previsível, ele sai de graça. Só com dados imprevisíveis a máscara compensa (C 0,38 s contra B 2,20 s).

### Conexão com a disciplina

- Previsão de desvio, hazards de controle e custo de esvaziar o pipeline (Aula 10).
- Código sem desvio (branchless), questão 2 da lista de revisão.

### Limitações adicionais

- O IPC de A (4,92) ficou acima de 4 provavelmente por **macro-fusão**: o par `cmp` + `jbe` vira uma micro-operação só, mas o `perf` conta as duas instruções.
- As flags `-fno-if-conversion*` impedem o compilador de trocar o `if` por `cmov`, o que não é o que ele faria num `-O2` comum.
- O resultado depende do preditor deste processador (Coffee Lake). Outras CPUs podem ter outros custos por erro.

## Experimento 3: hierarquia de memória e cache

### Hipótese (escrita antes de medir)

- O tempo por acesso **sobe em degraus** conforme o vetor deixa de caber em L1, L2 e L3, porque o vetor "transborda" para o próximo nível, que é mais lento.
- Tempos estimados: **L1 ≈ 1 ns, L2 ≈ 4 ns, L3 ≈ 15 ns, RAM ≈ 80 ns** (valores da lista de revisão).
- Não foi registrado antes da medição: em quais tamanhos exatos o tempo salta.

### Experimento

`cache.c` faz _pointer chasing_: o vetor guarda, em cada posição, o índice da próxima, formando **um único ciclo aleatório** que passa por todas as posições (algoritmo de Sattolo). O laço `pos = v[pos]` torna cada leitura **dependente da anterior**, então o processador não consegue adiantar acessos e o tempo medido é o de **um acesso**. 50 milhões de acessos por execução, tamanhos de 16 KB a 256 MB, 3 repetições cada, programa fixado no núcleo 2. Dados brutos: `exp3_cache/resultados/cache.csv`.

### Medição (mediana das 3 repetições)

| Vetor  | ns/acesso | Vetor  | ns/acesso |
| ------ | --------- | ------ | --------- |
| 16 KB  | 1,30      | 4 MB   | 11,69     |
| 32 KB  | 1,30      | 8 MB   | 18,73     |
| 64 KB  | 2,27      | 12 MB  | 32,19     |
| 128 KB | 2,69      | 16 MB  | 42,69     |
| 256 KB | 4,64      | 32 MB  | 59,55     |
| 512 KB | 7,85      | 64 MB  | 68,98     |
| 1 MB   | 10,01     | 128 MB | 75,77     |
| 2 MB   | 11,10     | 256 MB | 79,66     |

As 3 repetições de cada tamanho ficaram muito próximas (diferença menor que 1%, exceto em 256 KB, com cerca de 10%).

### Cálculos

| Nível | Tempo por acesso                   | Em ciclos (a 3,97 GHz) | Hipótese |
| ----- | ---------------------------------- | ---------------------- | -------- |
| L1    | 1,30 ns                            | ≈ 5,2                  | 1 ns     |
| L2    | ≈ 3,24 ns (calculado abaixo)       | ≈ 12,9                 | 4 ns     |
| L3    | ≈ 11 ns (platô de 2 a 4 MB)        | ≈ 44                   | 15 ns    |
| RAM   | ≈ 80 ns (platô a partir de 128 MB) | ≈ 316                  | 80 ns    |

**Latência "pura" do L2.** Com um vetor de 64 KB e L1 de 32 KB, metade dos acessos acerta no L1 e metade vai ao L2:

> 2,27 = 0,5 × 1,30 + 0,5 × x, logo x = (2,27 − 0,65) ÷ 0,5 = **3,24 ns**

O valor de 4,64 ns lido em 256 KB é maior porque esse vetor já enche o L2 inteiro e parte dos acessos vai ao L3.

### Interpretação

1. **A hipótese acertou:** o tempo sobe em degraus, e os saltos aparecem logo depois de cada capacidade: após **32 KB** (L1), após **256 KB** (L2) e após **9 MB** (L3). Os tempos medidos ficaram perto dos estimados (L1 1,3 contra 1; L2 3,2 a 4,6 contra 4; L3 11 contra 15; RAM 80 contra 80).
2. **Os degraus são inclinados, e não retos.** Como o acesso é aleatório, um vetor maior que o cache ainda acerta nele **na proporção** (tamanho do cache ÷ tamanho do vetor), e o restante vai ao nível seguinte. O tempo médio fica entre os dois níveis, como na conta do L2.
3. **A RAM custa cerca de 316 ciclos, contra cerca de 5 do L1:** é por isso que o `lw` é imprevisível para o compilador (questão 3 da lista, VLIW) e que um programa cujo conjunto de dados não cabe no cache pode ficar dezenas de vezes mais lento.
4. **O L3 já começa a subir antes de 9 MB** (18,7 ns em 8 MB, contra 11 ns em 4 MB). O L3 é compartilhado com os outros núcleos e com o sistema, então o programa não dispõe dos 9 MB inteiros.

### Conexão com a disciplina

- Hierarquia de memória, localidade e memória cache (Aula 12).
- Mesmo cálculo da questão 4 da lista de revisão (vetor de 8 MB: L3, ~15 ns).

### Limitações adicionais

- Os tempos em vetores grandes incluem também **faltas na TLB** (páginas de 4 KB), então o valor da RAM mistura o custo da memória com o da tradução de endereços. Isso será retomado na parte de memória virtual.
- O valor do L2 em 256 KB está contaminado por acessos ao L3; a estimativa de 3,24 ns (conta com 64 KB) é mais fiel.
- O vetor guarda índices de 8 bytes: cada linha de cache (64 bytes) tem 8 posições, então alguns acessos aleatórios caem na mesma linha, o que pode reduzir um pouco o tempo em tamanhos pequenos.
- Medição em um único núcleo e sem o sistema totalmente ocioso (o L3 é compartilhado).

## Parte 4: memória principal e memória virtual

Esta parte combina um experimento novo (Experimento 4, sobre a TLB) com o resultado de uma prática que já fiz na Aula 13 (`pratica-memoria-virtual/`, relatório `entrega/RELATORIO-dupla07.md`), medida neste mesmo servidor.

### Experimento 4: custo da tradução de endereços (TLB)

#### Hipótese (escrita antes de medir)

- Os ~80 ns de acesso à RAM do Experimento 3 **incluem também o custo da tradução de endereços** (faltas na TLB), e não só o da memória.
- Com **páginas grandes (2 MB)**, o tempo de acesso em vetores grandes será **menor**, porque a TLB erra menos: cada entrada cobre uma área maior.
- Não foi registrado antes da medição: em quais tamanhos a diferença aparece e o tamanho dela.

#### Experimento

`cache_tlb.c` repete o _pointer chasing_ do Experimento 3 (50 milhões de acessos, vetores de 2 MB a 256 MB, 3 repetições, núcleo 2), em duas versões: **páginas normais de 4 KB** (`MADV_NOHUGEPAGE`) e **páginas grandes de 2 MB** (`MADV_HUGEPAGE`). O programa confirma, lendo `/proc/self/smaps_rollup`, que o kernel realmente usou páginas grandes (`huge_kb` igual ao tamanho do vetor). As faltas na TLB vêm de `perf stat -e dTLB-load-misses`, descontando as faltas da montagem do vetor (uma execução com 0 acessos serve de linha de base). Dados brutos: `exp4_memoria_virtual/resultados/tlb.csv`.

#### Medição (mediana das 3 repetições)

| Vetor  | 4 KB: ns/acesso | 4 KB: faltas na TLB por acesso | 2 MB: ns/acesso | 2 MB: faltas na TLB por acesso |
| ------ | --------------- | ------------------------------ | --------------- | ------------------------------ |
| 2 MB   | 11,11           | 0,000                          | 9,12            | 0,000                          |
| 4 MB   | 11,73           | 0,000                          | 9,54            | 0,000                          |
| 8 MB   | 18,43           | 0,252                          | 17,55           | 0,000                          |
| 16 MB  | 42,68           | 0,628                          | 37,15           | 0,000                          |
| 32 MB  | 59,57           | 0,816                          | 51,60           | 0,000                          |
| 64 MB  | 69,05           | 0,909                          | 58,58           | 0,000                          |
| 128 MB | 75,79           | 0,958                          | 63,19           | 0,000                          |
| 256 MB | 79,68           | 0,981                          | 65,42           | 0,000                          |

#### Cálculos

- **Economia em 256 MB:** 79,68 − 65,42 = **14,26 ns**, ou seja, **17,9%** do tempo de acesso era custo de tradução de endereços.
- **Cobertura da TLB:** a fração de faltas é 1 − (cobertura ÷ tamanho do vetor). Com 8 MB, 0,252 dá cobertura ≈ **6 MB**; com 16 MB, 0,628 confirma (≈ 5,95 MB). Cada entrada cobre 4 KB, logo a TLB tem ≈ 6 MB ÷ 4 KB = **1536 entradas**.
- **Custo de uma falta na TLB:** (79,68 − 65,42) ÷ 0,981 ≈ 14,5 ns ≈ **58 ciclos** a 3,97 GHz.
- **Memória "pura":** com páginas grandes, a RAM custa ≈ 65 ns (≈ 260 ciclos), em vez dos ≈ 316 ciclos do Experimento 3.

#### Interpretação

1. **As duas hipóteses acertaram:** a medição de 80 ns do Experimento 3 mistura memória e tradução, e as páginas grandes reduzem o tempo em todos os tamanhos.
2. **A TLB cobre 6 MB com páginas de 4 KB.** Até 4 MB não há faltas; a partir daí a fração de faltas segue exatamente a fórmula, e chega perto de 1 falta por acesso em 256 MB. Cada falta custa ≈ 58 ciclos, o tempo de percorrer a tabela de páginas.
3. **Com páginas de 2 MB, as faltas desaparecem** (0,000 a 0,0001): um vetor de 256 MB precisa de só 128 traduções, e a mesma TLB, com 1536 entradas, cobriria até ~3 GB.
4. **A diferença em 2 MB e 4 MB** (9,1 contra 11,1 ns), sem nenhuma falta contada, provavelmente vem da TLB de primeiro nível, que é pequena: acima de alguns centenas de KB, os acessos deixam de acertar nela e passam a depender da de segundo nível, o que custa alguns ciclos (2 ns ≈ 8 ciclos). **É uma hipótese, não medida:** o contador usado só conta faltas que obrigam a percorrer a tabela de páginas.

### Resultado da prática de memória virtual (Aula 13), no mesmo servidor

Resumo do relatório `pratica-memoria-virtual/entrega/RELATORIO-dupla07.md` (Ubuntu Server, RAM de 7,2 GB, SSD SATA, swap de 4 GB em arquivo):

| Medida                                    | Resultado                                                 |
| ----------------------------------------- | --------------------------------------------------------- |
| Custo enquanto a memória cabe na RAM      | ≈ 0,48 ms/MB, 0 _major faults_                            |
| Ponto de quebra (mediana de 3 repetições) | 7424 MB ≈ 1,09 × a RAM disponível (≈ 6,6 GB)              |
| Salto no custo ao passar da RAM           | **16× a 21×** (8 a 10 ms/MB)                              |
| Escrita no swap observada                 | 200 a 330 MB/s (`so`), limite do SSD SATA                 |
| Leitura do swap (`si`)                    | perto de 0, porque o teste quase não relê páginas antigas |

**Ligação com os experimentos 3 e 4:** quando o vetor cabe na RAM, o custo é dominado pelo cache e pela TLB (dezenas de ns por acesso, experimentos 3 e 4); quando o conjunto de trabalho passa da RAM, o acesso a uma página no swap custa ≈ 50 000 ns, cerca de **600× um acesso à RAM** (a tabela de latências da aula), e o sistema entra em _thrashing_. Por isso, com `si` e `so` acima de zero o tempo todo, a solução é **mais RAM** e não uma CPU mais rápida, que só aceleraria a parte de ≈ 0,5 ms/MB. A mesma lógica responde à questão 10 da lista de revisão.

### Conexão com a disciplina

- Memória virtual, paginação, TLB, page fault e swap (Aula 13).
- Questões 4, 5 e 10 da lista de revisão.

### Limitações adicionais

- As páginas grandes dependem do modo `madvise` do kernel e de memória contígua disponível; em um servidor com a memória fragmentada, o kernel pode não conseguir páginas de 2 MB (aqui o programa verifica isso e registra `huge_kb`).
- O contador `dTLB-load-misses` só conta faltas que levam à percorrida da tabela de páginas, não os acertos na TLB de segundo nível.
- O número de entradas da TLB foi **deduzido** dos dados, e não lido da documentação do processador.
- O resultado do penhasco (prática) foi medido em outro dia e com outro programa, em Python.

## Parte 5: exceção × interrupção × trap (Experimento 5)

### Hipótese (escrita antes de medir)

Programa que lê um arquivo de 100 MB, de 4 em 4 KB, com `read()`:

- **Traps (chamadas de sistema):** cerca de **25 mil** (100 MB ÷ 4 KB = 25.600 leituras).
- **Exceções (page faults):** cerca de **centenas**.
- **Interrupções:** cerca de **mil**.
- Não foi registrado antes da medição: o "porquê" de cada chute e a diferença entre ler do cache de página e ler do disco. A duração prevista ("~1 s") também não era realista, e o chute de contagens foi mantido.

### Experimento

`leitor.c` lê o arquivo de 100 MB com `read()` de 4 KB, em dois cenários:

| Cenário    | O que faz                                                                    |
| ---------- | ---------------------------------------------------------------------------- |
| **cache**  | leitura normal, com o arquivo já no cache de página (RAM); não toca no disco |
| **direto** | `O_DIRECT`: ignora o cache de página e lê do disco a cada `read()`           |

Como cada tipo foi contado:

| Tipo            | Origem                                  | Ferramenta                                                                |
| --------------- | --------------------------------------- | ------------------------------------------------------------------------- |
| **Trap**        | o próprio programa pede (`read`)        | `strace -c -f` (uma execução separada, só para contar)                    |
| **Exceção**     | o programa causa sem pedir (page fault) | `perf stat -e page-faults,major-faults`                                   |
| **Interrupção** | evento externo (timer, disco)           | diferença do `/proc/interrupts` (somando todos os núcleos) antes e depois |

3 repetições por cenário, programa fixado no núcleo 2. Dados brutos: `exp5_excecoes/resultados/`. O servidor usa `CONFIG_HZ=1000` (timer de 1000 Hz por núcleo) e 6 núcleos.

### Medição (mediana das 3 repetições)

|                                  | Cache                  | Direto                           |
| -------------------------------- | ---------------------- | -------------------------------- |
| **Tempo real**                   | 0,026 s                | 7,33 s (variou de 5,24 a 7,34 s) |
| Tempo de CPU                     | 0,026 s                | 0,207 s                          |
| **Traps** (chamadas de sistema)  | 25.638 (25.602 `read`) | 25.638 (25.602 `read`)           |
| **Exceções** (page faults)       | 64                     | 64                               |
| Major faults                     | 0                      | 0                                |
| **Interrupções (total)**         | 240                    | 34.695                           |
| ↳ timer (`LOC`)                  | 177                    | 8.955                            |
| ↳ disco (`ahci`)                 | 0                      | 25.604                           |
| ↳ outras (total − timer − disco) | 63                     | 136                              |

### Cálculos

- Leituras esperadas: 100 MB ÷ 4 KB = **25.600**; o `strace` contou 25.602 `read` (25.600 leituras completas, uma que devolve 0 no fim do arquivo, e uma do carregador do programa).
- Interrupções do disco ÷ `read` no cenário direto: 25.604 ÷ 25.602 ≈ **1,0 interrupção por leitura**.
- Tempo real por `read`: 0,026 s ÷ 25.602 ≈ **1 µs** (cache) contra 7,33 s ÷ 25.602 ≈ **286 µs** (disco).
- O cenário direto foi **≈ 280× mais lento** em tempo real (7,33 ÷ 0,026).
- No direto, o programa usou só **0,207 s de CPU em 7,33 s de tempo real**: ficou **~97% do tempo bloqueado**, esperando o disco.
- Vazão do cenário direto com blocos de 4 KB: 104,9 MB ÷ 7,33 s ≈ **14 MB/s**.

### Interpretação

1. **Traps:** a hipótese acertou (25.638 contra ~25 mil). São os mesmos nos dois cenários, porque o programa faz o mesmo pedido ao sistema operacional, independente de onde o dado está.
2. **Exceções:** a hipótese errou (centenas contra 64). Os ~64 page faults são do **início do programa** (carregador, bibliotecas, pilha e o buffer de 4 KB), e ficam iguais nos dois cenários. Os 100 MB do arquivo **nunca entram na memória do processo**: cada `read` copia para o mesmo buffer de 4 KB, que é reutilizado. Se o arquivo fosse mapeado com `mmap`, a conta seria outra, com milhares de page faults.
3. **Interrupções:** a hipótese errou nos dois cenários, em direções opostas (240 no cache, 34.695 no disco). **Não existe um número único de interrupções:** ele depende de o dado estar na RAM ou no disco. Com o arquivo no cache, quase só o timer interrompe (177 de 240); no cenário direto, o **disco** é o maior responsável (25.604 de 34.695).
4. **Cada `read` no disco gera uma interrupção:** o programa **pede** (trap), o disco **avisa que terminou** (interrupção) e, enquanto espera, o programa fica bloqueado. É isso que explica a diferença de tempo real (≈ 280×) e a CPU quase parada. A mesma quantidade de traps (25.602) gerou **zero** interrupções do disco quando os dados estavam no cache.
5. **O timer também subiu no cenário direto** (8.955 contra 177). Uma explicação provável é que, com o processador ocioso entre as requisições, o sistema operacional programa e dispara mais eventos de timer, mas **isso não foi medido**.

### Conexão com a disciplina

- Exceção × interrupção × trap (Aula 09): trap é **interno e voluntário** (`read`), exceção é **interna e involuntária** (page fault), interrupção é **externa e assíncrona** (timer, disco). Questão 7 da lista de revisão.
- No MIPS, os três casos usam o mesmo mecanismo: o hardware guarda o endereço da instrução em **EPC**, registra o motivo em **Cause** (coprocessador 0) e desvia para o tratador do sistema operacional.
- Interrupção e DMA no acesso a disco (Aula 14), `O_DIRECT` e cache de página (Aula 15; questão 8 da lista).

### Limitações adicionais

- Um único arquivo de 100 MB e um único programa; a primeira coleta registrou só o **tempo de CPU** (`task-clock`), que não inclui a espera pelo disco, e isso escondeu a lentidão real do cenário "direto". O script foi corrigido para registrar também o **tempo real** e o experimento foi **repetido**; os números deste relatório são da segunda coleta. As contagens de traps, exceções e interrupções são as da segunda coleta (as da primeira eram parecidas, com mais interrupções totais no cenário direto, 39.709, por exemplo).
- O `/proc/interrupts` conta tudo o que aconteceu no servidor naquele intervalo, e não só as interrupções causadas pelo programa; por isso há "outras" interrupções (63 e 136).
- O `strace` altera o comportamento do programa, então foi usado só para contar chamadas de sistema, em uma execução separada.
- O `O_DIRECT` foi usado como forma de ir ao disco; um disco "frio" de verdade (cache esvaziado com `drop_caches`) exigiria `sudo` e foi evitado.

## Parte 6: E/S, DMA, barramentos e disco (Experimento 6)

### Hipótese (escrita antes de medir)

- Primeiro chute: a vazão com `O_DIRECT` ficaria **igual** ao variar o tamanho do bloco.
- O chute final foi que a vazão com blocos maiores seria **maior**, com cerca de **400 MB/s** para blocos de 1 MB. Esse chute foi feito depois de descobrir (no Experimento 5) que blocos de 4 KB rendem só ~14 MB/s. Uma conta anterior, que dava 293 MB/s, usava o tempo de CPU e estava errada (ver parte 5).
- Referência da lista de revisão: o limite do SATA é de ~600 MB/s.
- Não foi registrado antes da medição: onde a vazão para de crescer e o "porquê".

### Experimento

`leitor_bloco.c` lê o arquivo de 100 MB (104.857.600 bytes) com `read()` em blocos de **4 KB, 16 KB, 64 KB, 256 KB, 1 MB e 4 MB**, medindo a vazão com o **tempo real**, em dois modos: **direto** (`O_DIRECT`, mede o disco) e **cache** (arquivo já na RAM). Em cada medição, o script também conta as interrupções do disco (`ahci`) no `/proc/interrupts`. 3 repetições, núcleo 2. Dados brutos: `exp6_disco/resultados/vazao.csv`; configuração do disco e da rede em `ambiente.txt`.

Ambiente de E/S: SSD SATA (`sda`, rotacional = 0), enlace SATA a **6,0 Gbps**, controlador AHCI do chipset, placa de rede de **1 Gb/s**.

### Medição (mediana das 3 repetições)

| Bloco  | Direto: MB/s | Direto: interrupções do disco | Cache: MB/s |
| ------ | ------------ | ----------------------------- | ----------- |
| 4 KB   | 14,4         | 25.604                        | 4.077       |
| 16 KB  | 156,6        | 6.400                         | 9.231       |
| 64 KB  | 203,8        | 1.600                         | 13.524      |
| 256 KB | 354,2        | 400                           | 14.045      |
| 1 MB   | 470,6        | 200                           | 14.151      |
| 4 MB   | 525,5        | 200                           | 12.311      |

### Cálculos

- **Limite teórico do SATA:** 6 Gbit/s × 0,8 (codificação 8b/10b) ÷ 8 = **600 MB/s**. Com blocos de 4 MB o disco chegou a 525,5 ÷ 600 ≈ **87,6%** do limite.
- **Ganho com o bloco:** de 4 KB para 1 MB a vazão subiu **~33×** (14,4 → 470,6 MB/s); de 1 MB para 4 MB, só **12%** (470,6 → 525,5 MB/s).
- **Tamanho de cada requisição ao disco:** 100 MB ÷ 200 interrupções = **512 KB por requisição**, tanto com blocos de 1 MB quanto de 4 MB.
- **Tempo por requisição:** 4 KB: 7,30 s ÷ 25.604 ≈ 285 µs. 4 MB: 0,1995 s ÷ 200 ≈ 1,0 ms para cada 512 KB.
- **Cache contra disco:** com 4 KB, 4.077 ÷ 14,4 ≈ **283×**; com 1 MB, 14.151 ÷ 470,6 ≈ **30×**.
- **Disco contra rede:** a placa de rede de 1 Gb/s chega a no máximo ~**125 MB/s**, bem menos que os 204 MB/s do disco com blocos de 64 KB.

### Interpretação

1. **A hipótese final acertou:** a vazão **cresce** com o bloco (chute de 400 MB/s para 1 MB; medido 470,6) e **satura** perto de 525 MB/s, ~88% do limite do SATA.
2. **Cada requisição tem um custo fixo** (chamada de sistema, comando ao disco, interrupção de conclusão). Com blocos de 4 KB, são 25.604 requisições que carregam pouquíssimo dado cada, e o disco fica quase parado (14 MB/s, 2,4% do limite). Com blocos maiores, o custo fixo é diluído, e o número de interrupções cai na mesma proporção (25.604 → 6.400 → 1.600 → 400 → 200).
3. **A vazão para de crescer por dois motivos:**
   - o número de requisições para de cair em **200**: o sistema divide leituras grandes em requisições de **~512 KB**, então um bloco de 4 MB não reduz o custo fixo além do que o de 1 MB já reduziu (a causa exata desse limite de 512 KB **não foi investigada**; o `max_sectors_kb` do disco informa 4096 KB, então não é esse parâmetro);
   - o enlace SATA, com 600 MB/s de limite, já está a 88% de uso.
4. **O cache de página é 30× a 283× mais rápido** do que o disco. Com blocos de 4 KB, 4 GB/s é limitado pelo custo de cada chamada de sistema (~1 µs); a partir de 256 KB a vazão (~14 GB/s) é a velocidade de cópia da memória. A queda com blocos de 4 MB (12,3 GB/s) provavelmente vem de o buffer de 4 MB não caber nos caches menores, mas **isso não foi medido**.
5. **DMA e interrupção:** o disco transfere os dados para a RAM por **DMA**, sem a CPU copiar byte a byte, e só avisa a CPU ao final de cada requisição com uma **interrupção**. É por isso que, no Experimento 5, o programa passou ~97% do tempo bloqueado e usou pouquíssima CPU.
6. **O gargalo de um servidor de arquivos aqui seria a rede:** o disco, com blocos de 64 KB ou mais, entrega mais de 200 MB/s, mas a placa de rede de 1 Gb/s limita a ~125 MB/s. Esse é o contexto da questão 9 da lista (`read`/`write` contra `sendfile`).

### Conexão com a disciplina

- Barramentos e entrada/saída, interrupções e DMA (Aula 14); disco, cache de página e `O_DIRECT` (Aula 15).
- Questão 6 da lista (largura de banda de um enlace: aqui, SATA a 6 Gbps), questão 8 (cache de página) e questão 9 (cópias e DMA).
- Comparar o enlace com a vazão medida é o mesmo raciocínio da questão 6 (lanes do PCIe).

### Limitações adicionais

- O servidor só tem um **SSD SATA**: o comportamento de um **HDD** (tempo de busca, ~150 MB/s sequencial, da aula) **não foi medido**, e nem o de um **NVMe**.
- Só leitura **sequencial**; leitura aleatória não foi testada.
- O `lspci -vv` só mostra `LnkCap`/`LnkSta` com `sudo` (aqui aparece `access denied`), e o controlador SATA fica no chipset, então a comparação entre capacidade e estado do enlace da questão 6 foi feita apenas pelo `sata_spd` (6,0 Gbps), sem o PCIe.
- O tempo de 4 KB variou entre repetições (a primeira ficou em 21,6 MB/s, as outras em ~14 MB/s), e o SSD pode ter comportamento diferente logo depois de gravar o arquivo.
- A vazão máxima de rede de 125 MB/s é um limite **teórico** do enlace de 1 Gb/s, e **não foi medido**.

## Parte 7: monociclo, multiciclo e pipeline (análise)

Esta parte é **analítica**: não houve medição no servidor. Os tempos por etapa são **valores de exemplo escolhidos para o exercício**, e não dados da aula nem do processador do servidor. Não houve hipótese registrada antes dos cálculos.

### Programa (MIPS): soma de 1 a 10

```
      addi $t0, $zero, 0
      addi $t1, $zero, 1
      addi $t2, $zero, 11
loop: add  $t0, $t0, $t1
      addi $t1, $t1, 1
      bne  $t1, $t2, loop
      sw   $t0, 0($sp)
```

### Contagem de instruções executadas

3 (início) + 3 × 10 (loop) + 1 (`sw`) = **34**.

| Instrução | Quantidade  |
| --------- | ----------- |
| `add`     | 10          |
| `addi`    | 3 + 10 = 13 |
| `bne`     | 10          |
| `sw`      | 1           |
| **Total** | **34**      |

### Tempos por etapa (exemplo)

| Etapa | IF  | ID  | EX  | MEM | WB  |
| ----- | --- | --- | --- | --- | --- |
| ns    | 200 | 100 | 200 | 200 | 100 |

### Cálculos

| Organização              | Cálculo                                                                                                 | Tempo         | Speedup vs. monociclo |
| ------------------------ | ------------------------------------------------------------------------------------------------------- | ------------- | --------------------- |
| **Monociclo**            | ciclo = 200+100+200+200+100 = 800 ns; 34 × 800                                                          | **27.200 ns** | 1,00                  |
| **Multiciclo**           | ciclo = 200 ns; `add`/`addi`/`sw` = 4 ciclos, `bne` = 3; 40+52+30+4 = 126 ciclos; CPI = 126 ÷ 34 ≈ 3,71 | **25.200 ns** | 1,08                  |
| **Pipeline ideal**       | 34 + 4 = 38 ciclos × 200 ns                                                                             | **7.600 ns**  | 3,58                  |
| **Pipeline com desvios** | `bne` tomado 9 vezes × 2 ciclos perdidos = 18; 38 + 18 = 56 ciclos × 200 ns; CPI = 56 ÷ 34 ≈ 1,65       | **11.200 ns** | 2,43                  |

Suposições do pipeline: 5 etapas, forwarding resolve as dependências de dados sem paradas, o desvio é resolvido em EX e, quando tomado, descarta 2 instruções já buscadas (sem previsão de desvio).

### Interpretação

1. **O multiciclo ganhou pouco (1,08×):** cada instrução gasta em média 3,71 ciclos × 200 ns ≈ 741 ns, contra 800 ns no monociclo. O ganho só vem de nem toda instrução usar as 5 etapas (o `bne` usa 3). Como ID e WB levam 100 ns mas ocupam um ciclo de 200 ns, há desperdício.
2. **O pipeline é o que dá o grande ganho** (3,58× no caso ideal), porque termina quase uma instrução por ciclo (CPI ideal ≈ 1), com o ciclo de 200 ns.
3. **Os hazards de controle custam caro neste programa:** o loop é curto e desvia 9 vezes, o que subiu o tempo de 7.600 para 11.200 ns (+47%) e levou o speedup de 3,58 para 2,43. Isso conecta com o Experimento 2, em que um desvio mal previsto custou ~24 ciclos num processador real.
4. **Com previsão de desvio** acertando todas as vezes, o pipeline voltaria perto dos 38 ciclos; o ganho possível é portanto de até 18 ciclos (32%).

### Conexão com a disciplina

- Monociclo, multiciclo, pipeline, hazards, forwarding e previsão de desvio (Aulas 09 a 12; questões 1 a 5 da lista).
- Exceção, interrupção e trap no MIPS usam EPC e Cause (coprocessador 0), como visto na parte 5.
- O CPI do pipeline com desvios (1,65) e o do multiciclo (3,71) são os mesmos tipos de grandeza medidos com `perf stat` no Experimento 1.

### Limitações

- Tempos por etapa fictícios; num processador real o ciclo é definido pelo caminho crítico e pela frequência.
- Não foram considerados hazards de memória (cache miss), a dependência em `$t1` entre `addi` e `bne` sem forwarding, nem pipeline superescalar.
- O cálculo não foi confirmado em simulador (MARS/Logisim).

## Limitações

- Um único servidor, um único programa e um único compilador (gcc 15.2.0).
- O programa é limitado pelo processador (o vetor cabe no L2). Programas limitados pela memória terão outro comportamento, o que os Experimentos 2 e 3 explorariam.
- A frequência varia com o turbo, então o tempo sozinho não é comparável entre execuções feitas em momentos diferentes.
- O `perf_event_paranoid` foi baixado para 1 e o governor mudado para `performance` durante a medição; ambos voltam ao padrão quando o servidor reinicia.
- O compilador usou instruções SSE de 128 bits (padrão do x86-64), e não AVX2.
