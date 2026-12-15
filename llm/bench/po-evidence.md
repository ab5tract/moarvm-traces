# P6opaque in Zig: the gate (Task 7)

```
Date:      2026-12-15 (CET)
Campaign:  P6opaque in Zig, Task 7 "The gate" (plan traces/llm/plans/2026-12-11-zig-p6opaque-repr.md;
           spec traces/llm/specs/2026-12-11-zig-p6opaque-repr-design.md, sections 4.1-4.3)
MoarVM:    zig-p6opaque at cfff11084 + the held-back line (R11): `git diff --stat` shows build/sources.list
           1 + and nothing else of the library. The library's source is the C reference's, d82d6761b
           (po-interlude.md section 4, fourth run): `git diff --stat d82d6761b cfff11084 -- . ':!traces'` is
           empty; the two commits after it change the traces pointer only.
Sides:     control  -Dzig-reprs=VMArray,P6int,P6num,P6str            (P6opaque in C)
           head     -Dzig-reprs=VMArray,P6int,P6num,P6str,P6opaque   (P6opaque in Zig)
           the same tree; no default prefix is built before Step 6 (with the held-back line in the tree the
           default makes P6opaque Zig)
Runner:    /tmp/claude-1000/tune-zig-prefix/bin/nqp-m (a link to .superpowers/p6/runner), <rakudo>/rakudo-m;
           nqp aedc16465, Rakudo 96e42c25eb (the checkouts' HEADs, as in po-prefixes.md)
Scripts:   po-raw/evidence/stage.sh (one stage of the gate at a time; master.log), po-raw/oracle-driver.sh,
           po-raw/spectest-driver.sh (PO_SPECTEST_ORDER added for six runs), po-raw/maketest-driver.sh,
           po-raw/unit.sh, po-raw/evidence/valgrind.sh, po-raw/evidence/marker.py, po-raw/cost/
Raw:       po-raw/evidence/<stage>/, po-raw/cost/
Status:    STOPPED at 3.9 (ASan on the control: OB234, OB235, shared C), for the author's ruling; rows
           3.1-3.8 pass; valgrind and cost not run (valgrind.sh and cost/ written, never run); held-back
           line not committed
After:     the author ruled both fixed in the C; fixed at 9d6ce945b (OB234) and d362b00b2 (OB235), the
           ASan programs and nqp's suite then report nothing (section 4). The gate is not resumed here:
           the library's source changed, so the C reference runs a fifth time first
```

The gate's rows (spec 4.1) are run one at a time, each written here when it completes. The outcome table
is section 2; the rows' records follow it.

## 1. The prefixes (Step 1)

`stage.sh builds`, 15:41:09-15:48:24 (`po-raw/evidence/builds/`; po-prefixes.md, "Task 7"): the eight prefixes
of the plan, one at a time through `po-raw/build.sh`, each exit 0, each `moar --version`
"2026.11-762-gcfff11084", each boots nqp (`boot.txt`). The library's marker `MVM_zig_repr_ops` read from each
(`exports/marker.txt`): `po-c-base` and `po-c-orcl` have VMArray, P6int, P6num, P6str in Zig and P6opaque in C;
`po-o-base`, `-orcl`, `-safe`, `-dbgh` all five in Zig; `po-f-base` none. So each side is what it is named.

| Prefix | Options | Time | Load before |
|---|---|---|---|
| `po-c-base` | control: `-Dzig-reprs=VMArray,P6int,P6num,P6str` | 50 s | 0.08 |
| `po-c-orcl` | control, `-Dgc-debug=1` | 48 s | 0.60 |
| `po-c-asan` | control, `-Dasan=true` | 109 s | 0.86 |
| `po-o-base` | head: `-Dzig-reprs=VMArray,P6int,P6num,P6str,P6opaque` | 40 s | 1.55 |
| `po-o-orcl` | head, `-Dgc-debug=1` | 41 s | 1.28 |
| `po-o-safe` | head, `-Doptimize=safe -Dstrip=false` | 69 s | 1.30 |
| `po-o-dbgh` | head, `-Ddebug-helpers=true` | 39 s | 1.48 |
| `po-f-base` | `-Dzig-reprs=false` | 38 s | 1.37 |

Beyond the plan's eight, made for single rows and named in them: `po-p-perl` (the Perl `Configure.pl --zig`
build, its row). The cost row's `po-c-nsml`/`po-o-nsml` and sixteen layouts and the valgrind row's two container
prefixes were planned and are not built: the gate stopped at 3.9 (section 2).

## 2. The outcome

**The gate stopped at the ASan row (3.9), which fails on the control: two leaks that no record holds, both in
shared C, both placed (OB234, OB235).** A placed cause that needs a code fix is the author's to rule on, a C bug
is the author's ruling, so the hunt of spec 4.2 did not start and the rows after 3.9 were not run. The held-back
line is not committed; `build/sources.list` still carries it uncommitted, as R11 has it.

