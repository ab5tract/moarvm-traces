# OB61: the collector's worklist entry that names no slot, a diagnosis (not found; narrowed)

```
Date:      2026-12-08/09
Branch:    zig-known-bugs (MoarVM, tip 5d1498624); studied at d38ddd6d8, and at 69e71d642 (kba-zz's code)
Register:  cfix-open-bugs.md, OB61 (not edited here; proposed text in section 9)
Builds:    <MoarVM>/.superpowers/ob61/, each from a `git archive` export under src/<name>/MoarVM:
             cgc      d38ddd6d8  -Dasan=true -Dzig-gc=false   (AddressSanitizer, C collector, C REPRs)
             prot     d38ddd6d8  as cgc + list pages below `items` read-only (section 4b)
             allc     d38ddd6d8  -Dasan=true -Dzig-impl=false (no Zig at all)
             ins      d38ddd6d8  -Dasan=true + patches/ob61-ins.patch   (Zig collector, instrumented)
             ins2     d38ddd6d8  -Dasan=true + patches/ob61-ins2.patch  (as ins, plus the adder's address)
             ins2kba  69e71d642  -Dasan=true + patches/ob61-ins2.patch
             gdz      d38ddd6d8  -Dgc-debug=1 -Dnursery-size=524288                  (ordinary)
             gdc      d38ddd6d8  -Dgc-debug=1 -Dnursery-size=524288 -Dzig-gc=false   (ordinary)
           and, read and run only: .superpowers/pb/kba-zz (69e71d642, ASan, its installed rakudo-m is
           the runner of every ASan row), .superpowers/pb/kb3-zz (ordinary), .superpowers/kbv/kbv-zz
           (valgrind container, MoarVM 14ad9984a with nqp and Rakudo installed)
Raw files: kb-ob61-raw/ (scripts, patches, builds.tsv, runs/<tag>/rate.tsv, runs/*/report-*);
           ob-repro/OB61-collector-worklist/sub-17-18.rakutest (the cut-down file)
Machine:   shared with another agent's census job (1-minute load 1.5-8 during most runs here);
           zig 0.17.1, clang 23.1.5's ASan runtime, valgrind 3.25.1 in the kbv container
```

Marks: **[ran]** was run here, with the file that holds the output; **[read]** is from reading code or
earlier output and was not run. No MoarVM source was changed; the instrumentation is in the exports only.

## 1. In short

- **Not the Zig collector, not the Zig VMArray** [ran]. The C collector with the C REPRs crashes the
  same way: `cgc` 1 in 25 (run 12: SEGV on `0x7ca700000000`, `process_worklist` collect.c 176, entered
  from collect.c 138, the gen2-roots drain of a nursery collection, during subtest 18) and `prot` 1 in
  25 (run 23, below). In those builds the only Zig left is the hash engine, `intcache` and `time`
  (`nm`, [ran]). The port's C collector differs from upstream's merge base fcbdd7ab7 only in log
  formats, gc-debug counters, 64-bit worklist counts and two root fixes [read, `git diff`]; its
  `VMArray.c` carries the ported-bugs interlude's changes (368 lines), which are on the path.
- **The bad entry is an address in a heap red zone** [ran, prot run 23]: AddressSanitizer reported a
  heap-buffer-overflow READ at collect.c 176 (`*item_ptr`), "128 bytes after 64-byte region", the
  region an 8-slot VMArray buffer allocated by `MVM_VMArray_push` from JIT code on the main thread.
- **So the entry was changed after it was pushed** [read, an argument from the two facts above]. In
  the cgc and prot builds every adder of a nursery collection is C compiled with ASan and reads
  `*slot` before it pushes (worklist.h 66-102: `MVM_gc_worklist_add` and both no-check nursery
  adds; the only add that does not read, `..._include_gen2_nocheck`, is used only when the worklist
  includes gen2, which it does not in a nursery collection). The red zone belongs to a block that
  the collecting thread allocated before the collection started (from JIT code, which does not run
  inside a collection), so it was a red zone at push time too, and an instrumented read of it would
  have stopped in the adder, not in `process_worklist`. The remaining ways in: a store into the list
  after the push (prot watches the full pages only; the top, partly filled page is unwatched), or a
  take of a slot of the list that no push wrote in the current block (stale content of a recycled
  block, which would hold old slot addresses like this one), or a change of `list`/`items` between
  push and take. This is the draft's conclusion again, now with the C collector.
