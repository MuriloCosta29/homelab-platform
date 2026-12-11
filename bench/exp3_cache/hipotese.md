# Hipótese: Experimento 3 (hierarquia de memória)

Escrita antes de medir (09/12/2026).

- O tempo por acesso vai **subir em degraus** conforme o vetor deixa de caber em L1 (32 KB), L2 (256 KB) e L3 (9 MB).
- Quando o vetor não cabe em um nível, ele "transborda" para o próximo, que é mais lento.
- Tempo estimado por acesso: **L1 ≈ 1 ns, L2 ≈ 4 ns, L3 ≈ 15 ns, RAM ≈ 80 ns** (valores da lista de revisão).
- Não foi registrado antes da medição: em quais tamanhos exatos o tempo salta.
