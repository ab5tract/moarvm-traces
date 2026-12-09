/* mvbk.c: glibc memcpy of a page-aligned block into a fresh page-aligned
 * mapping (the shape of AddressSanitizer's realloc and of the OB61
 * instrument's resize: dst - src = 0 mod 4096, so glibc's 4x-vector loop runs
 * backward below the 24 MiB non-temporal threshold), every destination word
 * checked. Each wrong word is printed with its in-page offset, the value and
 * where else in the source that value's low dword sits nearby.
 * Args: seconds threads min_kib max_kib [fresh_src [nohuge [header]]]:
 * nohuge 1 = MADV_NOHUGEPAGE on the destination (a fault per 4 KiB page,
 * as in the MoarVM runs, whose blocks had AnonHugePages 0); header 1 = the
 * mapping is one page larger and the block starts one page in, its first
 * page touched (AddressSanitizer's large-chunk header page). */
#define _GNU_SOURCE
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdint.h>
#include <time.h>
#include <pthread.h>
#include <sys/mman.h>

static void *(*volatile memcpy_ptr)(void *, const void *, size_t) = memcpy;
static long seconds, min_kib, max_kib;
static int fresh_src, nohuge, header;
static volatile long total_rounds, total_bad, total_bytes;

static void *worker(void *arg) {
    unsigned seed = (unsigned)(uintptr_t)arg * 7919u + (unsigned)time(NULL);
    time_t end = time(NULL) + seconds;
    char *s_keep = NULL; size_t s_keep_map = 0;
    long r = 0;
    while (time(NULL) < end) {
        /* A multiple of 80 bytes (the instrument's records). */
        size_t bytes = ((size_t)(min_kib + rand_r(&seed) % (max_kib - min_kib + 1)) * 1024 + (size_t)(rand_r(&seed) % 1024)) / 80 * 80;
        size_t words = bytes / 8, map = bytes + 0x1000;
        char *s, *d;
        if (fresh_src || !s_keep || s_keep_map < map) {
            if (s_keep) munmap(s_keep, s_keep_map);
            s_keep = mmap(NULL, map, PROT_READ | PROT_WRITE, MAP_PRIVATE | MAP_ANONYMOUS, -1, 0);
            s_keep_map = map;
        }
        s = s_keep;
        d = mmap(NULL, map + 0x1000, PROT_READ | PROT_WRITE, MAP_PRIVATE | MAP_ANONYMOUS, -1, 0);
        if (s == MAP_FAILED || d == MAP_FAILED) { perror("mmap"); exit(2); }
        if (nohuge)
            madvise(d, map + 0x1000, MADV_NOHUGEPAGE);
        if (header)
            d[0] = 1;
        uint64_t *src = (uint64_t *)s, *dst = (uint64_t *)(d + (header ? 0x1000 : 0));
        /* 80-byte records like the instrument's: pointer-like words. */
        for (size_t i = 0; i < words; i++)
            src[i] = (i % 10 == 3 || i % 10 == 4 || i % 10 == 5) ? (uint64_t)(i * 3 + r)
                   : (0x00007b0000000000ULL | (uint32_t)(i * 8 + 0x1000 + r));
        memcpy_ptr(dst, src, bytes);
        for (size_t i = 0; i < words; i++) {
            if (dst[i] != src[i]) {
                uintptr_t a = (uintptr_t)&dst[i];
                long k, found = 0;
                long bad = __sync_add_and_fetch(&total_bad, 1);
                if (bad < 200) {
                    printf("thread %ld round %ld size %zu: word %zu (in-page 0x%03lx) got %016lx want %016lx",
                        (long)(uintptr_t)arg, r, bytes, i, (unsigned long)(a & 0xfff), (unsigned long)dst[i], (unsigned long)src[i]);
                    for (k = -16; k <= 16 && !found; k++)
                        if (k && (long)i + k >= 0 && (size_t)((long)i + k) < words && (uint32_t)src[i + k] == (uint32_t)dst[i] && (dst[i] >> 32) == (src[i] >> 32)) {
                            printf(" (low dword = source word %+ld, %+ld bytes)", k, k * 8);
                            found = 1;
                        }
                    printf("\n");
                    fflush(stdout);
                }
            }
        }
        munmap(d, map + 0x1000);
        __sync_add_and_fetch(&total_rounds, 1);
        __sync_add_and_fetch(&total_bytes, (long)bytes);
        r++;
    }
    return NULL;
}

int main(int argc, char **argv) {
    int threads, t;
    pthread_t tids[64];
    seconds = argc > 1 ? atol(argv[1]) : 60;
    threads = argc > 2 ? atoi(argv[2]) : 1;
    min_kib = argc > 3 ? atol(argv[3]) : 512;
    max_kib = argc > 4 ? atol(argv[4]) : 12288;
    fresh_src = argc > 5 ? atoi(argv[5]) : 0;
    nohuge = argc > 6 ? atoi(argv[6]) : 0;
    header = argc > 7 ? atoi(argv[7]) : 0;
    for (t = 0; t < threads; t++) pthread_create(&tids[t], NULL, worker, (void *)(uintptr_t)t);
    for (t = 0; t < threads; t++) pthread_join(tids[t], NULL);
    printf("rounds %ld bytes %ld bad words %ld\n", total_rounds, total_bytes, total_bad);
    return total_bad != 0;
}
