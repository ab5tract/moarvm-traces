# Task 7, the last two items: OB27 and OB15b

Campaign "the other known bugs" (spec `llm/specs/2026-12-07-known-bugs-design.md`, Task 7; owner's ruling
"2. all are in"). Branch `zig-known-bugs`, start `c72a59a64`. Zig 0.17.1 (`/usr/bin/zig`), gcc and perl of
the host. Outputs in `kb-task7-raw/` (home replaced by `<home>`); prefixes and exports under
`<MoarVM>/.superpowers/pb/kb7-*`.

| Item | Commit | Test that failed before | After |
|---|---|---|---|
| OB27 | `d47a6874e` The libmoar-linked test binaries are compiled by LLVM in every mode (OB27) | the two gc-test tests, Debug, in all three selections [ran] | pass in all three selections, Debug and default [ran] |
| OB15b | `14690dead` Makefile.in: hash_internal_strategies.h is a header of every object (OB15b) | a touch of the header rebuilt nothing under `make` [ran] | 182 objects rebuilt [ran] |

The Perl build path itself builds, installs and passes nqp's `make test` in three configurations, before and
after `14690dead` [ran].

## OB27. Debug: the two thread tests segfault on the C thread-local

### Cause

With `-Doptimize=debug` Zig 0.17.1 compiles the libmoar-linked test roots (`addShimTests` in
`build/zig/zigimpl.zig`: shim-test, hash-str-test, gc-test, repr-test) with its **self-hosted x86_64
backend** (the Debug default on x86_64 Linux; the other modes use LLVM). That backend writes an `extern
threadlocal` variable that a shared library defines as if the executable defined it: a local-exec sequence
and no dynamic relocation. In the Debug gc-test binary [ran, `objdump` and `readelf` of the binary of the
first failing run]:

```
<moar_c.MVM_set_running_threads_context>:
  xor    %eax,%eax
  mov    %fs:(%rax),%rax
  sub    $0x40038,%rax           ; the size of the test binary's own TLS segment
  lea    -0x12d81c8(%rax),%rax   ; symbol value 0 minus the segment's start
  mov    %rdx,(%rax)             ; the faulting write
```

`MVM_running_threads_context` is `UND TLS` in the binary and no relocation names it (`readelf -r`: only
`GLOB_DAT` and `JUMP_SLOT` rows). The address is the thread pointer minus a constant, not the variable's
slot in libmoar.so's TLS block. On a `std.Thread` it is unmapped and the write faults; the two tests are the
only Zig code that writes the variable (`allocation_test.zig:182`, `orchestrate_test.zig:192`, through the
translated static inline `MVM_set_running_threads_context` of `src/core/threadcontext.h`). The C side is
right: `extern MVM_THREAD_LOCAL` (`_Thread_local`) in the header, the definition in `src/moar.c:117`, and
libmoar's C (clang) addresses it correctly.

The same is shown without MoarVM [ran, `kb-task7-raw/ob27-repro/`, `run.sh` and `run.txt`]: a C shared
library with a `_Thread_local` pointer, a Zig executable that writes it through `extern threadlocal var` and
reads it back through the library. `-O Debug` default and `-fno-llvm -fno-lld`: segmentation fault at the
first write (on the main thread already). `-fllvm -fno-lld` and `-fllvm -flld`: exit 0, and the binary has
an `R_X86_64_TPOFF64` relocation against the variable (initial-exec). So it is the self-hosted code
generator, not the linker; with LLVM code Zig's own linker is right. In gc-test no Zig code writes the
variable on the main thread (libmoar's C does); the repro shows the Zig write is wrong there too.

### Fix

`addShimTests` passes `.use_llvm = true` to `b.addTest`, with a comment; `docs/zig-build.md` says so under
the unit-test paragraph. Non-Debug modes used LLVM already: the default-mode test results were reported
cached right after the change in the checkout's cache (`unit-default-after` was then rerun with a fresh
`--cache-dir` so every test ran). After the fix the Debug gc-test binary has
`R_X86_64_TPOFF64 MVM_running_threads_context` [ran, `unit-debug-after/gc-test-relocations.txt`].

Not changed: hash-bench and uni-bench (they do not touch the variable), the Zig object inside libmoar (no
Zig code there reads or writes the thread-local: `grep running_threads_context src/zig` finds only the two
tests). If Zig code inside libmoar ever touches it in a Debug build, the same hazard applies there; whether
the self-hosted backend's general-dynamic access from a shared object is right was not tested.

### Runs [ran]

