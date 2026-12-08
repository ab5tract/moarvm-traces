# The other known bugs: valgrind for the Zig port, in a container (the scripts)

```
Date:      2026-12-08
Branch:    zig-known-bugs (MoarVM), commit 14ad9984a; no MoarVM commit was made for this
Scope:     the image and the scripts, shown to work once. The proof runs, the table against
           AddressSanitizer, the noise study, the timings, the suite and the rest of this record
           are another agent's (scope change of 2026-12-08). Section 5 lists what had already been
           run when the scope changed, so that it is checked or redone and not taken on trust.
Raw files: kb-valgrind-raw/
Work:      <MoarVM>/.superpowers/kbv/ (untracked; exports, zig caches, prefixes, outputs)
Machine:   host zig 0.17.1 (/usr/bin/zig, static; /usr/lib/zig); podman; image Ubuntu 24.04.5,
           glibc 2.39-0ubuntu8.12 with libc6-dbg, valgrind 3.22.0
```

Marks: **[ran]** was run, with the file that holds the output; **[read]** is from reading. The home
directory is written `<home>` in the raw output files.

## 1. The recipe

    cd traces/llm/bench/kb-valgrind-raw
    podman build -t kbv-ubuntu2404 -f Containerfile.kbv-ubuntu2404 "$(mktemp -d)"   # once; the image exists
    ./kbv-build.sh kbv-zz 14ad9984a                      # export the commit, build the prefix in the container
    ./kbv-build.sh kbv-c4 14ad9984a -Dzig-reprs=false    # the same with the four REPRs in C
    ./kbv-nqp.sh kbv-zz                                  # nqp built in the container, installed in the prefix
    KBV_ENV="MVM_SPESH_BLOCKING=1" KBV_MOUNTS=/dir/of/programs ./kbv-run.sh kbv-zz nqp-m /dir/of/programs/p.nqp

`kbv-run.sh`'s exit status is the program's; 99 when valgrind reported an error; the signal's (139)
when the program died of one, after valgrind's report of the fault. Each script's header comment is
its manual.

## 2. The image

`localhost/kbv-ubuntu2404` (`Containerfile.kbv-ubuntu2404`, build log `image-build.out`; 542 MB)
**[ran]**. Ubuntu 24.04 with `valgrind` 3.22.0, `libc6-dbg` (the symbols valgrind needs for its
redirections, which the host's glibc 2.44 does not have), `build-essential` (the C library's headers
and start files for zig, `make`, `patch`), `libzstd-dev` (the port links the system libzstd),
`perl`, `git`, `pkg-config`, `python3`. Only Ubuntu's archive was contacted, by the image build.

The earlier image `localhost/prt-ubuntu2404` still runs (`valgrind -q true` exit 0, zig 0.17.1 with
the two mounts) **[ran]**. It has no `python3`, which `ob-repro/KB2-repossession/throw/damage-row.py`
needs; that is the one reason for a new image. The new one leaves out clang, `libffi-dev` and
`ca-certificates`, which the port's build does not use. A build of the port in the old image was
not tried.

Zig is not in the image: the host's `/usr/bin/zig` and `/usr/lib/zig` are mounted read-only, and
`zig version` in the container prints 0.17.1, target `gnu.2.39` **[ran]**.

## 3. The scripts

