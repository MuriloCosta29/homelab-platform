// Experimento 6: vazão de leitura em função do tamanho do bloco.
// Lê um arquivo inteiro com read() em blocos de <bloco_KB> e imprime a vazão em MB/s.
// Uso: ./leitor_bloco <arquivo> <bloco_KB> <direto|cache>
//   direto: O_DIRECT, ignora o cache de página (mede o disco)
//   cache:  leitura normal (com o arquivo já na RAM, mede a memória e o sistema operacional)
#define _GNU_SOURCE
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <fcntl.h>
#include <unistd.h>
#include <time.h>

int main(int argc, char **argv) {
    if (argc != 4) { fprintf(stderr, "uso: %s <arquivo> <bloco_KB> <direto|cache>\n", argv[0]); return 2; }
    size_t bloco = (size_t)atol(argv[2]) * 1024;
    int direto = !strcmp(argv[3], "direto");

    int fd = open(argv[1], O_RDONLY | (direto ? O_DIRECT : 0));
    if (fd < 0) { perror("open"); return 1; }
    char *buf = aligned_alloc(4096, bloco);
    if (!buf) return 1;

    struct timespec t0, t1;
    size_t total = 0;
    ssize_t n;
    clock_gettime(CLOCK_MONOTONIC, &t0);
    while ((n = read(fd, buf, bloco)) > 0)
        total += n;
    clock_gettime(CLOCK_MONOTONIC, &t1);

    double s = (t1.tv_sec - t0.tv_sec) + (t1.tv_nsec - t0.tv_nsec) / 1e9;
    printf("%.6f %.1f %zu\n", s, total / 1e6 / s, total);   // tempo_s  MB/s  bytes
    close(fd);
    free(buf);
    return 0;
}