`kb-task7-raw/unit.sh <dir> [options]`: `zig build unit-test --summary all` in the selections default,
`-Dzig-reprs=VMArray`, `-Dzig-reprs=false`, each under MemoryMax=10G.

| Run | Tree | default | VMArray | false |
|---|---|---|---|---|
| `unit-debug-before` (`-Doptimize=debug`) | `c72a59a64` | exit 1, gc-test 60 pass 5 skip **2 crash** | exit 1, same | exit 1, same |
| `unit-default-before` | `c72a59a64` | exit 0, gc-test 62 pass 5 skip | exit 0, same | exit 0, same |
| `unit-debug-after` (`-Doptimize=debug`, fresh cache) | `c72a59a64` + the change | exit 0, gc-test 62 pass 5 skip | exit 0, same | exit 0, same |
| `unit-default-after` (fresh cache) | `c72a59a64` + the change | exit 0, gc-test 62 pass 5 skip | exit 0, same | exit 0, same |

The other roots in every run: repr-test 181 pass, shim-test 13 pass, hash-str-test 103 pass 7 skip (in
`unit-debug-before`'s default row these three were reported cached from a first development run,
`dev/ob27-before-debug.log`, which ran them). The crashing tests in every `before` Debug log are
"allocation observes INTERRUPT set by another thread" and "a blocked thread's collection is stolen by the
coordinator". The tree of the after runs is the committed `d47a6874e` content (`commit.txt` shows the
uncommitted diff). Also at `14690dead`: `zig build test -Doptimize=debug -Dzig-reprs=false` exit 0, 107/107
steps, the installed moar runs nqp's stage0 (`test-debug/test-debug-none.log`).

### Register notes

- OB27: fixed by `d47a6874e`; the cause is Zig 0.17.1's self-hosted x86_64 backend (Debug default), which
  addresses an extern thread-local of a shared library with a local-exec sequence and no relocation. Not
  the C, not the TLS model of libmoar. A Zig upstream report is a candidate (a repro of 20 lines is in
  `kb-task7-raw/ob27-repro/`); not filed.

## OB15b. The Perl build path

### What the port changed in it

`git log origin/main..HEAD -- build/ Configure.pl` (74 commits, most of them zig-build only). For the Perl
path: `build/Makefile.in`'s object lists became `@objects_*@` placeholders filled by Configure.pl from
`build/sources.list`, the list both builds share; Configure.pl reads the `[zig]`, `[zig-gc]` and
`[zig-reprs]` sections (validated and dropped without `--zig`; with `--zig=PATH` the C files they replace
leave the lists and `zig build zig-objects` makes one `moar_zig.o`); `--cc=zig`, `--zig-lto`, `--march`.
The campaigns added no C file outside `src/zig`; the one header is
`src/core/hash_internal_strategies.h` (included by `src/moar.h`). This campaign added no file outside
`src/zig` (`git diff --diff-filter=A 8ca3f7528..HEAD`: only Zig test files, which the Perl path's
`ZIG_SOURCES` picks up by `find`).

### Runs [ran]

