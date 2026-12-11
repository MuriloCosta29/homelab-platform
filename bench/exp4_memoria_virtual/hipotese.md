# Hipótese: Experimento 4 (memória virtual e TLB)

Escrita antes de medir (09/12/2026).

- Os ~80 ns de acesso à RAM medidos no Experimento 3 **incluem também o custo da tradução de endereços** (faltas na TLB), e não só o da memória.
- Com **páginas grandes (2 MB)**, o tempo de acesso em vetores grandes será **menor**, porque a TLB erra menos (cada entrada cobre uma área maior).
- Não foi registrado antes da medição: em quais tamanhos de vetor a diferença aparece, nem quanto menor o tempo fica.
