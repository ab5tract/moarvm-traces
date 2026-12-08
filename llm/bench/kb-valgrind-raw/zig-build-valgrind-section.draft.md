<!-- DRAFT, not a patch yet. Text for docs/zig-build.md, to replace the subsection "### valgrind"
of "Memory checkers" (lines 1447-1465 at 14ad9984a). Written before the scope change of
2026-12-08; the agent that finishes the runs turns it into a patch after checking the statements
below that no run stands behind yet:
  - "some fifty times slower": measured so far 25 ms against 1.8 s for one start of nqp-m (about
    70 times) and 49 ms against 2.2 s for clean/small.nqp; no measured series.
  - "No report came from it [--partial-loads-ok=no] on programs without a defect": true of
    clean/small.nqp on both prefixes, of the 184 silent runs of kb2/partial-loads-no and of
    nqp's suite on kbv-zz (150 files, no report; suite/nqp-kbv-zz/).
  - "without an instruction it cannot decode": no "unhandled instruction" in the outputs of
    kb2/ and in the suite's logs; Rakudo was not run.
  - "four rows more on the default build": kb2/compare.tsv (8 of 288 runs, 4 rows, both settings).
The row for -Dstrip in the options table of docs/zig-build.md should also say that
-Dstrip=false keeps the debug info of the C objects (311 compile units by clang, DWARF 4, in
kbv-zz/lib/libmoar.so), not only the symbols. -->

### valgrind

Valgrind watches the whole process, the Zig code included, so it is the instrument for the Zig
side: where AddressSanitizer sees only a segmentation fault in Zig code, or nothing, valgrind names
the access. It needs a build whose `malloc` is the C library's, with symbols and debug info:

    zig build install --prefix /abs/path/to/prefix -Dmimalloc=false -Dstrip=false
    valgrind --error-exitcode=99 --num-callers=40 --smc-check=all-non-file --partial-loads-ok=no \
        --suppressions=traces/llm/bench/kb-valgrind-raw/kbv.supp \
        /abs/path/to/prefix/bin/nqp-m program.nqp

**The build.** `-Dmimalloc=false`: valgrind replaces the C library's `malloc`; mimalloc's heap
would be a few large blocks to it. `-Dstrip=false`: symbols and debug info (DWARF 4) stay in the C
objects and in the Zig object, so a report names function, file and line for both, inlined frames
included. Nothing else is needed: the default optimisation (`-O3`, `-Dcpu=x86_64_v3`, LTO, the JIT)
runs under valgrind 3.22 without an instruction it cannot decode, and frame pointers are not needed
(valgrind unwinds with the call frame information; a frame of JIT code shows as one `???` line and
the stack goes on below it).

**The options.**

| Option | Why |
|---|---|
| `--error-exitcode=99` | an exit status no nqp or Rakudo program gives by itself; a process that dies of a signal still ends with the signal's status (139), after valgrind's report of the fault |
| `--num-callers=40` | a stack from the interpreter down through the collector is deeper than the default 12 |
| `--smc-check=all-non-file` | the JIT writes machine code into anonymous memory |
| `--partial-loads-ok=no` | by default valgrind lets an aligned load pass when only its first bytes are inside a block (8 bytes read from a block of 4) and marks the rest undefined; AddressSanitizer reports such a load, and with this option valgrind does too. No report came from it on programs without a defect |
| `--suppressions=.../kbv.supp` | one entry: `realloc` of 0 bytes in the specialiser's `merge_graph` (`src/spesh/inline.c`), reported on nearly every program in which a frame is inlined; the file says why it is harmless with glibc |
| `--exit-on-first-error=yes` | for a wild write (a `memset` of a huge range): without it valgrind reports every word until its own heap bookkeeping breaks |
| `--leak-check=full` with the runner's `--full-cleanup` | a leak check: `moar` ends without freeing its heap unless `--full-cleanup` is given |

**The specialiser.** Under valgrind the threads run one at a time and the program is some fifty
times slower, so the specialiser's thread comes late: a short program can end before its hot code
is specialised or compiled by the JIT, and a defect that needs the JIT does not show. With
`MVM_SPESH_BLOCKING=1` the program waits for the specialiser and the run is the same every time.
`MVM_JIT_DISABLE=1` and `MVM_SPESH_DISABLE=1` take the JIT and the specialiser out when a report is
to be narrowed down.

**What it watches, and what it does not.**

- Watched: every load and store of the process, in C, in Zig (the collector, the hash engine, the
  Zig REPRs, zig's own `memcpy` and `memset`), in the JIT's machine code and in the C library,
  against the blocks of `malloc`, `calloc`, `realloc` and `free`; the use of a value that was
  never written (in a branch, as an address, in a system call); a `realloc` of 0 bytes; and,
  with the two options above, blocks that are never freed.
- Not watched: memory MoarVM hands out from blocks of its own, as with AddressSanitizer. The
  nursery is one block and generation 2 is pages: an overrun from one object into the next, or a
  read of a dead object, stays inside a live block (`src/memdebug.h` has valgrind's pool macros
  defined empty, and nothing uses them). The same holds for the call stack's regions and the
  specialiser's region allocator.
- Not watched: an access that is inside a valid block under a wrong layout; the bounds of
  arrays on the C stack and of globals (memcheck has no red zones there); races between threads
  (memcheck is not a race detector, and it changes the timing); overlapping source and
  destination of a `memcpy` inside libmoar (its `memcpy` is zig's own, a local symbol, not the C
  library's that valgrind replaces with a checking one).

**Where it runs.** On the machine the port is developed on valgrind 3.25.1 stops before any
program starts: the dynamic linker of the installed glibc is stripped and the configured debuginfod
server does not have its debug symbols (`A must-be-redirected function whose name matches the
pattern: memcmp in an object with soname matching: ld-linux-x86-64.so.2 was not found`). The runs
are therefore made in a container whose distribution ships the symbols (Ubuntu 24.04: glibc 2.39
with `libc6-dbg`, valgrind 3.22), with the host's zig (one static executable and its library
directory) mounted read-only. The scripts are in `traces/llm/bench/kb-valgrind-raw/`:

    kbv-build.sh kbv-zz <commit>                       # export the commit, build the prefix in the container
    kbv-build.sh kbv-c4 <commit> -Dzig-reprs=false     # the same with the four REPRs in C
    kbv-nqp.sh kbv-zz                                  # nqp built in the container against the prefix
    KBV_ENV="MVM_SPESH_BLOCKING=1" kbv-run.sh kbv-zz nqp-m /path/of/program.nqp
                                                       # the program under valgrind (the command line above)

`kbv-build.sh` builds from `git archive` of the commit (and of the submodules under `3rdparty/`
at the commits it records), never from the working tree, and the container has no network: the
`translate_c` package is copied from the checkout's `zig-pkg/`. A runner built on the host does
not start in the container (it is linked against the host's newer glibc), which is why nqp is
built there too. The record of the first runs is `traces/llm/bench/kb-valgrind.md`: every report
AddressSanitizer gives for the reproductions of the repossession defects valgrind gives too, and
four rows more on the default build, where the access is in a Zig REPR.

