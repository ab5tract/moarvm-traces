#!/usr/bin/env python3
# ob56-instrument.py EXPORT_DIR: instruments an export of MoarVM 240095695
# (never the working tree) for OB56, by text replacement; exits 1 if a
# piece of text is not found exactly once.
#
# - callstack.c, exit_heap_frame: while a thread leaves a heap frame, the
#   frame is in a table of frames being left (one entry per thread id, up to
#   256); every store of NULL into a frame's extra there is counted, and
#   counted again as "by another thread" if the frame's header.owner is not
#   the storing thread (heap frames are allocated by the thread that runs
#   them).
# - exceptions.c, run_handler's walk up the origin's caller chain: for every
#   frame walked, the walk is counted; a frame whose owner is not the
#   walking thread is counted as foreign; for a foreign frame the table is
#   searched for another thread that is leaving that frame right then; the
#   frame's extra is read before and after MVM_frame_extra, and a NULL
#   result or a change between the reads is counted. The first 20 events of
#   each kind are printed to stderr with "OB56:" in front; at exit (an
#   atexit handler) one line of totals is printed.
import sys, os
export_dir = sys.argv[1]
def patch(path, old, new):
    full = os.path.join(export_dir, path)
    text = open(full).read()
    if text.count(old) != 1:
        sys.exit('ob56-instrument.py: %s: text found %d times' % (path, text.count(old)))
    open(full, 'w').write(text.replace(old, new))

shared = '''
/* OB56 instrumentation (KB5 Step 0); scratch build only. */
#include <stdatomic.h>
#include <stdio.h>
#include <stdlib.h>
#define OB56_THREADS 256
extern MVMFrame * volatile ob56_leaving[OB56_THREADS];
extern atomic_ulong ob56_null_stores, ob56_null_stores_foreign, ob56_walked, ob56_walked_foreign,
    ob56_walked_while_left, ob56_extra_null, ob56_extra_changed;
'''
patch('src/core/callstack.c', '#include "moar.h"\n', '#include "moar.h"\n' + shared + '''
MVMFrame * volatile ob56_leaving[OB56_THREADS];
atomic_ulong ob56_null_stores, ob56_null_stores_foreign, ob56_walked, ob56_walked_foreign,
    ob56_walked_while_left, ob56_extra_null, ob56_extra_changed;
static atomic_int ob56_atexit_set;
static void ob56_totals(void) {
    fprintf(stderr, "OB56: totals: NULL stores into a heap frame's extra %lu (by a thread that does not own the frame %lu); "
        "frames walked by run_handler %lu, of them owned by another thread %lu, of those being left by their thread at that moment %lu; "
        "MVM_frame_extra gave NULL %lu; extra changed between two reads in the walk %lu\\n",
        atomic_load(&ob56_null_stores), atomic_load(&ob56_null_stores_foreign), atomic_load(&ob56_walked),
        atomic_load(&ob56_walked_foreign), atomic_load(&ob56_walked_while_left), atomic_load(&ob56_extra_null),
        atomic_load(&ob56_extra_changed));
}
''')
patch('src/core/callstack.c', '''static void exit_heap_frame(MVMThreadContext *tc, MVMFrame *returner) {
''', '''static void exit_heap_frame(MVMThreadContext *tc, MVMFrame *returner) {
    if (!atomic_exchange(&ob56_atexit_set, 1))
        atexit(ob56_totals);
    if (tc->thread_id < OB56_THREADS)
        ob56_leaving[tc->thread_id] = returner;
''')
patch('src/core/callstack.c', '''            MVM_free_at_safepoint(tc, e);
            returner->extra = NULL;
''', '''            MVM_free_at_safepoint(tc, e);
            returner->extra = NULL;
            atomic_fetch_add(&ob56_null_stores, 1);
            if (returner->header.owner != tc->thread_id)
                atomic_fetch_add(&ob56_null_stores_foreign, 1);
''')
patch('src/core/callstack.c', '''    /* Clean up the caller unless it is required. */
    if (!need_caller)
        returner->caller = NULL;
}''', '''    /* Clean up the caller unless it is required. */
    if (!need_caller)
        returner->caller = NULL;
    if (tc->thread_id < OB56_THREADS)
        ob56_leaving[tc->thread_id] = NULL;
}''')
patch('src/core/exceptions.c', '#include "moar.h"\n', '#include "moar.h"\n' + shared)
patch('src/core/exceptions.c', '''        while (pres_frame) {
            MVMFrameExtra *extra = MVM_frame_extra(tc, pres_frame);
            extra->caller_info_needed = 1;
''', '''        while (pres_frame) {
            MVMFrameExtra * volatile *extra_slot = (MVMFrameExtra * volatile *)&pres_frame->extra;
            MVMFrameExtra *extra_before = *extra_slot;
            MVMuint32 frame_owner = pres_frame->header.owner;
            MVMuint32 leaving_thread = 0;
            atomic_fetch_add(&ob56_walked, 1);
            if (frame_owner != tc->thread_id) {
                MVMuint32 thread_index;
                unsigned long foreign_count = atomic_fetch_add(&ob56_walked_foreign, 1);
                for (thread_index = 1; thread_index < OB56_THREADS; thread_index++)
                    if (thread_index != tc->thread_id && ob56_leaving[thread_index] == pres_frame)
                        leaving_thread = thread_index;
                if (foreign_count < 20)
                    fprintf(stderr, "OB56: thread %u walks a frame owned by thread %u (extra %s)\\n",
                        tc->thread_id, frame_owner, extra_before ? "set" : "NULL");
                if (leaving_thread) {
                    unsigned long left_count = atomic_fetch_add(&ob56_walked_while_left, 1);
                    if (left_count < 20)
                        fprintf(stderr, "OB56: thread %u walks a frame that thread %u is leaving at this moment\\n",
                            tc->thread_id, leaving_thread);
                }
            }
            MVMFrameExtra *extra = MVM_frame_extra(tc, pres_frame);
            MVMFrameExtra *extra_after = *extra_slot;
            if (!extra) {
                unsigned long null_count = atomic_fetch_add(&ob56_extra_null, 1);
                if (null_count < 20)
                    fprintf(stderr, "OB56: MVM_frame_extra gave NULL to thread %u for a frame owned by thread %u\\n",
                        tc->thread_id, frame_owner);
                extra = extra_after ? extra_after : MVM_frame_extra(tc, pres_frame);
            }
            if (extra_after != extra || (extra_before && extra_before != extra)) {
                unsigned long changed_count = atomic_fetch_add(&ob56_extra_changed, 1);
                if (changed_count < 20)
                    fprintf(stderr, "OB56: extra of a frame owned by thread %u changed while thread %u walked it: before %s, returned %s, after %s\\n",
                        frame_owner, tc->thread_id, extra_before ? "set" : "NULL", extra ? "set" : "NULL",
                        extra_after == NULL ? "NULL" : extra_after == extra ? "the same" : "another block");
            }
            if (!extra) break;
            extra->caller_info_needed = 1;
''')
print('instrumented', export_dir)
