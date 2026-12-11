# Hipótese: Experimento 6 (E/S, disco e vazão por tamanho de bloco)

Escrita antes de medir (09/12/2026).

- Primeiro chute: a vazão com `O_DIRECT` ficaria **igual** ao variar o tamanho do bloco.
- Depois de uma conta com os dados do Experimento 5 (100 MB ÷ 0,3403 s ≈ 293 MB/s com blocos de 4 KB), o chute passou a ser que a vazão com blocos maiores (1 MB) será **maior**. Esse é o chute final, anterior à medição.
- **Atenção:** os 293 MB/s vinham do **tempo de CPU** do Experimento 5 (que não conta a espera pelo disco) e estavam **errados**. O tempo real do mesmo teste foi de ~7 s, ou seja, ~14 MB/s. O chute "maior" foi feito antes de se saber disso.
- Referência da lista de revisão: o limite do SATA é de ~600 MB/s.
- Chute final de valor, depois de corrigir o tempo do Experimento 5 (vazão de 4 KB ≈ 14 MB/s): com blocos de **1 MB**, a vazão ficaria em **~400 MB/s**.
- Não foi registrado antes da medição: onde a vazão para de crescer, nem o "porquê".
