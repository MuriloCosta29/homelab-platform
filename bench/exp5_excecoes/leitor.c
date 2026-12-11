// Experimento 5: exceções, interrupções e traps.
// Lê um arquivo inteiro, de 4 em 4 KB, usando read() (cada read() é uma chamada de sistema = trap).
// Uso: ./leitor <arquivo> [direto]
//   sem "direto": leitura normal, passando pelo cache de página (arquivo já na RAM)
//   com "direto": O_DIRECT, que ignora o cache de página e vai ao disco a cada read()
#define _GNU_SOURCE
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <fcntl.h>
#include <unistd.h>

int main(int argc, char **argv) {
    if (argc < 2) { fprintf(stderr, "uso: %s <arquivo> [direto]\n", argv[0]); return 2; }
    int direto = argc > 2 && !strcmp(argv[2], "direto");
    int fd = open(argv[1], O_RDONLY | (direto ? O_DIRECT : 0));
    if (fd < 0) { perror("open"); return 1; }

    char *buf = aligned_alloc(4096, 4096);   // buffer pequeno (4 KB), alinhado (exigido pelo O_DIRECT)
    ssize_t n;
    size_t total = 0;
    while ((n = read(fd, buf, 4096)) > 0)
        total += n;

    close(fd);
    printf("lidos=%zu bytes\n", total);
    free(buf);
    return 0;
}
