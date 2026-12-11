// Experimento 3: hierarquia de memória (pointer chasing).
// Mede o tempo de UM acesso à memória para vetores de tamanhos diferentes.
// Cada leitura depende da anterior (pos = v[pos]), então o processador não consegue adiantar nada.
// Uso: ./cache <tamanho_em_KB>
#include <stdio.h>
#include <stdlib.h>
#include <time.h>

// Monta um ciclo ÚNICO e aleatório que passa por todas as posições (algoritmo de Sattolo).
// v[i] guarda o índice da próxima posição.
static void ciclo_aleatorio(size_t *v, size_t n) {
    for (size_t i = 0; i < n; i++) v[i] = i;
    for (size_t i = n - 1; i > 0; i--) {
        size_t j = rand() % i;
        size_t tmp = v[i]; v[i] = v[j]; v[j] = tmp;
    }
}

int main(int argc, char **argv) {
    if (argc != 2) { fprintf(stderr, "uso: %s <tamanho_em_KB>\n", argv[0]); return 2; }
    size_t kb = (size_t)atol(argv[1]);
    size_t n  = kb * 1024 / sizeof(size_t);
    size_t *v = malloc(n * sizeof *v);
    if (!v) return 1;
    srand(42);
    ciclo_aleatorio(v, n);

    size_t passos = 50000000;    // 50 milhões de acessos
    size_t pos = 0;

    struct timespec t0, t1;
    clock_gettime(CLOCK_MONOTONIC, &t0);
    for (size_t i = 0; i < passos; i++)
        pos = v[pos];
    clock_gettime(CLOCK_MONOTONIC, &t1);

    double ns_total = (t1.tv_sec - t0.tv_sec) * 1e9 + (t1.tv_nsec - t0.tv_nsec);
    double ns_por_acesso = ns_total / passos;

    // Imprimir `pos` impede o compilador de apagar o laço.
    printf("%zu KB: %.2f ns/acesso (pos=%zu)\n", kb, ns_por_acesso, pos);
    free(v);
    return 0;
}
