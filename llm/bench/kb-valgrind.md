# The other known bugs: valgrind for the Zig port, in a container

```
Date:      2026-12-08
Branch:    zig-known-bugs (MoarVM); the prefixes are built from commit 14ad9984a; no MoarVM commit
           was made for this
Scope:     the instrument for the Zig side (OB15c): an image, scripts, the proof runs, the table
           against AddressSanitizer, the noise, nqp's suite on both REPR selections, Rakudo in the
           container, timings. Written by two agents: the first wrote the image and the scripts and
           ran a first set (section 12 lists it); the second checked the scripts, reran part of the
           first set, ran the rest and wrote this record.
Raw files: kb-valgrind-raw/ (home directory written <home>)
Work:      <MoarVM>/.superpowers/kbv/ (untracked; exports, zig caches, prefixes, all outputs)
Machine:   host zig 0.17.1 (/usr/bin/zig, static; /usr/lib/zig); podman; image Ubuntu 24.04.5,
           glibc 2.39-0ubuntu8.12 with libc6-dbg, valgrind 3.22.0
Commits:   nqp 0a9a097f8, Rakudo 96e42c25eb (the checkouts' HEADs), reproductions of traces 4ada7da
```

Marks: **[ran]** was run, with the file that holds the output; **[read]** is from reading code or
output; **[first agent, rerun]** and **[first agent, not rerun]** mark the first agent's results,
the second agent's check of them, and which were only read.

## 1. The recipe

    cd traces/llm/bench/kb-valgrind-raw
    podman build -t kbv-ubuntu2404 -f Containerfile.kbv-ubuntu2404 "$(mktemp -d)"   # once; the image exists
    ./kbv-build.sh kbv-zz 14ad9984a                      # export the commit, build the prefix in the container
    ./kbv-build.sh kbv-c4 14ad9984a -Dzig-reprs=false    # the same with the four REPRs in C
    ./kbv-nqp.sh kbv-zz                                  # nqp built in the container, installed in the prefix
    KBV_RAKUDO=HEAD ./kbv-nqp.sh kbv-zz                  # nqp, then Rakudo (HEAD of the Rakudo checkout)
    KBV_ENV="MVM_SPESH_BLOCKING=1" KBV_MOUNTS=/dir/of/programs ./kbv-run.sh kbv-zz nqp-m /dir/of/programs/p.nqp
    ./kbv-run.sh kbv-zz raku -e 'say 1'
    ./kbv-proofs.sh OUT kbv-zz kbv-c4                    # the proof runs of section 6, about 2 minutes
    ./kbv-suite.sh kbv-c4 nqp-kbv-c4                     # nqp's suite, one job, about 10 minutes
    KBV_SUITE_PROJECT=rakudo ./kbv-suite.sh kbv-zz OUT t/04-nativecall ...   # Rakudo's files named
    KBV_TRACES_COMMIT=4ada7da ./kbv-kb2.sh OUT kbv-zz kbv-c4   # KB2-repossession, about 6 minutes a prefix

`kbv-run.sh`'s exit status: the program's own; 99 when valgrind reported an error; the signal's
(139) when the program died of one, after valgrind's report of the fault; **1 when a wild write
broke valgrind's own heap** (section 6: no error summary is printed then, so read the output; with
`--exit-on-first-error=yes` such a run ends with 99 at the first report). `kbv-build.sh` removes
the prefix first, so `kbv-nqp.sh` (and with it Rakudo) must be rerun after it. Each script's
header comment is its manual. One heavy job at a time: the build, nqp, `kbv-kb2.sh` and
`kbv-suite.sh` wait for a 1-minute load under 2.0 (`KBV_MAX_LOAD`).

## 2. The image

`localhost/kbv-ubuntu2404` (`Containerfile.kbv-ubuntu2404`, build log `image-build.out`; 542 MB)
**[first agent, not rerun; used by every run below]**. Ubuntu 24.04 with `valgrind` 3.22.0,
`libc6-dbg` (the symbols valgrind needs for its redirections, which the host's glibc 2.44 does not
have: kb-asan.md section 10), `build-essential`, `libzstd-dev`, `perl`, `git`, `pkg-config`,
`python3`. Only Ubuntu's archive was contacted, by the image build; nothing in this record rebuilt
it. Zig is not in the image: the host's `/usr/bin/zig` and `/usr/lib/zig` are mounted read-only.
Every container is `podman run --rm --network=none --memory=8g` (`kbv-settings.sh` `in_container`)
**[read]**. The older image `localhost/prt-ubuntu2404` has no `python3`, which
`KB2-repossession/throw/damage-row.py` needs; that is why there is a new one.

## 3. The scripts, and what the check found

