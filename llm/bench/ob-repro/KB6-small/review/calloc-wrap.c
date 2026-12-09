/* calloc-wrap.c: P1 (W2) of kb-small-proposal.md says MVM_calloc(num, size)
 * "with num * size == 0 asks for calloc(1, 1)". A product that wraps is 0
 * too. Here: gcc -O0 -o calloc-wrap calloc-wrap.c && ./calloc-wrap
 * Result (glibc, x86-64, 2026-12-09):
 *   num * size = 0; calloc(num, size) = NULL
 * Today MVM_calloc panics on that NULL; W2 as worded would ask calloc(1, 1)
 * and hand back a 1-byte block for a 2**64-byte request. The test must be
 * num == 0 || size == 0, not the product. */
#include <stdio.h>
#include <stdlib.h>
int main(void) {
    size_t num = (size_t)1 << 33, size = (size_t)1 << 31;
    void *real = calloc(num, size);
    printf("num * size = %zu; calloc(num, size) = %s\n", num * size, real ? "a block" : "NULL");
    free(real);
    return 0;
}