| Row (spec 4.1) | Pass condition | Result |
|---|---|---|
| 3.1 the export set | equal | pass (3050 a side; `po-o-dbgh` 3051) |
| 3.2 `diff.sh` all and p6opaque, four settings; the census | exit 0 for both; equal | pass |
| 3.3 unit tests, four selections and `-Doptimize=safe`; the dump test | every step passes | pass |
| 3.4 the collector oracle | exit 0 | pass (8/8) |
| 3.5 nqp and Rakudo `make test` | the control's per-file verdicts | pass |
| 3.6 the spectest (roast `9d4a9873ce59`) | zero new failures | pass (six runs) |
| 3.7 `cleanup.sh` plain and `--stress`, 20 runs | every run passes but OB61 | pass (240/240) |
| 3.8 Perl `Configure.pl --zig`, nqp `make test` | builds; the head's results | pass |
| 3.9 ASan with LeakSanitizer on the control | no report but the recorded | **fail**: OB234, OB235 (new, shared C); nqp `make test` clean |
| valgrind on the safe head in podman | no invalid read or write; leaks as the control's | not run (stopped) |
| cost: instructions per kind; wall and RSS over eight layouts | recorded, no bar | not run (stopped) |

Neither leak tells the head from the control: P6bigint.c and serialization.c are C on both sides, and the
programs' outputs on `po-c-asan` are the control's of 3.2 byte for byte. Whether they count against the gate (a
recorded C bug passes the row, as OB57 would have), are fixed first, or are fixed in the C and the Zig alike is
the author's ruling.

The ruling (2026-12-15): fix both in the C now. Section 4 has the fixes and what was run after them.

## 3. The rows

### 3.1 The export set (spec 3.6)

`stage.sh exports` (`po-raw/evidence/exports/`: one sorted list of `nm -D --defined-only` names per prefix,
`exports.txt`):

| Pair | Result |
|---|---|
| `po-o-base` against `po-c-base` | **equal**, 3050 names each |
| `po-o-orcl` against `po-c-orcl` | equal, 3052 each (the gc-debug builds add `MVM_gc_debug_find_region`, `MVM_gc_debug_log_collection`) |
| `po-o-safe` against `po-c-base` | equal, 3050 |
| `po-f-base` against `po-c-base` | equal, 3050 |
| `po-o-dbgh` against `po-o-base` | `po-o-base` plus `MVM_dump_p6opaque`, nothing less (3051) |
| `po-c-base`, `po-o-base`, `po-o-dbgh`, `po-f-base` against `po-raw/cstr-d82d6761b/` (the last record at this library source) | each equal |

`po-c-asan` has 2476 (an AddressSanitizer build without LTO exports other names: 597 of the base's are not
there, 23 are new); it has no head of its own and is not part of the row. **Pass condition: equal. Pass.**

### 3.2 The differential and the census

`stage.sh diff`, 15:49:08-16:09:25 (`po-raw/evidence/diff/`): `tools/bench/repr/diff.sh --base=po-c-base
--head=po-o-base --settings="spesh nospesh spesh-async nojit"`, first `--programs=p6opaque` (15:49-15:53, 4 min
40 s), then `--programs=all` (15:53-16:09). Three runs a side of each program in each setting, the
serialization cross-read in each setting, the spesh census of every `spesh` run.

- `--programs=p6opaque`: **exit 0**, "identical (3 runs a side; ... cross-read identical; spesh census
  identical, lines: p6opaque-attrs 1480 p6opaque-autoviv 60 p6opaque-box 523 p6opaque-mixin 196
  p6opaque-errors 119; the settings spesh nospesh spesh-async nojit print the same lines)". Lines per setting:
  attrs 1520, autoviv 63, box 719, mixin 34, serial 52, errors 132: po-base.md section 10's numbers.
- `--programs=all`: **exit 0**, "identical (...; cross-read identical; spesh census identical, lines: p6int
  1855 p6num 178 p6str 133 p6-raku 490; the settings spesh nospesh spesh-async nojit print the same lines)".
- The census, file by file (`census.txt`, `po-raw/dump-fix/census-check.sh`): the 27 census files of the base
  (nine programs, three runs) each equal, line for line, to the head's (`cmp`); no stderr file is non-empty;
  against the last record at this library source (`po-raw/cstr-d82d6761b/`, whose sha256 lists hold the same
  files): every census file and every first output (`-1.out`) that both have, the same bytes (174 files, none
  "NOT AS BEFORE"). So the head prints what the C printed at the C reference, on all four settings.