| file | what it does |
|---|---|
| `kbv-settings.sh` | sourced by the others: `KBV_ROOT` (default `<MoarVM>/.superpowers/kbv`, mounted in the container at the same path), `KBV_IMAGE`, `KBV_MEMORY` (8g), the zig paths; `wait_for_load` (1-minute load under 2.0); `in_container` (`podman run --rm --network=none --memory=...`, with `ZIG_GLOBAL_CACHE_DIR` and `ZIG_LOCAL_CACHE_DIR` under `KBV_ROOT`) |
| `kbv-build.sh PREFIX COMMIT [zig build options]` | `git archive COMMIT` and each submodule under `3rdparty/` at the commit it records, into `KBV_ROOT/src/PREFIX/MoarVM`; `VERSION` set to `git describe` of the commit (the export has no `.git`); the checkout's `zig-pkg/` copied in (no fetch: the container has no network); optional `KBV_PATCHES`; then `zig build install --prefix KBV_ROOT/PREFIX --cache-dir KBV_ROOT/zig-cache -Dmimalloc=false -Dstrip=false <options>` in the container. Log `KBV_ROOT/builds/PREFIX.out`, a row in `builds.tsv`. The checkout's working tree is never read and nothing is built in it |
| `kbv-nqp.sh PREFIX [NQP_COMMIT]` | `git archive` of the nqp checkout's commit (default HEAD) and its `nqp-configure` submodule into `KBV_ROOT/src/PREFIX/nqp`; `Configure.pl --backends=moar --with-moar=... --prefix=...`, `make`, `make install` in the container. With `KBV_RAKUDO=<commit>` Rakudo after it, the same way (**not run**) |
| `kbv-run.sh PREFIX COMMAND...` | COMMAND under valgrind in the container, the prefix's `bin` first in `PATH`. Settings: `KBV_ENV` (assignments for the program), `KBV_VALGRIND_EXTRA`, `KBV_VALGRIND` (the whole command line), `KBV_PLAIN=1` (no valgrind; the command line is in `KBV_VALGRIND_COMMAND` for a driver), `KBV_WORK_DIR`, `KBV_MOUNTS` (read-only, same path), `KBV_TIMEOUT` |
| `kbv.supp` | one suppression, explained in the file (section 5) |
| `kbv-kb2.sh OUT PREFIX...`, `kb2-shims/` | `ob-repro/KB2-repossession/run.sh` of a traces commit, unchanged, in the container: each case under valgrind, each compilation plain |
| `kbv-suite.sh PREFIX OUT [tests]` | nqp's test files under valgrind, one job, a log per process |
| `kbv-proofs.sh OUT PREFIX...` | the clean program, OB23, OB22 and timings in one go. **Written and syntax-checked (`bash -n`), never run** |
| `kbv-summarise.py`, `kbv-compare.py` | one row per case of `run.sh`'s report files; the table beside AddressSanitizer's |

The valgrind command line of `kbv-run.sh`:

    valgrind --error-exitcode=99 --num-callers=40 --smc-check=all-non-file --partial-loads-ok=no \
        --suppressions=kbv.supp $KBV_VALGRIND_EXTRA COMMAND ...

## 4. Shown to work

- **The build** **[ran]** (`builds/builds.tsv`, `builds/kbv-zz.out`): `./kbv-build.sh kbv-zz 14ad9984a`,
  exit 0, 77 s, no network; `moar --version` in the container: "This is MoarVM version
  2026.11-515-g14ad9984a built with JIT support". The first attempt failed: `zig build` of 0.17 has no
  `--global-cache-dir` option (`error: unrecognized argument`); the cache is now set by
  `ZIG_GLOBAL_CACHE_DIR`.
- **What `-Dstrip=false` gives** **[ran]**: `kbv-zz/lib/libmoar.so` (32 MB) has 311 compile units by
  clang 22.1.8 and 2 by zig 0.17.1, all DWARF 4; valgrind's stacks name file and line for C and for
  Zig, inlined frames included. kb-asan.md section 10 says such a build has no line numbers; that was
  read, not run, and is not so.
- **nqp** **[ran]** (`builds/kbv-zz.nqp.out`): `./kbv-nqp.sh kbv-zz`, nqp 0a9a097f8, exit 0, 23 s.
  nqp is built in the container, against the container's prefix, from an export of the nqp checkout's
  commit. Why not the host's bytecode under `moar`: a prefix with its own `nqp-m` is whole (the
  runner, the `nqp::backendconfig` paths, a tree to run nqp's tests in), it costs 23 s, and no
  host installation has to be named and kept in step with the commit. A host-built runner in the
  container was not tried.
