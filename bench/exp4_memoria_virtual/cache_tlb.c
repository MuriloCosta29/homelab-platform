// Experimento 4: custo da tradução de endereços (TLB) com páginas de 4 KB vs 2 MB.
// Mesmo pointer chasing do Experimento 3, mas pedindo ao kernel páginas normais ou grandes.
// Uso: ./cache_tlb <tamanho_KB> <normal|grande> [passos]
#define _GNU_SOURCE
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
#include <sys/mman.h>

#define HUGE (2u * 1024 * 1024)

static void ciclo_aleatorio(size_t *v, size_t n) {
    for (size_t i = 0; i < n; i++) v[i] = i;
    for (size_t i = n - 1; i > 0; i--) {
        size_t j = rand() % i;
        size_t tmp = v[i]; v[i] = v[j]; v[j] = tmp;
    }
}

// Quanto da memória deste processo está em páginas grandes agora (kB)?
static long anon_huge_kb(void) {
    FILE *f = fopen("/proc/self/smaps_rollup", "r");
    if (!f) return -1;
    char linha[256]; long kb = -1;
    while (fgets(linha, sizeof linha, f))
        if (sscanf(linha, "AnonHugePages: %ld kB", &kb) == 1) break;
    fclose(f);
    return kb;
}

int main(int argc, char **argv) {
    if (argc < 3) { fprintf(stderr, "uso: %s <tamanho_KB> <normal|grande> [passos]\n", argv[0]); return 2; }
    size_t kb = (size_t)atol(argv[1]);
    int grande = !strcmp(argv[2], "grande");
    size_t passos = argc > 3 ? (size_t)atol(argv[3]) : 50000000;

    size_t bytes = kb * 1024;
    if (grande) bytes = (bytes + HUGE - 1) / HUGE * HUGE;     // múltiplo de 2 MB
    size_t n = bytes / sizeof(size_t);

    size_t *v = aligned_alloc(HUGE, bytes);                   // alinhado em 2 MB nos dois casos
    if (!v) return 1;
    madvise(v, bytes, grande ? MADV_HUGEPAGE : MADV_NOHUGEPAGE);

    srand(42);
    ciclo_aleatorio(v, n);                                    // toca todas as páginas
    long huge_kb = anon_huge_kb();

    size_t pos = 0;
    struct timespec t0, t1;
    clock_gettime(CLOCK_MONOTONIC, &t0);
    for (size_t i = 0; i < passos; i++)
        pos = v[pos];
    clock_gettime(CLOCK_MONOTONIC, &t1);

    double ns_total = (t1.tv_sec - t0.tv_sec) * 1e9 + (t1.tv_nsec - t0.tv_nsec);
    double ns_por_acesso = passos ? ns_total / passos : 0;

    printf("%zu KB %s: %.2f ns/acesso huge_kb=%ld (pos=%zu)\n", kb, argv[2], ns_por_acesso, huge_kb, pos);
    free(v);
    return 0;
}
