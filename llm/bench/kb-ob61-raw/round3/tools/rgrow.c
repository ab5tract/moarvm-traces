/* rgrow.c: the original OB61 path without MoarVM: a list of 8-byte
 * pointer-like entries grown by realloc to exactly items + n (as
 * MVM_gc_worklist_presize_for does), filled by single pushes, every entry
 * checked after every realloc. Built with -fsanitize=address, realloc is
 * AddressSanitizer's (allocate, REAL(memcpy), free into quarantine). A
 * second thread waits on a condition variable meanwhile (the spesh worker).
 * Args: seconds. */
#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>
#include <time.h>
#include <pthread.h>

static pthread_mutex_t mutex = PTHREAD_MUTEX_INITIALIZER;
static pthread_cond_t cond = PTHREAD_COND_INITIALIZER;
static volatile int done_flag;
static void *waiter(void *arg) {
    pthread_mutex_lock(&mutex);
    while (!done_flag)
        pthread_cond_wait(&cond, &mutex);
    pthread_mutex_unlock(&mutex);
    return arg;
}

int main(int argc, char **argv) {
    long seconds = argc > 1 ? atol(argv[1]) : 60;
    time_t end = time(NULL) + seconds;
    unsigned seed = (unsigned)time(NULL);
    long collections = 0, reallocs = 0, bad = 0, bytes_copied = 0;
    pthread_t t;
    pthread_create(&t, NULL, waiter, NULL);
    while (time(NULL) < end) {
        size_t alloc = 4096, items = 0;
        uint64_t *list = malloc(alloc * 8);
        uint64_t tag = 0x00007b0000000000ULL | ((uint64_t)(collections & 0xff) << 32);
        int arrays = 20 + rand_r(&seed) % 200;
        for (int a = 0; a < arrays; a++) {
            size_t elems = a == 0 ? 100000 + rand_r(&seed) % 80000 : (size_t)(rand_r(&seed) % 4000);
            if (items + elems >= alloc) {
                alloc = items + elems;
                list = realloc(list, alloc * 8);
                reallocs++;
                bytes_copied += (long)(items * 8);
                for (size_t i = 0; i < items; i++) {
                    uint64_t want = tag | (uint32_t)(i * 8 + 0x1000);
                    if (list[i] != want) {
                        if (bad < 100)
                            printf("collection %ld realloc %ld: entry %zu of %zu (at %p, in-page 0x%03lx) got %016lx want %016lx\n",
                                collections, reallocs, i, items, (void *)&list[i], (unsigned long)((uintptr_t)&list[i] & 0xfff),
                                (unsigned long)list[i], (unsigned long)want);
                        bad++;
                    }
                }
            }
            for (size_t e = 0; e < elems && items < alloc; e++, items++)
                list[items] = tag | (uint32_t)(items * 8 + 0x1000);
        }
        free(list);
        collections++;
    }
    pthread_mutex_lock(&mutex); done_flag = 1; pthread_cond_signal(&cond); pthread_mutex_unlock(&mutex);
    pthread_join(t, NULL);
    printf("collections %ld reallocs %ld bytes copied %ld bad entries %ld\n", collections, reallocs, bytes_copied, bad);
    return bad != 0;
}