Kept: the two logs, `census.txt`, and of each directory `libmoar.log` (each side mapped its own prefix's
library), `load.log` (1-minute load before each run) and `sha256.txt` (every output file's checksum), as the
earlier records keep them; the 91 MB of outputs stay on disk for the sanitizer rows, which compare against
them. **Pass conditions: exit 0 for both sets; census equal line for line. Pass.**

### 3.3 The unit tests, on `-Doptimize=safe`, and the dump's unit test

`stage.sh unit`, 16:09:45-16:18:55 (`po-raw/evidence/unit/`): `po-raw/unit.sh` (`zig build unit-test --summary
all` per selection, `MemoryMax=10G`, load under 2.0 before each), in the checkout's tree (the commit then was
aa674b11a, a traces pointer after cfff11084, + the held-back line; `commit.txt`):

| Run | Selection | Options | Exit | Build Summary | repr-test |
|---|---|---|---|---|---|
| `four/` | `false` | | 0 | 93/93 steps; 408/420 tests passed (12 skipped) | 230 pass |
| `four/` | `VMArray,P6int,P6num,P6str` (control) | | 0 | the same | 230 pass |
| `four/` | `VMArray,P6int,P6num,P6str,P6opaque` (head) | | 0 | the same | 230 pass |
| `four/` | `P6opaque` | | 0 | the same | 230 pass |
| `safe/` | head | `-Doptimize=safe -Dstrip=false` | 0 | the same, no panic | 230 pass |
| `dbgh/` | head | `-Ddebug-helpers=true` | 0 | 93/93 steps; 412/424 tests passed (12 skipped) | 234 pass |

gc-test 62 pass, 5 skip; shim-test 13; hash-str-test 103 pass, 7 skip, in every run. The four tests more under
`-Ddebug-helpers=true` are the dump's (`p6opaque_test.zig`, "the dump prints a mixed-in object with an attribute
of every kind, a nested object and a cycle as the C does" and the three after it), compiled only with the
option. The twin tests compare the Zig functions with the library's table in each selection (the C's in
`false` and the control, the Zig's in the head and `P6opaque`), and OB81's unit row runs in all four (R32).
**Pass conditions: every step passes; the dump's test passes. Pass (both rows).**

### 3.4 The collector oracle

`stage.sh oracle`, 16:19:13-16:35:07 (`po-raw/evidence/oracle/`): `po-raw/oracle-driver.sh` (the P6 family's
`p6-oracle-driver.sh` re-pointed at `.superpowers/pb/`), group a, `po-c-orcl` against `po-o-orcl` (equal-length
names, both `-Dgc-debug=1`): `tools/bench/gc/oracle.sh`, volumes 10,000 and 100,000, plain and
`--bad-packages`, tiers 1 and 2, each cell under `MemoryMax=10G` after the load fell under 2.0:

| Volume | Set | Tier | Exit | Seconds | Load before | Log lines | Raw logs (base-1 against head-1) |
|---|---|---|---|---|---|---|---|
| 10,000 | plain | 1 | 0 | 37 | 1.48 | 55 | same |
| 10,000 | plain | 2 | 0 | 37 | 1.36 | 55 | same |
| 10,000 | bad | 1 | 0 | 37 | 1.20 | 55 | same |
| 10,000 | bad | 2 | 0 | 37 | 1.17 | 55 | same |
| 100,000 | plain | 1 | 0 | 200 | 1.21 | 361 | same |
| 100,000 | plain | 2 | 0 | 201 | 1.01 | 361 | same |
| 100,000 | bad | 1 | 0 | 201 | 1.04 | 362 | same |
| 100,000 | bad | 2 | 0 | 204 | 1.10 | 362 | same |

Each cell's three runs a side repeat (oracle.sh's repeatability check) and the per-collection logs of the two
sides are byte-identical, before the tier filter too. **Pass condition: exit 0. Pass, 8 of 8.**

### 3.5 nqp and Rakudo `make test`

`stage.sh maketest`, 16:35:39-16:43:43 (`po-raw/evidence/maketest/`): `po-raw/maketest-driver.sh` with the pairs
nqp:po-c-base, nqp:po-o-base, rakudo:po-c-base, rakudo:po-o-base (the checkouts' `make test` with each side's
`LD_LIBRARY_PATH`, the mapped library probed first, `MemoryMax=10G`, load under 2.0 before each):

| Project | Side | Exit | Time | Load | Files / tests | Result |
|---|---|---|---|---|---|---|
| nqp | po-c-base | 0 | 18 s | 0.71 | 150 / 13746 | PASS |
| nqp | po-o-base | 0 | 17 s | 0.76 | 150 / 13746 | PASS |
| rakudo | po-c-base | 2 | 163 s | 0.87 | 600 / 11182 | FAIL (1 file) |
| rakudo | po-o-base | 2 | 166 s | 1.03 | 600 / 11182 | FAIL (1 file) |