- No cheaper reproduction: every crash on record (now 8 reports) happened in subtests 17-18 of
  `t/12-rakuast/sub.rakutest`; the cut-down file did not crash in 15 runs; ordinary gc-debug builds
  0 in 80; valgrind 0 errors in 2.
- Port or upstream: **narrowed, not settled.** Not the Zig collector or Zig VMArray; the C on the path
  is upstream's apart from VMArray.c's interlude changes and the Zig hash engine. The all-C build
  (`allc`) ran 0 in 14 (1 + 13, section 3), which at 1 in 25 has probability 0.57: it says nothing
  either way. Upstream's C was not built.

## 2. The reports, read again

The six Zig-collector reports and the panic are in `ob-repro/OB61-collector-worklist/` (from
`kb-repossession.md` 13.1). Read with kb3-az's `libmoar.so` disassembled (processWorklist at 0x11e4a20):

| what | evidence [read] |
|---|---|
| `r14` is the entry, `rbx` the item count before the take, `rax` the list, `r15` the worklist struct | processWorklist+0x48..0x79: `mov (%r15),%rax; mov -0x8(%rax,%rbx,8),%r14; ...; mov (%r14),%rbx` (collect.zig 99 then 406) |
| the phase | frame #2 `gc.collect.mainRun collect.zig:382:14` in all six: the drain after `roots.addGen2sToWorklist` |
| the list's size | `rbx` = 86,229 to 175,327 items |
| the values | `0x7b7e00000000`, `0x7bea00000000`, `0x7bcc00000000`, `0x7c0d00000000`, `0x7c0c00000005`, `0x7bfc25aabed0` |
| entered from | five of six from JIT code (`sp_fastcreate`'s call of `MVM_gc_allocate_nursery`), the suite's from `MVM_frame_move_to_heap`: only the place the nursery filled |

The two reports of this session [ran, `kb-ob61-raw/runs/{cgc,prot}-full/report-*`]:

| run | symptom | phase | entered from |
|---|---|---|---|
| cgc 12 | SEGV on `0x7ca700000000` at collect.c 176:32 | collect.c 138, gen2 roots | `MVM_gc_allocate_object` from the interpreter, after `ok 17` |
| prot 23 | heap-buffer-overflow READ of 8 at `0x7bbbc62e62c0`, 128 bytes after a 64-byte block from `MVM_VMArray_push` (JIT) | collect.c 138, gen2 roots | `MVM_repr_box_int` from the interpreter (interp.c 2084), after `ok 17` |

Threads [ran]: two, `rakudo-m` and `spesh optimizer`.

## 3. Rates

All ASan rows use kba-zz's installed `rakudo-m` with the library mapped through `LD_LIBRARY_PATH`
(`scripts/rate.sh`), `ASAN_OPTIONS=detect_leaks=0:allocator_may_return_null=1:exitcode=66:handle_abort=1`;
ordinary rows the rakudo checkout's `rakudo-m -Ilib` with the library mapped (`scripts/orate.sh`).
One process at a time. Files: `runs/<tag>/rate.tsv`. Counts are runs, not rounded.

| tag | library | file | crashes | s/run | load |
|---|---|---|---|---|---|
| (earlier, kb-repossession 13.1) | kba-zz (69e71d642), Zig collector | full | 5 in 25 | 48-153 | 1.0-2.9 |
| (earlier) | kb3-az (d38ddd6d8), Zig collector | full | 1 in 25 | 132-151 | 1.0-2.2 |
| kba-full | kba-zz | full | 0 in 15 | 145-165 | 1.6-4.0 |
| kba-1718 | kba-zz | subtests 17-18 | 0 in 11 | 112-127 | 1.5-3.4 |
| ins-sub | ins | full | 0 in 7 | 257-300 | 1.3-3.4 |
| ins-q16 | ins, `quarantine_size_mb=16` | full | 0 in 5 | 235-254 | 2.1-3.4 |
| ins-1718 | ins | subtests 17-18 | 0 in 4 | 210-271 | 1.7-3.7 |
| ins-q0 | ins, `quarantine_size_mb=0` | subtests 17-18 | 0 in 2 | 141 | 3.7 |
| ins2kba-full | ins2kba | full | 0 in 10 | 328-344 | 1.5-3.5 |
| **cgc-full** | cgc (C collector, C REPRs) | full | **1 in 25** (run 12) | 98-172 | 1.7-7.0 |
| **prot-full** | prot (as cgc, list pages protected) | full | **1 in 25** (run 23) | 109-209 | 1.5-7.9 |
| allc-full | allc (no Zig) | full | 0 in 1 (stopped to run prot first) | 159 | 3.0 |
| allc-full2 | allc | full | 0 in 13 | 148-161 | 1.4-2.8 |
| gdz-full | gdz (ordinary, gc-debug 1, 512 KiB) | full | 0 in 40 | 6 | 2-3 |
| gdc-full | gdc (ordinary, C collector, gc-debug 1, 512 KiB) | full | 0 in 40 | 6 | 2-3 |
| valgrind | kbv-zz (14ad9984a), container | subtests 17-18 | 0 errors in 2 (242 s; 2650 s with `--freelist-vol=4000000000 --freelist-big-blocks=0`) | | |

Totals: Zig collector under ASan 0 in 54 this session (28 instrumented); C collector under ASan 2 in
50 (Zig hash engine) and 0 in 14 (no Zig). At 1 in 25, 0 in 54 has probability 0.11; the rates are low and noisy, and no row here separates
the configurations that did not crash from those that did. The cut-down file holds the part where
every crash happened but did not crash in 15 runs; whether subtests 1-16 are needed is not known.

## 4. The instrumentation

### 4a. ins, ins2 (patches/ob61-ins.patch, ob61-ins2.patch): a shadow of every entry

Every adder also stores the entry in a shadow at `list[alloc + i]` (C macros of `worklist.h` through
one helper `MVM_OB61_PUSH`; the Zig inlines and `addSlow`); `processWorklist` compares entry and
shadow at every take and scans the list periodically, stopping with a report on a difference, a
misaligned entry, or an entry inside the list's block. ins2 adds the adder's code address. Sanity
[ran]: both build and run a 300,000-element program. **It never fired** (0 in 28 runs). Cost about
1.75x on subtests 17-18.

### 4b. prot (patches/ob61-prot.patch): the list pages below `items` read-only

The list is a page-aligned block (`posix_memalign`); when a push fills a page, that page is
`mprotect`ed read-only; a take that re-enters a full page makes it writable again; a resize copies
and re-protects. A store into a full page of the list by anyone but the take faults with the
storer's stack. Sanity [ran, `runs/prot-sanity.txt`]: 300,000 elements, exit 0. In run 23 no write
fault happened; ASan stopped at the read instead. Limit: the top, partly filled page stays writable,
so a store into an entry pushed less than 512 entries before the take is not watched.

## 5. What was ruled out, and how

| candidate | how | verdict |
|---|---|---|
| the Zig collector or Zig VMArray | cgc and prot (C collector, C REPRs) crash with the same symptom [ran] | **ruled out** as the cause |
| a stray store into the list's full pages | prot run 23: no write fault, ASan stopped at the read [ran] | not in that run (top page unwatched) |
| VMArray's marker keeps a stale list pointer over `presize_for` | kb3-az `markArm`: list and items reloaded after the call [read, disassembly]; the C marker indexes through `worklist->` [read] | no |
| `markThreadUnblocked`, work passing, in-tray | compared with orchestrate.c and collect.c [read] | faithful; and moot after cgc |
| a single-thread use-after-free of a heap block | valgrind, 2 runs of subtests 17-18 [ran] | 0 errors; valgrind replaces the allocator and changes the timing, so a dead array whose buffer is recycled may not arise the same way |
| ordinary builds corrupt silently | gdz, gdc: 80 runs, gc-debug checks on [ran] | 0 failures |
| the spesh worker writes a collectable while marked blocked | worker.c 291-297, only under `MVM_SPESH_BLOCKING` [read] | not on this path by default; a separate observation |

| a VMArray marked with a stale body (dead array, or `start + elems > ssize`) | the C mark reads each slot under ASan before pushing it; the red zone existed before the collection (section 1) [read] | would have stopped in the mark; not what was seen |

Open [read]: (1) a store into the top page of the list between push and take (by the collecting
thread, uninstrumented code such as JIT output or the Zig hash engine, or the spesh thread); (2) a
take of an index no push wrote in the current block (`items` ahead of the stores, e.g. a push that
stored through a `list` pointer cached over a reallocation); (3) `list` or `items` of the worklist
struct overwritten (the Zig reports' values share the high half with the struct's 32-byte class).

## 6. Why the instrument is slow on this file

`perf` on an ins run of subtests 17-18 [ran]: page clearing, faults, `munmap` and copies under
`presizeFor`. Each gen2 VMArray marked in the gen2 phase grows the list to exactly `items + elems`,
so the list is copied once per such array; upstream's C does the same (`worklist.c` 24-29). Ordinary
subtests 17-18 take 3.9 s [ran, kb3-zz]. A geometric presize would remove the churn; it is a separate
performance change, not OB61's fix.

## 7. What a fix would be

Not known yet: the writer (or the stale take) is not found. Since the C collector shows it, the fix
goes where the writer is, in the C and the Zig alike; nothing in the collector's port is indicated.

## 8. Next steps

1. Put the shadow instrumentation of 4a into the C collector (worklist.h's `MVM_OB61_PUSH` already
   covers the C adders; add the compare at `MVM_gc_worklist_get` and the scan before each
   `process_worklist`), plus the prot protection, in one cgc-based build; at a difference, report
   index, entry, shadow, `items`, `alloc`, and abort. That separates (1)/(2) (entry differs from its
   shadow, or the slot has no shadow) from (3). About 1 in 25 runs of 160 s: an hour per hit.
2. If (1): narrow the window with a page watch on the top page too (protect after every push,
   unprotect around the store: slow, but only the gen2 phase needs it).
3. Port or upstream: the allc row; then, if needed, upstream MoarVM's C with `Configure.pl --asan`.

## 9. For the register (OB61)

Proposed replacement of the entry's "Not known" and "Next step" paragraphs:

> **Diagnosis, 2026-12-09 (kb-ob61.md)** [ran unless marked]. Not the Zig collector: the C collector
> with the C REPRs (ASan, d38ddd6d8 `-Dzig-gc=false`) crashes the same way, 1 in 25 and 1 in 25 in a
> variant with the list's full pages read-only (no stray store seen). Both crashes, like the six
> Zig-collector ones, are in the gen2-roots drain of a nursery collection during subtests 17-18. In
> the second, ASan reports the entry as a read in the red zone 128 bytes past an 8-slot VMArray
> buffer allocated before the collection; since every C adder reads the slot under ASan before
> pushing it, the entry was changed after the push or taken from a list slot no push wrote (read,
> an argument). The Zig collector ran 0 in 54 this session (28 instrumented), ordinary gc-debug
> builds 0 in 80, valgrind 0 errors in 2. Next: the entry shadow of kb-ob61 4a in the C collector.

## 10. Not run, unsure

- Not run: the environment options of question 1 (`MVM_SPESH_BLOCKING`, `MVM_SPESH_DISABLE`,
  `MVM_JIT_DISABLE`); `-Dgc-debug=2`; an ASan build with a small nursery; upstream's C with
  `Configure.pl --asan`; ins2 (d38ddd6d8) beyond its sanity run; the VMArray mark check of step 1.
- Unsure: the argument of section 1 rests on ASan checking every C read on the add path; checked
  for `VMArray_gc_mark` only (prot's libmoar: 19 calls of `__asan_report_load8` in it [ran,
  objdump]), not for every gc_mark the gen2-roots walk reaches; whether the port's C changes (VMArray.c's interlude, the hash engine) are involved:
  allc keeps the C changes, so only upstream's C would clear them; why the Zig collector did not
  crash this session while it gave 5 in 25 the same afternoon.

