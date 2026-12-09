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