| file | what it does |
|---|---|
| `kbv-settings.sh` | sourced by the others: `KBV_ROOT` (default `<MoarVM>/.superpowers/kbv`, mounted in the container at the same path), `KBV_IMAGE`, `KBV_MEMORY` (8g), the zig paths; `wait_for_load`; `in_container` |
| `kbv-build.sh PREFIX COMMIT [zig build options]` | `git archive COMMIT` and each submodule under `3rdparty/` at the commit it records into `KBV_ROOT/src/PREFIX/MoarVM`; `VERSION` from `git describe`; the checkout's `zig-pkg/` copied in; optional `KBV_PATCHES`; `zig build install -Dmimalloc=false -Dstrip=false <options>` in the container. Never reads the working tree |
| `kbv-nqp.sh PREFIX [NQP_COMMIT]` | nqp (and with `KBV_RAKUDO=<commit>` Rakudo) from `git archive`, configured, built and installed in the container against the prefix |
| `kbv-run.sh PREFIX COMMAND...` | COMMAND under valgrind in the container (command line in section 5); `KBV_ENV`, `KBV_VALGRIND_EXTRA`, `KBV_VALGRIND`, `KBV_PLAIN`, `KBV_WORK_DIR`, `KBV_MOUNTS`, `KBV_TIMEOUT` |
| `kbv.supp` | one suppression (section 8) |
| `kbv-proofs.sh OUT PREFIX...` | the clean program, OB23, OB22 and a timing series (section 6) |
| `kbv-kb2.sh OUT PREFIX...`, `kb2-shims/` | `ob-repro/KB2-repossession/run.sh` of a traces commit, unchanged, in the container: each case under valgrind, each compilation plain |
| `kbv-suite.sh PREFIX OUT [tests]` | nqp's test files (or, with `KBV_SUITE_PROJECT=rakudo`, Rakudo's files named) under valgrind, one job, a log per process |
| `kbv-summarise.py`, `kbv-compare.py` | one row per case of `run.sh`'s report files; the table beside AddressSanitizer's |

**What the check found** (each script read whole, then used by the runs below), ranked:

1. **`kbv-run.sh`'s exit status is not always 99 after a report** **[ran]**
   (`proofs/first/kbv-*.OB23.blocking.txt`). A wild write without `--exit-on-first-error=yes`
   breaks valgrind's heap (`m_mallocfree.c:304 (get_bszB_as_is): Assertion 'bszB_lo == bszB_hi'
   failed`); valgrind stops, prints no error summary, and the run ends with **exit 1**, which is also
   what an nqp exception gives. The header said "99 when valgrind reported an error". Not changed in
   the script (any fix would be a guess at valgrind's crash output); the header of `kbv-proofs.sh` and
   this record say it, and `kbv-suite.sh` already lists a log without a summary in `reports.txt`.
2. **`kbv.supp` named two functions that LTO can rename** **[ran]**. Valgrind takes a frame's name
   from the symbol table for an out-of-line function, and LTO gives static functions numbered names
   that differ from build to build: the same CStruct `initialize` is `initialize.3080` in `kbv-c4` and
   `initialize.2957` in `kbv-zz` (`kb2/compare.tsv`). In the build of record `MVM_realloc` and
   `merge_graph` are inlined into `MVM_spesh_inline` and named from the debug info, so the entry
   matched; a build that keeps `merge_graph` out of line would have reported `merge_graph.NNNN` and
   the entry would not have matched. **Corrected**: `fun:MVM_realloc*`, `fun:merge_graph*`.
   `MVM_realloc_at_safepoint` also starts with `MVM_realloc`; `merge_graph` does not call it, so the
   entry still matches only the two calls in `merge_graph` **[read]**. Checked after the change:
   `clean/small.nqp` with `MVM_SPESH_BLOCKING=1` still has "0 errors, suppressed: 6 from 2" **[ran]**,
   and so does every run below that was started after it.
3. **`kbv-kb2.sh` logged every `run.sh` exit status as 0** **[ran]** (`bash -c 'false; echo
   "$(date +%s) exit $?"'` prints "exit 0"): the `$?` in the log line was that of the line's own
   `$(date)`. Only the log line was wrong; the case results are run.sh's files. **Corrected**: the
   status is kept in `run_exit_status` first. The `kbv-kb2.log` files of the first agent's sets say
   "run.sh exit 0" whatever happened.
