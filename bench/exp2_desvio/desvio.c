// Experimento 2: previsão de desvio.
// Soma só os valores >= 128 de um vetor (128 KB, cabe no L2), repetido 20000 vezes.
// Uso: ./desvio <ordenado|aleatorio> <if|mascara>
//   ordenado/aleatorio: ordem dos dados no vetor
//   if:      usa um desvio (if) em cada elemento
//   mascara: versão sem desvio (branchless), a da questão 2 da lista
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#define N (1u << 15)
#define REPS 20000u

static int cmp(const void *a, const void *b) {
    unsigned x = *(const unsigned *)a, y = *(const unsigned *)b;
    return (x > y) - (x < y);
}

int main(int argc, char **argv) {
    if (argc != 3) { fprintf(stderr, "uso: %s <ordenado|aleatorio> <if|mascara>\n", argv[0]); return 2; }
    int ordenado = !strcmp(argv[1], "ordenado");
    int usa_if   = !strcmp(argv[2], "if");

    unsigned *v = malloc(N * sizeof *v);
    if (!v) return 1;
    srand(42);                               // mesma semente: mesmos dados em toda execução
    for (unsigned i = 0; i < N; i++) v[i] = rand() % 256;
    if (ordenado) qsort(v, N, sizeof *v, cmp);

    unsigned soma = 0;
    if (usa_if) {
        for (unsigned r = 0; r < REPS; r++)
            for (unsigned i = 0; i < N; i++)
                if (v[i] >= 128)             // desvio: imprevisível se os dados forem aleatórios
                    soma += v[i] + r;
    } else {
        for (unsigned r = 0; r < REPS; r++)
            for (unsigned i = 0; i < N; i++) {
                unsigned mascara = -(unsigned)(v[i] >= 128);   // 0xFFFFFFFF ou 0
                soma += (v[i] + r) & mascara;
            }
    }
    printf("soma = %u\n", soma);
    free(v);
    return 0;
}
