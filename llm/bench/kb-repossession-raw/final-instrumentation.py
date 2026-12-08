#!/usr/bin/env python3
# final-instrumentation.py apply|remove: fix-instrumentation.py for the code
# after the review's fix wave (kb-repossession.md section 12): the ROW line's
# anchor and its "refused-repr" test follow the reworked check in repossess
# (the name compared, not looked up). Everything else is that script's.
# Uncommitted instrumentation of
# src/6model/serialization.c and src/6model/reprs/P6opaque.c as they are
# after the fix of Task 2 of "the other known bugs" (kb-repossession.md),
# for scratch builds (kbt-*). Run from the MoarVM checkout; "remove"
# restores the two files' text exactly. It is census-instrumentation.py of
# Step 0 cut down to what the fixed code is asked: that code cannot take
# the older script, whose anchors are the lines the fix replaced.
#
# The census. With MVM_KB2_CENSUS=<file> in the environment a process
# appends one tab-separated line to <file> (one write(2) each, O_APPEND) for
#   ROW   every entry of a repossessions table that names an STable, where
#         repossess reads it: the REPR of the STable, its debug name, and
#         "taken", "refused-slot" (the slot is outside the unit's STables
#         table) or "refused-repr" (the row names another REPR)
#   ST    every repossessed STable whose row deserialize_stable has read,
#         before the exchange: the REPR, the debug name the STable holds,
#         and "first" (the STable held no REPR data), "same" (the layout
#         read is the layout held) or "refused-layout"
#   BODY  every call of P6opaque's allocate_replaced_body: the two types,
#         whether the object had a replaced body, how many bytes the copy
#         takes, how many the source holds (the object's own body by the
#         size it was allocated with, a replaced body by its type's size)
#         and the new block has, and how many bytes the copy reads past the
#         source or writes past the new block
#
# Two hooks for the reproductions, off unless the variable is set:
#   MVM_KB2_WINDOW_GC=<debug name>   while the row of the repossessed STable
#         with that debug name is read, the thread marks itself blocked, as
#         a mutex it does not hold would make it, and stays so until
#         another thread has started a collection; it then joins as a
#         blocked thread does. Twice: before the row is read (where the
#         code before the fix had just freed the STable's REPR data) and
#         when the whole row has been read into the second STable, before
#         the exchange.
#   MVM_KB2_WINDOW_NOTE=1            prints to stderr the sizes of each
#         allocate_replaced_body, in the words of Step 0's note.
import sys

serialization_path = 'src/6model/serialization.c'
p6opaque_path = 'src/6model/reprs/P6opaque.c'

