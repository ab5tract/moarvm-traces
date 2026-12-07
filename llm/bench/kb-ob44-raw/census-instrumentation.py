#!/usr/bin/env python3
# census-instrumentation.py apply|remove: an uncommitted counter in
# src/6model/serialization.c for the stub census of OB44 (kb-ob44.md). With
# MVM_KB_STUB_CENSUS=<file> in the environment the process appends one line
# to <file> when it exits: how many STables of P6int, of P6num and of every
# other REPR were stubbed (stub_stable allocated one), how many were read
# whole (deserialize_stable), and how many of those were being repossessed.
# The counters are plain integers: a census, not a measurement under
# threads. Run from the MoarVM checkout; "remove" restores the file's text
# exactly.
import sys
path = 'src/6model/serialization.c'
pieces = [
("""#include <moar.h>
#include <sha1.h>
""", """#include <moar.h>
#include <sha1.h>
/* KB-STUB-CENSUS begin (uncommitted instrumentation) */
#include <stdio.h>
#include <unistd.h>
static unsigned long long kb_census_counts[3][3];
static int kb_census_registered;
static void kb_census_report(void) {
    const char *census_path = getenv("MVM_KB_STUB_CENSUS");
    FILE *census_file = census_path ? fopen(census_path, "a") : NULL;
    static const char *kind_names[3] = { "P6int", "P6num", "other" };
    int kind;
    if (!census_file)
        return;
    fprintf(census_file, "pid %d", (int)getpid());
    for (kind = 0; kind < 3; kind++)
        fprintf(census_file, "\\t%s stubbed %llu read %llu repossessed %llu", kind_names[kind],
            kb_census_counts[kind][0], kb_census_counts[kind][1], kb_census_counts[kind][2]);
    fprintf(census_file, "\\n");
    fclose(census_file);
}
static void kb_census_note(MVMSTable *st, int event) {
    int kind = st->REPR->ID == MVM_REPR_ID_P6int ? 0 : st->REPR->ID == MVM_REPR_ID_P6num ? 1 : 2;
    if (!kb_census_registered) {
        kb_census_registered = 1;
        if (getenv("MVM_KB_STUB_CENSUS"))
            atexit(kb_census_report);
    }
    kb_census_counts[kind][event]++;
}
/* KB-STUB-CENSUS end */
"""),
("""        st = MVM_gc_allocate_stable(tc, repr, NULL);
        MVM_sc_set_stable(tc, reader->root.sc, i, st);
    }
""", """        st = MVM_gc_allocate_stable(tc, repr, NULL);
        MVM_sc_set_stable(tc, reader->root.sc, i, st);
        kb_census_note(st, 0); /* KB-STUB-CENSUS */
    }
"""),
("""    /* If the STable is being repossessed, clean up its existing data before we
     * write over it. */
    if (st->being_repossessed) {
""", """    kb_census_note(st, 1); /* KB-STUB-CENSUS */
    if (st->being_repossessed) kb_census_note(st, 2); /* KB-STUB-CENSUS */
    /* If the STable is being repossessed, clean up its existing data before we
     * write over it. */
    if (st->being_repossessed) {
"""),
]
text = open(path).read()
for plain, instrumented in pieces:
    old, new = (plain, instrumented) if sys.argv[1] == 'apply' else (instrumented, plain)
    assert text.count(old) == 1, old[:60]
    text = text.replace(old, new)
open(path, 'w').write(text)
print(sys.argv[1], 'done')