## Second round (Task 9, 2026-12-09)

```
Tip:       3b7c7aca3 (zig-known-bugs); every build below is a `git archive` export of it under
           <MoarVM>/.superpowers/ob61/src/<name>/MoarVM, prefix <MoarVM>/.superpowers/ob61/<name>
             ob61-tz  -Dasan=true                     (Zig collector; step 0)
             ob61-tc  -Dasan=true -Dzig-gc=false      (C collector; step 0)
             ob61-sh  -Dasan=true -Dzig-gc=false      + the shadow instrument (v1 to v4; left at v4)
             ob61-s5  -Dasan=true -Dzig-gc=false      + v5
             ob61-sa  -Dasan=true -Dzig-impl=false    + v4 (no Zig at all)
             ob61-s6  -Dasan=true -Dzig-gc=false      + v6
             ob61-s7  -Dasan=true -Dzig-gc=false      + v7
Runner:    .superpowers/pb/kba-zz/bin/rakudo-m (69e71d642's Rakudo), the build's lib/ first in
           LD_LIBRARY_PATH (the version line shows 3b7c7aca3; between 69e71d642 and the tip the
           oplist changed only sp_* operand types, no new op, no serialization version change [read]);
           test files copied to round2/t (cwd round2), never run inside the Rakudo checkout
Options:   ASAN_OPTIONS=detect_leaks=0:allocator_may_return_null=1:exitcode=66:handle_abort=1:log_path=...;
           each run under `systemd-run --user --scope -p MemoryMax=10G`, after a 1-minute load < 2.0
Raw files: kb-ob61-raw/round2/ (scripts/, patches/ob61-r2-v1..v7.patch, reports/, runs/<tag>/,
           tools/); the v1-v4 patches were taken against the current worklist.h, which has the
           `ob61_slot` field and the typedef that v1 and v2 lacked
Machine:   AMD Ryzen 9 5900X (Zen 3, not affected by Zenbleed), Linux 6.12.117, glibc 2.44, clang
           23.1.5's ASan runtime, THP "always"; load about 1.0 during the runs (one job at a time)
```