`kb-task7-raw/perl-build.sh NAME COMMIT [options]`: `git archive COMMIT` plus each `3rdparty/` submodule at
the commit it records, into `.superpowers/pb/kb7-perl/src/NAME/MoarVM` (no `.git`, so `VERSION` is given
`git describe`), the checkout's `zig-pkg/` copied in, then under MemoryMax=10G `perl Configure.pl
--prefix=.superpowers/pb/kb7-perl/NAME <options> && make -j12 && make install`. `nqp-build.sh NAME`: `git
archive` of the nqp checkout's HEAD (`aedc16465`, plus `3rdparty/nqp-configure`) into
`src/NAME/nqp`, `perl Configure.pl --backends=moar --with-moar=<prefix>/bin/moar --prefix=<prefix>`,
`make -j12 && make install && make test`. The load bound was 12 (other jobs, not mine, held it at 3 to 5).

| Name | Commit | Configure.pl options | Build | moar --version | nqp `make test` |
|---|---|---|---|---|---|
| `upstream-c` | `fcbdd7ab7` (merge base, upstream) | (none) | exit 0, 13 s | 2026.11-25-gfcbdd7ab7 | not run |
| `c` | `d47a6874e` | (none): all C | exit 0, 12 s | 2026.11-632-gd47a6874e | PASS, 150 files, 13746 tests |
| `zig-gcc` | `d47a6874e` | `--zig=/usr/bin/zig` (gcc, `-Dlto=false`) | exit 0, 20 s | same | PASS, 150 / 13746 |
| `zig-zigcc` | `d47a6874e` | `--zig=/usr/bin/zig --cc=zig` (LTO on, `-Dcpu=x86_64_v3`) | exit 0, 82 s | same | PASS, 150 / 13746 |
| `c-fixed` | `14690dead` | (none) | exit 0, 12 s | 2026.11-633-g14690dead | PASS, 150 / 13746 |

With `--zig` the replaced C files are not compiled (in both `--zig` exports no `src/gc/*.o` and no
`VMArray.o`, `P6int.o`, `P6str.o`; the plain `c` export has 10 `src/gc/*.o` and all three) and `zig-out/lib/moar_zig.o` is linked: the Perl path builds the full port (the collector and all
four Zig REPRs; it has no `-Dzig-gc=false` or `-Dzig-reprs=false` control, as Configure.pl's comment says).

Zig builds at `14690dead` (`pb-base-raw/build.sh`, `zig-builds.tsv`): `kb7-d4` (`-Doptimize=debug
-Dzig-reprs=false`) exit 0, `kb7-zz` (default) exit 0. Neither commit changes what those builds compile for
libmoar or moar, so nqp's `make test` was not run on `kb7-zz`; the Perl-built prefixes ran it.

### What was wrong: the header list

`build/Makefile.in`'s `HEADERS`, the prerequisites of every object, did not name the port's
`src/core/hash_internal_strategies.h`. In a built export (`perl/header-dependency.txt`): touching it gave 0
compile lines in `make -n`, touching `src/core/threads.h` 161 (the `--zig` export, where the replaced C files
are not objects). After `14690dead`, in a fresh plain export: 0 untouched, 182 after touching the header.
The zig build tracks it through the compiler's dependency files and was not affected.

Upstream's list misses headers too (`core/nativecall_libffi.h`, `core/nativecall_dyncall.h`,
`spesh/dead_bb_elimination.h`, `strings/shiftjis.h`, `strings/unicode_ops.h`: names `src/moar.h` includes
and `HEADERS` lacks); those are upstream's and were left.

### Compiler warnings, port against upstream (gcc, plain Configure.pl)

`perl/builds/*.warnings` (unique file and message, line numbers dropped). Upstream's merge base: 8. The port
at `d47a6874e` and `14690dead`: 17, the 8 of upstream plus 9 new:

- `src/6model/serialization.c`, `-Wsign-compare`, twice: `(MVMuint32)(i + 1) < reader->root.num_stables`
  (an `MVMint32`), from `6c60d4c6e` (Task 2's row end, lines 2265 and 2897). Harmless as written (`i` is below
  `num_stables`, which is not negative), but new.
- `src/core/nativecall.c`, `-Wmaybe-uninitialized`, 8 fields of `NativeStructParts`, from `d3d614cb2`
  (OB84, OB86, OB87): `MVM_nativecall_inlined_get` (1442), `MVM_nativecall_inlined_bind` (1526) and the
  bind's struct branch (1587) ignore the return of `native_struct_parts`, which leaves `parts` unwritten
  when the REPR is not one of the three or `REPR_data` is NULL. The callers are the three REPRs' own
  get and bind of an inlined slot, and the bind checks the value's STable against the member type first,
  so a 0 return looks unreachable; not proven, not changed.

`zig-zigcc` (clang) gives 3, all also in its sources upstream or the bundled libraries (libuv, a vectorizer
note in `src/strings/ops.c`); not compared with an upstream `--cc=zig` build.

### Register notes

- OB15b: exercised. The Perl path builds, installs and passes nqp's `make test` in the three configurations
  (plain, `--zig`, `--zig --cc=zig`) at `d47a6874e` and plain at `14690dead`. One port defect, fixed by
  `14690dead`: the header the port added was missing from `HEADERS` (a dependency, not a build failure).
- New observations for the owner: the 9 new gcc warnings above; the ignored `native_struct_parts` return.

## Unsure points

- Whether Zig code inside libmoar (a shared object, Debug) would address the thread-local correctly: not
  tested, no such code exists.
- The Debug unit-test totals in a Build Summary depend on what the cache had (`412/426` in the first
  development run, `357/371` and `359/371` later): the per-root counts in the table are what compares.
- Core dumps: before `ulimit -c 0` was added to the scripts, systemd-coredump stored 8 cores (6 of the
  Debug gc-test runs, 2 of the first repro run; `coredumpctl list`, 2026-12-09 19:32 to 19:38). The
  later repro run shows `none` stored. Removing the stored ones needs root.
- Rakudo was not built against a Perl-built prefix; nqp's `t/moar` is part of the `make test` above.
