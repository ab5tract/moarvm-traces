# OB13: the exit-time crash in full cleanup, a diagnosis (found: the JIT's sleep returns into freed code)

```
Date:      2026-12-09
Task:      known-bugs spec Task 9 (traces/llm/specs/2026-12-07-known-bugs-design.md): diagnosis first
Branch:    zig-known-bugs (MoarVM), tip 3b7c7aca3; no source change in the checkout, no MoarVM commit
Register:  cfix-open-bugs.md, OB13 (not edited here; proposed text in section 8)
Builds:    <MoarVM>/.superpowers/ob13/<name>, each a `git archive` export of 3b7c7aca3 under
           src/<name>/MoarVM (scripts/export.sh, scripts/build.sh), all with
           -Dgc-debug=1 -Dnursery-size=524288 -Dstrip=false (the stress options, unstripped):
             ob13-zs      as is                                       (Zig collector, the default)
             ob13-cs      -Dzig-gc=false                              (the port's C collector)
             ob13-fix     + patches/ob13-fix.patch                    (Zig collector)
             ob13-fixc    -Dzig-gc=false + patches/ob13-fix.patch     (C collector)
             ob13-amp     -Dzig-gc=false + patches/ob13-amp.patch     (amplifier, diagnosis only)
             ob13-ampfix  -Dzig-gc=false + ob13-amp.patch + ob13-fix.patch
           (`moar --version` of every one says 3b7c7aca3: the export's VERSION; the patches are not in it)
nqp:       /tmp/claude-1000/tune-zig-prefix/share/nqp/lib (cleanup.sh's default, as p6-cleanup.md)
Program:   kb-ob13-raw/blocked-stress.nqp: tools/bench/gc/cleanup/blocked.nqp with cleanup.sh --stress's
           sed (cmp-identical with ob13-raw/pure-gcc-2026-12-06/blocked-stress.nqp)
Runner:    kb-ob13-raw/scripts/rate.sh TAG PREFIX RUNS: serial runs of
             timeout 60 PREFIX/bin/moar --full-cleanup --libpath=NQPLIB NQPLIB/nqp.moarvm blocked-stress.nqp
           LD_LIBRARY_PATH=PREFIX/lib, ulimit -c unlimited for the loop only; a run is clean when it
           exits 0 and its last line is `main returning`; each loop under one
           `systemd-run --user --scope -q -p MemoryMax=10G` (not one scope per run as cleanup.sh does),
           started with `setsid nohup`, PIDs in runs/pids.txt; cores fetched from systemd-coredump with
           `coredumpctl dump PID` (core_pattern pipes to it) into .superpowers/ob13/runs/<tag>/cores/
Raw files: kb-ob13-raw/ (scripts, patches, builds.tsv, runs/<tag>/{runs.tsv,start.txt,end.txt},
           cores/*.tsv and coredumpctl stack excerpts, jit/ disassembly). Cores stay under
           .superpowers/ob13/ (29 cores, about 15 MB each on disk, 1 GB each apparent: sparse)
Machine:   1-minute load 0.7 to 3.0 at the starts (runs/*-load.txt, start.txt); r2 started at 2.18,
           over the 2.0 line, while a build ran; the rate loops are not timing measurements
```

Marks: **[ran]** was run here, with the file that holds the output; **[read]** is from reading code
and was not run.

## 1. In short

- **Cause [ran + read]:** the JIT compiles `sleep` as three calls from JIT code:
  `MVM_gc_mark_thread_blocked(tc)`, `MVM_platform_sleep(t)`, `MVM_gc_mark_thread_unblocked(tc)`
  (src/jit/graph.c 3570-3578). `MVM_gc_global_destruction` (orchestrate.c 807-898, the Zig port the
  same) counts a thread that is blocked with the suspend request stored (`UNABLE | SUSPEND_REQUEST`)
  as settled, on the premise that it parks when it unblocks, "before touching anything
  GC-managed". The JIT'd sleep breaks that premise: when `nanosleep` returns, the thread **returns
  into the JIT code** of its frame before it reaches the unblock, and global destruction may have
  unmapped that code by then (`MVM_jit_code_destroy` under `MVM_gc_collect_free_gen2_unmarked`). The
  `ret` lands on an unmapped page: SIGSEGV with the PC "in no module", called from `MVM_interp_run`.
