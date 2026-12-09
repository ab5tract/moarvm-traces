/* null-for-zero.c: an LD_PRELOAD shim that plays a C library whose
 * malloc(0) is NULL (C17 7.22.3p1 allows it): malloc(0), calloc with a
 * count or a size of 0 and realloc(NULL, 0) return NULL; realloc(p, 0)
 * frees p and returns NULL (as glibc does). Every other request goes to
 * glibc's own functions (__libc_malloc and so on, which glibc exports), so
 * nothing here calls dlsym. Each NULL for 0 bytes is counted, and the count
 * is printed to stderr at exit when NULL_FOR_ZERO_REPORT is set.
 * Build: cc -O2 -shared -fPIC -o null-for-zero.so null-for-zero.c
 * Use: LD_PRELOAD=<path>/null-for-zero.so <program> (a program built
 * without mimalloc: mimalloc does not call malloc for its blocks). */
#include <stddef.h>
#include <stdio.h>
#include <stdlib.h>

extern void *__libc_malloc(size_t size);
extern void *__libc_calloc(size_t num, size_t size);
extern void *__libc_realloc(void *p, size_t size);
extern void __libc_free(void *p);

static unsigned long nulls_given;

static void report(void) {
    if (getenv("NULL_FOR_ZERO_REPORT"))
        fprintf(stderr, "null-for-zero: %lu requests for 0 bytes answered with NULL\n", nulls_given);
}

__attribute__((constructor)) static void set_up(void) {
    atexit(report);
}

void *malloc(size_t size) {
    if (size == 0) {
        nulls_given++;
        return NULL;
    }
    return __libc_malloc(size);
}

void *calloc(size_t num, size_t size) {
    if (num == 0 || size == 0) {
        nulls_given++;
        return NULL;
    }
    return __libc_calloc(num, size);
}

void *realloc(void *p, size_t size) {
    if (size == 0) {
        __libc_free(p);
        nulls_given++;
        return NULL;
    }
    return __libc_realloc(p, size);
}
