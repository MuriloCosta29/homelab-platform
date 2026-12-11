# Baseline de desempenho do servidor `star-platinum`

Projeto complementar de **Infraestrutura de Hardware** (prof. Ronierison Maciel), feito no meu homelab.
Autor: Carlos Murilo de Oliveira Costa Filho · Turma 3A

Professor Roni, escrevi este README para deixar claro o que é meu e o que foi necessário uso de IA para suporte.

## O que é

Um estudo de desempenho do meu servidor (Intel i5-8400, 8 GB de RAM, Ubuntu Server), usando o conteúdo da AV1 e da AV2, Sendo eles: CPI, IPC e desempenho do processador (AV1), e também pipeline, desvios, cache, memória virtual, exceções e interrupções, entrada e saída e disco (AV2). Cada experimento segue o ciclo **hipótese → experimento → medição → interpretação**; a parte 7 (monociclo, multiciclo e pipeline) é uma análise por cálculo, sem medição.

| Experimento | Pergunta                                                                                                | Pasta                                   |
| ----------- | ------------------------------------------------------------------------------------------------------- | --------------------------------------- |
| 1           | Quanto o `-O2` melhora CPI, IPC e tempo em relação ao `-O0`?                                            | `exp1_otimizacao/`                      |
| 2           | Quanto custa um erro de previsão de desvio, e a versão sem desvio compensa?                             | `exp2_desvio/`                          |
| 3           | Quais são as latências de L1, L2, L3 e RAM, e onde estão os degraus?                                    | `exp3_cache/`                           |
| 4           | Quanto da latência da RAM é tradução de endereços (TLB), e as páginas grandes ajudam?                   | `exp4_memoria_virtual/`                 |
| 5           | Quantos traps, exceções e interrupções um programa gera ao ler um arquivo, do cache e do disco?         | `exp5_excecoes/`                        |
| 6           | Como a vazão de leitura do disco varia com o tamanho do bloco, e qual é o limite?                       | `exp6_disco/`                           |
| 7           | Qual o tempo de um mesmo programa em monociclo, multiciclo e pipeline? (análise por cálculo, sem pasta) | [`relatorio.md`](relatorio.md), parte 7 |

O **relatório** com as tabelas e a interpretação está em [`relatorio.md`](relatorio.md), e só as contas estão em [`calculos.md`](calculos.md). Para repetir tudo do zero, siga o [`runbook.md`](runbook.md).

## Estrutura

```
bench/
├── README.md
├── relatorio.md            hipóteses, medições, cálculos, interpretação e limitações
├── calculos.md             só as contas, na ordem do relatório
├── runbook.md              como repetir os experimentos do zero
├── exp1_otimizacao/
│   ├── soma.c              programa medido
│   ├── rodar.sh            compila e mede com perf stat
│   ├── hipotese.md         hipótese escrita antes de medir
│   └── resultados/         saídas brutas do perf e ambiente.txt
├── exp2_desvio/
│   ├── desvio.c
│   ├── rodar.sh
│   ├── hipotese.md
│   └── resultados/         saídas brutas do perf, ambiente.txt e desvio.s (assembly)
├── exp3_cache/
│   ├── cache.c             pointer chasing em vetores de 16 KB a 256 MB
│   ├── rodar.sh
│   ├── hipotese.md
│   └── resultados/         cache.csv
├── exp4_memoria_virtual/
│   ├── cache_tlb.c         mesmo teste com páginas de 4 KB e de 2 MB
│   ├── rodar.sh
│   ├── hipotese.md
│   └── resultados/         tlb.csv
├── exp5_excecoes/
│   ├── leitor.c            lê um arquivo de 100 MB (normal ou O_DIRECT)
│   ├── rodar.sh            conta traps, page faults e interrupções
│   ├── hipotese.md
│   └── resultados/         contagens.csv, syscalls.csv e saídas do strace
└── exp6_disco/
    ├── leitor_bloco.c      lê o arquivo variando o tamanho do bloco
    ├── rodar.sh
    ├── hipotese.md
    └── resultados/         vazao.csv e ambiente.txt
```

## Uso de IA

Usei o Claude para me auxiliar em algumas coisas que não tenho capacidade de fezer. Para ficar transparente:

**O que o Claude fez**

- Escreveu os programas em C (`soma.c`, `desvio.c`, `cache.c`, `cache_tlb.c`, `leitor.c` e `leitor_bloco.c`) e os scripts `rodar.sh`.

**O que eu fiz**

- Conferi o servidor e rodei, com a minha senha de `sudo`, os dois ajustes necessários para a medição: baixar o `perf_event_paranoid` para 1 e colocar o governor em `performance`.
- Nos Experimentos 3, 4, 5 e 6, copiei os arquivos para o servidor, rodei os scripts e trouxe os resultados de volta, eu mesmo.
- A prática de memória virtual (`pratica-memoria-virtual/`) é de uma aula anterior, feita por mim antes deste projeto; o relatório apenas a resume.
- Fiz todas as contas do [`calculos.md`](calculos.md) (CPI, IPC, custo de cada erro de previsão, latências em ciclos, cobertura da TLB, interrupções por `read`, vazão e limite do SATA, tempos de monociclo, multiciclo e pipeline), a partir dos números brutos do `perf`, dos CSVs e do `/proc/interrupts`. O Claude me guiou com perguntas passo a passo e conferiu os resultados; quando errei um valor, refiz eu mesmo.
- Escrevi as minhas hipóteses antes de cada medição. No `hipotese.md` de cada experimento está registrado o que eu previ **antes** de medir e o que **não** foi registrado antes (por exemplo, o "por quê" de cada previsão), sem completar depois.
- Revisei o relatório e a interpretação.

**O que não foi alterado**

- Nenhum dado foi editado à mão. Os arquivos em `resultados/` são as saídas originais do `perf`.

## Limitações

- Um único servidor, um único compilador (gcc 15.2.0) e programas simples, limitados pelo processador. Os detalhes de cada experimento estão em `relatorio.md`.
- O runbook foi montado a partir do que fiz, mas ainda não foi seguido por outra pessoa do zero.