**The per-file verdict lists are byte-identical between the sides** (`cmp`: nqp 150 lines, rakudo 600), and
Rakudo's equals the C reference's fourth run (`po-raw/cref4/maketest/rakudo-po-c-base.list`). Rakudo's one
failing file on both sides is the pre-existing `t/04-nativecall/02-simple-args.t` 17-18 (OB15a); TODO passed
`t/12-rakuast/xx-fixed-in-rakuast.rakutest` 71-72 on both. **Pass condition: the same per-file verdicts as the
control. Pass.**

### 3.6 The spectest

Roast fetched at 16:44:11 and detached at `origin/master`: **9d4a9873ce59181809ab05b9b60995bbcb9d1430** (origin/master
had not moved since the C reference's runs; `po-raw/evidence/spectest/spectest-roast.txt`); all six runs on it.
`stage.sh spectest`, 16:44:14-17:33:40: `po-raw/spectest-driver.sh` with `PO_SPECTEST_ORDER="base head head base
base head"`, base `po-c-base`, head `po-o-base`; `TEST_JOBS=24 timev.py make -o spectest_update spectest` in the
Rakudo checkout, `.precomp` under t/spec removed before each run, the mapped library probed, no `raku` or `moar`
process before any run, each run under `MemoryMax=10G` (peak 5.86-6.23 GB, `oom` and `oom_kill` 0 in every run;
`runs.log`), the 1-minute load waited below 2.0 (`loads.log`):

| Run | Side | Start | Load before (1, 5, 15) | Exit | Files / tests | Failing files | Wall | Peak RSS |
|---|---|---|---|---|---|---|---|---|
| 1 | base | 16:46:14 | 0.96 3.59 3.03 | 2 | 1365 / 138712 | S03-sequence/misc.t | 358.60 s | 793,452 kB |
| 2 | head | 16:55:16 | 0.86 10.28 8.90 | 2 | 1365 / 138712 | S03-sequence/misc.t | 361.62 s | 795,332 kB |
| 3 | head | 17:03:23 | 1.72 13.64 12.91 | 2 | 1365 / 138712 | S03-sequence/misc.t | 360.65 s | 779,664 kB |
| 4 | base | 17:11:25 | 1.94 14.44 15.30 | 2 | 1365 / 138712 | S03-sequence/misc.t | 361.92 s | 788,244 kB |
| 5 | base | 17:19:32 | 1.98 14.78 16.78 | 2 | 1365 / 138712 | S03-sequence/misc.t, **S17-channel/basic.t** (test 29) | 360.11 s | 776,156 kB |
| 6 | head | 17:27:34 | 1.90 14.51 17.51 | 2 | 1365 / 138712 | S03-sequence/misc.t | 361.98 s | 783,872 kB |

- Verdict lists (`po-raw/cref/spectest-lists.sh`, `lists-summary.txt`): runs 1, 2, 3, 4 and 6 identical, and equal to
  the C reference's fourth run (`po-raw/cref4/spectest/run1-base.list`). Run 5 (base, the control) differs in
  `t/spec/S17-channel/basic.t` only. **The three head runs fail exactly the control's file and nothing else.**
- `S17-channel/basic.t` failed once, on the control. Run alone 20 times a side, alternating, as the harness runs it
  (`rerun.sh`, the C reference's `po-raw/cref/rerun.sh` with the sides changed; `rerun-channel-basic/runs.tsv`):
  29 of 29 in all 40 runs on both sides. A flaky threaded test, seen on the C side only; not a head difference.
- `S03-sequence/misc.t` ("You planned 33 tests but ran 32") is the known newer-roast-than-Rakudo file
  (pb-evidence.md section 9), every run; TODO passed `S02-types/native.rakudo.moar` 50, every run.
- One SIGSEGV per run in `coredumpctl` (16:51:35, 17:00:37, 17:08:44, 17:16:47, 17:24:53, 17:32:55), each in the
  runner's `moar` at the time of the NativeCall test's own `strdup` child, on both sides alike, as in every
  earlier run.
- Wall medians: base 360.11 s, head 361.62 s (head/base 1.004); peak RSS 0.994; user 1.004, system 0.998
  (`analysis.txt`, `p6-spectest-raw/analyze.py`; not a timing gate).

**Pass condition: zero new failures against the control. Pass.**

### 3.7 The full-cleanup runs

`stage.sh cleanup`, 17:36:13-17:37:24 (`po-raw/evidence/cleanup/`): `tools/bench/gc/cleanup.sh --runs=20`, then
`--stress --runs=20`, on `po-c-base` and `po-o-base` (the three programs, each run `moar --full-cleanup` under
`MemoryMax=8G` and `timeout 60`; a run passes when it exits 0 and its last line is `main returning`):

| Side | Programs | running.nqp | blocked.nqp | three.nqp | Total | Exit | Load before |
|---|---|---:|---:|---:|---:|---:|---:|
| po-c-base | plain | 20/20 | 20/20 | 20/20 | 60/60 | 0 | 1.84 |
| po-o-base | plain | 20/20 | 20/20 | 20/20 | 60/60 | 0 | 1.74 |
| po-c-base | `--stress` | 20/20 | 20/20 | 20/20 | 60/60 | 0 | 1.61 |
| po-o-base | `--stress` | 20/20 | 20/20 | 20/20 | 60/60 | 0 | 1.48 |

No run failed, so OB61's signature (or OB13's) was not seen: its rate here is 0 of 120 a side. The plan names
`po-c-base` and `po-o-base` for both, so `--stress` ran on the ordinary builds, not on `-Dgc-debug=1
-Dnursery-size=524288` builds as the P6 family's stress prefixes were. **Pass condition: every run passes,
apart from OB61's signature. Pass.**

### 3.8 The Perl `Configure.pl --zig` build

`stage.sh perl`, 17:37:48-17:39:25 (`po-raw/evidence/perl/`): the checkout's source (HEAD 2b3e4caa6 plus the
held-back line, `source-copy.txt`) copied to the scratch directory, then `perl Configure.pl --zig=/usr/bin/zig
--prefix=.superpowers/pb/po-p-perl && make -j12 install` under `MemoryMax=10G` (exit 0, 18 s; the copy removed
after). The Makefile's `ZIG_BUILD_FLAGS` are `-Dconfig-h=src/gen/config.h -Dzstd=true -Doptimize=fast -Djit=true
-Dlto=false`: no `-Dzig-reprs`, so the default selection applies, and with the held-back line present it holds
P6opaque.

| Check | Result |
|---|---|
| `moar --version` | `This is MoarVM version 2026.11 built with JIT support` |
| `nqp-m -e 'say(42)'` | `42` |
| `MVM_zig_repr_ops` | VMArray, P6int, P6num, P6str, P6opaque all Zig (as `po-o-base`; `po-c-base` P6opaque C) |
| Exports | 3050 names, equal to `po-o-base`'s (diff exit 0) |
| nqp `make test` | Files=150, Tests=13746, PASS; per-file verdicts identical to `po-o-base`'s (150 files) |

**Pass condition: the build installs and nqp's `make test` gives the head's verdicts. Pass.**

### 3.9 ASan with LeakSanitizer on the control

`stage.sh asan` (`po-raw/evidence/asan/`). Two parts on `po-c-asan` (the control, `-Dasan=true`):

**nqp's suite** (`kb-asan-raw/run-suites.sh`, 17:39:36-17:40:42; `suite/`): nqp `aedc16465` built against
`po-c-asan` in the scratch directory (exit 0, 47 s, no report), then its `make test` with
`ASAN_OPTIONS=detect_leaks=1:allocator_may_return_null=1:exitcode=66` (label `leaks`): Files=150,
Tests=13746, PASS, **no report**. OB57's two files (`t/nqp/102-multidim.t`, `t/nativecall/01-basic.t`) are
clean, as OB57's fix on `zig-known-bugs` has it.

**The p6opaque programs** (17:41:56-17:44:33; `programs/`): each program once with `MVM_SPESH_BLOCKING=1` and once
with `MVM_SPESH_DISABLE=1`, LeakSanitizer on, a report file a run. The nqp programs run through `po-c-asan`'s
`moar` with the scratch build's `nqp.moarvm` named absolutely (the build tree's `nqp-m` names it relatively and
works only from that directory; the first attempt, which ran nothing, was stopped and its results replaced),
the Raku one through `kba-zz`'s `rakudo-m`; `probe.txt` shows both map `po-c-asan`'s `libmoar.so`.
The column "stdout" compares with the control's output of 3.2 (`diff-p6opaque/base-<program>-<setting>-1.out`).

| Program | spesh | nospesh | stdout | Report |
|---|---|---|---|---|
| p6opaque-attrs | exit 66, 1 report | exit 66, 1 report | same, both | leaks, ~280 MB in ~2,000,000 allocations a run: OB234 |
| p6opaque-autoviv | exit 0 | exit 0 | same | none |
| p6opaque-box | exit 0 | exit 0 | same | none |
| p6opaque-mixin | exit 0 | exit 0 | same | none |
| p6opaque-serial | exit 66, 1 report | exit 66, 1 report | same, both | leaks, 6,288 bytes in 11 allocations: OB235 |
| p6opaque-errors | exit 66, 1 report | exit 66, 1 report | same, both | leaks, 6,288 bytes in 11 allocations: OB235 |

No report is an invalid access; every one is LeakSanitizer's, and every stack is one of two:

- **OB234**: `MVM_p6bigint_store_as_mp_int` from P6bigint's `set_int`, and `copy_to` (P6bigint.c 81), each called
  by P6opaque's `bind_attribute`, with their digit arrays as the indirect leaks. Both write a fresh `mp_int` into a
  flattened P6bigint attribute without freeing the one already there. The probe `asan/bigint-rebind/` (`run.sh`,
  `probe.nqp`, `out/`) places it: one object, N binds of `2**32 + i` into its flattened `BigStore` attribute,
  nospesh: N = 1 clean, N = 2 one direct leak of 24 bytes (280 with its digits), N = 1000 999 direct and 999
  indirect leaks, 279,720 bytes. Upstream code (P6bigint.c, not ported).
- **OB235**: the serializer's writer (`MVM_serialization_serialize`, serialization.c 1394, and its nine tables,
  1399-1424), one a run, leaked when P6opaque's `serialize_repr_data` refuses the uncomposed type of the case
  `opaque.uncomposed` / `serialize.uncomposed` and the throw skips the writer's frees. Upstream code.

Neither is in the register before this row (searched for P6bigint, `set_int`, `store_as_mp_int`, the writer and
`MVM_serialization_serialize`; OB74 is the same throw's `allocate_in_gen2`, not the leak); both are now OB234 and
OB235 in `cfix-open-bugs.md`, open, the author's ruling pending. **Pass condition: no report other than those
recorded on the C reference. Fail: two unrecorded leaks, both in shared C, both placed.** No hunt: the causes are
named with their evidence here (spec 4.2), and a C bug is the author's ruling, so the gate stops at this row.

### 3.C The cost row: method, fixed before its data

**Not run**: the gate stopped at 3.9 (section 2). The method below stands for when the gate resumes; its scripts
(`po-raw/cost/`) are written, the benchmark counts not yet calibrated, no prefix of its own built.

Spec 4.1: "`perf stat` user instructions, spesh off and on, per kind (attribute get/bind per width, auto-viv,
short-lived allocation on a small nursery, `does`/`but`, `raku -e ''`), then wall and RSS over eight layouts a
side (`p6-bench-layouts-raw/build-all.sh`'s method)". Recorded; no bar. Written, with the scripts and the
layout plan, before the first cost build and the first cost run; the traces commit is the timestamp.

**The programs.** No P6opaque benchmark existed. The attribute kinds per width are the P6 family's
`tools/bench/repr/p6-box-bench.nqp` `attr_<t>_bind` and `attr_<t>_read` (one P6opaque object with an attribute
of each native width, i8 to u64, n32, n64, str: with P6opaque in Zig these are P6opaque's get and bind with the
P6 REPRs flattened into it). The kinds it lacks are in `po-raw/cost/p6opaque-bench.nqp` (`attr_o_bind`,
`attr_o_read`, `autoviv_type`, `autoviv_obj`, `alloc`) and `po-raw/cost/p6opaque-bench.raku` (`does`, `but`);
their headers say what each does. Each kind's loop sits in a routine called once per 1,000 iterations (the P6
program's pattern, so that with the specialiser the routine is specialised on its argument types), checks
what it did, and prints `<kind> <seconds>`. The iteration counts are set once, before the runs, so that a kind
lasts about 1 to 3 seconds on `po-c-base` without the specialiser (a calibration run of each kind; kept as
`po-raw/cost/calibration.txt`). Kept in traces, not in `tools/`: they are this row's instruments only.

**Instructions** (`po-raw/cost/instructions.sh`, from `p6-bench-instructions.sh`): one process per run of a
kind, pinned to CPU 1, `perf stat -e instructions:u,cycles:u`, under `MemoryMax=10G`, 1-minute load under 2.0
before each; settings `nospesh` (`MVM_SPESH_DISABLE=1`) and `spesh` (`MVM_SPESH_BLOCKING=1`); three runs a side
per kind and setting, the sides alternating run by run. Control `po-c-base`, head `po-o-base`; the kind
`alloc_small` (the `alloc` kind) on `po-c-nsml` and `po-o-nsml`, the same two selections built with
`-Dnursery-size=524288` (the small nursery; the size the P6 family's stress prefixes used). `startup_nqp` is
`nqp-m -e ''`, `startup_raku` is `rakudo-m -e ''`. The count is the whole process's; the two startup kinds say
how much of it is the start. Reported: per kind and setting, each side's median, minimum and maximum and the
ratio of the medians (`instructions.tsv`).

**Wall and RSS over eight layouts a side** (`po-raw/cost/layouts/`; the P6 family's many-layouts method,
`p6-bench-layouts.md` section 1, with these changes): `plan.py 20261215 > plan.tsv` draws eight layouts of
the control's code (`po-c-lay1` to `8`) and eight of the head's (`po-o-lay1` to `8`), each four pads (one
section pad, three function pads in C files drawn from the 134 candidates; `P6opaque.c` is not one, since the
head does not compile it). `layout-build.sh` builds each from the gate's tree (it refuses a tree that is not
the commit plus the held-back line, and checks it again afterwards) through `po-raw/build.sh` at its default
load bound of 2.0; `build-all.sh` checks each build (exit, the export list and checksum, `.text` grown by the
pads' sum, `nqp-m` boots, the tree). One padded build a side gets `diff.sh --programs=p6opaque` against
`po-c-base`. `run.py` runs eight kinds (`attr_o_read`, `attr_o_bind`, `attr_i64_read`, `attr_s_bind`,
`autoviv_obj`, `alloc`, `does`, `startup_raku`) on the 16 padded and the two unpadded builds (`po-c-base`,
`po-o-base`), **five rounds** a setting (the P6 experiment ran ten; five keeps the row near an hour), both
settings, in the P6 experiment's interleaved and rotated order, pinned to CPU 1, under `MemoryMax=10G`, the
load under 2.0 before each process. Per process: the kind's own seconds, the process's wall (the start of
`taskset` to its end), the largest resident set of the process tree (`wait4`'s `ru_maxrss`, as
`tools/bench/timev.py` reads it), cycles and instructions. `analyse.py`: the P6 experiment's statistic (a
build's value is the median of its processes, a side's value the mean of its eight layouts, the ratio head
over control with a 10,000-resample bootstrap interval seeded `20261215 <setting> <kind> <measure>`, the
layouts' spread, the unpadded builds beside), for the measures seconds, wall, maxrss_kb, cycles and
instructions. With eight layouts a side the interval is somewhat too narrow (`p6-bench-layouts.md` section
1); an effect of a few percent per kind is not resolved.

## 4. Fixes after the ASan row

The author's ruling on the stop (2026-12-15): OB234 and OB235 are fixed in the C now. Neither file is ported
(P6bigint.c, serialization.c), and both P6opaques reach P6bigint's `set_int`, `set_uint` and `copy_to` through
the attribute's STable, so there is no Zig change. Two commits on `zig-p6opaque`, one a bug:

- **OB234, `9d6ce945b`** (P6bigint.c). `set_int`, `set_uint` and `copy_to` free the `mp_int` the body holds
  before they store (`free_held_big_integer`: only a body that tests as big and has a pointer; a small integer
  holds nothing and a body of all zeroes is a new object's). The new value is made first and the held one freed
  after. A small value written over a big one leaked too and is fixed with it. The other writers of a body were
  read and left: `MVM_p6bigint_store_as_mp_int` and `MVM_p6bigint_store_uint64_as_mp_int` (the `sp_fastbox_b*`
  ops call them on the object they have just made; `set_int` and `set_uint` now on a local body), the results
  of bigintops.c (`store_int64_result`, `store_bigint_result`, `MVM_bigint_from_str`, `MVM_bigint_from_bigint`,
  the fallbacks of `sp_add_I`, `sp_sub_I`, `sp_mul_I`: each into an object made for the result) and
  `deserialize` (a stub's zeroed body, or a repossessed object's after the reader's `gc_free` and `memset`).
- **OB235, `d362b00b2`** (serialization.c and .h, exceptions.c, interp.c, threadcontext.h).
  `MVM_serialization_serialize` keeps its writer in `tc->serialization_writer` for the time of the call, and
  the ad hoc throw frees it (`MVM_serialization_unwind_writer`) after it has popped the temporary roots and
  unwound the reader's entries: the mechanism the reader has (`MVM_serialization_unwind_reader_entries`), since
  the throw seen is a REPR's and `MVM_exception_throw_adhoc_free` frees only at its own throw site. The writer
  roots nothing. The two new functions are inline in serialization.h, so the export set is unchanged. OB74
  (the same throw leaves `allocate_in_gen2` raised) is not touched. Seen while reading and registered as
  OB236, open: `concatenate_outputs`' `output` and `write_hash_str_var`'s `keys` are still lost when a call
  between their allocation and their free throws.

**Prefixes rebuilt** at `d362b00b2` + the held-back line, through `po-raw/build.sh` (`builds.tsv`, 19:37:21 to
19:42:04): `po-c-asan` (107 s), `po-c-base` (47 s), `po-o-base` (39 s); each `moar --version`
"2026.11-771-gd362b00b2", the base pair boots nqp, the marker reads P6opaque C in `po-c-base` and Zig in
`po-o-base`. The gate's other prefixes (`po-c-orcl`, `po-o-orcl`, `po-o-safe`, `po-o-dbgh`, `po-f-base`,
`po-p-perl`) are still the library of `cfff11084`.

**The ASan row, before and after** (`stage.sh asan` on the rebuilt `po-c-asan`, 20:05:55-20:09:35, exit 0;
before it the programs part alone with `PO_ASAN_SKIP_SUITES=1`, 19:37:42-19:40:16, the same twelve results).
Before: `asan/programs-before-fix/`, `asan/suite-before-fix/` (section 3.9). After: `asan/programs/`,
`asan/suite/`.

| Program | Before (`cfff11084`), spesh and nospesh | After (`d362b00b2`), spesh and nospesh | stdout after |
|---|---|---|---|
| p6opaque-attrs | exit 66, 1 report each: ~280 MB in ~2,000,000 allocations (OB234) | exit 0, no report | same, both |
| p6opaque-autoviv | exit 0, no report | exit 0, no report | same |
| p6opaque-box | exit 0, no report | exit 0, no report | same |
| p6opaque-mixin | exit 0, no report | exit 0, no report | same |
| p6opaque-serial | exit 66, 1 report each: 6,288 bytes in 11 allocations (OB235) | exit 0, no report | same, both |
| p6opaque-errors | exit 66, 1 report each: 6,288 bytes in 11 allocations (OB235) | exit 0, no report | same, both |

"stdout" is against the control's output of 3.2, as in 3.9. No report file in any of the twelve runs
(`reports-*/` empty). nqp's suite on the rebuilt `po-c-asan` (nqp `aedc16465` built again in the scratch
directory: exit 0, 47 s, no report; `make test` with LeakSanitizer on): Files=150, Tests=13746, PASS, **no
report**, the per-file verdicts those of 3.9 (`cmp`, 150 files).

The probe `asan/bigint-rebind/` now takes `PROBE_KIND` (`int`: `bindattr_i`, `set_int`; `uint`: `bindattr_u`,
`set_uint`; `copy`: `bindattr` of one boxed 2**32, `copy_to`; `shrink`: `bindattr_i` of a big value, then of a
small one). One object, N writes into its flattened `BigStore` attribute, nospesh. `out-before-fix/` is the
`po-c-asan` of the gate (`cfff11084`), `out-after-fix/` the rebuilt one; the value read back is the same before
and after in every cell.

| Kind | N | Before: exit, LeakSanitizer's summary | After |
|---|---|---|---|
| int | 1 | 0, no report | 0, no report |
| int | 2 | 66, 280 bytes in 2 allocations | 0, no report |
| int | 1000 | 66, 279,720 bytes in 1,998 allocations | 0, no report |
| uint | 1 | 0, no report | 0, no report |
| uint | 2 | 66, 280 bytes in 2 | 0, no report |
| uint | 1000 | 66, 279,720 bytes in 1,998 | 0, no report |
| copy | 1 | 0, no report | 0, no report |
| copy | 2 | 66, 40 bytes in 2 | 0, no report |
| copy | 1000 | 66, 39,960 bytes in 1,998 | 0, no report |
| shrink | 1 | 66, 280 bytes in 2 | 0, no report |
| shrink | 2 | 66, 560 bytes in 4 | 0, no report |
| shrink | 1000 | 66, 280,000 bytes in 2,000 | 0, no report |

No run on the rebuilt build reports an invalid access either (a free of a body that held nothing, or a second
free, would be one).

**The checks on the rebuilt base pair** (`po-raw/evidence/fixes/`; the gate's own directories of 3.1-3.5 are
left as they were):

| Check | Result |
|---|---|
| exports (`exports/`) | `po-o-base` equal to `po-c-base`, **3050** names each; each equal to `cstr-d82d6761b`'s list and to 3.1's; `po-c-asan` 2476, equal to 3.1's |
| `diff.sh --programs=p6opaque`, four settings, `po-c-base` against `po-o-base` (`diff/`, 19:42:16-19:46:37) | **exit 0**, identical, cross-read identical, spesh census identical; lines attrs 1520, autoviv 63, box 719, mixin 34, serial 52, errors 132 (3.2's) |
| `diff.sh --programs=all`, four settings (19:46:45-19:58:54) | **exit 0**, identical, cross-read identical, spesh census identical (p6int 1855, p6num 178, p6str 133, p6-raku 490) |
| the census (`diff/census.txt`, `census-check.sh`) | the 27 census files of the base equal to the head's; no stderr file non-empty; every census file and every first output the same bytes as `cstr-d82d6761b`'s (174 files, none "NOT AS BEFORE") |
| `unit.sh`, four selections (`unit/`, 19:59:25-20:04:45) | each exit 0, 93/93 steps, 408/420 tests passed (12 skipped), repr-test 230 pass; gc-test 62 pass 5 skip, shim-test 13, hash-str-test 103 pass 7 skip (3.3's) |
| nqp `make test` (`maketest/`) | `po-o-base` and `po-c-base`: Files=150, Tests=13746, PASS; the verdict lists identical to each other and to 3.5's |

The outputs of the two `diff.sh` runs (91 MB) stay in the scratch directory; `diff/` keeps the logs, the census
and each directory's `libmoar.log`, `load.log` and `sha256.txt`.

**What this does not do.** The gate is not resumed and the held-back line is not committed. Rows 3.1 to 3.8
were run on the library of `d82d6761b`; the two fixes change shared C, so the C reference must run a fifth
time on the new source before the gate's rows are run again (the controller dispatches it). Not rerun here:
the `-Doptimize=safe` and `-Ddebug-helpers` unit rows, the oracle, Rakudo's `make test`, the spectest, the
cleanup runs, the Perl build.