- **A small nqp program under valgrind** **[ran]** (`clean/small.nqp`; `first-runs/vg-small.txt`,
  `first-runs/vg-say1.txt`): right output, `ERROR SUMMARY: 0 errors from 0 contexts`, exit 0. Plain
  0.05 s, under valgrind 2.2 s (`time` inside the container, once each); `nqp-m -e 'say(1)'` 0.025 s
  against 1.8 s. The default optimisation (`-O3`, `x86_64_v3`, LTO, the JIT) ran: no instruction
  valgrind could not decode was met: `grep -l "unhandled instruction"` over the outputs of
  `kb2/` and the suite's logs finds no file.

## 5. Already run when the scope changed

Everything here was run once, by the agent that wrote the scripts, with the scripts as they were at
the time (`kbv-run.sh` got `--partial-loads-ok=no` as a default after the first two sets of
`kb2/`). The outputs are in `kb-valgrind-raw/`; nothing below was repeated or reviewed.

1. **A second prefix** `kbv-c4` (`-Dzig-reprs=false`, 66 s) with nqp (23 s) (`builds/`).
2. **Noise: `realloc() with size 0`** in the specialiser's `merge_graph` (`src/spesh/inline.c` 996,
   1007: `MVM_realloc(types, 0)` when neither frame has lexicals or locals), on the specialiser's
   thread, in nearly every program that inlines: 71 of the 72 reproduction rows with the specialiser
   on (`kb2/unsuppressed-partial/`). Upstream's C (`git diff origin/main` of the file is empty).
   `kbv.supp` suppresses exactly that (`Memcheck:ReallocZero` under `realloc`, `MVM_realloc`,
   `merge_graph`); valgrind matches inlined frames by name. With it `clean/small.nqp` under
   `MVM_SPESH_BLOCKING=1` has 0 errors, 6 suppressed (`first-runs/small-partial-loads-no-*.txt`). No
   other noise was seen. **Candidate for the register** (not entered; the register is being edited by
   another agent): a `realloc` of 0 bytes is implementation-defined; with glibc the pointer goes back
   and forth between null and a block of no bytes, and nothing reads through it **[read]**.