serialization_pieces = [
("""#include <moar.h>
#include <sha1.h>
""", """#include <moar.h>
#include <sha1.h>
/* KB2-FIX-EVIDENCE begin (uncommitted instrumentation) */
#include <stdio.h>
#include <stdarg.h>
#include <unistd.h>
#include <fcntl.h>
void MVM_kb2_log(const char *format, ...) {
    static int census_fd = -2;
    char line[1024];
    va_list args;
    int length;
    if (census_fd == -2) {
        const char *census_path = getenv("MVM_KB2_CENSUS");
        census_fd = census_path ? open(census_path, O_WRONLY | O_CREAT | O_APPEND, 0644) : -1;
    }
    if (census_fd < 0)
        return;
    va_start(args, format);
    length = vsnprintf(line, sizeof(line), format, args);
    va_end(args);
    if (length > (int)sizeof(line) - 1) {
        length = (int)sizeof(line) - 1;
        line[length - 1] = '\\n';
    }
    if (write(census_fd, line, length) < 0)
        return;
}
static void kb2_wait_for_collection(MVMThreadContext *tc, MVMSTable *st, const char *where) {
    const char *wanted_name = getenv("MVM_KB2_WINDOW_GC");
    const char *debug_name  = st->debug_name ? st->debug_name : "";
    if (wanted_name && strcmp(wanted_name, debug_name) == 0) {
        AO_t seen_collections = MVM_load(&tc->instance->gc_seq_number);
        fprintf(stderr, "KB2 hook: %s of %s (REPR %s), blocked until another thread starts a collection\\n",
            where, debug_name, st->REPR->name);
        MVM_gc_mark_thread_blocked(tc);
        while (MVM_load(&tc->instance->gc_seq_number) == seen_collections)
            usleep(1000);
        MVM_gc_mark_thread_unblocked(tc);
        fprintf(stderr, "KB2 hook: a collection has run, %s of %s\\n", where, debug_name);
    }
}
/* KB2-FIX-EVIDENCE end */
"""),
("""        read_into_st = read_aside_st;
        st->being_repossessed = 0;
""", """        read_into_st = read_aside_st;
        st->being_repossessed = 0;
        kb2_wait_for_collection(tc, st, "before the read of the row"); /* KB2-FIX-EVIDENCE */
"""),
("""    if (read_aside_st) {
        if (repossessed_layout_differs(tc, st, read_aside_st)) {
""", """    if (read_aside_st) {
        MVM_kb2_log("ST\\t%s\\t%s\\t%s\\n", st->REPR->name, st->debug_name ? st->debug_name : "<no name>", /* KB2-FIX-EVIDENCE */
            !st->REPR_data ? "first" : repossessed_layout_differs(tc, st, read_aside_st) ? "refused-layout" : "same");
        kb2_wait_for_collection(tc, st, "before the exchange, the row read"); /* KB2-FIX-EVIDENCE */
        if (repossessed_layout_differs(tc, st, read_aside_st)) {
"""),
("""        if (!row_repr_name
                || !MVM_string_equal(tc, row_repr_name, tc->instance->repr_names[orig_st->REPR->ID]))
            fail_deserialize(tc, NULL, reader,
""", """        MVM_kb2_log("ROW\\t%s\\t%s\\t%s\\n", orig_st->REPR->name, orig_st->debug_name ? orig_st->debug_name : "<no name>", /* KB2-FIX-EVIDENCE */
            slot >= (MVMuint32)reader->root.num_stables ? "refused-slot"
            : !row_repr_name || !MVM_string_equal(tc, row_repr_name, tc->instance->repr_names[orig_st->REPR->ID]) ? "refused-repr"
            : "taken");
        if (!row_repr_name
                || !MVM_string_equal(tc, row_repr_name, tc->instance->repr_names[orig_st->REPR->ID]))
            fail_deserialize(tc, NULL, reader,
"""),
]

p6opaque_pieces = [
("""    size_t  old_size = (body->replaced ? STABLE(obj)->size : obj->header.size) - sizeof(MVMObject);
    void   *new      = MVM_calloc(1, new_size);
""", """    size_t  old_size = (body->replaced ? STABLE(obj)->size : obj->header.size) - sizeof(MVMObject);
    void   *new      = MVM_calloc(1, new_size);
    { /* KB2-FIX-EVIDENCE begin */
        extern void MVM_kb2_log(const char *format, ...);
        size_t own_body_size = obj->header.size - sizeof(MVMObject);
        size_t source_holds  = body->replaced ? STABLE(obj)->size - sizeof(MVMObject) : own_body_size;
        size_t copy_size     = old_size < new_size ? old_size : new_size;
        MVM_kb2_log("BODY\\t%s\\t%s\\thad_replaced=%d\\tcopies=%d\\tsource_holds=%d\\tnew_block_has=%d\\treads_past_source=%d\\twrites_past_new_block=%d\\n",
            STABLE(obj)->debug_name ? STABLE(obj)->debug_name : "<no name>",
            new_type->debug_name ? new_type->debug_name : "<no name>",
            body->replaced ? 1 : 0, (int)copy_size, (int)source_holds, (int)new_size,
            copy_size > source_holds ? (int)(copy_size - source_holds) : 0,
            copy_size > new_size ? (int)(copy_size - new_size) : 0);
        if (getenv("MVM_KB2_WINDOW_NOTE"))
            fprintf(stderr, "KB2 allocate_replaced_body: %s -> %s, the object was allocated with %d bytes of body, "
                "has_replaced_body=%d, the copy reads %d bytes into a new block of %d\\n",
                STABLE(obj)->debug_name ? STABLE(obj)->debug_name : "<no name>",
                new_type->debug_name ? new_type->debug_name : "<no name>",
                (int)own_body_size, body->replaced ? 1 : 0, (int)copy_size, (int)new_size);
    } /* KB2-FIX-EVIDENCE end */
"""),
]

def rewrite(path, pieces, action):
    text = open(path).read()
    for plain, instrumented in pieces:
        old, new = (plain, instrumented) if action == 'apply' else (instrumented, plain)
        assert text.count(old) == 1, (path, text.count(old), old[:70])
        text = text.replace(old, new)
    open(path, 'w').write(text)

action = sys.argv[1]
assert action in ('apply', 'remove')
rewrite(serialization_path, serialization_pieces, action)
rewrite(p6opaque_path, p6opaque_pieces, action)
print(action, 'done')