4. **`kbv-proofs.sh`'s "valgrind errors" column** counted report lines by kind with `grep`, and read
   6 for the OB23 run whose valgrind aborted as for a finished run **[ran]**. **Corrected**: the column
   is valgrind's own `ERROR SUMMARY` count with the suppressed count, or, when there is no summary,
   the number of reports and why (stopped at the first error; valgrind's own assertion).
   `proofs/first/summary.tsv` has the old column, `proofs/second/summary.tsv` the new one.
5. **`kbv-suite.sh` ran nqp only.** Extended (not a correction) with `KBV_SUITE_PROJECT=rakudo`:
   Rakudo's export, the installed `rakudo-m`, and prove's `--ignore-exit`, because Rakudo's
   `t/harness5` runs its files with `ignore_exit => 1`; a valgrind report is then seen only in the
   logs (`reports.txt`).
6. Read and found right **[read]**: `kbv-build.sh`'s submodule loop ends in a subshell whose `exit 1`
   reaches the `|| { cat ...; exit 1; }` after `done`; the build's status is `zig build`'s; the
   `podman_options` array of `kbv-run.sh` has the same name as the one `in_container` resets, which
   is harmless because the arguments are expanded before the call (fragile, not wrong);
   `nqp-under-valgrind` keeps valgrind's status when it times a case; `kbv-summarise.py` treats only
   `realloc() with size 0` as noise and every other report as a report, and the 104 cells it counts
   as reports in `kb2/valgrind-reports.tsv` are all invalid reads or writes (`Invalid read of size
   1/2/8`: 16/36/48, `Invalid write of size 8`: 4), none a bare "Process terminating" **[ran]**; no
   option of the command line silences a kind of report (`--partial-loads-ok=no` makes valgrind
   stricter, not quieter).
7. `kbv-kb2.sh` starts `run.sh` with `bash --posix` because under the container's `dash` it wrote no
   case files; why was not looked into by either agent (not run).

## 4. What valgrind watches here, and what it does not

- **Watched** **[read; the runs of sections 6 and 7 are examples]**: every load and store of the
  process, in C, in Zig (the collector, the hash engine, the Zig REPRs, zig's own `memcpy` and
  `memset`), in the JIT's machine code and in the C library, against the blocks of `malloc`,
  `calloc`, `realloc` and `free`; the use of a value never written (in a branch, as an address, in a
  system call); a `realloc` of 0 bytes; with `--leak-check=full` and the runner's `--full-cleanup`,
  blocks never freed. A frame of JIT code shows as one `???` line and the stack goes on below it
  (OB23, section 6) **[ran]**.
- **Zig's own `memcpy`, `memmove`, `memset`, `bcmp`, `strlen` are in libmoar** as local symbols
  (`nm libmoar.so`: `t memcpy`, `t memmove`, `t memset`, `t bcmp`, `t strlen`; `nm -D` has none of
  them, and has `U malloc`, `U realloc`) **[ran]**. Every call from C goes to them, so valgrind
  cannot put its checking `memcpy` in place: an overlap of source and destination is not reported.
  Their loads and stores are watched like any other: OB23's write is reported inside
  `memset (compiler_rt.zig:657)` on both prefixes, called from Zig's `Storage.setSize` on `kbv-zz`
  and from C's `zero_slots` on `kbv-c4` **[ran]**.
- **Not watched: memory MoarVM hands out from blocks of its own** **[read]**, as for
  AddressSanitizer (kb-asan.md section 4). The nursery is one block and generation 2 is pages carved
  into size classes: to valgrind they are single blocks too, so an overrun from one object into the
  next, or a read of a dead object whose page is live, stays inside a valid block. The same holds for
  the call stack's regions and the specialiser's region allocator. `src/memdebug.h` has valgrind's
  mempool macros defined empty and no file uses them; that is the hook that would change this. The
  row `body: an object repossessed again as a mixin` (OB52) is silent under both instruments for
  this reason **[ran]** (`kb2/`).
- **Not watched**: an access inside a valid block under a wrong layout (the `width`/`kind`/`layout`
  rows that end with wrong values and exit 0 are silent under both instruments) **[ran]**; the bounds
  of arrays on the C stack and of globals (memcheck has no red zones there) **[read]**; races between
  threads (memcheck is no race detector, and it runs one thread at a time) **[read]**; the JIT's code
  is executed and watched, but nothing tells a JIT frame apart in a stack (`???`).

## 5. The options, and why each is there

The command line of `kbv-run.sh` (and, through `KBV_VALGRIND_COMMAND`, of the suite and the
reproduction shims) **[read]**:

    valgrind --error-exitcode=99 --num-callers=40 --smc-check=all-non-file --partial-loads-ok=no \
        --suppressions=kbv.supp $KBV_VALGRIND_EXTRA COMMAND ...

| option | why |
|---|---|
| `--error-exitcode=99` | an exit status no nqp or Rakudo program gives by itself; see section 1 for the two cases where the status is not 99 (a fault: 139; valgrind's own heap broken: 1) |
| `--num-callers=40` | a stack from the interpreter down through the collector is deeper than the default 12 |
| `--smc-check=all-non-file` | the JIT writes machine code into anonymous memory; without it valgrind could run stale translations of rewritten code |
| `--partial-loads-ok=no` | by default an aligned 8-byte load whose first 4 bytes are inside a block passes and only marks the rest undefined; with it valgrind reports it, as AddressSanitizer does. Two rows of the reproductions are such loads (section 7). No report came from it on a program without a defect: `clean/small.nqp`, the silent reproduction rows, nqp's suite three times, Rakudo's start and the Rakudo files of section 10 **[ran]** |
| `--suppressions=kbv.supp` | one entry, section 8 |
| `--exit-on-first-error=yes` (optional, `KBV_VALGRIND_EXTRA`) | for a wild write: without it valgrind reports every word until its own heap breaks (section 6) |
| `--leak-check=full` with the runner's `--full-cleanup` (optional) | a leak check: `moar` ends without freeing its heap otherwise |
| `-q` (the reproduction shim, the timing series) | the output of a run without a report is the program's own |

The build options (`kbv-build.sh`): `-Dmimalloc=false` (valgrind replaces the C library's
`malloc`; mimalloc's heap would be a few large blocks to it) and `-Dstrip=false` (symbols and debug
info stay). `kbv-zz/lib/libmoar.so` has 313 DWARF compile units **[ran]** (`readelf
--debug-dump=info`; the first agent counted 311 by clang 22.1.8 and 2 by zig 0.17.1, all DWARF 4
**[first agent, not rerun]**), and valgrind's stacks name file and line for C and for Zig, inlined
frames included **[ran]** (section 6). kb-asan.md section 10 said such a build has no line numbers;
that was read there, not run, and is not so. No instruction valgrind could not decode was met:
`grep -l "unhandled instruction"` over the outputs of sections 6, 7, 9 and 10 finds no file **[ran]**.

## 6. The proof runs

`./kbv-proofs.sh first kbv-zz kbv-c4` **[ran]**, the first run of the script, 124 s for both
prefixes, worked without a change (outputs `proofs/first/`). `./kbv-proofs.sh second kbv-zz kbv-c4`
after the corrections of section 3 **[ran]** (`proofs/second/`). Per prefix:

| run | `kbv-zz` | `kbv-c4` |
|---|---|---|
| `clean/small.nqp`, specialiser as it comes | exit 0, 0 errors | the same |
| the same, `MVM_SPESH_BLOCKING=1` | exit 0, 0 errors (6 suppressed) | the same |
| the same, `MVM_SPESH_DISABLE=1` | exit 0, 0 errors | the same |
| `--full-cleanup` under `--leak-check=full`, blocking | exit 0, "All heap blocks were freed -- no leaks are possible" (296,473 allocs and frees) | the same |
| OB23 `typeobj-bindpos-jit.nqp write`, specialiser as it comes | exit 0, "died 3 returned 199997", 0 errors | the same |
| OB23, blocking, `--exit-on-first-error=yes` | exit 99: `Invalid write of size 8` at `memset (compiler_rt.zig:657)` < `Storage.setSize (vmarray/storage.zig:119)` < `bindIndex (elements.zig:170)` / `MVM_VMArray_bind_pos (elements.zig:527)` < `MVM_repr_bind_pos_i (reprconv.c:291)` < `???` (JIT) < `MVM_interp_run (interp.c:6537)` < `main` | exit 99: the same write at `memset (compiler_rt.zig:657)` < `zero_slots (VMArray.c)` < `set_size_internal_with` < `set_size_internal (VMArray.c:531)` / `MVM_VMArray_bind_pos (VMArray.c:614)` < `MVM_repr_bind_pos_i (reprconv.c:291)` < `???` < `MVM_interp_run` |
| OB23, blocking, whole run | exit 1: `Invalid write of size 8` six times (first run), twice (second run), then valgrind's assertion `bszB_lo == bszB_hi`, no summary | exit 1: two writes in both runs, then the same assertion |
| OB23, `MVM_SPESH_DISABLE=1` | exit 0, "bindpos_i requires a concrete object" three times, 0 errors | the same |
| OB22 `oslice-delegate.nqp`, blocking | exit 1, "MoarVM panic: Memory allocation failed; could not allocate 2251765453946888 bytes", 0 errors | the same |

What they show:

- **OB23 is the plain case for the instrument** **[ran]**: under AddressSanitizer the Zig array's
  `memset` is a `SEGV` (kb-asan.md 6.2: `kba-zz`), here it is the first invalid word, named, with the
  JIT frame and the Zig frames. The address is "0 bytes after a block of size 152 alloc'd", and that
  block is whatever lies before the address, a block of the hash engine's on both prefixes: the write
  goes from a type object's unset fields, and the block named is a neighbour, not the array's
  **[read]**. Under AddressSanitizer `kba-c4` stopped the C `memset` before the first byte
  (`__asan_memset`); here the C array calls zig's `memset` too (section 4) and is caught at the first
  word, as the Zig array is.
- **OB23 needs `MVM_SPESH_BLOCKING=1` under valgrind** **[ran]**: with the specialiser as it comes
  the run takes the interpreter's path, which throws (exit 0, "died 3"). Valgrind runs one thread at
  a time and the specialiser's thread is late for a short program.
- **OB22 is not reported** **[ran]**, as under AddressSanitizer: the delegate's `slice` reads a
  P6opaque body as an array body inside the object, and the first thing outside it is a request for
  2.25e15 bytes, which valgrind's `malloc` refuses without a report and MoarVM turns into its panic.
- **The leak check is clean** **[ran]**: `--full-cleanup` frees every block on both prefixes. (The
  first agent's run on `kbv-zz` [first agent, rerun]: the same.)

## 7. The table against AddressSanitizer

The first agent's table **[first agent]**: `ob-repro/KB2-repossession/run.sh` of traces 4ada7da
(72 rows), `kbv-zz` and `kbv-c4`, specialiser on and off, 288 runs; summarised by
`kbv-summarise.py`, compared by `kbv-compare.py` with AddressSanitizer's verdicts of the same commit
(`kb2/asan-reports.tsv`): `kb2/compare.md`, `compare.tsv`, totals **both report 96, neither 184,
valgrind only 8, AddressSanitizer only 0**. The 8: four rows on `kbv-zz`, both settings: `struct`
CStruct, CPPStruct and CUnion with two 32-bit members in the process and three 64-bit ones in the
repossession (`Invalid read of size 8` in `loadArm (p6/int.zig:189)` under the struct's
`get_attribute`), and `carray` int8 against int64 (`Invalid read of size 8` in `loadArm` under
CArray's `at_pos`). `kba-zz` is silent on them because the access is in the Zig P6int; `kba-c4`
and `kbv-c4` report it in `MVMP6int_get_int P6int.c:100`.

**The check** **[ran]** (`kb2/recheck-*`, the table's command line, traces 4ada7da):

| rerun | compared with | result |
|---|---|---|
| all 72 rows, specialiser on, `MVM_SPESH_BLOCKING=1`, `kbv-zz` (225 s) | the table's set `kb2/partial-loads-no/` `kbv-zz.spesh.txt` | **the same** exit status and first error of every row |
| the same | the first agent's `kb2/blocking/` | differs on 2 rows: CUnion (there `Conditional jump or move depends on uninitialised value(s)` in `MVM_coerce_i_s`, here `Invalid read of size 8` in `loadArm`) and carray int8/int64 (there the write in `storeArm`, here first the read in `loadArm`) |
| rows `struct` (10) and `carray` (4), both settings, both prefixes (56 runs; the 8 valgrind-only cells among them) | `kb2/valgrind-reports.tsv` | **identical** exit, first error and frames in all 56 |

The two differences are not a change of behaviour: `kb2/blocking/` was run at 13:50, before
`--partial-loads-ok=no` was used at all (the set `partial-loads-no/` at 14:02 passed it as an extra
option; `kbv-run.sh` got it as a default after that), and `kb2/blocking/` agrees with
`kb2/valgrind-default-partial-loads/` row for row (`diff` of the two `kbv-zz.spesh` summaries:
empty) **[ran]**. So the record's sentence that the blocking set has "every row as without it" holds
against the set without the option, not against the table. With the table's command line, blocking
gives the same verdicts as the table on the 72 rows of `kbv-zz` with the specialiser on.

**The table stands** for what was rerun: the 72 specialiser-on cells of `kbv-zz` and the 56 cells of
the `struct` and `carray` rows, the 8 valgrind-only cells among them. The other 160 cells
(`kbv-c4`, and `kbv-zz` without the specialiser, except `struct` and `carray`) were **not rerun**.

**What each instrument is for** **[read, from the two tables]**:

- **AddressSanitizer** (`-Dasan`, kb-asan.md): the C. Fast enough for Rakudo's whole `make test`
  (1566 s with 4 jobs), sees the C stack and globals, stops a wild C `memset` before its first byte,
  reports use-after-free with the freeing stack thanks to its quarantine. Blind to the Zig code's own
  loads and stores, to the JIT's code and to `memcmp`/`strlen` (zig's local copies).
- **valgrind** (this record): the Zig side, the JIT's code and uninitialised values. Needs no
  special build (only `-Dmimalloc=false -Dstrip=false`), so the default REPR selection is watched as
  it is shipped; it adds exactly the rows whose bad access is in Zig (the 8 cells). It costs 40 to
  70 times the time (section 11), runs one thread at a time (a race such as OB56 is not its field),
  and needs `MVM_SPESH_BLOCKING=1` to reach the JIT in a short program.
- Neither: memory inside MoarVM's own blocks (OB52's row) and accesses under a wrong layout inside a
  valid block.

## 8. The noise, and the suppression

**`realloc() with size 0`** in the specialiser's `merge_graph` (`src/spesh/inline.c` 996 and 1007,
the `local_types` and `lexical_types` of the inliner), on the specialiser's thread
**[first agent, rerun in part]**: in the first agent's unsuppressed set it is on 71 of the 72 rows
with the specialiser on (`kb2/unsuppressed-partial-reports.tsv`: the one without is `repr: process
P6int, repossession P6int`) **[ran: counted again from the summary]**; that set's half without the
specialiser stopped after 7 of 72 cases (no end line in its log) **[ran: counted]**. With the
suppression every summary of every run in this record shows it suppressed and nothing else; the
suite logs show "suppressed: N from 2 to 4" contexts: one entry, several stacks above it **[ran]**.
No other kind of report was seen on a program without a defect **[ran]**.

The reading **[read]** (`git show 14ad9984a:src/core/alloc.h`, `src/spesh/inline.c` 985-1012):

    inliner->lexical_types = MVM_realloc(inliner->lexical_types,
        (inliner->num_lexicals + inlinee->num_lexicals) * sizeof(MVMuint16));
    if (inlinee->num_lexicals)
        memcpy(...);

`MVM_realloc` (without mimalloc) is `realloc(p, size)` and panics only `if (!ptr && size > 0)`, so a
null result of a 0-byte request is accepted. When both frames have no lexicals (or no locals) the size
is 0. With glibc a `realloc(NULL, 0)` returns a fresh block of 0 bytes and a `realloc(p, 0)` frees `p`
and returns NULL; the pointer then alternates between null and a block of no bytes. Nothing reads
through it while the count is 0: the `memcpy` is guarded by the inlinee's count, the next merge
reallocs it again, and every reader indexes it by a local or lexical number, of which there are
none; `MVM_free` of a null pointer is a no-op. With mimalloc (`mi_realloc(p, 0)`) the result is a
small block, never null. So: **not a defect with glibc or mimalloc today**; it is
implementation-defined in C17 and undefined in C23 (which made `realloc` with size 0 undefined), so
a C library that did something else with it could break it. The fix, if anyone wants one, is to skip
the `realloc` when the new count is 0. Upstream's code (`git diff origin/main` of the file is empty
**[first agent, not rerun]**). Text for the register in section 13.

`kbv.supp` keeps out exactly this: kind `Memcheck:ReallocZero`, frames `realloc` < `MVM_realloc*` <
`merge_graph*` (section 3, finding 2, for the `*`). A `realloc` of 0 bytes from anywhere else, and
any other report in `merge_graph`, still shows.

## 9. nqp's suite

`kbv-suite.sh`: prove over nqp's test directories in the nqp export, one job, each `nqp-m` under the
valgrind command line with `--trace-children=yes --trace-children-skip=/bin/*,/usr/bin/*` and a log
per process.

| run | result | time | logs |
|---|---|---|---|
| `kbv-zz` (first agent, `suite/nqp-kbv-zz/`) **[first agent, not rerun]** | Files=150, Tests=13746, PASS | 559 s | 157: 151 "0 errors", 6 header-only |
| `kbv-c4` (`suite/nqp-kbv-c4/`) **[ran]** | Files=150, Tests=13746, PASS | 548 s | 157: 151 "0 errors" (at most 209 suppressed in one), 6 header-only |
| `kbv-zz`, `MVM_SPESH_BLOCKING=1` (`suite/nqp-kbv-zz-blocking/`) **[ran]** | Files=150, Tests=13746, PASS | 624 s | 157: 151 "0 errors" (up to 286 suppressed in one), 6 header-only |

The six header-only logs in each run are processes of `t/nqp/111-spawnprocasync.t` (2) and
`t/nqp/113-run-command.t` (4): a child of `nqp-m` that starts a program under `/bin` or `/usr/bin`,
which `--trace-children-skip` leaves untraced, so its log ends after the header **[read]**.
`verdicts.list` of all three runs is the same and is the same as AddressSanitizer's nqp list
(`kb-asan-raw/suites/nqp-test.list`: 147 ok, 3 skipped: `t/hll/02-modules.t`, `03-exports.t`,
`04-import.t`) **[ran: diff]**. **No valgrind report in nqp's suite on either REPR selection, with or
without the blocking specialiser.**

## 10. Rakudo in the container

**Rakudo builds and runs in the container** **[ran]**. `KBV_RAKUDO=HEAD ./kbv-nqp.sh kbv-zz`:
nqp 0a9a097f8 again (22 s) and Rakudo 96e42c25eb (274 s), exit 0 both, no change to the scripts
(`builds/builds.tsv`, `builds/kbv-zz.rakudo.out`). It is installed in `kbv-zz` only.

| run | result |
|---|---|
| `kbv-run.sh kbv-zz raku -e 'say 1'` | "1", exit 0, 0 errors; 660,279 allocs, 76 MB in use at exit (no `--full-cleanup`) (`rakudo/say1.txt`) |
| the same with `--full-cleanup`, `MVM_SPESH_BLOCKING=1`, `--leak-check=full` | exit 0, 0 errors (3 suppressed), "All heap blocks were freed -- no leaks are possible", 783,999 allocs and frees (`rakudo/say1-full-cleanup-leak-check.txt`) |

**A part of Rakudo's `make test`** **[ran]** (`suite/rakudo-kbv-zz/`): `KBV_SUITE_PROJECT=rakudo
./kbv-suite.sh kbv-zz rakudo-kbv-zz t/04-nativecall t/02-rakudo/26-channel-closed-promise-race.t`,
specialiser as it comes, one job. Why these: `t/04-nativecall` (31 files) is where Rakudo's code goes
through CStruct, CPPStruct, CUnion and CArray into the Zig P6int and P6num, the place where valgrind
saw what AddressSanitizer could not (section 7), and it builds and calls C libraries, so it also runs
dyncall and the callbacks across threads; `26-channel-closed-promise-race.t` is the one file in which
AddressSanitizer stopped Rakudo's suite (OB56, kb-asan.md 8.1), to see what valgrind does with it.

- Files=32, Tests=528, 981 s. One file fails: `t/04-nativecall/02-simple-args.t` tests 17-18, the
  known clang and dyncall failure (OB15a), as on every prefix. `verdicts.list` is the same as the
  ordinary build's for these 32 files (`kb-asan-raw/suites/rakudo-test.list`) **[ran: diff]**.
- 94 valgrind logs: 48 end with "ERROR SUMMARY: 0 errors" (each of the 32 test files, 15
  `--target=mbc` precompilations and one `-I` run of `00-misc.t`); 46 are header-only, two per file,
  children that start a program under `/bin` or `/usr/bin` (the C compiler step of the files that
  build a library) and are not traced **[ran]**. **No valgrind report.**
- `26-channel-closed-promise-race.t` passed (10 of 10) without a report: with the threads run one at a
  time the race of OB56 does not happen. Expected; not evidence about OB56 either way.
- The whole of Rakudo's `make test` (600 files) was not run: at about 30 s a file it would take some
  five hours with one job.

**Rakudo in the container**: no change to the scripts was needed for the build; the runner is a
compiled executable (`rakudo-m`, ELF, linked in the container), so valgrind runs the VM itself.
`raku` is a link to `rakudo`.

## 11. Timings

For planning; one machine, the 1-minute load under 2.0 at each start **[ran]**. Inside one
container (the container's own start, about 0.5 s, not counted), five runs each, the spread in
brackets (`proofs/first/kbv-*.times.tsv`, `rakudo/times.tsv`):

| what | plain | under valgrind | factor |
|---|---|---|---|
| `moar --version` | 2 ms (2-6) | 310 ms (308-316) | - (valgrind's own start) |
| `nqp-m -e 'say(1)'` | 24-26 ms | 1.51-1.63 s | about 63 |
| `clean/small.nqp` | 42-46 ms | 2.06-2.41 s | about 47 |
| the same, `MVM_SPESH_BLOCKING=1` | - | 2.66-2.69 s | |
| `raku -e 'say 1'` | 127-134 ms | 4.68-4.71 s | about 37 |
| `raku -e 'say (1..20000).map(* ** 2).sum'` | 156-166 ms | 6.28-7.26 s (blocking: 6.19-6.24 s) | about 40 |

Through `kbv-run.sh` (with the container's start) a small proof run takes 2.4-3.7 s
(`proofs/*/summary.tsv`) and `raku -e 'say 1'` 5.1 s. One reproduction case of `KB2-repossession`
under valgrind (the shim's own timing, compilation plain and not counted): 2.9 s on average with the
blocking specialiser (72 cases, 2.4-3.3 s), 2.5 s without (56 cases); a prefix's 144 cases with their
compilations about 6 minutes, the 72 with the specialiser on about 4. nqp's suite, one job: 548-624 s
(plain: 15-17 s with the default jobs, kb-asan.md section 7). Builds: MoarVM 66-77 s **[first agent]**,
nqp 22-23 s, Rakudo 274 s.

## 12. The first agent's results: what was rerun

| result | status |
|---|---|
| the image and the build of both prefixes; nqp in both | used, not rebuilt (only nqp in `kbv-zz` again, with Rakudo) |
| `-Dstrip=false` gives file and line for C and Zig | rerun: every report of sections 6 and 7 |
| no instruction valgrind could not decode | rerun on the new outputs (section 5) |
| the small program clean; the leak check | rerun (section 6) |
| OB23 shows only with `MVM_SPESH_BLOCKING=1`, in zig's `memset` under `Storage.setSize` on `kbv-zz` | rerun, the same (section 6); and it shows on `kbv-c4` under C's `zero_slots`, which is zig's `memset` too |
| OB23's whole run ends in valgrind's heap assertion | rerun; it is exit 1 (section 3, finding 1) |
| the noise on 71 of 72 rows | counted again from the recorded summary; the unsuppressed set was not rerun |
| `--partial-loads-ok=no` and the two rows | rerun with the option: the same; the set without it read only |
| the table, 96/184/8/0 | 128 of 288 cells rerun, all the same (section 7); 160 not rerun |
| `kb2/blocking/` "as without it" | rerun: true against the set without `--partial-loads-ok=no`, 2 rows differ from the table (section 7) |
| nqp's suite on `kbv-zz`, PASS, no report | not rerun; the blocking run and `kbv-c4` agree with it |
| `kbv-proofs.sh` never run | run, worked the first time |
| `run.sh` under `dash` writes no case file | not looked into |

## 13. Findings

**No valgrind report in this record falls outside a known open entry** **[ran]**. Every report seen is:

- OB23 (sections 6, 12): the JIT's `bindpos_i` on a type object, on both REPR selections; the Zig
  `VMArray`'s `memset` and C's `zero_slots`, both through zig's `memset`.
- the `KB2-repossession` rows (section 7): the repossession entries the reproduction was written
  for (kb-asan.md 6.1 ties its rows to them), among them the four rows whose access is in the Zig P6int.
- `realloc() with size 0` in `merge_graph`: harmless with glibc and mimalloc (section 8); not in the
  register yet: the candidate entry of section 14.

Not reported by valgrind and reported elsewhere: OB22 (neither instrument; its panic), OB52's row
(neither), OB56 (AddressSanitizer only; valgrind serialises the threads).

On the scripts: section 3 (the exit status 1 after valgrind's own assertion; the suppression's
LTO-renamable names, corrected; the `kbv-kb2.sh` log's swallowed status, corrected; the proofs'
error column, corrected; a Rakudo mode for the suite).

## 14. For the register

**A note for OB15c** (the register is being edited by another agent; this is the text, not an edit):

> OB15c, 2026-12-08: the Zig side has an instrument. Valgrind 3.22 runs the port in a container
> (Ubuntu 24.04 with glibc's debug symbols; the host's valgrind cannot start without them):
> `traces/llm/bench/kb-valgrind.md`, scripts `kb-valgrind-raw/`. The build is the default one with
> `-Dmimalloc=false -Dstrip=false` (REPRs in Zig: `kbv-zz`; in C: `kbv-c4`); stacks name file and
> line in C and Zig, the JIT's frames show as `???`. It sees what AddressSanitizer does not: the
> Zig code's own loads and stores (the four `KB2-repossession` rows whose bad access is in the Zig
> P6int, both settings: 8 cells that `kba-zz` misses) and OB23's wild `memset` inside the Zig
> `VMArray`, named at its first word (needs `MVM_SPESH_BLOCKING=1`). On the 288 runs of
> `KB2-repossession` it reports everything AddressSanitizer reports. nqp's suite passes under it on
> both REPR selections, with and without the blocking specialiser, without a report; Rakudo builds
> and starts under it, and `t/04-nativecall` plus `26-channel-closed-promise-race.t` pass with the verdicts of the ordinary build (OB15a only) and no report.
> Still open for both instruments: memory inside MoarVM's own blocks (the nursery and
> generation 2's pages are one block each to them; `src/memdebug.h`'s mempool macros are empty and
> unused), so OB52's row stays silent. Valgrind runs one thread at a time and costs 40-70 times the
> time: not the instrument for races (OB56) or for the whole spectest.

**A candidate entry** (number to be given by the register's owner):

> `merge_graph` (`src/spesh/inline.c` 996, 1007) grows the inliner's `local_types` and
> `lexical_types` with `MVM_realloc(types, (inliner count + inlinee count) * sizeof(MVMuint16))`,
> which is a `realloc` of 0 bytes when neither frame has locals (lexicals); valgrind reports it on
> nearly every program that inlines (71 of 72 specialiser-on rows of `KB2-repossession`). Evidence:
> reproduced (valgrind, `kb-valgrind.md` section 8). Effect: none with glibc (the pointer alternates
> between a 0-byte block and NULL; `MVM_realloc` accepts NULL for size 0; no read while the count is
> 0) or mimalloc; implementation-defined in C17, undefined in C23. Reach: any program the
> specialiser inlines in. Port: the same C. Fix: skip the `realloc` when the new count is 0. Kept out
> of valgrind's reports by `kbv.supp`.

No other new entry.

## 15. For docs/zig-build.md

`kb-valgrind-raw/zig-build-valgrind-section.patch`, against `docs/zig-build.md` as committed at
MoarVM `d38ddd6d8` (HEAD of `zig-known-bugs` when it was made; it changed the AddressSanitizer part,
not the valgrind subsection): it replaces the subsection "### valgrind" of "## Memory checkers" (the recipe
"written down and not run") with the container recipe, the options, what valgrind watches, the
timings in one line, and where the record is; it also adds to the `-Dstrip=` row of the options
table that `false` keeps the debug info (file and line), which valgrind uses. **Not applied** to the
tree (`patch --dry-run` against the committed file: applies without offset) **[ran]**.
`zig-build-valgrind-section.draft.md` was the first agent's draft; its four unchecked statements are
checked now (the factor is 40-70, not "fifty"; the option was silent on programs without a defect;
no undecodable instruction; four rows more).

## 16. Not run

- The 160 cells of the table not rerun (section 7); the unsuppressed noise set (not rerun, and its
  half without the specialiser never finished).
- The rest of Rakudo's `make test` under valgrind, and any of it on `kbv-c4` (Rakudo is installed in
  `kbv-zz` only). The spectest.
- `kbv-c4`'s nqp suite with `MVM_SPESH_BLOCKING=1`; nqp's suite with `MVM_JIT_DISABLE=1`.
- `--track-origins=yes` on anything (it would say where an uninitialised value came from; no such
  report came up outside the CUnion row without `--partial-loads-ok=no`).
- Any build other than the default optimisation: `-Doptimize=debug` or without LTO.
- `run.sh` under `dash`; a host-built runner in the container; the old image `prt-ubuntu2404` for a
  build.
- The full-cleanup stress runs (OB13) under valgrind.

## 17. Unsure

- Why the six header-only logs end where they do is read, not shown (the children were not traced
  on purpose); a child that is `nqp-m` itself would have a full log, and none of the six names one.
- Whether `--smc-check=all-non-file` is needed is read from valgrind's manual and the JIT's use of
  anonymous memory; a run without it was not made.
- The exit status 1 after valgrind's own assertion was seen with valgrind 3.22 on two prefixes; other
  versions may differ.
- The factor of 40-70 is for short programs on this machine; a long-running program's factor was not
  measured beyond the 20000-element Raku program.

## 18. On disk

`<MoarVM>/.superpowers/kbv/` (untracked): prefixes `kbv-zz` (default REPRs, nqp, Rakudo) and
`kbv-c4` (`-Dzig-reprs=false`, nqp), both MoarVM `14ad9984a`; their exports under `src/`; zig caches;
`builds/`; `repro/4ada7da/` (the reproduction export); `work/` with every output of both agents
(`proofs/first`, `proofs/second`, `kb2/recheck-*`, `suite/nqp-kbv-c4`, `suite/nqp-kbv-zz-blocking`,
`suite/rakudo-kbv-zz`, `rakudo/`; the suite logs `vg/` are only there). Image `localhost/kbv-ubuntu2404`.
