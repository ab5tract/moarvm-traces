/* wlstress.c: the memory pattern of the OB61 instrument (v4) without
 * MoarVM. Each "collection" builds a list of 8-byte entries and an array of
 * 80-byte records in page-aligned posix_memalign blocks; a "presize" to
 * exactly items + n copies both into new blocks (memcpy) and frees the old;
 * pages wholly below the last push are kept read-only (mprotect watermark);
 * an 884736-byte "slots" buffer is malloc'd and every pushed entry points
 * into it. At the end of each collection every record and entry is checked
 * against the values it was given. Build with and without
 * -fsanitize=address. Args: collections [seed]. */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdint.h>
#include <sys/mman.h>

typedef struct { uint64_t entry, value, root, body[4], file; uint32_t line, phase; uint64_t seq; } Rec;
#define PAGE 4096
static uint64_t **list; static Rec *rec; static uint64_t items, alloc_n, wl_l, wl_r;

static size_t rnd(size_t b) { return ((b + PAGE - 1) / PAGE) * PAGE ? ((b + PAGE - 1) / PAGE) * PAGE : PAGE; }
static void *amem(size_t b) { void *p = NULL; if (posix_memalign(&p, PAGE, rnd(b))) abort(); return p; }
static void prot(void *base, uint64_t *wm, uint64_t end, int before, uint64_t off) {
    if (before) { uint64_t pg = off / PAGE; if (pg < *wm) { if (mprotect((char *)base + pg * PAGE, (*wm - pg) * PAGE, PROT_READ | PROT_WRITE)) abort(); *wm = pg; } }
    else { uint64_t full = end / PAGE; if (full > *wm) { if (mprotect((char *)base + *wm * PAGE, (full - *wm) * PAGE, PROT_READ)) abort(); *wm = full; } }
}
static void resize(uint64_t n) {
    uint64_t **nl = amem(n * 8); Rec *nr = amem(n * sizeof(Rec));
    memcpy(nl, list, items * 8); memcpy(nr, rec, items * sizeof(Rec));
    mprotect(list, rnd(alloc_n * 8), PROT_READ | PROT_WRITE); mprotect(rec, rnd(alloc_n * sizeof(Rec)), PROT_READ | PROT_WRITE);
    free(list); free(rec); list = nl; rec = nr; alloc_n = n; wl_l = wl_r = 0;
    prot(list, &wl_l, items * 8, 0, 0); prot(rec, &wl_r, items * sizeof(Rec), 0, 0);
}
static void push(uint64_t *slot, uint64_t root, uint64_t *body, uint64_t seq) {
    if (items == alloc_n) resize(alloc_n * 2);
    prot(list, &wl_l, 0, 1, items * 8); list[items] = slot; prot(list, &wl_l, (items + 1) * 8, 0, 0);
    Rec *r = &rec[items];
    prot(rec, &wl_r, 0, 1, items * sizeof(Rec));
    r->entry = (uint64_t)slot; r->value = *slot; r->root = root; memcpy(r->body, body, 32);
    r->file = 0x7f0000001234; r->line = 98; r->phase = 7; r->seq = seq;
    prot(rec, &wl_r, (items + 1) * sizeof(Rec), 0, 0);
    items++;
}
int main(int argc, char **argv) {
    long cols = argc > 1 ? atol(argv[1]) : 20; long bad = 0;
    srand(argc > 2 ? atoi(argv[2]) : 1);
    for (long c = 0; c < cols; c++) {
        uint64_t nslots = 110592, *slots = malloc(nslots * 8), body[4], seq = 0;
        for (uint64_t i = 0; i < nslots; i++) slots[i] = 0x7b00000000000000ULL + i * 16 + c;
        body[0] = 110974; body[1] = 0; body[2] = nslots; body[3] = (uint64_t)slots;
        items = 0; alloc_n = 256; list = amem(alloc_n * 8); rec = amem(alloc_n * sizeof(Rec)); wl_l = wl_r = 0;
        /* "gen2 roots": 3000 small arrays then the big one, presizing each */
        for (int a = 0; a < 3000; a++) {
            uint64_t n = 1 + rand() % 64;
            if (items + n >= alloc_n) resize(items + n);
            for (uint64_t k = 0; k < n; k++) push(&slots[rand() % nslots], 0x7dc000000000 + a * 64, body, ++seq);
            if (a == 1500) {
                if (items + nslots >= alloc_n) resize(items + nslots);
                for (uint64_t k = 0; k < nslots; k++) if (k % 3 == 0) push(&slots[k], 0x7dc6fdc20678, body, ++seq);
            }
        }
        for (uint64_t i = 0; i < items; i++) {
            Rec *r = &rec[i];
            if (r->entry != (uint64_t)list[i] || r->value != *(uint64_t *)r->entry || r->line != 98 || r->phase != 7 || r->seq != i + 1 || r->file != 0x7f0000001234) {
                if (bad < 50) printf("collection %ld index %lu (rec %p in-page 0x%03lx): entry %016lx list %016lx root %016lx line %u phase %u seq %lu\n",
                    c, (unsigned long)i, (void *)r, (unsigned long)((uintptr_t)r & 0xfff), (unsigned long)r->entry, (unsigned long)list[i], (unsigned long)r->root, r->line, r->phase, (unsigned long)r->seq);
                bad++;
            }
        }
        mprotect(list, rnd(alloc_n * 8), PROT_READ | PROT_WRITE); mprotect(rec, rnd(alloc_n * sizeof(Rec)), PROT_READ | PROT_WRITE);
        free(list); free(rec); free(slots);
    }
    printf("collections %ld bad records %ld\n", cols, bad);
    return bad != 0;
}