3. **OB23** (`first-runs/ob23-*.txt`): with the specialiser as it comes the defect does **not** show
   under valgrind on either prefix ("died 3 returned 199997", only the `realloc` report): valgrind
   runs one thread at a time and the specialiser's thread is late. With `MVM_SPESH_BLOCKING=1` valgrind
   reports, on `kbv-zz`: `Invalid write of size 8` at `memset (compiler_rt.zig:657)` <
   `Storage.setSize (src/zig/6model/reprs/vmarray/storage.zig:119)` < `bindIndex (elements.zig:170)` /
   `MVM_VMArray_bind_pos (elements.zig:527)` < `MVM_repr_bind_pos_i (reprconv.c:291)` < `???` (the JIT's
   frame) < `MVM_interp_run (interp.c:6537)` < `main`, "0 bytes after a block of size 152 alloc'd" with
   the allocation's stack; on `kbv-c4` the same write under `zero_slots` < `set_size_internal
   (VMArray.c:531)` < `MVM_VMArray_bind_pos (VMArray.c:614)`. The write goes on, one report per word,
   until valgrind's own heap check fails (`m_mallocfree.c:304 ... Assertion 'bszB_lo == bszB_hi'`,
   exit 1); with `--exit-on-first-error=yes` and the suppression the run ends after the first report
   (seen on the terminal, no file kept).
4. **`KB2-repossession`**, `run.sh` of traces 4ada7da (72 rows; the working tree's `run.sh` has two
   more, uncommitted), both prefixes, specialiser on and off (`kb2/`):
   - `kb2/partial-loads-no/` (the command line of section 3): 288 runs, exit 0 184 times, 99 52
     times, 139 52 times. `kb2/valgrind-reports.tsv` has a row per run, `kb2/compare.md` and
     `compare.tsv` the table beside AddressSanitizer's verdicts (`out-fix-before-asan/` of the same
     traces commit, summarised again as `kb2/asan-reports.tsv`): **both report 96, neither 184,
     valgrind only 8, AddressSanitizer only 0**. The 8 are four rows on `kbv-zz`, both settings:
     `struct` CStruct, CPPStruct and CUnion with two 32-bit members in the process and three 64-bit
     ones in the repossession (`Invalid read of size 8` in `loadArm (p6/int.zig:189)` under the
     struct's `get_attribute`), and `carray` int8 against int64 (the read, and `Invalid write of size 8`
     in `storeArm (p6/int.zig:182)`, "20 bytes after a block of size 4"). `kba-zz` is silent on them
     (the access is in the Zig P6int); `kba-c4` reports the read.
   - `kb2/valgrind-default-partial-loads/` (without `--partial-loads-ok=no`): the same verdicts,
     but the CUnion row shows only as `Conditional jump or move depends on uninitialised value(s)` in
     `MVM_coerce_i_s` and the carray row only as the write: an 8-byte load of which the first 4 bytes
     are in the block passes by default. That is why the option is in the command line.
   - `kb2/blocking/` (`MVM_SPESH_BLOCKING=1`, the specialiser-on half only): exit, number of errors,
     first error and frames of every row as without it.
   - The row `body: an object repossessed again as a mixin` (OB52) is silent in every set, as under
     AddressSanitizer: the read is inside the nursery, one block to valgrind too.
   - `kbv-kb2.sh` starts `run.sh` with `bash --posix`: under the container's `sh` (dash) `run.sh`'s
     `{ ( ... ) > file 2>&1; } 2>/dev/null` wrote no file and left the output on standard output; why
     was not looked into.
   - A case takes 2.4 s under valgrind on average (`times.tsv`), a prefix's 144 cases with their
     compilations about 6 minutes.
5. **Leak check**: `nqp-m --full-cleanup small.nqp` under `--leak-check=full` on `kbv-zz`: "All heap
   blocks were freed -- no leaks are possible" (`first-runs/small-full-cleanup-leak-check.txt`).
6. **nqp's suite** on `kbv-zz` (`./kbv-suite.sh kbv-zz nqp-kbv-zz`, started before the scope change
   and left to end; `suite/nqp-kbv-zz/`): Files=150, Tests=13746, PASS, 559 s with one job;
   `verdicts.list` 147 ok, 3 skipped. 157 valgrind logs; 151 end with `ERROR SUMMARY: 0 errors`; the
   other six (`reports.txt`) are a header and nothing else, from processes of
   `t/nqp/111-spawnprocasync.t` and `t/nqp/113-run-command.t` that went on to start a program under
   `/bin` or `/usr/bin` (not traced). So no report in the suite, with `--partial-loads-ok=no` and the
   one suppression. The logs themselves (628 KB) are only on disk, `KBV_ROOT/work/suite/nqp-kbv-zz/vg/`.
   Not compared with the ordinary build's verdict list; not read further.

## 6. Left to do

See the hand-back of 2026-12-08 for the commands. In short: `kbv-proofs.sh` (never run); a check or
repeat of section 5; the table and the noise written up; timings as a series; nqp's suite on
`kbv-c4` and with `MVM_SPESH_BLOCKING=1`; Rakudo in the container (`KBV_RAKUDO=HEAD
./kbv-nqp.sh kbv-zz`, never run); the text for docs/zig-build.md
(`kb-valgrind-raw/zig-build-valgrind-section.draft.md` is a draft with its unchecked statements
listed at its top, not a patch); the register note.
