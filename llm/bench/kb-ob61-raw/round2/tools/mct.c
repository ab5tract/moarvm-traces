/* mct.c: does glibc's memcpy copy large blocks correctly on this machine?
 * Fresh mmap'd source and destination (as AddressSanitizer's large chunks),
 * user offsets 0, 0x800 and others, sizes 256 KiB .. 16 MiB; source words
 * are their own index tagged; every destination word is checked. Prints
 * each wrong word (offset, in-page offset, got, want). Args: rounds seed. */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdint.h>
#include <sys/mman.h>

static void *(*volatile memcpy_ptr)(void *, const void *, size_t) = memcpy;

int main(int argc, char **argv) {
    long rounds = argc > 1 ? atol(argv[1]) : 200;
    unsigned seed = argc > 2 ? (unsigned)atol(argv[2]) : 1;
    long bad_total = 0;
    static const size_t offs[] = { 0, 0x800, 0x10, 0x810, 0xfe0, 0x40 };
    srand(seed);
    for (long r = 0; r < rounds; r++) {
        size_t words = (size_t)(32768 + (rand() % (2 * 1024 * 1024 - 32768)));
        size_t bytes = words * 8;
        size_t so = offs[rand() % 6], doff = offs[rand() % 6];
        size_t map = bytes + 0x2000;
        char *s = mmap(NULL, map, PROT_READ | PROT_WRITE, MAP_PRIVATE | MAP_ANONYMOUS, -1, 0);
        char *d = mmap(NULL, map + 0x100000, PROT_READ | PROT_WRITE, MAP_PRIVATE | MAP_ANONYMOUS, -1, 0);
        if (s == MAP_FAILED || d == MAP_FAILED) { perror("mmap"); return 2; }
        uint64_t *src = (uint64_t *)(s + so), *dst = (uint64_t *)(d + doff);
        for (size_t i = 0; i < words; i++)
            src[i] = 0x00007b0000000000ULL | ((uint64_t)r << 32 & 0xff00000000ULL) | (uint32_t)(i * 8 + 0x1000);
        memcpy_ptr(dst, src, bytes);
        for (size_t i = 0; i < words; i++) {
            if (dst[i] != src[i]) {
                uintptr_t a = (uintptr_t)&dst[i];
                if (bad_total < 200)
                    printf("round %ld size %zu src_off 0x%zx dst_off 0x%zx: word %zu (in-page 0x%03lx) got %016lx want %016lx\n",
                        r, bytes, so, doff, i, (unsigned long)(a & 0xfff), (unsigned long)dst[i], (unsigned long)src[i]);
                bad_total++;
            }
        }
        munmap(s, map);
        munmap(d, map + 0x100000);
    }
    printf("rounds %ld bad words %ld\n", rounds, bad_total);
    return bad_total != 0;
}