- **The 2-second give-up is not involved [ran + read]:** in every core the crashing thread's status is
  6 (`UNABLE | SUSPEND_REQUEST`), which the wait counts as not pending; the wait ended on its normal
  exit, on the pass where the thread was asleep.
- **Rate at the tip [ran]:** `blocked-stress.nqp` under `--full-cleanup`: Zig collector (ob13-zs)
  **17 in 7,500** (15 in 5,000 with four loops at once, 2 in 2,500 with two); C collector (ob13-cs)
  **12 in 5,000**. Every failure is exit 139 after `main returning`; no hang, no other exit code.
- **Fix [ran]:** one C function, `MVM_thread_sleep(tc, seconds)`, which does blocked, sleep, unblocked
  in C; the JIT calls it once and the interpreter's `sleep` uses it too (patches/ob13-fix.patch, 4
  files, section 6). With it: Zig collector **0 in 7,500**, C collector **0 in 5,000**; with the
  amplifier 0 in 50 against 20 in 20 without the fix.
- It is upstream's bug, not the port's [read + earlier records]: graph.c, interp.c and the wait are
  C that the port did not change, and the pure-gcc core of 2026-12-06 (upstream #2074) has the same
  PC offset, 0x093 (section 3).

## 2. Rates at the tip (step 0)

| tag | build | loops at once | runs | clean | exit 139 | file |
|---|---|---|---:|---:|---:|---|
| r1-zs-a, r1-zs-b | ob13-zs (Zig collector) | 4 | 5,000 | 4,985 | 15 (4 + 11) | runs/r1-zs-* |
| r1-cs-a, r1-cs-b | ob13-cs (C collector) | 4 | 5,000 | 4,988 | 12 (6 + 6) | runs/r1-cs-* |
| r3-zs | ob13-zs | 2 (with r3-fix) | 2,500 | 2,498 | 2 | runs/r3-zs |
| r2-fix-a, r2-fix-b | ob13-fix (Zig collector + fix) | 4 | 5,000 | 5,000 | 0 | runs/r2-fix-* |
| r2-fixc-a, r2-fixc-b | ob13-fixc (C collector + fix) | 4 | 5,000 | 5,000 | 0 | runs/r2-fixc-* |
| r3-fix | ob13-fix | 2 (with r3-zs) | 2,500 | 2,500 | 0 | runs/r3-fix |

Times: r1 18:16 to about 18:27; r2 18:26 to 18:36 (fix) and 18:30 to 18:42 (fixc); r3 18:37 to 18:47
(2026-12-09, local). A clean run takes about 237 ms with or without the fix (mean of clean runs, r1-zs-a
237.8, r2-fix-a 237.1; not a timing comparison).

Reading:

- The unfixed rate here, 29 in 12,500 over both collectors (about 1 in 430), is higher than the
  register's 1 in 600 (2026-12-04) and upstream's 3 in 6,752 (2026-12-06, serial). With four loops at
  once it was 27 in 10,000, with two 2 in 2,500; the samples are too small to say that concurrency
  raises it, only that it does not lower it. The two collectors are not told apart (15 and 12 in
  5,000 under the same conditions).
- With the fix, 0 in 12,500. At the unfixed rate of the same conditions (17 in 7,500 on the Zig
  collector), 0 in 7,500 happens with probability about e^-17; on the C collector (12 in 5,000),
  0 in 5,000 about e^-12.
- r2 started at load 2.18 (a build was running; over the 2.0 line). r3 ran the unfixed and the fixed
  build side by side at load 0.85 to answer that: 2 in 2,500 against 0 in 2,500.

## 3. The cores

All 29 cores of the unfixed builds (r1: 15 zs + 12 cs; r3: 2 zs) analysed with
`scripts/cores.sh` (gdb batch on the unstripped builds; `cores/cores-r1-zs.tsv`, `cores-r1-cs.tsv`,
`cores-r3-zs.tsv`). Every one has two threads, and every one has the same faulting thread:

| field | value in all 29 |
|---|---|
| faulting thread | not the main one; `thread_id` 4 (the `newthread` of blocked.nqp) |
| PC | an address in no mapped module, **page offset 0x093** |
| PC page | the page of the JIT code of that thread's current frame (`cur_frame->spesh_cand->body.jitcode->exit_label` is on the same page; the code is 1,323 bytes, exit label at +0x47d) |
| its `tc->gc_status` (tc from r14, the JIT's TC register) | **6** = `MVMGCStatus_UNABLE` (2) \| `MVMSuspendState_SUSPEND_REQUEST` (4) |
| main thread | in global destruction's gen2 sweep: `MVM_gc_collect_free_gen2_unmarked` (C) or `gc.collect.freeGen2Unmarked` (Zig) under `MVM_gc_global_destruction` / `gc.orchestrate.globalDestruction` under `MVM_vm_destroy_instance`, at that moment in `munmap` (via `MVM_jit_code_destroy` / `MVM_platform_free_pages`, 15 cores), `MVM_disp_inline_cache_destroy` / `cleanup_entry` / `MVM_disp_program_destroy`, or mimalloc's `mi_free` / `mi_malloc` (the one `mi_malloc` is `MVM_free_at_safepoint` under `cleanup_entry`, same sweep) |

The main thread's `gc_status` is 0 in the three cores read for it (r1-zs-b runs 15 and 41, r1-cs-a
run 209), and `in_gc` 0 in run 15 (not read in the other two).

**What is at offset 0x093 [ran]:** a run of ob13-zs with `MVM_JIT_DUMP_BYTECODE=1` (TMPDIR in
`.superpowers/ob13/live/`) wrote the JIT code of every compiled frame; exactly one is 1,323 bytes
(`moar-jit-0035.bin`), the thread's loop. Its disassembly (`jit/unfixed-blocked-loop-0035-head.dis`):

```
  6a:  movabs rcx,0x3f50624dd2f1a9fc      ; 0.001, the sleep's argument
  74:  mov    QWORD PTR [rbx+0x20],rcx
  78:  mov    r11,r14
  7b:  mov    rdi,r11
  7e:  call   QWORD PTR [rip+0x415]       ; slot 0x499 = MVM_gc_mark_thread_blocked
  84:  mov    r11,QWORD PTR [rbx+0x20]
  88:  movq   xmm0,r11
  8d:  call   QWORD PTR [rip+0x40e]       ; slot 0x4a1 = MVM_platform_sleep
  93:  mov    r11,r14                     ; <- the PC of every core
  96:  mov    rdi,r11
  99:  call   QWORD PTR [rip+0x40a]       ; slot 0x4a9 = MVM_gc_mark_thread_unblocked
```

The slots hold 0x7f9e1e1bebf0, 0x7f9e1e227100, 0x7f9e1e1bebe0 (and 0x7f9e1e21a920 at 0x4b1); with
libmoar at 0x7f9e1da00000 those are `nm`'s `MVM_gc_mark_thread_blocked` 0x7bebf0,
`MVM_platform_sleep` 0x827100, `MVM_gc_mark_thread_unblocked` 0x7bebe0, `MVM_gc_allocate_nursery`
0x81a920 (`jit/unfixed-0035-call-slots.txt`). So 0x093 is the return address of the call to
`MVM_platform_sleep`, and status 6 says the thread had not reached the unblock.

**Upstream:** the pure-gcc core of 2026-12-06 (`ob13-raw/pure-gcc-2026-12-06/core-backtrace.txt`,
upstream #2074 built by gcc) has the faulting PC 0x7f5baa93c093 and the main thread in
`MVM_gc_collect_free_gen2_unmarked`; the pb-evidence core of 2026-12-07 0x7f2836643093 with the main
thread in `MVM_jit_code_destroy`. Both offset 0x093 [read; the JIT emits the same code whichever
compiler built libmoar].

## 4. The sequence

[read, src/jit/graph.c 3570-3578, src/gc/orchestrate.c 344-410 and 807-898; consistent with every
core]

1. The app-lifetime thread, in its JIT-compiled loop, calls `MVM_gc_mark_thread_blocked`: status
   NONE -> UNABLE. It calls `MVM_platform_sleep(0.001)`.
2. The main thread enters `MVM_gc_global_destruction`, marks itself blocked, and in its first pass
   finds the thread UNABLE: it stores the request (UNABLE -> UNABLE | SUSPEND_REQUEST) and counts the
   thread as not pending. No other thread is pending and no GC run is in flight, so the wait ends at
   once.
3. The main thread sweeps: nursery, gen2 roots, `MVM_gc_collect_free_gen2_unmarked(tc, tc, 1)`,
   whose `gc_free` of static frames and spesh candidates frees their JIT code (`munmap`).
4. The thread's `nanosleep` returns and `MVM_platform_sleep` returns to 0x093 of the JIT code, which
   is now unmapped: SIGSEGV. Had it got to step 5 it would have parked: `MVM_gc_mark_thread_unblocked`
   sees the request, moves to INTERRUPT | SUSPEND_REQUEST and parks in `MVM_gc_enter_from_interrupt`.

The window is step 3 reaching that code's unmap within the remainder of a 1 ms sleep that was under
way when the wait ended; hence the low rate, and why a thread that wakes earlier (it parks) or later
(the process has exited) does not crash. The interpreter's `sleep` op is not affected: it calls the
unblock from C (interp.c 3542-3548) and reads the bytecode only after it.

## 5. The amplifier and the controls

To turn the window into a certainty (diagnosis only, not a proposed change):

- `patches/ob13-amp.patch`: a 100 ms `MVM_platform_nanosleep` at the end of
  `MVM_gc_global_destruction` (C collector), so that a thread waking after the sweep runs before the
  process exits.
- `blocked-amp.nqp`: blocked-stress.nqp, except that after 200 iterations of 1 ms (enough for the loop
  to be JIT-compiled) the thread sleeps 50 ms at a time, and the main thread sleeps 0.5 s; so the
  thread is nearly always asleep when the wait ends and wakes after the sweep.

| tag | build | setting | runs | result | file |
|---|---|---|---:|---|---|
| amp-1 | ob13-amp | | 20 | **20 SIGSEGV** (exit 139 after `main returning`) | runs/amp-1 |
| amp-nojit | ob13-amp | `MVM_JIT_DISABLE=1` | 20 | 20 clean | runs/amp-nojit |
| ampfix-1 | ob13-ampfix | | 50 | 50 clean | runs/ampfix-1 |

The amp-1 core read (run 1; `cores/coredumpctl-amp-1-run1-stacks.txt`): the main thread in the
100 ms hold (`MVM_platform_nanosleep` under `MVM_gc_global_destruction`), the other thread at an
unmapped PC (offset 0x1ed: the loop's code differs, the sleep's argument now comes from a register)
with status 6. With the JIT off the same build never crashes; with the fix it never crashes.

That the fixed build really runs the new call from JIT code [ran, `jit/scan.txt`]: the JIT dump of an
ob13-ampfix run has one frame (`moar-jit-0038.bin`, the thread's loop) with a call slot of
`MVM_thread_sleep` and none of `MVM_gc_mark_thread_blocked` or `MVM_platform_sleep`; the unfixed
loop has all three of blocked, sleep and unblocked.

## 6. The proposed fix (patches/ob13-fix.patch; for the owner to decide)

```diff
--- a/src/core/interp.c
+++ b/src/core/interp.c
@@ -3540,9 +3540,7 @@
                 cur_op += 2;
                 goto NEXT;
             OP(sleep): {
-                MVM_gc_mark_thread_blocked(tc);
-                MVM_platform_sleep(GET_REG(cur_op, 0).n64);
-                MVM_gc_mark_thread_unblocked(tc);
+                MVM_thread_sleep(tc, GET_REG(cur_op, 0).n64);
                 cur_op += 2;
                 goto NEXT;
             }
--- a/src/core/threads.c
+++ b/src/core/threads.c
@@ -1,4 +1,5 @@
 #include "moar.h"
+#include "platform/time.h"
 
 /* Temporary structure for passing data to thread start. */
 typedef struct {
@@ -253,6 +254,20 @@
     MVM_platform_thread_yield();
 }
 
+/* Sleeps for the given number of seconds, marked blocked meanwhile, for
+ * the sleep op of the interpreter and of the JIT. The unblock is done here,
+ * in C, before returning to the caller: global destruction counts a thread
+ * that is blocked with the suspend request set as settled and frees the
+ * code of frames meanwhile, JIT code included, and a thread unblocking with
+ * that request parks inside MVM_gc_mark_thread_unblocked. JIT code that
+ * marked itself blocked around the call instead would return into code that
+ * may be unmapped by then (OB13). */
+void MVM_thread_sleep(MVMThreadContext *tc, MVMnum64 seconds) {
+    MVM_gc_mark_thread_blocked(tc);
+    MVM_platform_sleep(seconds);
+    MVM_gc_mark_thread_unblocked(tc);
+}
+
 /* Gets the object representing the current thread. */
 MVMObject * MVM_thread_current(MVMThreadContext *tc) {
     return (MVMObject *)tc->thread_obj;
--- a/src/core/threads.h
+++ b/src/core/threads.h
@@ -5,6 +5,7 @@
 MVMint64 MVM_thread_native_id(MVMThreadContext *tc, MVMObject *thread);
 MVMint64 MVM_thread_current_os_thread_id(MVMThreadContext *tc);
 void MVM_thread_yield(MVMThreadContext *tc);
+void MVM_thread_sleep(MVMThreadContext *tc, MVMnum64 seconds);
 MVMObject * MVM_thread_current(MVMThreadContext *tc);
 MVMint64 MVM_thread_lock_count(MVMThreadContext *tc, MVMObject *thread);
 MVMint32 MVM_thread_cleanup_threads_list(MVMThreadContext *tc, MVMThread **head);
--- a/src/jit/graph.c
+++ b/src/jit/graph.c
@@ -381,7 +381,7 @@
     case MVM_OP_freemem: return MVM_platform_free_memory;
     case MVM_OP_totalmem: return MVM_platform_total_memory;
     case MVM_OP_getsignals: return MVM_io_get_signals;
-    case MVM_OP_sleep: return MVM_platform_sleep;
+    case MVM_OP_sleep: return MVM_thread_sleep;
     case MVM_OP_getlexref_i32: case MVM_OP_getlexref_i16: case MVM_OP_getlexref_i8: case MVM_OP_getlexref_i: return MVM_nativeref_lex_i;
     case MVM_OP_getlexref_u32: case MVM_OP_getlexref_u16: case MVM_OP_getlexref_u8: case MVM_OP_getlexref_u: return MVM_nativeref_lex_u;
     case MVM_OP_getlexref_n32: case MVM_OP_getlexref_n: return MVM_nativeref_lex_n;
@@ -3569,11 +3569,10 @@
     }
     case MVM_OP_sleep: {
         MVMint16 time = ins->operands[0].reg.orig;
-        MVMJitCallArg block_args[] = { { MVM_JIT_INTERP_VAR, { MVM_JIT_INTERP_TC } } };
-        MVMJitCallArg sleep_args[] = { { MVM_JIT_REG_VAL_F, { time } } };
-        jg_append_call_c(tc, jg, MVM_gc_mark_thread_blocked, 1, block_args, MVM_JIT_RV_VOID, -1);
-        jg_append_call_c(tc, jg, op_to_func(tc, op), 1, sleep_args, MVM_JIT_RV_VOID, -1);
-        jg_append_call_c(tc, jg, MVM_gc_mark_thread_unblocked, 1, block_args, MVM_JIT_RV_VOID, -1);
+        MVMJitCallArg args[] = { { MVM_JIT_INTERP_VAR, { MVM_JIT_INTERP_TC } },
+                                 { MVM_JIT_REG_VAL_F, { time } } };
+        /* One call: MVM_thread_sleep unblocks before it returns here. */
+        jg_append_call_c(tc, jg, op_to_func(tc, op), 2, args, MVM_JIT_RV_VOID, -1);
         break;
     }
     case MVM_OP_currentthread: {
```

(Verbatim `patches/ob13-fix.patch`, against 3b7c7aca3, `patch -p1`.)

- All four files are C in every build of the port (`build/sources.list`: interp.c, threads.c in
  `[core]`, graph.c in `[jit]`; no Zig file implements them) [read], so the same diff applies to
  upstream MoarVM. The JIT passes a tc and a double in one call elsewhere already (graph.c 2655-2661)
  [read]; the x64 emitter puts the tc in a general register and the double in xmm0 [read, emit.dasc
  2860-2925].
- The call order is unchanged (blocked, sleep, unblocked); only the place the unblock returns to
  moves from JIT code to C. The debugserver's suspend semantics go through the same two functions
  and are not changed [read].
- The `sleep` op is the only place the JIT emits blocked/unblocked itself (grep of src/jit:
  graph.c 3574 and 3576 only) [read]. Every other blocking call from JIT code is a C function that
  unblocks before it returns [read, not audited one by one].
- Verified: the rate rows of section 2 and the amplifier rows of section 5. Not run: nqp's or
  Rakudo's test suites, spectest, the ASan build (not needed for the cause), any upstream build.

## 7. Ruled out, and what remains

- **The 2-second give-up:** not on this path (status 6 is never pending; section 1) [ran + read].
- **The Zig collector, the Zig REPRs, Zig as compiler:** the C collector crashes the same way at the
  same rate (12 in 5,000 against 15 in 5,000), and upstream's pure-gcc core has the same PC offset
  [ran; read].
- **The interpreter's sleep:** the JIT off, the amplifier never crashes (0 in 20 against 20 in 20)
  [ran].
- **The three debug-only blocks of a `-Dgc-debug=1` build** (stage-a-2026-12-04.md section 3): not
  on the crashing path [read]; the crash is in the JIT code, not in the collector.

Two hazards of the same family seen while reading, **not observed** in any core and not tested:

- A thread that is asked to suspend while running (INTERRUPT | SUSPEND_REQUEST) and then enters a
  blocking call before a safepoint gets UNABLE | SUSPENDED from `MVM_gc_mark_thread_blocked`, which
  the wait also counts as settled. When it unblocks it spins in `MVM_gc_mark_thread_unblocked`'s
  yield branch, which locks `tc->instance->mutex_gc_orchestrate` and reads `tc->instance->in_gc` on
  every turn; `MVM_vm_destroy_instance` destroys that mutex and frees the instance at its end. With
  the fix this can no longer return into JIT code, but it can touch the freed instance.
- A thread blocked in C on a mutex, condition variable or queue owned by an object (ReentrantMutex,
  ConditionVariable, Semaphore, ConcBlockingQueue) waits on memory that the gen2 sweep frees.

## 8. For the register (OB13)

Proposed text, not applied:

> **Status 2026-12-09 (kb-ob13.md): cause found.** The JIT compiles `sleep` as three calls from JIT
> code (blocked, `MVM_platform_sleep`, unblocked; graph.c 3570). Global destruction counts a thread
> that is blocked with the suspend request stored as settled and sweeps; the sweep unmaps the JIT code
> of that thread's frame, and when its `nanosleep` returns it returns into the unmapped page before it
> reaches the unblock (where it would have parked). All 29 cores of the tip (Zig collector 17 in
> 7,500, C collector 12 in 5,000) have the faulting PC at the return address of that call (page offset
> 0x093) and the thread's status UNABLE | SUSPEND_REQUEST; upstream's pure-gcc core of 2026-12-06 has
> the same offset. Fix proposed (kb-ob13-raw/patches/ob13-fix.patch): `MVM_thread_sleep` in C,
> called once by the JIT and by the interpreter; with it 0 in 7,500 and 0 in 5,000, and 0 in 50
> against 20 in 20 under an amplifier. Upstream's defect; the 2-second give-up is not involved.

## 9. Builds and what is left

`.superpowers/ob13/`: six prefixes (42 MB each), their exports (`src/`, 340 MB), the zig cache
(1.2 GB), the 29 cores and run outputs (`runs/`, about 0.7 GB on disk, 50 GB apparent: sparse
cores), the JIT dumps (`live/`); 2.5 GB in all. All loops finished; nothing left running.

What a next step needs: the owner's decision on the diff; if taken, the port's suites with it and a
commit on the branch (C files; the Zig mirror has nothing to change), and upstream as its own PR
when upstream PRs open again (user 2026-12-07: none for now). A regression test cannot reproduce
the window without a delay in global destruction; the amplifier is a diagnostic only.

## 10. The fix, committed (2026-12-09)

`c0c9064c5` "The sleep op unblocks in C before it returns to JIT code (OB13)": `patches/ob13-fix.patch`
as is (`patch -p1 --dry-run` clean; `git diff 3b7c7aca3 833c4593f` is empty for the four files, so the
patch's base equals the tree it was applied to). Followed by `b40c6b0e6` (K21, exceptions.c; see
`kb-spesh.md`, "After the review"). Outputs: `kb-ob13-raw/fix/`.

Checked in the patch before applying it **[read]**:

- The one JIT call, `(tc, double)`: arguments `{ MVM_JIT_INTERP_VAR, MVM_JIT_INTERP_TC }` then
  `{ MVM_JIT_REG_VAL_F, time }`, the same kinds and order as `coerce_nI` (graph.c 2657-2661: TC, an object
  register, a `REG_VAL_F`) and `coerce_ns` (TC, then `args[1]` as `REG_VAL_F`, 2647-2650); `op_to_func`'s
  `MVM_OP_sleep` row is changed to `MVM_thread_sleep` in the same patch, so the call and the table agree.
- No other emitter of `sleep`: `grep -rn sleep src/jit` finds only graph.c (the table row and the case);
  `core_templates.expr`, `macro.expr`, `unsafe.expr` and `x64/tile_pattern.tile` have no `sleep`, so the
  expression JIT falls back to the graph builder's call.
- `platform/time.h` in threads.c: `moar.h` does not include it, interp.c's own use was already
  covered; `MVM_platform_sleep` is Zig (`src/zig/platform/time.zig`, `export fn`) in the default builds and
  C (`src/platform/posix/time.c`) otherwise, the same symbol either way.

Runs **[ran]**, at `b40c6b0e6` unless said:

| what | prefix (options) | result | file |
|---|---|---|---|
| builds | `kbo-c4` (`-Dzig-reprs=false`), `kbo-zz`, `kbo-a4` (`-Dzig-reprs=false -Dasan=true`), `pb-base-raw/build.sh`, `PB_BUILD_MAX_LOAD=12` | exit 0, 45 s, 38 s, 106 s | `fix/builds-kbo.tsv` |
| unit tests | `unit.sh fix/unit` | test-default, test-vmarray, test-none exit 0, 359/371 (12 skipped), repr-test 181/181, shim-test 13/13; `zig fmt --check` exit 0 | `fix/unit/` |
| nqp suite | `pb-maketest-driver.sh fix/suites nqp:kbo-zz` | `Files=150, Tests=13746`, `Result: PASS` | `fix/suites/nqp-kbo-zz.*` |
| Rakudo `make test` | `rakudo:kbo-zz` | `Files=600, Tests=11182`, FAIL: only `t/04-nativecall/02-simple-args.t` 17-18 (OB15a, the known failure) | `fix/suites/rakudo-kbo-zz.*` |
| amplifier with the fix | `ob13-kboamp`: export of `b40c6b0e6` + `patches/ob13-amp.patch`, `-Dgc-debug=1 -Dnursery-size=524288 -Dstrip=false -Dzig-gc=false` | `blocked-amp.nqp` 50 of 50 clean (exit 0, `main returning`) | `fix/ampfix-kbo/` |
| OB181 (K21's path) | `kbo-a4`, `kba-zz`'s `rakudo-m`, `review-fix/run-ob181-parts.sh` | `fail-receive` 5 of 5 exit 0, 0 leak records | `fix/ob181-fail-receive-kbo-a4.txt` |
| OB56 | `kbo-a4`, `kba-zz`'s `rakudo-m`, `kb-spesh-raw/ob56/run-ob56.sh` | 3 of 3 exit 0, `ok 10`, no sanitizer, oops or panic line | `fix/ob56/` |
| rate-loop prefixes, smoke | `ob13-kbo` (Zig collector), `ob13-kboc` (`-Dzig-gc=false`), both `-Dgc-debug=1 -Dnursery-size=524288 -Dstrip=false`, exports of `b40c6b0e6` | 3 of 3 clean each (not a rate) | `fix/builds-ob13-kbo.tsv`, `fix/smoke/` |

The amplifier and smoke runs used `scripts/rate.sh` with `ulimit -c 0` in place of `unlimited` (core
dumps off); no run failed, so nothing would have been fetched. No unfixed control of the amplifier was
built at this commit (section 5's 20 of 20 is at `3b7c7aca3`). The Rakudo checkout's `lib/.precomp` has no
file newer than the runs.

Not run here: the long rate loop (left to the evidence job), spectest, valgrind. The command, from the
MoarVM checkout, one loop per collector (each about 20 minutes for 5,000 runs):

```
sed "s|<home>|$HOME|g" traces/llm/bench/kb-ob13-raw/scripts/rate.sh > /tmp/claude-1000/kbo-scripts/rate.sh
setsid nohup systemd-run --user --scope -q -p MemoryMax=10G \
  bash /tmp/claude-1000/kbo-scripts/rate.sh kbo-rate-zs .superpowers/ob13/ob13-kbo 5000
setsid nohup systemd-run --user --scope -q -p MemoryMax=10G \
  bash /tmp/claude-1000/kbo-scripts/rate.sh kbo-rate-cs .superpowers/ob13/ob13-kboc 5000
```

(outputs in `.superpowers/ob13/runs/kbo-rate-{zs,cs}/`; `rate.sh` sets `ulimit -c unlimited` for the
loop, which is how section 2's cores were taken.)

## 11. The rate at the committed tip (2026-12-09)

`rate.sh` (as in section 3, `ulimit -c unlimited`), 5,000 runs each, both loops at once under one
10G scope each, started at load 0.39, on exports of `b40c6b0e6` (the fix `c0c9064c5` plus K21):

| Build | Runs | Exit codes |
|---|---|---|
| `ob13-kbo` (Zig collector) | 5,000 | 0 × 5,000 |
| `ob13-kboc` (C collector, `-Dzig-gc=false`) | 5,000 | 0 × 5,000 |

Against 29 in 12,500 unfixed at `3b7c7aca3` (section 3): 0 in 10,000. Rows in `kb-ob13-raw/tip-rate/`.
