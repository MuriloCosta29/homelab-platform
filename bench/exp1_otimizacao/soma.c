// Experimento 1: soma de um vetor, repetida muitas vezes.
// O vetor (128 KB) cabe no L2, então o teste mede o processador, não a RAM.
// O resultado é impresso para o compilador não apagar o laço no -O2.
#include <stdio.h>
#include <stdlib.h>

#define N (1u << 15)      // 32768 elementos de 4 bytes = 128 KB
#define REPS 20000u       // quantas vezes soma o vetor inteiro

int main(void) {
    unsigned int *v = malloc(N * sizeof *v);
    if (!v) return 1;
    for (unsigned int i = 0; i < N; i++) v[i] = i;

    unsigned int soma = 0;
    for (unsigned int r = 0; r < REPS; r++)
        for (unsigned int i = 0; i < N; i++)
            soma += v[i] + r;   // depende de r: o compilador não pode calcular uma vez só

    printf("soma = %u\n", soma);
    free(v);
    return 0;
}