### R2.1 In short

- **Step 0: it still reproduces at the tip** [ran]. ob61-tz (Zig collector), full `sub.rakutest`:
  **1 in 25** (2 clean, then 23 with one hit: second series run 2, 82 s, exit 66, ASan SEGV on
  `0x7c1c00000000` in `gc.collect.processWorklist` from `gc.collect.drain`, the original symptom;
  runs/tz-full/report-2.3588586). Clean runs 138-155 s. ob61-tc (C collector): **0 in 25**, clean
  runs 138-142 s. At 1 in 25, 0 in 25 has probability 0.36: it does not separate the collectors.
  The second tz series reused the out-N file names, so the first series' two (clean) outputs were
  overwritten; their rows are kept.
- **The shadow instrument fires, and what it catches is not a worklist bug** [ran]. In every hit the
  pending list entry is right (it is `&slots[i]` of the gen2 VMArray being marked, and that slot
  holds the value the push read); what changed is the instrument's own record of the push, in a
  large block the instrument allocated during the collection. The change is always the same shape:
  **two 4-byte stores into the low halves of two 8-byte words 16 bytes apart**, the high halves
  untouched. That is the shape of the original symptom (SEGV on `0x7c1c00000000`, `0x7ca700000000`:
  an entry whose low half is zero; prot run 23's entry with a replaced low half), moved from the
  list to whichever large block was hit.
- **The all-C build shows it too** [ran]: ob61-sa (`-Dzig-impl=false`, v4) fired 1 in 1 completed
  run. So no Zig code is the writer, not even the hash engine.
- **Not found: the writer.** What it is not, and what is still open, in R2.5 and R2.6.
- **No fix is proposed.** Nothing found is local.

### R2.2 The instrument

All in the export's `src/gc` and `src/core/alloc.h` (patches/ob61-r2-v*.patch); nothing in the checkout.

1. Each worklist gets a record block parallel to its list: per push, the entry, the value read at
   push, the root being marked, the root's first four body words, the adder's file and line, the
   phase, a push number (80 bytes). `MVM_OB61_PUSH` is in the four non-debug adders of worklist.h.
2. `MVM_gc_worklist_get` compares the taken entry with its record; `MVM_ob61_scan` compares every
   pending entry with its record before each `process_worklist` in collect.c (phases 1 to 9: the
   in-tray, finalizing, permanents, instance roots, thread roots, temps, gen2 adding, gen2 drain).
3. The root being marked is set around `MVM_gc_mark_collectable` and around each gen2 root in
   `MVM_gc_root_add_gen2s_to_worklist`.
4. alloc.h: while a worklist is live, `MVM_free`, `MVM_realloc` and `MVM_recalloc` check that the
   block freed or moved holds no pending entry.
5. Versions: v1 page-aligned list, pages below `items` read-only; v2 both blocks read-only except
   around each store, a safe readability probe and raw word dumps; v3 a watermark (pages wholly
   below the last push read-only, a push below the mark lowers it; self-tests 1-3 verified the
   protection traps a stray store); v4 v3 without the memset of the records; v5 v4 plus a check
   that each resize copy equals its source and that the previous push's record and entry are
   unchanged at the next push; v6 v4 plus a snapshot of the root's body at the start of its mark,
   compared at every push of that mark, and a list of every thread at a report; v7 v6 plus a
   check, at the start of each mark of a VMArray, that `start + elems <= ssize`.
6. A death callback prints the last take's record when ASan stops the process.

### R2.3 Runs (subtests 17-18, `t/sub-17-18.rakutest`; killed runs are not counted)

| build | completed | fired | time of a clean run | notes |
|---|---|---|---|---|
| sh v1 | 1 | 1 | - | scan in the gen2 drain, gc_seq 36 (reports/sh-1718-v1.txt) |
| sh v2 | 1 | 0 | 918 s | mprotect at every push |
| sh v3 | 1 | 0 | 761 s | |
| sh v4 | 4 | 3 | 729 s | sh4 run 1 (20 s, gc_seq 6), sh4b run 1 (291 s, gc_seq 26), sh4c run 1 (226 s, gc_seq 29) |
| sa v4 (no Zig) | 1 | 1 | - | 292 s, gc_seq 26; sa2's only run was killed at 80 s to stop the queue |
| s5 v5 | 2 | 0 | 1236 s, 838 s | the second with a word compare in place of `memcmp` (compiler_rt's byte `bcmp` took 41%) |
| s6 v6 | 1 | 1 | - | 49 s, gc_seq 16; the root-body check did not fire |
| s6 v6, THP off | 0 | 0 | - | `prctl(PR_SET_THP_DISABLE)`; timed out at 1800 s after 8 `ok`s: inconclusive |
| s7 v7 | 1 | 1 | - | 584 s, gc_seq 55; the VMArray check did not fire |

Every hit is the scan before the gen2-roots drain (phase 8), and the bad record is one pushed in
the gen2-roots adding phase (7) by `VMArray_gc_mark` (VMArray.c 98) while it marked the one large
gen2 VMArray of these subtests (elems 0x1ad7e, ssize 0x1b000, an 884736-byte slots buffer that
`MVM_VMArray_push` reallocated from JIT code on the main thread). The instruments that did not fire
(v2, v3, v5, THP off) are the slow ones: 6 completed runs, 0 hits, against 7 in 8 for v1, v4, v6, v7.

### R2.4 What was overwritten [ran]

Words are those of the 80-byte record (0 entry, 1 value, 2 root, 3-6 the root's body: elems,
start, ssize, slots; 7 file; 8 line 98 and phase 7; 9 push number).

| hit | where in the record block | old low halves -> new |
|---|---|---|
| sh v1 | record words 0 and 2, in-page 0xfe0 and 0xff0 | entry, root -> 0, 0 |
| sh4 run 1 | word 8 of one record and word 0 of the next, block offset 0x186fe0 and 0x186ff0 | line 98 -> 0; entry -> 0 |
| sh4b run 1 | words 0 and 2, block offset 0x6ffe0 and 0x6fff0 | entry -> low half of `slots`; root -> 0x62 |
| sa run 1 | words 0 and 2, block offset 0xfe60 (in-page 0xe60) | entry -> 0; root -> low half of `slots` |
| sh4c run 1 | words 0 and 2, in-page 0xee0 and 0xef0 | entry -> 0; root -> low half of `slots` |
| s6 run 1 | words 0 and 2, in-page 0xee0 and 0xef0 | entry -> 0; root -> low half of `slots` |
| s7 run 1 | words 0 and 2, in-page 0xee0 and 0xef0 | entry -> 0; root -> low half of `slots` |

The new values are all values the same record holds elsewhere: 0 is the low half of `start` (word
4), the low half of `slots` is word 6, 0x62 is the line (word 8). In four hits the pair (0, `slots`)
is words 4 and 6 of the record moved 32 bytes down; in sh4b the pair (`slots`, 0x62) is words 6 and
8 moved 48 bytes down. It reads as a copy of dwords at a 16-byte stride from a little further on in
the same block, not as a value from outside it. Observation only: no code that does this was found.
Not every hit is at a page end (sa: in-page 0xe60).

### R2.5 Ruled out or tested

- Zig code, the hash engine included, as the writer: the all-C sa build fired [ran].
- A freed or moved block that still holds a pending entry: the alloc.h hook checked every free and
  realloc during collections (thousands per collection) and never fired [ran].
- The root's body changing during its mark (v6) and a VMArray whose `start + elems` exceeds `ssize`
  at its mark (v7): neither check fired in the hits [ran].
- glibc's `memcpy` on large fresh mappings, alone: tools/mct.c, 300 rounds, 0 bad words [ran]. The
  instrument's memory pattern (page-aligned blocks, exact presizes, the watermark mprotect, an
  884736-byte slots buffer) without MoarVM: tools/wlstress.c, 100 collections under ASan, 0 bad
  records (tools/wlstress-asan-1.txt) [ran].
- A write in a mark function: none of the gc_mark functions reached in this phase stores [read,
  script scan].
- Zenbleed: the CPU is Zen 3, not affected [read].
- The other thread: at each report the only other MoarVM thread is the spesh worker, with
  `gc_status` 3 (its work stolen: blocked, not running) [ran, v6/v7 thread lists]. Its stack was
  not printed: the instrument sent SIGUSR2 to `native_thread_id`, which holds a pthread handle,
  not a kernel thread id, so the signal went nowhere. The kernel log has no machine-check or
  memory error for the day [ran, journalctl].

### R2.6 Still open

1. A concurrent writer: the spesh worker looks idle, but `MVM_SPESH_DISABLE=1` was not run.
2. A store through a stale pointer into a large block that was freed and whose address range a
   later large allocation reused; a stale store after reuse is invisible to ASan. The hit blocks
   are all large and allocated during the collection. Not checked: which block held these
   addresses before.
3. A kernel or hardware effect (the hits need the fast instruments; THP-off runs were too slow to
   tell).

### R2.7 What a next attempt needs

- A writer caught in the act: a hardware write watchpoint set by the process on itself
  (`perf_event_open` with `PERF_TYPE_BREAKPOINT`, `HW_BREAKPOINT_W`, len 8, on all threads) on the
  records at in-page 0xee0/0xef0 of the big array's pushes, which four of seven hits share; it
  costs nothing until it fires. rr would also do it but needs the owner's Zen workaround and was
  not tried.
- v4 runs with `MVM_SPESH_DISABLE=1`, then `MVM_JIT_DISABLE=1` (about 4 runs each at 3 in 4: an
  hour each).
- The spesh worker's stack at a report: send the signal to the kernel tid (record it with
  `gettid()` at thread start).
- An ASan option run: `ASAN_OPTIONS=...:quarantine_size_mb=1024:thread_local_quarantine_size_kb=...`
  and a run with the secondary allocator's chunks kept mapped, to test open point 2.

### R2.8 Builds left

`.superpowers/ob61/` is 5.5 GB (2.5 GB before this round): seven prefixes of 57-60 MB, seven
sources of 57 MB, the shared zig-cache at 3.8 GB, round2/ at 49 MB (two perf data files of 216 KB
and 521 KB among them). Nothing was deleted.
