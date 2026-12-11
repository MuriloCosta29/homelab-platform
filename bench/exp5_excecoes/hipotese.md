# Hipótese: Experimento 5 (exceção × interrupção × trap)

Escrita antes de medir (09/12/2026).

Programa: lê um arquivo de 100 MB, de 4 em 4 KB, com `read()`.

- **Traps (chamadas de sistema):** cerca de **25 mil** (100 MB ÷ 4 KB = 25.600 leituras). O `strace` vai contar mais eventos do que os outros tipos.
- **Exceções (page faults):** cerca de **centenas**.
- **Interrupções:** cerca de **mil**.
- Não foi registrado antes da medição: o "por quê" de cada chute, nem a diferença entre ler do cache de página e ler do disco.
- Observação: na hora de propor o chute, a duração prevista do programa foi dita como ~1 s; a duração real depende do cenário (ver `relatorio.md`).
