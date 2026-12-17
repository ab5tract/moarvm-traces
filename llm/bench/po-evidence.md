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
Status:    second pass at 817a08d33 in section 5 (2026-12-16): every row passes (5.13), the held-back
           line committed (5.14); Task 8's code fix wave and its checks at bce81db8a in section 6
           (MIN_VERSION 24, the u32 JIT probe, 5bb5ebb22); the author ruled on 5bb5ebb22 on 2026-12-16,
           "Keep, fix C too": OB240, fixed in the C at d66b807a7 (6.5); OB241, found by OB240's survey,
           reproduced and fixed in the C at ea0aff227 (6.6); OB242 and OB243, found beside it, fixed in
           the C at 335804518 and e35468d15, OB242's remainder registered open (6.7); the gate's rows at
           the final tree, d248b4d82, with the seventh C reference run, in section 7: every row passes,
           ASan on both sides included, and the head's unit tests on safe and with the dump run again
           at the final tree in Task 8 Step 4 (7.8); the first pass, below:
           STOPPED at 3.9 (ASan on the control: OB234, OB235, shared C), for the author's ruling; rows
           3.1-3.8 pass; valgrind and cost not run (valgrind.sh and cost/ written, never run); held-back
           line not committed
After:     the author ruled both fixed in the C; fixed at 9d6ce945b (OB234) and d362b00b2 (OB235), the
           ASan programs and nqp's suite then report nothing (section 4). After the review of that
           fix the held big integer is freed at a safe point and not at once (c4e847233, 87cc76f7e),
           and set_uint's bound is the fast box's (OB237, ec1848876): section 4.1, which also says
           what still grows. On that measurement the author ruled the free at once again (the
           deferred free reverted) and OB238 fixed: a big integer's body is written with one store
           and read with one load (19ac7e214): section 4.2. After the review of that (2026-12-16)
           the store is a release and the load an acquire (b981f199a), the operations of
           bigintops.c read each operand's body once (f5457bcd1), and sp_p6oget_bi has no
           expression template (2683329be): section 4.3. After the review of those
           (2026-12-16) the small arms of sp_add_I, sp_sub_I and sp_mul_I load each operand's
           body once (5ba35fe37) and the body helpers are for 64-bit pointers only
           (817a08d33): section 4.4. The gate is not resumed here: the
           library's source changed, so the C reference runs a fifth time first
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
aa674b11a for `four/` and c4ea2526e for `safe/` and `dbgh/`, each a traces pointer after cfff11084, + the
held-back line; each directory's `commit.txt`):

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
Before: `asan/programs-before-fix/`, `asan/suite-before-fix/` (section 3.9). After:
`asan/programs-immediate-free/`, `asan/suite-immediate-free/` (so named since 4.1, whose run `asan/programs/`
and `asan/suite/` now are).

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

### 4.1 After the review: the held big integer waits for a safe point (OB234); `set_uint`'s bound (OB237)

The review of `9d6ce945b` (2026-12-15) found the fix right in what it frees and wrong in when. Freed at once,
the held `mp_int` can still be in the hands of a thread that read the body's pointer before the write: another thread
that reads the attribute, or the specialiser's thread folding an unbox of a known object (P6opaque.c's spesh
hook; spesh.zig's). Before the fix such a reader read a leaked `mp_int`; after it, freed memory. The author's
ruling: **the `mp_int` and its digits are both freed at a safe point**, and (the review's M2) `set_uint` takes
the bound of the fast box. Not ruled and not done: M1, M3, OB236.

Four commits on `zig-p6opaque`:

- **`c4e847233`** (alloc.h, P6bigint.c, moar.zig). An entry of the list of what is freed at a safe point
  (`MVMAllocSafepointFreeListEntry`) gains a `free_function`; `MVM_free_at_safepoint_with_function` adds an
  entry with one, `MVM_free_at_safepoint` adds one without (null: `MVM_free`, as before), and
  `MVM_alloc_safepoint` calls the function when there is one. `free_held_big_integer` gives the held `mp_int`
  to the list with `free_big_integer` (`mp_clear`, then `MVM_free`), and carries the comment that says why it
  waits. The Zig twin of the adder (`freeAtSafepoint`, moar.zig) sets the field null; a unit row frees an entry
  that has a function.
- **`ec1848876`** (P6bigint.c). `set_uint`: `value <= 2147483647ULL`. **OB237**, registered and fixed by it.
- **`87cc76f7e`** (P6bigint.c). The bytes that wait (the `mp_int`, its digits, the list's entry) are taken off
  the room left in the thread's nursery, as bigintops.c's `adjust_nursery` takes a result's digits off it, so
  that writes over big integers bring the next collection nearer. The collector sets the limit again when it
  runs.
- **`a09dc3288`** (tests only: `p6bigint_test.zig`, two rows in repr-test). The bound of `set_uint` and
  `set_int`; a write over a big integer queues the held one with a function, whole, and lowers the nursery's
  limit; a write over a small integer queues nothing; `MVM_alloc_safepoint` empties the list.

**The route, and why.** The review's route was to map libtommath's `MP_MALLOC`, `MP_REALLOC`, `MP_CALLOC` and
`MP_FREE` onto the VM's allocator in both build systems, so that the digits could go on the list as a plain
block. The typed entry was taken instead:

- `Configure.pl --has-libtommath` links the system's libtommath, whose allocator the VM cannot choose: the
  macro route would free its digits with `MVM_free` (`mi_free` under mimalloc) there. The typed entry frees
  the digits through `mp_clear`, which is libtommath's own free in every build, and the `mp_int` through
  `MVM_free`, which pairs with the `MVM_malloc` that made it.
- The macro route changes the allocator of every big integer in the VM (all of bigintops.c, serialization,
  the bundled library's internals) for the sake of one deferred free; the typed entry changes none: every
  other user of libtommath allocates and frees as it did.
- The macros need allocator functions that libtommath's own files can call: the VM's headers inside the
  3rdparty code, or new wrappers the library exports. The export set must stay as it is (3050). The typed
  entry adds one inline function and no export.
- No build system changes: neither `build.zig` nor the Perl Makefile is touched, so the plain Perl C build has
  nothing new to prove (it was not run).

**Which allocator each build uses.** `zig build`: mimalloc unless `-Dmimalloc=false`; off under `-Dasan`
(`mimallocChoice`, build/zig/options.zig). Perl `Configure.pl`: mimalloc by default when `<stdatomic.h>` works
(`MVM_USE_MIMALLOC` is defined in this build's `src/gen/config.h`, `fixes-deferred/perl/build.txt`). The
checks below ran the deferred free in both: `po-c-asan` without mimalloc; `po-c-base`, `po-o-base` and
`po-p-perl` with it.

**At exit.** An entry that still waits when the process ends stays reachable from the instance's list, as
every entry of that list always did: LeakSanitizer reports nothing. With `--full-cleanup`,
`MVM_vm_destroy_instance` runs `MVM_alloc_safepoint`, which frees each with its function: the probe's four
kinds at 1000 writes with `--full-cleanup` report nothing either
(`out-deferred/out-<kind>-1000-full-cleanup.txt`).

**Prefixes rebuilt** at `87cc76f7e` + the held-back line through `po-raw/build.sh` (`builds.tsv`, 20:59:55 to
21:03:14): `po-c-base` (47 s), `po-c-asan` (107 s), `po-o-base` (39 s); `moar --version`
"2026.11-775-g87cc76f7e". `a09dc3288` after it adds test files only, so the libraries are HEAD's.

**The ASan row again** (`stage.sh asan` on the rebuilt `po-c-asan`, full, 21:06:28-21:10:09, exit 0; before it
the programs part alone, the same twelve results). The state at `d362b00b2` is kept as
`asan/programs-immediate-free/` and `asan/suite-immediate-free/`; `asan/programs/` and `asan/suite/` are this
run. Twelve program runs (six programs, spesh and nospesh): each exit 0, no report, stdout the control's of
3.2. nqp built again in the scratch directory (exit 0, 47 s, no report); `make test` with LeakSanitizer on:
Files=150, Tests=13746, PASS, no report, the per-file verdicts those of 3.9 (`cmp`).

The probe (`asan/bigint-rebind/out-deferred/`, `summary.txt`), on `po-c-asan` with LeakSanitizer, nospesh:
kinds int, uint, copy, shrink at N = 1, 2, 1000: **each exit 0, no report**, the value read back that of the
earlier records; the four kinds at 1000 with `--full-cleanup`: the same; the four kinds at N = 1,000,000,
with and without `PROBE_ALLOCATE=1`: the same.

**The growth, measured** (`asan/bigint-rebind/growth.sh`; peak RSS in kB from `tools/bench/timev.py`, one run
a cell, nospesh, under `MemoryMax=10G`; at N = 1 every cell is 33,100 to 34,300). `PROBE_ALLOCATE=1` makes
each turn of the loop allocate an empty list as well; without it the loop allocates nothing on the collector's
heap. N = 1,000,000 writes over a big integer:

| Library | Loop allocates nothing: int, uint, copy, shrink | Loop also allocates: int, uint, copy, shrink |
|---|---|---|
| the leak (`po-f-base` of the gate, `cfff11084`; `growth-leak-cfff11084/`) | 332,760; 332,204; 97,676; 332,008 | 359,032; 359,372; 125,084; 359,356 |
| freed at once (`po-c-base` at `d362b00b2`; `growth-immediate-d362b00b2/`) | 33,660; 33,984; 33,844; 33,720 | 64,560; 64,680; 65,004; 64,548 |
| freed at a safe point, not counted (`po-c-base` at `ec1848876`; `growth-deferred-ec1848876/`) | 362,900; 362,832; 128,384; 362,924 | 159,952; 160,492; 90,500; 160,792 |
| freed at a safe point and counted (`po-c-base` at `87cc76f7e`, HEAD's library; `growth-counted-87cc76f7e/`) | **381,428; 381,420; 147,176; 381,100** | **79,276; 79,248; 77,064; 79,044** |

The list's length (`asan/bigint-rebind/list-length/`: the probe with `--full-cleanup` under gdb on HEAD's
`po-c-base`; the collections are counted at `MVM_profile_heap_take_snapshot`, which the coordinator calls once
in each just before it drains the list, the frees at `mp_clear`, which the probe's writers reach only through
the list):

| Loop, N = 1,000,000 | Collections before exit | Big integers freed in them | Still on the list at exit |
|---|---|---|---|
| allocates nothing: int, uint, copy, shrink | **1** each (the `say` after the loop is the first allocation that looks at the limit) | 999,999 each (shrink 1,000,000): **the list held them all when it ran** | 0 |
| also allocates: int, uint, shrink | 21 | 969,238 (shrink 969,239): about 46,150 a collection | 30,761 |
| also allocates: copy | 7 | 950,335: about 135,800 a collection | 49,664 |

At N = 1 and N = 1000 no cell reaches a collection; what was queued (0, and 999 or the shrink's 1000) is
freed when `--full-cleanup` destroys the instance (`counts-after-exit-began.tsv`, less the 5 or 4 big integers
of live objects).

What the numbers say, plainly:

- **A loop that writes over a big integer and allocates nothing on the collector's heap grows without bound,
  as the leak did**: about 330 bytes a write for `set_int` and `set_uint` (the leak's 300 and the list's
  entry), about 95 for `copy_to`. Nothing in such a loop reaches a safe point: this VM enters a collection
  from an allocation in the nursery or at another thread's request, and `set_int` can start none itself (its
  callers hold pointers that no collection may move under them). Counting the bytes does not change this: the
  limit it lowers is only looked at by the next allocation. The counted build's cells are 18.5 MB above the
  uncounted one's because the `say` after the loop then starts the process's first collection while the
  million still wait (one collection costs this probe 18.7 MB: `growth-counted-87cc76f7e/collection-cost.txt`).
  What waits is freed by that collection; the memory is held, not lost.
- **A loop that allocates anything is bounded by the counting**: the waiting bytes and the loop's own
  allocations together fill one nursery (16 MiB) between collections, about 46,150 big integers, 15 MB: the
  peak is 79 MB against 64.5 MB for the free at once and 160 MB without the counting (where only the loop's
  own lists brought a collection).
- Another thread's collection drains the list too (it is the instance's), so only a program in which no
  thread allocates is unbounded.

**The remedy that is proposed and not made** (the ruling: nothing large; stop and report if it is not small).
Two were weighed for the loop that allocates nothing:

1. *Write into the held `mp_int`* when the body already holds one with room (`mp_set_i64`, `mp_set_u64`;
   `mp_copy` in `copy_to` when the destination's `alloc` covers the source's `used`): about fifteen lines in
   P6bigint.c, no growth for int, uint and copy. It gives up the property the ruling bought, in part: a reader
   that races the write would see the `mp_int` half written (a wrong value; never freed memory, since nothing
   is freed or reallocated). The shrink loop (a small value over a big one, then a big one again) would still
   queue one `mp_int` a turn. Whether a torn value in a data race is acceptable is the author's ruling.
2. *Ask for a collection at the next sync point* when the waiting bytes pass the nursery's size: sound for
   every kind, but the VM has no way for a thread to ask this of itself: it needs a new state beside
   `gc_status` that the interpreter's sync points, the JIT's (`gc_sync_point`, emit.dasc) and both
   orchestrators (C and Zig) honour. Not small; not started.

Rakudo's `Int` binds its big-integer attribute once, when the object is made; the loop above needs
`nqp::bindattr_i`, `bindattr_u` or `bindattr` on a flattened big-integer attribute, again and again, in code
that allocates nothing.

**Seen while this was made, registered as OB238 (open, read only):** the race has a second half that a
deferred free does not close. A small value written over a big one is two 32-bit stores (flag, then value);
a reader that tested the flag before them and loads the pointer between them takes a word that is half flag
for an `mp_int`. It was so before any of these fixes.

**The checks** (`po-raw/evidence/fixes-deferred/`, `checks.sh` and `checks.log`; the gate's own directories
are left as they were, but for `po-p-perl`, below). The libraries are those of `87cc76f7e`; the unit rows and
the Perl build are HEAD's tree (`a09dc3288` + the held-back line).

| Check | Result |
|---|---|
| exports (`exports/`) | `po-o-base` equal to `po-c-base`, **3050** names each; each equal to `cstr-d82d6761b`'s list and to 3.1's; `po-c-asan` 2476, equal to 3.1's. No new exported name |
| `diff.sh --programs=p6opaque`, four settings, `po-c-base` against `po-o-base` (`diff/`, 21:10:34-21:14:58) | **exit 0**, identical, cross-read identical, spesh census identical |
| `diff.sh --programs=all`, four settings (21:14:58-21:27:16) | **exit 0**, identical, cross-read identical, spesh census identical |
| the census (`diff/census.txt`, `census-check.sh`) | the 27 census files of the base equal to the head's; no stderr file non-empty; every census file and every first output the same bytes as `cstr-d82d6761b`'s (none "NOT AS BEFORE") |
| `unit.sh`, four selections (`unit/`, 21:27:17-21:32:54) | each exit 0, 93/93 steps, **411/423** tests passed (12 skipped): repr-test 232 (230 and the two new rows), shim-test 14 (13 and the new one), gc-test 62 pass 5 skip, hash-str-test 103 pass 7 skip |
| `unit.sh`, the head selection with `-Doptimize=safe -Dstrip=false` (`unit-safe/`, to 21:34:36) | exit 0, 93/93 steps, 411/423, the same four counts |
| nqp `make test` (`maketest/`) | `po-o-base` and `po-c-base`: Files=150, Tests=13746, PASS; the verdict lists identical to each other and to 3.5's |
| Perl `Configure.pl --zig` in a copy of the source (`perl/`; `source-copy.sh`; the checkout is not cleaned) | `perl Configure.pl --zig=/usr/bin/zig --prefix=<MoarVM>/.superpowers/pb/po-p-perl && make -j12 install`: exit 0 (17 s, zig's cache warm); `MVM_USE_MIMALLOC` defined; the marker reads all five REPRs Zig; exports 3050, equal to `po-o-base`'s; nqp's stage0 prints 42 under it (`perl/stage0.txt`, and under the base pair); nqp `make test` Files=150, Tests=13746, PASS, verdicts identical to `po-o-base`'s |

The outputs of the two `diff.sh` runs stay in the scratch directory; `diff/` keeps the logs, the census and
each directory's `libmoar.log`, `load.log` and `sha256.txt`. `po-p-perl` was removed and built again by this
check: it is now the library of HEAD's tree (`moar --version` "2026.11": the copy has no git), not the gate's
of 3.8.

**What this does not do.** The gate is not resumed and the held-back line is not committed. The C reference
must run again on the new source before the gate's rows are (as section 4 says; the source has changed
again). The gate's other prefixes (`po-c-orcl`, `po-o-orcl`, `po-o-safe`, `po-o-dbgh`, `po-f-base`) are still
the library of `cfff11084`. Not rerun here: the `-Ddebug-helpers` unit row, the oracle, Rakudo's `make test`,
the spectest, the cleanup runs. The plain Perl C build was not run (no build file changed).

### 4.2 The last rulings: the free at once again (OB234), and the body as one word (OB238)

On 4.1's measurement the author ruled (2026-12-15): **OB234 goes back to the free at once**, the behaviour
of `9d6ce945b`, by `git revert` and no rewrite of history; and **OB238 is fixed now**: every transition of a
big integer's body is a single store, and the readers read the word once, C and Zig alike.

Seven commits on `zig-p6opaque`, after the pointer `e258f07a1`:

- **`c853263d2`** reverts `a09dc3288` (the unit rows), **`a9b1c57f2`** reverts `87cc76f7e` (the nursery
  accounting), **`52d07eb51`** reverts `c4e847233` (the free at a safe point). One conflict, in `set_uint`:
  the bound stays `<=` (OB237's `ec1848876` is not reverted).
- **`8b47532f1`** (P6bigint.c, a comment). `free_held_big_integer` says that it frees at once by the author's
  ruling, that a racing reader can then read freed memory, and the measured reason: freed at a safe point, a
  loop that allocates nothing grew by about 330 bytes a write without bound, and the only general cure, a
  collection the thread asks of itself, is not small.
- **`19ac7e214`** (OB238; moar.h, P6bigint.h, P6bigint.c, bigintops.c, interp.c, P6opaque.c, debugserver.c,
  emit.dasc; layout.zig, spesh.zig, dump.zig). Below.
- **`59a1c0a37`** (tests: `p6bigint_test.zig`, three rows in repr-test).
- **`01d8fc6c9`** (OB238; P6bigint.h, P6bigint.c). The two inline stores of a small integer and of a pointer
  compute the word and store it, with no local body: inlined into `MVM_interp_run`, which calls `setjmp`, the
  local drew five `-Wclobbered` warnings from gcc (found by compiling the changed files with gcc, below).

**What the reverts dropped and what was kept.** Dropped: the safe-point list's `free_function` and
`MVM_free_at_safepoint_with_function` (alloc.h), the Zig twin's field and its unit row (moar.zig), the
accounting of waiting bytes against the nursery, and `a09dc3288`'s row of the queueing. Kept: OB237's bound
(`ec1848876`, never reverted), and `a09dc3288`'s first row (the bound of `set_uint` and `set_int`), which the
revert took with its neighbour and `59a1c0a37` brings back as it was. New in its place: a row that a write
over a big integer, by `set_int`, `set_uint` and `copy_to`, leaves nothing on the safe-point list and the
nursery's limit where it was. The tree after the three reverts is `9d6ce945b`'s for these files, but for the
bound.

**The use after free under a race is known and accepted** (the ruling): a reader that took the body's pointer
before a write can read the `mp_int` that the write then frees. The records of what decided it are 4.1's
tables (`asan/bigint-rebind/growth-*/`, `list-length/`). One thing is better than at `9d6ce945b`: the new
value is now stored before the held one is freed (`write_over_body`), so a reader that comes after the store
never finds the freed pointer in the body; only one that loaded the body before the store is exposed.

**OB238: one store.** A body is a flag and a 32-bit value, or a pointer whose low half lies where the flag
does. A small value over a big one was two stores (flag, then value) and a reader tested the flag and then
loaded the pointer, two loads: between them a reader could take a word that is half flag for an `mp_int`.

- *The primitive.* `MVM_store_relaxed` and `MVM_load_relaxed`, new in moar.h beside `MVM_trycas`:
  `atomic_store_explicit` and `atomic_load_explicit` with `memory_order_relaxed` under C11 atomics (what the
  zig build sets, and the Perl build's default when `<stdatomic.h>` works), `AO_store` and `AO_load` under
  libatomic_ops. `MVM_store`, the primitive the VM
  has, was not taken: it is a full barrier (`xchg` on x86), `set_int` is on the path of every box that is
  not specialised, and what is wanted is a word that is never torn, not an order. The relaxed forms are the
  same atomic store without the barrier. No build of the port uses the libatomic_ops arm, so the five
  changed C files were compiled with gcc in a copy of the source configured both ways (`perl Configure.pl
  --no-c11-atomics --no-mimalloc`, and the defaults; gcc 16.2.1; `fixes-single-store/gcc/`): each compiles
  with no warning at `01d8fc6c9`; neither was linked or run.
- *The layout.* `MVM_p6bigint_body_store` and `MVM_p6bigint_body_load` (P6bigint.h, inline) move a whole body
  through the word that holds the flag and the pointer. With 64-bit pointers that word is the body (either
  byte order: the 64-bit big-endian layout puts the flag where the pointer's low half is). With 32-bit
  pointers the body is two words, the flag and the pointer sharing the first, the value the second: a small
  value is stored before its flag, so a reader that finds the flag finds a value that was stored as one, and
  a reader that finds a pointer does not look at the second word. Not built here (no 32-bit target).
- *The writers* (every C writer of a body): P6bigint.c's `initialize`, `set_int`, `set_uint`, `copy_to`,
  `MVM_p6bigint_store_as_mp_int`, `MVM_p6bigint_store_uint64_as_mp_int` and `deserialize` (which now also
  makes the big integer whole before the body is given it: the body pointed at one not yet read, and after
  a failed read at one already freed); bigintops.c's `store_int64_result`, `store_bigint_result`,
  `MVM_bigint_from_str` and `MVM_bigint_from_bigint`; interp.c's `sp_fastbox_bi`, `_bu`, `_bi_ic`, `_bu_ic`
  and the results of `sp_add_I`, `sp_sub_I`, `sp_mul_I`.
- *The readers that now load once:* P6bigint.c's `get_int`, `get_uint`, `copy_to` (its source), `serialize`,
  `unmanaged_size`; `MVM_p6bigint_get_int64` and `MVM_p6bigint_get_uint64`, which a caller reaches after it
  found a big integer and which now answer for a small one too; interp.c's `sp_p6oget_bi`, `sp_p6oget_bu`,
  `sp_bool_I`; the x64 emitter's same three (the qword is loaded once, the flag is its low half, the value
  its high half); P6opaque.c's spesh hook (the fold of a known object's unbox, signed and unsigned) and its
  dump; the debug server's attribute read; `MVM_bigint_from_bigint`'s source.
- *Zig.* Two Zig readers read the halves apart: spesh.zig's `bigIntegerUnboxDecision` (the same fold) and
  dump.zig. Both now read through `loadBigIntegerBody` (layout.zig): one `@atomicLoad` of the word,
  `.monotonic`, the answer made from it. No Zig code writes a body.
- *Left, and why.* **bigintops.c's operations** still test an operand's flag and then load its pointer or
  value (23 tests of the flag, through `force_bigint` and the operation macros): the arithmetic core, wide,
  and not among the paths named for this fix. A reader there that races a small value written over a big
  one can still take a torn pointer; it is the same race whose use after free is accepted above. Each
  operation can take its operands through `MVM_p6bigint_body_load` at entry. `gc_free` and `gc_cleanup`
  read a dead object's body. Two-load readers of a flag and a value (interp.c's and the emitter's `sp_add_I`,
  `sp_sub_I`, `sp_mul_I`; the expression template of `sp_p6oget_bi`): a race gives a wrong value, never a
  pointer. The emitter's own stores of a small integer are two, into an object it has just made.
- *Seen in the build* (`fixes-single-store/disassembly/`): in `po-c-base` at `01d8fc6c9`, `set_int` loads the held body
  with one `mov (%r14),%rbx`, stores the new one with one `mov %r12,(%r14)` and then frees; `initialize`,
  `copy_to`, `set_uint` and `deserialize` store the same way; `MVM_p6bigint_get_int64` loads once
  (`notes.txt` has each address). gcc's `set_int` has the same one load and one store (`gcc/set_int-*.s`).
- *The unit rows.* After each write the body's eight bytes are a whole small integer or a whole pointer;
  the Zig load answers what the fields say; the two getters answer for a small integer. A row with a second
  thread watching the word was tried and is not kept: against a writer made to store the two halves apart
  it found nothing in 600,000 writes (the stores are adjacent), so it could not have failed.

**Prefixes rebuilt** at `01d8fc6c9` + the held-back line through `po-raw/build.sh` (`builds.tsv`,
23:30:49 to 23:32:14): `po-c-asan` (108 s), `po-c-base` (46 s), `po-o-base` (39 s); `moar --version` "2026.11-784-g01d8fc6c9", HEAD's library. (The three were first built and the
checks first run at `59a1c0a37`, all passing; the gcc warning then changed the two stores, and everything
below was run again on the final source. The rows of 22:52:55 to 22:54:21 in `builds.tsv` are that first
build.)

**The ASan row again** (`stage.sh asan` on the rebuilt `po-c-asan`: the full stage, 23:32:14-23:35:54, exit 0,
its programs' summary kept as `fixes-single-store/asan-full-stage-programs-summary.tsv`; then the programs
part alone, 23:35:55-23:38:30, exit 0). The deferred state of 4.1 is kept as `asan/programs-deferred-free/` and
`asan/suite-deferred-free/`; `asan/suite/` is this full stage and `asan/programs/` the programs part. Twelve
program runs (six programs, spesh and nospesh), both times: each exit 0, no report, stdout the control's of
3.2. nqp built again in the scratch directory (exit 0, 48 s, no report); `make test` with LeakSanitizer on: Files=150, Tests=13746, PASS, no report, the per-file
verdicts those of 3.9 (`cmp`).

The probe (`asan/bigint-rebind/out-single-store/`, `summary.txt`), on `po-c-asan` with LeakSanitizer,
nospesh: kinds int, uint, copy, shrink at N = 1, 2, 1000, and the four at 1000 with `--full-cleanup`: **each
exit 0, no report** (no leak, no second free, no read of freed memory in one thread), the values those of the
earlier records.

The growth, once more on HEAD's `po-c-base` (`asan/bigint-rebind/growth-single-store/`; peak RSS in kB at
N = 1,000,000): with nothing allocated in the loop, int 33,788, uint 33,884, copy 33,652, shrink 33,244 (at
one write: 34,108, 33,968, 33,788, 33,716): **flat**, where the free at a safe point stood at about 381,000
(the copy 147,000) and the leak at about 332,000 (the copy 98,000), 4.1's table. With an allocation in the
loop: 64,864, 64,860, 62,880, 64,796, as the free at once of that table (about 64,500 to 65,000).

**The checks** (`po-raw/evidence/fixes-single-store/`, `checks.sh` and `checks.log`; the gate's own
directories are left as they were, but for `po-p-perl`). They began at 23:38 on 2026-12-15 and ended at 00:05
on 2026-12-16. Libraries, unit rows and the Perl build are all
HEAD's tree (`01d8fc6c9` + the held-back line).

| Check | Result |
|---|---|
| exports (`exports/`) | `po-o-base` equal to `po-c-base`, **3050** names each; each equal to `cstr-d82d6761b`'s list and to 3.1's; `po-c-asan` 2476, equal to 3.1's. No new exported name |
| `diff.sh --programs=p6opaque`, four settings, `po-c-base` against `po-o-base` (`diff/`, 23:38:33-23:42:55) | **exit 0**, identical, cross-read identical, spesh census identical |
| `diff.sh --programs=all`, four settings (23:42:55-23:55:04) | **exit 0**, identical, cross-read identical, spesh census identical |
| the census (`diff/census.txt`, `census-check.sh`) | the 27 census files of the base equal to the head's; no stderr file non-empty; every census file and every first output the same bytes as `cstr-d82d6761b`'s (none "NOT AS BEFORE") |
| `unit.sh`, four selections (`unit/`, 23:55:04-23:59:55) | each exit 0, 93/93 steps, **411/423** tests passed (12 skipped): repr-test 233 (230 and the three rows), shim-test 13, gc-test 62 pass 5 skip, hash-str-test 103 pass 7 skip |
| `unit.sh`, the head selection with `-Doptimize=safe -Dstrip=false` (`unit-safe/`, 23:59:55-00:02:08) | exit 0, 93/93 steps, 411/423, the same four counts |
| nqp `make test` (`maketest/`) | `po-o-base` and `po-c-base`: Files=150, Tests=13746, PASS; the verdict lists identical to each other and to 3.5's |
| Perl `Configure.pl --zig` in a copy of the source (`perl/`; `source-copy.sh`; the checkout is not touched) | `perl Configure.pl --zig=/usr/bin/zig --prefix=<MoarVM>/.superpowers/pb/po-p-perl && make -j12 install`: exit 0 (18 s); `MVM_USE_MIMALLOC` defined; the marker reads all five REPRs Zig; exports 3050, equal to `po-o-base`'s; nqp's stage0 prints 42 under it (`perl/stage0.txt`, and under the base pair); nqp `make test` Files=150, Tests=13746, PASS, verdicts identical to `po-o-base`'s |

The outputs of the two `diff.sh` runs stay in the scratch directory; `diff/` keeps the logs, the census and
each directory's `libmoar.log`, `load.log` and `sha256.txt`. `po-p-perl` was removed and built again by this
check, as in 4.1: it is the library of HEAD's tree (`moar --version` "2026.11": the copy has no git).

**What this does not do.** The gate is not resumed and the held-back line is not committed. The C reference
must run again on the new source before the gate's rows are: the shared C changed again, and this time the
interpreter's and the x64 emitter's reads of a big integer with it. The gate's other prefixes (`po-c-orcl`,
`po-o-orcl`, `po-o-safe`, `po-o-dbgh`, `po-f-base`) are still the library of `cfff11084`. Not rerun here: the
`-Ddebug-helpers` unit row, the oracle, Rakudo's `make test`, the spectest, the cleanup runs, the cost row
(never run), a whole build with libatomic_ops, a 32-bit build.

### 4.3 After the review of 4.2: release and acquire, one read of each operand, no expression template (OB238)

The review of 4.2's commits found nothing critical (the body's word, the emitter, the reverts and the
records held). The author ruled three of its findings fixed now (2026-12-16): **I1**, the store publishes a
new `mp_int` with no release; **I2**, bigintops.c's operations still read the flag and the pointer apart;
**M1**, the expression JIT's template of `sp_p6oget_bi` still loads the flag and the value apart. Not ruled,
and left as they are: M2 (no NULL test in `gc_free` and `gc_cleanup`), M3 (a row for `deserialize`'s old
failure path), M4, M5, M6 and M7.

Three commits on `zig-p6opaque`, after the pointer `2c796653a`:

- **`b981f199a`** (I1; moar.h, P6bigint.h, layout.zig). `MVM_store_release` and `MVM_load_acquire` replace
  `MVM_store_relaxed` and `MVM_load_relaxed` in moar.h, which had no other user and are gone:
  `atomic_store_explicit(..., memory_order_release)` and `atomic_load_explicit(..., memory_order_acquire)`
  under C11 atomics, `AO_store_release` and `AO_load_acquire` under libatomic_ops. The four store helpers and
  the load helper of P6bigint.h use them; the Zig load (`loadBigIntegerBody`) is `@atomicLoad(.acquire)`. A
  write of a big integer makes the `mp_int` and its digits and then stores the pointer: with the release and
  the acquire a reader that loads the pointer sees those writes too, on a machine that does not keep the
  order of stores (ARM64, POWER) and whatever the compiler moves. The comment on the 32-bit layout now says
  what the order gives there: the value is stored before the flag, the flag's store is the release, and a
  reader whose acquire load finds that flag sees the value (the value's own word is a plain store and load).
- **`f5457bcd1`** (I2; bigintops.c). Below.
- **`2683329be`** (M1; core_templates.expr, macro.expr). Below.

**The x86-64 code** (`fixes-acquire/disassembly/`: `compare.sh`, `compare.txt`, `notes.txt`; round 3's
disassemblies in `round3/`). On x86-64 a release store and an acquire load are the plain moves the relaxed
ones were: no `lock`, `mfence` or `xchg` with memory comes with them, in either compiler. The instructions
are not all where they were.

| Compiler, code | Against round 3 (`01d8fc6c9`), the addresses masked |
|---|---|
| clang (`po-c-base`), P6bigint.c's functions: `set_int`, `set_uint`, `copy_to`, `initialize`, `deserialize`, the getters | **identical** (963 lines); each store of a body one plain `mov`, each load one plain `mov` |
| clang, `MVM_interp_run` (`sp_p6oget_bi`, `sp_p6oget_bu`, `sp_bool_I`, the fast boxes, `sp_add_I`) | **not identical**: 55 hunks, 363 lines of diff in 22,155 (`clang-interp-run.diff`); none of them a barrier instruction |
| gcc 16.2.1, `P6bigint.o` (C11 atomics, not linked) | `set_int` and `set_uint` each have two adjacent instructions in the other order (the load of the held body and a reload of the local); the rest identical |
| gcc, `interp.o` | 33 lines of diff in 22,087: register choices and the order of a few moves; the file's two `lock` instructions are there in both rounds |

`checks.sh`'s step asks for identity and so ends with exit 1; the difference in clang's `MVM_interp_run`
has two causes, taken apart by a build of each commit in a copy of the source
(`disassembly/i1-alone/notes.txt`; the copy's build of `01d8fc6c9` gives round 3's `MVM_interp_run`):

- **The release and the acquire alone** (`b981f199a`): P6bigint.c's functions identical; `MVM_interp_run`
  differs in 23 hunks (229 lines of diff). No instruction that reads or writes a body changed:
  `sp_p6oget_bi` and `sp_p6oget_bu` are still one `mov` of the word, `cmp $0xffffffff` of its low half and
  `sar $0x20`; `sp_bool_I` one `mov`, `cmp`, `shr $0x20`. What changed is where clang puts the blocks:
  with the relaxed load each arm of those ops ended in its own copy of the store of the result and the
  dispatch of the next op, with the acquire load the arms jump to one copy. The small integer's arm of
  `sp_p6oget_bi` is now load, `cmp`, `jne`, `sar`, `jmp`: one direct jump more than in round 3. The other
  hunks move blocks or change padding. So for `sp_p6oget_bi` "unchanged" holds for what is loaded and how,
  not for the bytes.
- **I2** (`f5457bcd1`): the library is linked with LTO, and `MVM_bigint_bool`, `MVM_bigint_to_num` and
  `MVM_bigint_is_big` are inlined into `MVM_interp_run`; where round 3 had `cmpl $0xffffffff,(%rax)` and
  then a load of the value at `0x4(%rax)` there is one `mov` of the word.

The interpreter's `sp_` ops run only where the JIT has not compiled the frame; the emitter's code for
them is `19ac7e214`'s, not touched here. No timing was taken.

**I2: the operations read each operand once.** Each operation of bigintops.c copies each operand's body
once (`load_bigint_body`: `MVM_p6bigint_body_load`, the acquire load, of the body `get_bigint_body` gives)
and points its `ba`, `bb` (and `bc` in expmod) at the copy; the flag it tests and the pointer or value it
then uses are of one load. The sites:

| Site | Where the copy is taken | Allocation after it |
|---|---|---|
| `force_bigint` | takes a caller's copy, never a body in an object (all 26 calls) | none |
| `BIGINT_IS_NEGATIVE` | takes `MVM_bigint_shr`'s copy; it also read the pointer before it tested the flag | none |
| `adjust_nursery` | one load of the result's body | none |
| `MVM_bigint_abs`, `_neg` (`MVM_BIGINT_UNARY_OP`) | after the allocation, where the body was read | none |
| `MVM_bigint_lcm` (`MVM_BIGINT_BINARY_OP`) | after the allocation | none |
| `MVM_bigint_fallback_add`, `_sub`, `_mul` | at entry, of the two bodies in objects that the interpreter and the emitter give them | none |
| `MVM_bigint_add`, `_sub`, `_mul` (`MVM_BIGINT_BINARY_OP_SIMPLE`) | at entry | the result, in `MVMROOT2(tc, a, b)`; the second read of both bodies after it is gone |
| `MVM_bigint_or`, `_xor`, `_and` (`MVM_BIGINT_BINARY_OP_2`), `MVM_bigint_gcd`, `MVM_bigint_mod` | after the allocation | none |
| `MVM_bigint_cmp`, `_to_num`, `_div_num`, `_is_prime`, `_is_big`, `MVM_bigint_bool` | at entry | none |
| `MVM_bigint_div` | the divisor at entry; the dividend after the allocation, where it was first read | the result, in `MVMROOT2(tc, a, b)`; the divisor's second read after it is gone |
| `MVM_bigint_pow` | at entry | the results, each after the last use of the copies |
| `MVM_bigint_shl`, `_shr`, `_not` | after the allocation | none |
| `MVM_bigint_expmod` | `a`, `b`, `c` at entry | the result, in `MVMROOT3(tc, a, b, c)` (the three `mp_int` pointers were already held across it) |
| `MVM_bigint_to_str` | at entry | the string, after the last use |
| `MVM_bigint_rand` | the bound at entry | the result, in `MVMROOT2(tc, type, b)` |
| `MVM_bigint_from_bigint` | after the allocation (since `19ac7e214`; now through `load_bigint_body`) | none |

A copy holds nothing that the GC moves (the `mp_int` is malloced), so it is good across an allocation as long
as the operand is rooted, which keeps its `mp_int` from `gc_free`; each of the five regions above roots it.
**The copy is taken where the function first read the operand, not before every allocation:** the ruling's
"once before any allocation" is kept as once, and before the allocation wherever the function read the body
there; where it first read the body after the allocation the copy is taken there, so that the order of the
errors is what it was (an operand that is a type object is refused after the result is allocated, as
before, and `MVM_bigint_div` still gives a type object back for a divisor of one before it reads the
dividend) and the copy is not held across a collection for nothing. No behaviour changes in one thread.

**The audit** (`fixes-acquire/readers.txt`: every `MVM_BIGINT_IS_BIG`, every test of the flag and every other
way to a body in src/ and src/zig, at `2683329be`). **No reader of a live body tests the flag and then loads
the pointer.** Left:

- `gc_free` and `gc_cleanup` (P6bigint.c) read the flag and then the pointer from the body in the object:
  the object is dead or its owner is being freed, and no other thread has it. Known and not ruled (M2):
  neither tests for a NULL pointer, so a body that is still zero (an object allocated and never given a
  value, as a deserialization stub whose read threw before the store) is a NULL `mp_int` there and
  `mp_clear` reads through it. Read, not run.
- The arm for two small integers of `sp_add_I`, `sp_sub_I`, `sp_mul_I` (interp.c and the x64 emitter): the
  flag and then the value, two 32-bit loads of each operand. A write between them gives a wrong value,
  never a pointer; for a big operand both call the fallback function, which copies each body once.
- The emitter's two stores of a small integer into an object it has just made.
- The Zig readers (spesh.zig, dump.zig) read a copy since `19ac7e214`; nothing else in src/zig reads a body
  but the unit rows.

What a racing reader can still meet is OB234's, accepted: the `mp_int` its copy points at freed by a write.

**M1: the template is removed.** The expressions have no shift, so a template cannot take the two halves
of one loaded word. The two ways left were a template that calls `MVM_p6bigint_get_int64` for every unbox,
and no template. No template is the cleaner: an op without one is compiled by the x64 emitter, whose code
for `sp_p6oget_bi` loads the word once, tests its low half, shifts for the value and calls the function
only for a big integer (`19ac7e214`), so the small integer's arm stays inline; `sp_p6oget_bu` never had a
template and is compiled the same way, and the two ops are now alike. A call for every unbox would have
made the expression JIT's unbox of a small integer slower than the emitter's. The macro
`^bigint_is_smallint` had no other user and went with it. The expression JIT is off unless
`MVM_JIT_EXPR_ENABLE` is set. It still builds: both template compilers ran (the Zig one in every prefix
build and unit run below, the Perl one in the gcc compile, whose `src/jit/expr.o` includes the generated
`core_templates.h`). It ran (`fixes-acquire/exprjit/`):

- nqp's `make test` with `MVM_JIT_EXPR_ENABLE=1` on `po-o-base` (the driver's scrub of `MVM_*` taken out
  for this one variable): Files=150, Tests=13746, PASS, the verdicts those of the run without it.
- `unbox-big.raku` (an `Int` unboxed to a native `int` in a loop: small values, big integers that fit
  64 bits, one that does not and is refused), under Rakudo on `po-o-base` and `po-c-base`, with
  `MVM_SPESH_BLOCKING=1`, with the expression JIT and without: each exit 0, the four outputs identical.
  With the expression JIT the spesh log has 3,526 expression trees and, for the frame's `sp_p6oget_bi`,
  "expr bail: Cannot get template for: sp_p6oget_bi": the op goes to the emitter, as meant.
- **A crash that is not of this round, found by this check (OB239, open, not ruled).**
  `tools/bench/repr/p6opaque-box.nqp` with `MVM_SPESH_BLOCKING=1 MVM_JIT_EXPR_ENABLE=1` dies with SIGSEGV
  after 529 of its 719 lines (exit 0 without the variable; the 529 lines are the same). The same exit 139
  after the same 529 lines in every library tried: `po-o-base` and `po-c-base` at `2683329be`, builds of
  `b981f199a` and `01d8fc6c9` in copies, `po-f-base` (`cfff11084`, every REPR in C), `po-r-base`
  (`9db531de3`), `po-b-base` (`0db6c385c`), the known-bugs campaign's `kbt-c4` and `kbt-zz` (`584e20e69`),
  `kb1-c4` (`7e465eaca`) and the ported-bugs interlude's `pb2-c4` (`e866e80ad`). In that run's spesh log no
  line has `sp_p6oget_bi` or `sp_p6oget_bu`. The line that does not come is the reads of a type object
  whose box target is a P6bigint attribute; the fault is the load of the body in P6bigint.c's `get_int`,
  called from JIT-compiled code with a data pointer that is no address. The candidate, read and not
  reduced: the expression templates of `unbox_i` and `unbox_u` (upstream's text) call the REPR's
  `get_int` and `get_uint` with no test that the object is concrete, which the interpreter and the other
  JIT path make. Two small programs for it did not die. `exprjit/crash.txt`; nothing was changed for it.

**Prefixes rebuilt** at `2683329be` + the held-back line through `po-raw/build.sh` (`builds.tsv`, 09:17:19 to
09:19:46 on 2026-12-16): `po-c-asan` 108 s, `po-c-base` 49 s, `po-o-base` 38 s, each exit 0; `moar --version`
"2026.11-788-g2683329be", HEAD's library.

**The ASan row again** (`stage.sh asan`, the full stage, on the rebuilt `po-c-asan`: 09:19:46 to 09:23:25,
exit 0). Round 3's run is kept as `asan/programs-single-store/` and `asan/suite-single-store/`;
`asan/programs/` and `asan/suite/` are this run. Twelve program runs (six programs, spesh and nospesh): each
exit 0, no report, stdout the control's of 3.2. nqp built again in the scratch directory (exit 0, 47 s, no
report); `make test` with LeakSanitizer on: Files=150, Tests=13746, PASS, no report, the per-file verdicts
those of 3.9 (`cmp`).

The probe (`asan/bigint-rebind/out-acquire/`, `summary.txt`), on `po-c-asan` with LeakSanitizer, nospesh:
kinds int, uint, copy, shrink at N = 1, 2, 1000, and the four at 1000 with `--full-cleanup`: **each exit 0,
no report**, the values those of the earlier records.

**The checks** (`po-raw/evidence/fixes-acquire/`, `checks.sh` and `checks.log`, 09:23:28 to 09:49:21 and
09:55:49 to 09:56:14 on 2026-12-16; the gate's own directories are left as they were, but for `po-p-perl`).
Libraries, unit rows and the Perl build are all HEAD's tree (`2683329be` + the held-back line).

| Check | Result |
|---|---|
| the comparison of the disassemblies (`disassembly/`) | above: P6bigint.c's functions identical under clang; `MVM_interp_run` not, the loads the same plain moves |
| exports (`exports/`) | `po-o-base` equal to `po-c-base`, **3050** names each; each equal to `cstr-d82d6761b`'s list and to 3.1's; `po-c-asan` 2476, equal to 3.1's. No new exported name |
| `diff.sh --programs=p6opaque`, four settings, `po-c-base` against `po-o-base` (`diff/`, 09:23:28 to 09:27:49) | **exit 0**, identical, cross-read identical, spesh census identical |
| `diff.sh --programs=all`, four settings (09:27:49 to 09:39:58) | **exit 0**, identical, cross-read identical, spesh census identical |
| the census (`diff/census.txt`, `census-check.sh`) | the 27 census files of the base equal to the head's; no stderr file non-empty; every census file and every first output the same bytes as `cstr-d82d6761b`'s (none "NOT AS BEFORE") |
| `unit.sh`, four selections (`unit/`, 09:39:58 to 09:44:49) | each exit 0, 93/93 steps, **411/423** tests passed (12 skipped): repr-test 233, shim-test 13, gc-test 62 pass 5 skip, hash-str-test 103 pass 7 skip |
| `unit.sh`, the head selection with `-Doptimize=safe -Dstrip=false` (`unit-safe/`, 09:44:49 to 09:46:31) | exit 0, 93/93 steps, 411/423, the same four counts |
| nqp `make test` (`maketest/`) | `po-o-base` and `po-c-base`: Files=150, Tests=13746, PASS; the verdict lists identical to each other and to 3.5's |
| the expression JIT (`exprjit/`; 09:47:06 to 09:47:28, and again with the unbox loop 09:55:49 to 09:56:14) | nqp `make test` with `MVM_JIT_EXPR_ENABLE=1` on `po-o-base`: Files=150, Tests=13746, PASS, verdicts identical to the run without it; `unbox-big.raku` on both base prefixes: the four outputs identical; `p6opaque-box.nqp` dies with it, as in every older library (OB239, above). The first run of the step ended with exit 1 for that crash; the step now records it and does not decide on it |
| Perl `Configure.pl --zig` in a copy of the source (`perl/`; `source-copy.sh`; the checkout is not touched) | `perl Configure.pl --zig=/usr/bin/zig --prefix=<MoarVM>/.superpowers/pb/po-p-perl && make -j12 install`: exit 0 (17 s); `MVM_USE_MIMALLOC` defined; the marker reads all five REPRs Zig; exports 3050, equal to `po-o-base`'s; nqp's stage0 prints 42 under it (`perl/stage0.txt`, and under the base pair); nqp `make test` Files=150, Tests=13746, PASS, verdicts identical to `po-o-base`'s |
| gcc 16.2.1 compile of the changed C in a copy of the source (`gcc/`, `gcc-compile.sh`, `summary.txt`), not linked | under C11 atomics (`perl Configure.pl`) and under libatomic_ops (`--no-c11-atomics --no-mimalloc`): P6bigint.o, bigintops.o, interp.o, P6opaque.o, debugserver.o and jit/expr.o each compile with `-Wall -Wextra -Werror`, **0 warnings** in both (`-Wextra` turns `-Wclobbered` on: `gcc -Q --help=warnings`); no `lock`, `mfence` or `xchg` with memory in P6bigint.o or bigintops.o in either |

No unit row is added: in one thread nothing changes, and a row with a second thread has no power (4.2). The
outputs of the two `diff.sh` runs stay in the scratch directory; `diff/` keeps the logs, the census and each
directory's `libmoar.log`, `load.log` and `sha256.txt`. `po-p-perl` was removed and built again by this
check: it is the library of HEAD's tree (`moar --version` "2026.11": the copy has no git).

**What this does not do.** The gate is not resumed and the held-back line is not committed. The C reference
must run again on the new source before the gate's rows are: since `cfff11084` the shared C has changed in
P6bigint.c, bigintops.c, the interpreter, the x64 emitter and the expression templates. The gate's other
prefixes (`po-c-orcl`, `po-o-orcl`, `po-o-safe`, `po-o-dbgh`, `po-f-base`) are still the library of
`cfff11084`. Not rerun here: the `-Ddebug-helpers` unit row, the oracle, Rakudo's `make test`, the spectest
(with or without the expression JIT), the cleanup runs, the cost row (never run), a whole build with
libatomic_ops, a 32-bit build, any build for ARM64 or POWER (where the release and the acquire matter).
OB239 is recorded and not touched.

### 4.4 After the review of 4.3: one load in the small arms of `sp_add_I`, `sp_sub_I`, `sp_mul_I`; 64-bit only (OB238)

The review of 4.3's three commits found nothing critical: the three are correct. The author ruled on
2026-12-16:

- **I-a, fixed now.** The arm for two small integers of `sp_add_I`, `sp_sub_I` and `sp_mul_I` still read each
  operand's flag and then its value, two 32-bit loads, in the interpreter and in the x64 emitter (4.3 listed
  them as left): a racing write gives a wrong value.
- **Project ruling: the hand-enabled JIT needs no attention.** In this tree that is the expression JIT
  (`MVM_JIT_EXPR_ENABLE`, `src/jit/*.expr`). OB239 is out of scope and its code is left alone; no check runs
  under the variable any more (none does below); `2683329be` stays as it is. The default x64 JIT
  (`emit.dasc`, `graph.c`) is in scope.
- **Project ruling: 32-bit is dropped.** New and touched code is for 64-bit pointers only.
- Not ruled, and left: the review's other minors (`check-jit-tools.sh`, the cross-compile, the throw of
  `MVM_bigint_pow` with the thread blocked, the wording of the template's comment).

Two commits on `zig-p6opaque`, after the pointer `b9077e9ce`:

- **`5ba35fe37`** (I-a; interp.c, emit.dasc). The interpreter's three ops copy each operand's body with
  `MVM_p6bigint_body_load` (`a_held_body`, `b_held_body`) and test the flags and compute from the copies. The
  emitter loads each body as one qword (the first operand into TMP4, the second into TMP3, which nothing
  else in the arm holds), compares the low half with the flag, shifts right by 32 for the value, and does
  the 32-bit `add`, `sub` or `imul` on the two registers. It is the same 32-bit operation on the same two
  values as the one with a memory operand was, so the overflow flag that `jo` sends to the slow path is set
  as before. The slow path is not changed: after the allocation it takes both operands again from their
  registers (the allocation can move them), each from the body it holds (the replaced one, if there is
  one), and passes the bodies in the objects to `MVM_bigint_fallback_add`, `_sub` or `_mul`, which copies
  each once (`f5457bcd1`).
- **`817a08d33`** (32-bit dropped; P6bigint.h, layout.zig). The arms for 32-bit pointers of
  `MVM_p6bigint_body_store`, `_load` and `_store_small` are removed (`_store_big` had none), with the
  comment's paragraph on that layout, and the same line of the Zig `loadBigIntegerBody`. Where they were:
  `_Static_assert(sizeof(MVMP6bigintBody) == sizeof(AO_t) && sizeof(void *) == 8, ...)`, the form moar.c
  has for `ALIGNOF` (the `MVM_STATIC_ASSERT` of jit/expr.h is a typedef of one name and is the expression
  JIT's header), and in Zig a `comptime` assertion that `usize` is the size of the body. Nothing changes
  in a 64-bit build, since the arms were compiled out: P6bigint.c's functions are the same instructions
  (below). **No bytecode shape changes:** no op, operand or specialised instruction is added, removed or
  resized. The struct's own `MVM_PTR_SIZE > 4` (which half is the flag on a big-endian machine) is upstream's
  and not touched; no other 32-bit code was looked for.

**The audit** (`fixes-fast-arms/readers.txt`, which replaces `fixes-acquire/readers.txt`: every
`MVM_BIGINT_IS_BIG`, every test of the flag and every other way to a body in src/ and src/zig, at
`817a08d33`). **No reader of a live body tests the flag and then loads the pointer or the value.** Left:
`gc_free` and `gc_cleanup` (P6bigint.c), on an object that is dead or whose owner is being freed and that no
other thread has (their missing NULL test, the first review's M2, is still not ruled: read, not run); and
the emitter's stores of a small integer into an object it has just made, which are not reads.

**The emitter's new code** (`fixes-fast-arms/disassembly/`, `emitter-arm.sh`: `arith.raku` under `po-c-base`
with `MVM_SPESH_BLOCKING=1` and `MVM_JIT_DUMP_BYTECODE=1`; the first JIT-compiled specialisation of
`Int`'s `infix:<+>`, `infix:<->` and `infix:<*>` that holds the op, disassembled whole
(`emitter-after-add.s` and the two others) and the op's code cut out (`emitter-after-add-arm.s`; the same
of the library before the change in `emitter-before-2683329be-*`). `rcx` and `rdx` are the two operands
(each already moved to its replaced body, if it has one), `0x20` is the offset of the big integer in an
`Int`:

| Before (`2683329be`), `infix:<+>` | After (`817a08d33`) |
|---|---|
| `mov 0x20(%rcx),%r9d` | `mov 0x20(%rcx),%r9` |
| `cmp $0xffffffff,%r9d` | `cmp $0xffffffff,%r9d` |
| `jne` slow path | `jne` slow path |
| `mov 0x20(%rdx),%r9d` | `mov 0x20(%rdx),%r8` |
| `cmp $0xffffffff,%r9d` | `cmp $0xffffffff,%r8d` |
| `jne` slow path | `jne` slow path |
| `mov 0x24(%rcx),%r9d` | `shr $0x20,%r9` |
| `add 0x24(%rdx),%r9d` | `shr $0x20,%r8` |
|  | `add %r8d,%r9d` |
| `jo` slow path | `jo` slow path |

Four loads of 32 bits became two of 64. `infix:<->` has `sub %r8d,%r9d` and `infix:<*>` has
`imul %r8d,%r9d` in the place of the `add`. With the addresses masked no other instruction of the three
frames differs from before (each frame is 3 bytes longer: 571, 571 and 572 bytes for 568, 568 and 569;
after the code comes the frame's table of addresses, which objdump prints as instructions and which is
other addresses in every run). What follows the `jo` is as it was: the test for the cache's range on `r9d`, the
cached object or the allocation and the two 32-bit stores into the new object, and at the slow path's
label the allocation, both operands taken again from their registers, and the call of the fallback. No
`lock`, `mfence` or `xchg` in the op's code. 517 frames were dumped; the three were found by the spesh log
of the same run (`emitter-after.txt`).

**The interpreter and the rest of the library** (`disassembly/compare.sh`, `compare.txt`, against round
4's disassemblies in `round4/`):

| Compiler, code | Against round 4 (`2683329be`), the addresses masked |
|---|---|
| clang (`po-c-base`), P6bigint.c's functions: `set_int`, `set_uint`, `copy_to`, `initialize`, `deserialize`, the getters | **identical** (963 lines): taking the 32-bit arms out changed no instruction |
| clang, `MVM_interp_run` | 6,364 lines of diff in 22,187 (`clang-interp-run.diff`): the function's stack frame changed size (`sub $0x628,%rsp` is now `sub $0x618,%rsp`) and clang gave several registers other jobs, so most of the difference is displacements and register names all over the function, and the whole diff says little. The three ops were read instead (next rows) |
| clang, `sp_add_I`, `sp_sub_I`, `sp_mul_I` in `MVM_interp_run` (`interp-sp_add_I-po-c-base.s` and the two others; round 4's in `round4/`) | each: round 4 had four 32-bit reads of the operands' bodies (`cmpl $0xffffffff,-0x18(%rax,%rbx,1)` and the same of the other operand, then `movslq -0x14(...)` of each value); now two 64-bit loads (`mov -0x18(%rcx,%r14,1),%rcx`, `mov -0x18(%rax,%r14,1),%rax`), then `cmp $0xffffffff,%ecx`, `cmp $0xffffffff,%edx` (a copy of `eax`), `sar $0x20` of each, and `add`, `sub` or `imul` on the two registers, with the same test that the 64-bit result fits 32 bits after it. No `lock`, `mfence` or `xchg` with memory. The slow path's block before the call of the fallback is the same instructions with other registers |
| gcc 16.2.1, `P6bigint.o` (C11 atomics, not linked) | **identical** |
| gcc, `interp.o` | 15,748 lines of diff in 22,089 (`gcc-interp.diff`), for the same reason: the frame is `sub $0x720,%rsp` for `sub $0x710,%rsp`, and 10,133 of the lines have a displacement from `rsp`. The file's two `lock` instructions are there in both rounds; none is new |

`compare.sh` asks for identity and so ends with exit 1, as expected for `MVM_interp_run`.

**The probe** (`fixes-fast-arms/arith/`: `arith.raku`, `run.sh`). `Int + Int`, `Int - Int` and
`Int * Int` under Rakudo (`rakudo-m` with the prefix's library first and precompilation off): the
specialiser lowers them to the three ops for `Int`, the only type with an integer cache here. 57 pairs of
operands and 7 values taken twice as both operands, each computed 3,000 times in each of two passes and
each result compared with the pair's first: two small integers with a result in the cache's range (-1 to
14), just outside it, anywhere in 32 bits, and overflowing 32 bits into a big integer (2147483647 + 1,
-2147483648 - 1, 46341 * 46341, 65536 * 32768, -2147483648 * -1, 65536 * -32768 which just fits); a big
operand on the left, on the right and on both sides; a big result that is small again
(2**64 - 2**64, 2**31 - 1); then a running value that goes from small to big and back with the result
written over an operand, and three long sums. 133 lines of output. Run on the libraries before the change
(`out-before-2683329be/`, the prefixes of 4.3) and after (`out-after/`):

| Library | Setting | Before the change (`2683329be`) | After (`817a08d33`) |
|---|---|---|---|
| `po-c-base`, `po-o-base` | spesh, JIT (`MVM_SPESH_BLOCKING=1`) | exit 0, 133 lines, "changed 0" on every line | exit 0, the same bytes |
| `po-c-base`, `po-o-base` | spesh, JIT, the default (no variable) | exit 0, the same bytes | exit 0, the same bytes |
| `po-c-base`, `po-o-base` | spesh, no JIT (`MVM_SPESH_BLOCKING=1 MVM_JIT_DISABLE=1`) | exit 0, the same bytes | exit 0, the same bytes |
| `po-c-base`, `po-o-base` | no spesh (`MVM_SPESH_DISABLE=1`) | exit 0, the same bytes | exit 0, the same bytes |
| `po-c-base`, `po-o-base` | spesh, JIT, with `MVM_SPESH_LOG` | exit 0, the same bytes | exit 0, the same bytes |

**All twenty outputs are the same 133 lines** (sha256 `196e63453e978c6e...`; `before-after.txt`: each of the ten
outputs after identical to the one before), with no line whose count of changed results is not 0 and no
byte on stderr. The spesh log of the fifth run says the ops were there and compiled: after the change, in
either library, 15 `sp_add_I`, 12 `sp_sub_I` and 9 `sp_mul_I` instructions in the log, in the
specialisations of `arith`, `running`, the mainline's blocks and `Int`'s `infix:<+>`, `infix:<->` and
`infix:<*>`; the nine specialisations that hold one of the ops after optimisation are all JIT-compiled ("JIT
was successful"), none refused. So the blocking run goes through the emitter's new code for small and
small, for the overflow (the `jo` to the slow path) and for big operands (the `jne`), the no-JIT run through
the interpreter's three ops, and the no-spesh run through `MVM_bigint_add`, `_sub` and `_mul`.

**Prefixes rebuilt** at `817a08d33` + the held-back line through `po-raw/build.sh` (`builds.tsv`, 11:22:24 to
11:23:49 on 2026-12-16): `po-c-asan` 108 s, `po-c-base` 46 s, `po-o-base` 39 s, each exit 0; `moar --version`
"2026.11-791-g817a08d33", HEAD's library. (The row of `po-o-base` at 11:19:49, "2026.11-789-gb9077e9ce", is a
trial build of the working tree before the two commits; the prefix was built again.)

**The ASan row again** (`stage.sh asan`, the full stage, on the rebuilt `po-c-asan`: 11:23:49 to 11:27:28,
exit 0). Round 4's run is kept as `asan/programs-acquire/` and `asan/suite-acquire/`; `asan/programs/` and
`asan/suite/` are this run. Twelve program runs (six programs, spesh and nospesh): each exit 0, no report,
stdout the control's of 3.2. nqp built again in the scratch directory (exit 0, 47 s, no report); `make test`
with LeakSanitizer on: Files=150, Tests=13746, PASS, no report, the per-file verdicts those of 3.9 (`cmp`). No
report file after the stage.

The probe of the rebinds (`asan/bigint-rebind/out-fast-arms/`, `summary.txt`), on `po-c-asan` with
LeakSanitizer, nospesh: kinds int, uint, copy, shrink at N = 1, 2, 1000, and the four at 1000 with
`--full-cleanup`: **each exit 0, no report**, the values those of the earlier records.

**The checks** (`po-raw/evidence/fixes-fast-arms/`, `checks.sh` and `checks.log`, 11:27:31 to 11:55:27 on
2026-12-16; the gate's own directories are left as they were, but for `po-p-perl`). Libraries, unit rows
and the Perl build are all HEAD's tree (`817a08d33` + the held-back line). None runs with
`MVM_JIT_EXPR_ENABLE`.

| Check | Result |
|---|---|
| exports (`exports/`) | `po-o-base` equal to `po-c-base`, **3050** names each; each equal to `cstr-d82d6761b`'s list and to 3.1's; `po-c-asan` 2476, equal to 3.1's. No new exported name |
| `diff.sh --programs=p6opaque`, four settings, `po-c-base` against `po-o-base` (`diff/`, 11:27:31 to 11:31:50) | **exit 0**, identical, cross-read identical, spesh census identical |
| `diff.sh --programs=all`, four settings (11:31:50 to 11:44:53) | **exit 0**, identical, cross-read identical, spesh census identical |
| the census (`diff/census.txt`, `census-check.sh`) | the 27 census files of the base equal to the head's; no stderr file non-empty; every census file and every first output the same bytes as `cstr-d82d6761b`'s (none "NOT AS BEFORE") |
| `unit.sh`, four selections (`unit/`, 11:44:53 to 11:49:43) | each exit 0, 93/93 steps, **411/423** tests passed (12 skipped): repr-test 233, shim-test 13, gc-test 62 pass 5 skip, hash-str-test 103 pass 7 skip |
| `unit.sh`, the head selection with `-Doptimize=safe -Dstrip=false` (`unit-safe/`, 11:49:43 to 11:51:26) | exit 0, 93/93 steps, 411/423, the same four counts |
| nqp `make test` (`maketest/`) | `po-o-base` and `po-c-base`: Files=150, Tests=13746, PASS; the verdict lists identical to each other and to 3.5's |
| the add, sub and mul probe (`arith/`, 11:53:00 to 11:53:25) | above: ten outputs, each identical to the one before the change |
| Perl `Configure.pl --zig` in a copy of the source (`perl/`; `source-copy.sh`; the checkout is not touched) | `perl Configure.pl --zig=/usr/bin/zig --prefix=<MoarVM>/.superpowers/pb/po-p-perl && make -j12 install`: exit 0 (19 s); `MVM_USE_MIMALLOC` defined; the marker reads all five REPRs Zig; exports 3050, equal to `po-o-base`'s; nqp's stage0 prints 42 under it (`perl/stage0.txt`, and under the base pair); nqp `make test` Files=150, Tests=13746, PASS, verdicts identical to `po-o-base`'s |
| gcc 16.2.1 compile of the changed C in a copy of the source (`gcc/`, `gcc-compile.sh`, `summary.txt`), not linked | under C11 atomics (`perl Configure.pl`) and under libatomic_ops (`--no-c11-atomics --no-mimalloc`), with `-Werror` put before the Makefile's `-Wall -Wextra` (which turns `-Wclobbered` on: `gcc -Q --help=warnings`): P6bigint.o, bigintops.o, interp.o, P6opaque.o, debugserver.o and jit/x64/emit.o (emit.c made again from emit.dasc) each compile, exit 0, **0 warnings** in both; the `_Static_assert` holds in both; no `lock`, `mfence` or `xchg` with memory in P6bigint.o or bigintops.o in either |
| the disassemblies (`disassembly/`, 11:55:20 to 11:55:27; `compare.sh` again after its window on the three ops was widened) | above: the emitter's code for the three ops; P6bigint.c's functions identical under clang and gcc; the interpreter's three ops with two 64-bit loads for four 32-bit reads |

No unit row is added: in one thread nothing changes (the probe above is the check of that), and a row with
a second thread has no power (4.2). The outputs of the two `diff.sh` runs stay in the scratch directory;
`diff/` keeps the logs, the census and each directory's `libmoar.log`, `load.log` and `sha256.txt`.
`po-p-perl` was removed and built again by this check: it is the library of HEAD's tree (`moar --version`
"2026.11": the copy has no git).

**What this does not do.** The gate is not resumed and the held-back line is not committed. The C reference
must run again on the new source before the gate's rows are: since `cfff11084` the shared C has changed in
P6bigint.c and P6bigint.h, bigintops.c, the interpreter, the x64 emitter and the expression templates. The
gate's other prefixes (`po-c-orcl`, `po-o-orcl`, `po-o-safe`, `po-o-dbgh`, `po-f-base`) are still the library
of `cfff11084`. Not rerun here: the `-Ddebug-helpers` unit row, the oracle, Rakudo's `make test`, the
spectest, the cleanup runs, the cost row (never run), a whole build with libatomic_ops, any build for ARM64
or POWER (where the release and the acquire matter). No timing of the three ops was taken. A 32-bit build
is no longer a thing to run: the header refuses it. Nothing runs under the expression JIT, by the ruling.

## 5. Gate, second pass at `817a08d33`

```
Date:      2026-12-16 (CET)
MoarVM:    zig-p6opaque at 6ac64ec3b and later commits that change the traces pointer only (2cc11ddcd, ...);
           the library's source is the C reference's, 817a08d33 (po-interlude.md section 4, fifth run):
           `git diff --stat 817a08d33 HEAD -- . ':!traces'` is empty. The tree: the held-back line in
           build/sources.list (R11), uncommitted
Sides:     as section 1: control po-c-base (P6opaque in C), head po-o-base (P6opaque in Zig), the same tree
Roast:     9d4a9873ce59181809ab05b9b60995bbcb9d1430 (fetched 2026-12-16 12:00:05 CET; po-raw/cref5/spectest-roast.txt)
Runner:    /tmp/claude-1000/tune-zig-prefix/bin/nqp-m, <rakudo>/rakudo-m; nqp aedc16465, Rakudo 96e42c25eb.
           Both runners take --full-cleanup as a VM option (rakudo src/vm/moar/runner/main.c 47, 328; nqp's
           41, 239): `rakudo-m --full-cleanup -e 'say 42'` on po-o-base prints 42, exit 0
Scripts:   section 1's; stage.sh and valgrind.sh with PO_EVIDENCE_NAME=evidence2
Raw:       po-raw/evidence2/<stage>/ (master.log), po-raw/cost/
```

Every row of spec 4.1 is run again: the shared C changed under both sides after the first pass (section 4),
so its results describe a different tree. The first pass (sections 1-4) is kept as it was written.

### 5.1 The prefixes

`stage.sh builds`, 12:00:12-12:07:20 (`evidence2/builds/`), at 6ac64ec3b + the held-back line, through
`po-raw/build.sh` (`PB_BUILD_MAX_LOAD=12`):

| Prefix | Options | Exit | Time | 1-min load before |
|---|---|---:|---:|---:|
| `po-c-base` | control | 0 | 47 s | 0.13 |
| `po-c-orcl` | control, `-Dgc-debug=1` | 0 | 48 s | 0.77 |
| `po-c-asan` | control, `-Dasan=true` | 0 | 107 s | 1.12 |
| `po-o-base` | head | 0 | 39 s | 1.41 |
| `po-o-orcl` | head, `-Dgc-debug=1` | 0 | 41 s | 1.26 |
| `po-o-safe` | head, `-Doptimize=safe -Dstrip=false` | 0 | 68 s | 1.21 |
| `po-o-dbgh` | head, `-Ddebug-helpers=true` | 0 | 39 s | 1.61 |
| `po-f-base` | `-Dzig-reprs=false` | 0 | 39 s | 1.34 |

Each `moar --version` "2026.11-792-g6ac64ec3b", JIT; each boots nqp (`say(42)`; `po-c-asan` through
`kba-zz`'s nqp-m). The marker (`marker.py`): `po-c-base` VMArray, P6int, P6num, P6str Zig, P6opaque C;
`po-o-base` and `po-o-dbgh` all five Zig; `po-f-base` all five C. Unlike the first pass (`evidence/exports/
marker.txt`), `evidence2/` has no `marker.txt`: of these readings only `po-c-base`'s and `po-o-base`'s are saved
(`evidence2/perl/build.txt`, read at the Perl build row).

### 5.2 The export set

`stage.sh exports` (`evidence2/exports/`): `po-o-base` 3050 = `po-c-base` 3050; `po-o-orcl` 3052 = `po-c-orcl`
3052 (`MVM_gc_debug_find_region`, `MVM_gc_debug_log_collection`); `po-o-safe` and `po-f-base` 3050 =
`po-c-base`; `po-o-dbgh` 3051 = `po-o-base` + `MVM_dump_p6opaque`; `po-c-asan` 2476. Every list is
byte-identical to the first pass's (3.1), and the four that 3.1 held to it (`po-c-base`, `po-o-base`,
`po-o-dbgh`, `po-f-base`; `exports.txt`) to `cstr-d82d6761b`'s. **Pass condition: equal. Pass.**

### 5.3 The differential and the census

`stage.sh diff`, 12:53:14-13:15:24 (`evidence2/diff/`): `diff.sh --base=po-c-base --head=po-o-base
--settings="spesh nospesh spesh-async nojit"`, three runs a side:

| Set | Exit | Result |
|---|---:|---|
| `--programs=p6opaque` (12:53-12:59) | 0 | identical; cross-read identical; spesh census identical (attrs 1480, autoviv 60, box 523, mixin 196, errors 119 lines); the four settings print the same lines |
| `--programs=all` (12:59-13:15) | 0 | identical (diff-nqp 11128, diff-raku 2497, serial 205, devirt 10, p6int 2684, p6num 551, p6str 195, p6-raku 956, p6-serial 178 lines); cross-read identical; spesh census identical |

`census.txt` (`census-check.sh`): the 27 census files of the base equal to the head's; no stderr file
non-empty; all 174 census files and first outputs the same bytes as `cstr-d82d6761b`'s. As in 3.2 the outputs
stay untracked; `diff/` keeps the logs, the census and each set's `libmoar.log`, `load.log`, `sha256.txt`.
**Pass condition: exit 0 for both sets; the census equal. Pass.**

### 5.4 The unit tests, on `-Doptimize=safe`, and the dump's unit test

`stage.sh unit`, 13:15:42-13:24:18 (`evidence2/unit/`), `po-raw/unit.sh` in the checkout's tree (2cc11ddcd +
the held-back line; `commit.txt`):

| Run | Selection | Options | Exit | Build Summary | repr-test |
|---|---|---|---|---|---|
| `four/` | `false` | | 0 | 93/93 steps; 411/423 tests passed (12 skipped) | 233 pass |
| `four/` | control | | 0 | the same | 233 pass |
| `four/` | head | | 0 | the same | 233 pass |
| `four/` | `P6opaque` | | 0 | the same | 233 pass |
| `safe/` | head | `-Doptimize=safe -Dstrip=false` | 0 | the same, no panic | 233 pass |
| `dbgh/` | head | `-Ddebug-helpers=true` | 0 | 93/93 steps; 415/427 tests passed (12 skipped) | 237 pass |

gc-test 62 pass, 5 skip; shim-test 13; hash-str-test 103 pass, 7 skip, in every run. repr-test has three tests
more than in 3.3: the unit rows of 59a1c0a37 (P6bigint's bound, its free at once and its one-word body; OB237,
OB234, OB238). **Pass conditions: every step passes; the dump's test passes. Pass (both rows).**

### 5.5 The collector oracle

`stage.sh oracle`, 13:24:35-13:40:12 (`evidence2/oracle/`): `po-raw/oracle-driver.sh`, group a, `po-c-orcl`
against `po-o-orcl` (both `-Dgc-debug=1`), as 3.4:

| Volume | Set | Tier | Exit | Seconds | Load before | Log lines | Raw logs (base-1 against head-1) |
|---|---|---|---|---|---|---|---|
| 10,000 | plain | 1 | 0 | 36 | 1.40 | 55 | same |
| 10,000 | plain | 2 | 0 | 36 | 1.40 | 55 | same |
| 10,000 | bad | 1 | 0 | 37 | 1.29 | 55 | same |
| 10,000 | bad | 2 | 0 | 37 | 1.27 | 55 | same |
| 100,000 | plain | 1 | 0 | 196 | 1.33 | 361 | same |
| 100,000 | plain | 2 | 0 | 198 | 1.40 | 361 | same |
| 100,000 | bad | 1 | 0 | 198 | 1.02 | 362 | same |
| 100,000 | bad | 2 | 0 | 199 | 1.06 | 362 | same |

**Pass condition: exit 0. Pass, 8 of 8.**

### 5.6 nqp and Rakudo `make test`

`stage.sh maketest`, 13:40:19-13:48:16 (`evidence2/maketest/`), `po-raw/maketest-driver.sh` (`MemoryMax=10G`,
the mapped libmoar.so probed before each run):

| Project | Prefix | Exit | Time | Load | Files / tests | Result |
|---|---|---|---|---|---|---|
| nqp | po-c-base | 0 | 17 s | 1.15 | 150 / 13746 | PASS |
| nqp | po-o-base | 0 | 17 s | 1.01 | 150 / 13746 | PASS |
| rakudo | po-c-base | 2 | 157 s | 1.00 | 600 / 11182 | FAIL (1 file) |
| rakudo | po-o-base | 2 | 165 s | 1.01 | 600 / 11182 | FAIL (1 file) |

The per-file verdict lists are byte-identical between the sides (nqp 150, rakudo 600) and to 3.5's; Rakudo's one
failing file on both is `t/04-nativecall/02-simple-args.t` 17-18, TODO passed `xx-fixed-in-rakuast.rakutest`
71-72 on both. **Pass condition: the control's per-file verdicts. Pass.**

### 5.7 The spectest

Roast fetched at 13:48:29 and detached at `origin/master`: **9d4a9873ce59181809ab05b9b60995bbcb9d1430**
(`evidence2/spectest-roast.txt`; unchanged since the fifth C reference run); all six runs on it. `stage.sh
spectest`, 13:48:38-14:35:59: `po-raw/spectest-driver.sh`, `PO_SPECTEST_ORDER="base head head base base head"`,
base `po-c-base`, head `po-o-base`, as 3.6 (peak 5.94-6.22 GB, `oom` and `oom_kill` 0 in every run; the
1-minute load waited below 2.0; no `raku` or `moar` process before any run):

| Run | Side | Start | Load before (1, 5, 15) | Exit | Files / tests | Failing files | Wall | Peak RSS |
|---|---|---|---|---|---|---|---|---|
| 1 | base | 13:49:38 | 1.75 3.72 3.16 | 2 | 1365 / 138712 | S03-sequence/misc.t | 358.41 s | 791,752 kB |
| 2 | head | 13:57:40 | 1.85 12.31 9.40 | 2 | 1365 / 138712 | S03-sequence/misc.t | 362.43 s | 786,508 kB |
| 3 | head | 14:05:47 | 1.82 14.04 13.11 | 2 | 1365 / 138712 | S03-sequence/misc.t | 361.93 s | 794,396 kB |
| 4 | base | 14:13:53 | 1.77 14.37 15.34 | 2 | 1365 / 138712 | S03-sequence/misc.t | 357.07 s | 783,204 kB |
| 5 | base | 14:21:55 | 1.78 14.07 16.44 | 2 | 1365 / 138712 | S03-sequence/misc.t | 359.11 s | 786,896 kB |
| 6 | head | 14:29:57 | 1.85 14.04 17.04 | 2 | 1365 / 138712 | S03-sequence/misc.t | 360.31 s | 791,112 kB |

- **The six verdict lists are byte-identical** (`lists-summary.txt`) and equal to the first pass's run 1 and to
  the fifth C reference run's. No file fails on one side only, so none was run again.
- `S03-sequence/misc.t` (planned 33, ran 32), the known newer-roast-than-Rakudo file, every run; TODO passed
  `S02-types/native.rakudo.moar` 50, every run.
- One SIGSEGV per run in `coredumpctl` (13:54:56, 14:03:03, 14:11:09, 14:19:11, 14:27:13, 14:35:19), each the
  NativeCall test's own `rakudo -e 'use NativeCall; sub strdup(int64) ...` child, on both sides alike.
- Wall medians: base 358.41 s, head 361.93 s (head/base 1.010); peak RSS 1.005; user 1.016, system 1.013
  (`analysis.txt`; not a timing comparison: the runs after the first start with the 5- and 15-minute loads
  high from the run before).

**Pass condition: zero new failures against the control. Pass.**

### 5.8 The full-cleanup runs

`stage.sh cleanup`, 14:36:37-14:39:49 (`evidence2/cleanup/`; the stage waited for the load to fall under 2.0
after the spectest), as 3.7: `tools/bench/gc/cleanup.sh --runs=20`, then `--stress --runs=20`, on `po-c-base` and
`po-o-base`:

| Side | Programs | Total | Exit | Load before |
|---|---|---:|---:|---:|
| po-c-base | plain | 60/60 | 0 | 1.18 |
| po-o-base | plain | 60/60 | 0 | 1.06 |
| po-c-base | `--stress` | 60/60 | 0 | 1.12 |
| po-o-base | `--stress` | 60/60 | 0 | 1.08 |

(running.nqp, blocked.nqp and three.nqp, 20 runs each per row.) No run failed; OB61's signature was not seen,
0 of 120 a side. **Pass condition: every run passes, apart from OB61's signature. Pass.**

### 5.9 The Perl `Configure.pl --zig` build

`stage.sh perl`, 14:40:05-14:41:40 (`evidence2/perl/`): a copy of the source (HEAD 0dd2f68e3 + the held-back
line, `source-copy.txt`) in the scratch directory, `po-p-perl` removed first, then `perl Configure.pl
--zig=/usr/bin/zig --prefix=.superpowers/pb/po-p-perl && make -j12 install` under `MemoryMax=10G`: exit 0, 18 s;
the copy removed after; the checkout not touched. `ZIG_BUILD_FLAGS` without `-Dzig-reprs` (the default
selection, which with the held-back line holds P6opaque).

| Check | Result |
|---|---|
| `moar --version` | `This is MoarVM version 2026.11 built with JIT support` (the copy has no git) |
| `nqp-m -e 'say(42)'` | `42` |
| `MVM_zig_repr_ops` | all five Zig, as `po-o-base` (`po-c-base`: P6opaque C) |
| Exports | 3050, equal to `po-o-base`'s (diff exit 0) |
| nqp `make test` | Files=150, Tests=13746, PASS; per-file verdicts identical to `po-o-base`'s of 5.6 |

**Pass condition: builds, and the same results as the zig build's head. Pass.**

### 5.10 ASan with LeakSanitizer on the control

`stage.sh asan`, 14:42:19-14:45:59 (`evidence2/asan/`), as 3.9, in a fresh scratch work tree (`<scratch>` =
the job's scratch directory `e2/`):

- **nqp's suite** (`suite/`): nqp `aedc16465` built against `po-c-asan` (exit 0, 48 s, no report); its `make test`
  with `ASAN_OPTIONS=detect_leaks=1:allocator_may_return_null=1:exitcode=66`: Files=150, Tests=13746, PASS, **no
  report**.
- **The p6opaque programs** (`programs/`; `probe.txt`: both runners map `po-c-asan`'s libmoar.so), LeakSanitizer
  on, spesh and nospesh:

| Program | spesh | nospesh | stdout (against 5.3's control output) | Reports |
|---|---|---|---|---|
| p6opaque-attrs | exit 0 | exit 0 | same | none |
| p6opaque-autoviv | exit 0 | exit 0 | same | none |
| p6opaque-box | exit 0 | exit 0 | same | none |
| p6opaque-mixin | exit 0 | exit 0 | same | none |
| p6opaque-serial | exit 0 | exit 0 | same | none |
| p6opaque-errors | exit 0 | exit 0 | same | none |

OB234's and OB235's leaks of 3.9 are gone (section 4's fixes); nothing else is reported. **Pass condition: no
report other than those recorded on the C reference. Pass: no report at all.**

### 5.11 The safe head under valgrind, in podman

`po-raw/evidence/valgrind.sh evidence2/valgrind build nqp run` (`PO_EVIDENCE_NAME=evidence2`; the container
recipe of `kb-valgrind.md`, `kb-valgrind-raw/kbv-*.sh` unchanged, image `localhost/kbv-ubuntu2404`, valgrind
3.22.0). The host's `po-o-safe` links the host's C library and mimalloc, so the two sides are built in the
container from `git archive` of HEAD 53703febc with the held-back line applied as a patch
(`held-back-line.patch`), `-Doptimize=safe` and kbv-build.sh's `-Dmimalloc=false -Dstrip=false`:

| Prefix | Selection | Build | nqp aedc16465 | Rakudo 96e42c25eb |
|---|---|---|---|---|
| `po-c-vsaf` | control (P6opaque C) | exit 0, 68 s | exit 0, 22 s | exit 0, 268 s |
| `po-o-vsaf` | head (P6opaque Zig) | exit 0, 67 s | exit 0, 22 s | exit 0, 269 s |

`moar --version` "2026.11-795-g53703febc" on both (`builds.tsv`). Each p6opaque program, spesh
(`MVM_SPESH_BLOCKING=1`) and nospesh (`MVM_SPESH_DISABLE=1`), each side, the runner given `--full-cleanup` (both
runners take it, section 5's header), valgrind `--leak-check=full --error-exitcode=99 --smc-check=all-non-file
--partial-loads-ok=no` (kbv-run.sh's line), 14:59:07-15:23:27, the load under 2.0 before each (`summary.tsv`,
one `.vg` report each):

| Program | Setting | Control: exit, errors, in use at exit | Head: exit, errors, in use at exit | stdout |
|---|---|---|---|---|
| attrs | spesh | 0, 0, 0 bytes | 0, 0, 0 bytes | same, both |
| attrs | nospesh | 0, 0, 0 bytes | 0, 0, 0 bytes | same, both |
| autoviv | spesh | 99, 1 (possibly lost), 2,384 bytes in 8 blocks | 99, 1 (possibly lost), 2,688 bytes in 9 blocks | same, both |
| autoviv | nospesh | 99, 1 (possibly lost), 2,688 bytes in 9 blocks | 99, 1 (possibly lost), 2,688 bytes in 9 blocks | same, both |
| box | spesh | 0, 0, 0 bytes | 0, 0, 0 bytes | same, both |
| box | nospesh | 0, 0, 0 bytes | 0, 0, 0 bytes | same, both |
| mixin | spesh | 0, 0, 0 bytes | 0, 0, 0 bytes | same, both |
| mixin | nospesh | 0, 0, 0 bytes | 0, 0, 0 bytes | same, both |
| serial | spesh | 0, 0, 0 bytes | 0, 0, 0 bytes | same, both |
| serial | nospesh | 0, 0, 0 bytes | 0, 0, 0 bytes | same, both |
| errors | spesh | 0, 0, 0 bytes | 0, 0, 0 bytes | same, both |
| errors | nospesh | 0, 0, 0 bytes | 0, 0, 0 bytes | same, both |

**No invalid read or write, no use of an uninitialised value, no mismatched or invalid free in any of the 24
reports** (none of valgrind's error kinds but the leak). Every run but autoviv frees every block ("All heap blocks
were freed"). autoviv's one error, on both sides, is a leak kind `--leak-check=full` counts as an error: a
loss record of blocks "possibly lost", allocated by glibc's `allocate_dtv` in `pthread_create` from
`uv_thread_create` from `MVM_thread_run` (threads.c 186): the TLS vectors of the program's own threads
(`nqp::threadrun`, four at a time, `p6opaque-autoviv.nqp` 290-295), not P6opaque.

**The one-block difference (spesh, 8 against 9).** A short hunt (spec 4.2), its hypothesis written first
(`valgrind/autoviv-repeat/hypothesis.txt`): H1, the count varies run to run on both sides with thread timing.
Test: three more runs a side, alternating (`autoviv-repeat/run.sh`, `summary.tsv`): control 9, 9, 7 blocks,
head 7, 8, 9 blocks, the same loss record and stack in every run, every stdout the control's. **H1 confirmed**:
the counts overlap, 7 to 9 on each side; not a difference of the head.

**Pass condition: no invalid read or write; leaks as the control's. Pass** (no invalid access; the same leak,
the same stack, counts within the same run-to-run range).

### 5.12 The cost row (recorded; no bar)

The method is 3.C's, fixed before its data. Since then, before the first cost run: the iteration counts were
calibrated (`po-raw/cost/calibrate.sh`; `calibration-run1.txt` with the planned counts, `calibration.txt` with the
counts set: one run a kind on `po-c-base`, nospesh, CPU 1). `autoviv_type` 20M took 0.67 s, `autoviv_obj` 8M 0.57 s,
`alloc` 20M 1.05 s, `but` 200,000 3.68 s, so they were set to 60M, 28M, 40M and 120,000; the calibration run with
them: attr_o_bind 2.15 s, attr_o_read 2.29, autoviv_type 2.10, autoviv_obj 1.96, alloc 1.96, does 1.21, but 2.22.
`po-c-nsml` and `po-o-nsml` (`-Dnursery-size=524288`, the control and head selections) were built at 15:27-15:28
(`po-raw/builds.tsv`; exit 0, boot, marker P6opaque C and Zig; the boot and marker readings were not saved,
`builds.tsv` holds the build rows only).

**Instructions** (`po-raw/cost/instructions.sh <...>/cost/instructions 3`, 15:28:48-15:40:45; `instructions.tsv`,
`settings.log` with each library's sha256; 384 runs, failed_runs 0): user-space instructions of the whole
process, median of three runs a side (each side's min and max are within 0.04 % of its median in every row but the
starts, up to 0.09 %, and `does` spesh on the head, 0.11 %), in millions:

| Kind | nospesh control (M) | nospesh head (M) | nospesh head/control | spesh control (M) | spesh head (M) | spesh head/control |
|---|---:|---:|---:|---:|---:|---:|
| startup_nqp | 117.0 | 117.1 | 1.0008 | 156.0 | 156.0 | 0.9999 |
| startup_raku | 794.4 | 794.4 | 1.0000 | 826.6 | 827.3 | 1.0008 |
| attr_i8_read | 33,165.9 | 33,014.9 | 0.9954 | 19,324.6 | 19,174.4 | 0.9922 |
| attr_i8_bind | 34,992.0 | 35,218.9 | 1.0065 | 19,940.6 | 20,165.5 | 1.0113 |
| attr_i16_read | 29,682.7 | 29,496.0 | 0.9937 | 18,237.6 | 18,051.7 | 0.9898 |
| attr_i16_bind | 31,186.8 | 31,310.3 | 1.0040 | 18,750.9 | 18,875.0 | 1.0066 |
| attr_i32_read | 34,191.0 | 33,958.2 | 0.9932 | 23,486.6 | 23,254.7 | 0.9901 |
| attr_i32_bind | 35,599.6 | 35,656.8 | 1.0016 | 23,968.4 | 24,026.6 | 1.0024 |
| attr_i64_read | 31,792.8 | 31,566.9 | 0.9929 | 23,487.8 | 23,263.1 | 0.9904 |
| attr_i64_bind | 32,882.5 | 32,887.5 | 1.0002 | 23,866.9 | 23,867.3 | 1.0000 |
| attr_u8_read | 34,152.3 | 33,853.6 | 0.9913 | 23,120.5 | 22,820.4 | 0.9870 |
| attr_u8_bind | 34,059.9 | 34,009.0 | 0.9985 | 23,387.7 | 23,337.9 | 0.9979 |
| attr_u16_read | 34,603.4 | 34,325.5 | 0.9920 | 25,778.3 | 25,498.2 | 0.9891 |
| attr_u16_bind | 34,526.9 | 34,446.0 | 0.9977 | 25,997.0 | 25,916.6 | 0.9969 |
| attr_u32_read | 32,426.9 | 32,162.1 | 0.9918 | 25,145.7 | 24,881.6 | 0.9895 |
| attr_u32_bind | 32,360.3 | 32,263.3 | 0.9970 | 25,330.0 | 25,231.0 | 0.9961 |
| attr_u64_read | 34,981.1 | 34,692.6 | 0.9918 | 27,920.5 | 27,632.3 | 0.9897 |
| attr_u64_bind | 34,916.0 | 34,787.1 | 0.9963 | 28,099.8 | 27,971.9 | 0.9954 |
| attr_n32_read | 33,066.9 | 32,804.6 | 0.9921 | 27,830.0 | 27,569.3 | 0.9906 |
| attr_n32_bind | 34,285.8 | 34,139.7 | 0.9957 | 28,112.5 | 27,967.5 | 0.9948 |
| attr_n64_read | 34,949.9 | 34,669.6 | 0.9920 | 29,893.8 | 29,613.6 | 0.9906 |
| attr_n64_bind | 36,126.1 | 35,957.5 | 0.9953 | 30,167.2 | 29,999.5 | 0.9944 |
| attr_s_read | 37,847.2 | 37,296.3 | 0.9854 | 28,369.3 | 27,819.3 | 0.9806 |
| attr_s_bind | 36,556.3 | 36,208.3 | 0.9905 | 28,287.0 | 27,936.9 | 0.9876 |
| attr_o_read | 34,554.3 | 34,554.1 | 1.0000 | 21,751.2 | 21,751.0 | 1.0000 |
| attr_o_bind | 31,830.7 | 31,830.8 | 1.0000 | 22,202.4 | 22,202.3 | 1.0000 |
| autoviv_type | 32,247.0 | 32,547.9 | 1.0093 | 15,427.7 | 15,728.2 | 1.0195 |
| autoviv_obj | 31,457.7 | 32,045.6 | 1.0187 | 17,657.9 | 18,330.2 | 1.0381 |
| alloc | 34,642.5 | 34,722.2 | 1.0023 | 24,628.0 | 24,707.9 | 1.0032 |
| alloc_small | 34,850.0 | 34,928.6 | 1.0023 | 24,962.4 | 25,043.0 | 1.0032 |
| does | 18,120.9 | 18,149.3 | 1.0016 | 12,125.5 | 12,131.5 | 1.0005 |
| but | 22,607.4 | 22,632.3 | 1.0011 | 10,337.1 | 10,352.7 | 1.0015 |

Read: the whole process's count, startup included (117 M for nqp, 794 M for Rakudo nospesh), so a kind's ratio
is the ratio of its loop with the start beside it. Object attributes (`attr_o_*`) are the same on both sides to
the instruction; every native read is 0.5 to 2 % fewer on the head, the int binds of 8 and 16 bits 0.4 to 1.1 %
more, str 1 to 2 % fewer; auto-viv of a type object 0.9 % (nospesh) and 1.9 % (spesh) more, of an object 1.9 % and
3.8 % more; allocation (both nursery sizes) 0.2 to 0.3 % more; `does` and `but` 0.05 to 0.16 % more; the starts
equal within 0.1 %.

**Wall and RSS over eight layouts a side** (`po-raw/cost/layouts/`). The 16 padded builds (`build-all.sh`,
15:41-15:51, `plan.tsv` of seed 20261215 as committed with the method; `builds-check.tsv`, `build-logs/`): every
build exit 0 at the 1-minute load under 2.0, 3050 exports with the unpadded builds' checksum, `.text` grown by
exactly the pads' bytes (3,872 to 11,504), `nqp-m` boots, the tree back to the held-back line alone after each
("gate"). `diff.sh --programs=p6opaque` of `po-c-lay1` and of `po-o-lay1` against `po-c-base` (`diff/`): both exit
0, identical. `run.py`, five rounds a setting over the 18 builds (16 padded, `po-c-base`, `po-o-base`), eight
kinds, CPU 1, the load under 2.0 before each process (the highest 1.64): nospesh 15:56:58-16:20:22, spesh
16:20:22-16:35:27, 720 processes each, none failed (`runs-nospesh/`, `runs-spesh/`). `analyse.py` over both
(`analysis.tsv` with cycles and instructions too, `analysis.md`), the side's value the mean of its eight
layouts, the interval a 10,000-resample bootstrap:

| setting | kind | measure | head / control over layouts | 95 % interval | width | the interval | control's layouts, lowest to highest over their mean | head's layouts | unpadded head / unpadded control |
|---|---|---|---:|---|---:|---|---|---|---:|
| nospesh | `attr_o_read` | seconds | 0.9947 | 0.9697 to 1.0195 | 0.0498 | includes 1 | 0.9618 to 1.0537 | 0.9704 to 1.0286 | 1.0018 |
| nospesh | `attr_o_read` | wall | 0.9943 | 0.9709 to 1.0180 | 0.0471 | includes 1 | 0.9633 to 1.0493 | 0.9719 to 1.0285 | 0.9955 |
| nospesh | `attr_o_read` | maxrss_kb | 0.9984 | 0.9970 to 0.9999 | 0.0029 | below 1 | 0.9975 to 1.0023 | 0.9989 to 1.0026 | 1.0033 |
| nospesh | `attr_o_bind` | seconds | 0.9732 | 0.9455 to 1.0025 | 0.0570 | includes 1 | 0.9551 to 1.0576 | 0.9600 to 1.0436 | 0.9912 |
| nospesh | `attr_o_bind` | wall | 0.9756 | 0.9472 to 1.0056 | 0.0584 | includes 1 | 0.9512 to 1.0549 | 0.9573 to 1.0433 | 0.9955 |
| nospesh | `attr_o_bind` | maxrss_kb | 0.9846 | 0.9711 to 0.9951 | 0.0241 | below 1 | 0.9977 to 1.0028 | 0.9756 to 1.0149 | 1.0022 |
| nospesh | `attr_i64_read` | seconds | 0.9865 | 0.9597 to 1.0112 | 0.0515 | includes 1 | 0.9740 to 1.0338 | 0.9463 to 1.0337 | 0.9356 |
| nospesh | `attr_i64_read` | wall | 0.9847 | 0.9599 to 1.0087 | 0.0488 | includes 1 | 0.9739 to 1.0348 | 0.9516 to 1.0321 | 0.9480 |
| nospesh | `attr_i64_read` | maxrss_kb | 0.9990 | 0.9983 to 0.9996 | 0.0013 | below 1 | 0.9994 to 1.0011 | 0.9984 to 1.0009 | 1.0006 |
| nospesh | `attr_s_bind` | seconds | 0.9662 | 0.9246 to 1.0050 | 0.0804 | includes 1 | 0.9543 to 1.0653 | 0.9079 to 1.0631 | 0.9349 |
| nospesh | `attr_s_bind` | wall | 0.9693 | 0.9321 to 1.0052 | 0.0730 | includes 1 | 0.9650 to 1.0615 | 0.9148 to 1.0596 | 0.9409 |
| nospesh | `attr_s_bind` | maxrss_kb | 0.9984 | 0.9974 to 0.9996 | 0.0022 | below 1 | 0.9989 to 1.0005 | 0.9986 to 1.0021 | 0.9989 |
| nospesh | `autoviv_obj` | seconds | 1.0042 | 0.9795 to 1.0304 | 0.0509 | includes 1 | 0.9594 to 1.0333 | 0.9679 to 1.0504 | 0.9812 |
| nospesh | `autoviv_obj` | wall | 1.0011 | 0.9783 to 1.0263 | 0.0481 | includes 1 | 0.9686 to 1.0286 | 0.9662 to 1.0505 | 0.9836 |
| nospesh | `autoviv_obj` | maxrss_kb | 0.9999 | 0.9993 to 1.0005 | 0.0012 | includes 1 | 0.9986 to 1.0006 | 0.9985 to 1.0009 | 1.0004 |
| nospesh | `alloc` | seconds | 0.9773 | 0.9487 to 1.0066 | 0.0579 | includes 1 | 0.9511 to 1.0560 | 0.9623 to 1.0443 | 1.0171 |
| nospesh | `alloc` | wall | 0.9769 | 0.9500 to 1.0044 | 0.0544 | includes 1 | 0.9522 to 1.0541 | 0.9603 to 1.0452 | 1.0159 |
| nospesh | `alloc` | maxrss_kb | 0.9993 | 0.9985 to 1.0000 | 0.0015 | includes 1 | 0.9994 to 1.0004 | 0.9977 to 1.0008 | 1.0002 |
| nospesh | `does` | seconds | 1.0090 | 0.9738 to 1.0629 | 0.0891 | includes 1 | 0.9821 to 1.0372 | 0.9580 to 1.1707 | 1.0003 |
| nospesh | `does` | wall | 1.0069 | 0.9761 to 1.0535 | 0.0774 | includes 1 | 0.9810 to 1.0331 | 0.9653 to 1.1478 | 0.9983 |
| nospesh | `does` | maxrss_kb | 1.0004 | 1.0000 to 1.0008 | 0.0009 | includes 1 | 0.9990 to 1.0008 | 0.9997 to 1.0004 | 1.0010 |
| nospesh | `startup_raku` | wall | 0.9861 | 0.9395 to 1.0403 | 0.1008 | includes 1 | 0.8812 to 1.0724 | 0.9636 to 1.0979 | 1.0690 |
| nospesh | `startup_raku` | maxrss_kb | 1.0010 | 0.9997 to 1.0029 | 0.0032 | includes 1 | 0.9939 to 1.0015 | 0.9994 to 1.0010 | 1.0011 |
| spesh | `attr_o_read` | seconds | 1.0149 | 0.9880 to 1.0417 | 0.0536 | includes 1 | 0.9628 to 1.0261 | 0.9598 to 1.0426 | 1.1121 |
| spesh | `attr_o_read` | wall | 1.0121 | 0.9914 to 1.0342 | 0.0428 | includes 1 | 0.9608 to 1.0284 | 0.9655 to 1.0284 | 1.1013 |
| spesh | `attr_o_read` | maxrss_kb | 0.9989 | 0.9983 to 0.9995 | 0.0013 | below 1 | 0.9992 to 1.0006 | 0.9991 to 1.0017 | 0.9986 |
| spesh | `attr_o_bind` | seconds | 1.0315 | 0.9955 to 1.0675 | 0.0720 | includes 1 | 0.9628 to 1.0554 | 0.9444 to 1.0550 | 1.1621 |
| spesh | `attr_o_bind` | wall | 1.0263 | 0.9946 to 1.0580 | 0.0634 | includes 1 | 0.9701 to 1.0470 | 0.9487 to 1.0447 | 1.1240 |
| spesh | `attr_o_bind` | maxrss_kb | 0.9960 | 0.9901 to 0.9994 | 0.0094 | below 1 | 0.9983 to 1.0007 | 0.9803 to 1.0046 | 1.0013 |
| spesh | `attr_i64_read` | seconds | 1.0206 | 0.9915 to 1.0550 | 0.0635 | includes 1 | 0.9602 to 1.0285 | 0.9599 to 1.0851 | 1.0563 |
| spesh | `attr_i64_read` | wall | 1.0116 | 0.9885 to 1.0379 | 0.0495 | includes 1 | 0.9733 to 1.0207 | 0.9655 to 1.0722 | 1.0431 |
| spesh | `attr_i64_read` | maxrss_kb | 0.9997 | 0.9990 to 1.0004 | 0.0013 | includes 1 | 0.9985 to 1.0012 | 0.9997 to 1.0008 | 0.9999 |
| spesh | `attr_s_bind` | seconds | 1.0171 | 0.9759 to 1.0594 | 0.0835 | includes 1 | 0.9402 to 1.0629 | 0.9412 to 1.0523 | 1.0166 |
| spesh | `attr_s_bind` | wall | 1.0139 | 0.9795 to 1.0499 | 0.0703 | includes 1 | 0.9493 to 1.0504 | 0.9469 to 1.0496 | 1.0109 |
| spesh | `attr_s_bind` | maxrss_kb | 1.0000 | 0.9994 to 1.0007 | 0.0013 | includes 1 | 0.9986 to 1.0012 | 0.9994 to 1.0009 | 1.0001 |
| spesh | `autoviv_obj` | seconds | 1.0083 | 0.9979 to 1.0185 | 0.0207 | includes 1 | 0.9853 to 1.0218 | 0.9868 to 1.0127 | 1.0176 |
| spesh | `autoviv_obj` | wall | 1.0044 | 0.9929 to 1.0153 | 0.0225 | includes 1 | 0.9791 to 1.0198 | 0.9814 to 1.0112 | 1.0242 |
| spesh | `autoviv_obj` | maxrss_kb | 0.9997 | 0.9993 to 1.0002 | 0.0009 | includes 1 | 0.9991 to 1.0006 | 0.9995 to 1.0010 | 1.0009 |
| spesh | `alloc` | seconds | 0.9925 | 0.9711 to 1.0142 | 0.0431 | includes 1 | 0.9672 to 1.0415 | 0.9785 to 1.0382 | 1.0498 |
| spesh | `alloc` | wall | 0.9961 | 0.9769 to 1.0154 | 0.0385 | includes 1 | 0.9729 to 1.0364 | 0.9791 to 1.0278 | 1.0562 |
| spesh | `alloc` | maxrss_kb | 1.0001 | 0.9997 to 1.0007 | 0.0010 | includes 1 | 0.9991 to 1.0006 | 0.9994 to 1.0010 | 1.0003 |
| spesh | `does` | seconds | 1.0052 | 0.9853 to 1.0249 | 0.0396 | includes 1 | 0.9753 to 1.0432 | 0.9728 to 1.0256 | 0.9951 |
| spesh | `does` | wall | 0.9985 | 0.9831 to 1.0134 | 0.0303 | includes 1 | 0.9832 to 1.0274 | 0.9778 to 1.0221 | 1.0101 |
| spesh | `does` | maxrss_kb | 0.9990 | 0.9939 to 1.0041 | 0.0102 | includes 1 | 0.9934 to 1.0042 | 0.9947 to 1.0056 | 1.0015 |
| spesh | `startup_raku` | wall | 0.9781 | 0.9481 to 1.0060 | 0.0579 | includes 1 | 0.9704 to 1.0403 | 0.9239 to 1.0519 | 0.9448 |
| spesh | `startup_raku` | maxrss_kb | 1.0002 | 0.9997 to 1.0007 | 0.0011 | includes 1 | 0.9994 to 1.0009 | 0.9992 to 1.0009 | 1.0068 |

Read: **no kind's seconds or wall interval excludes 1**, in either setting; the head's means over layouts lie
between 0.966 (nospesh `attr_s_bind`) and 1.032 (spesh `attr_o_bind`), with intervals 2 to 10 points wide
(0.0207, spesh `autoviv_obj` seconds, to 0.1008, nospesh `startup_raku` wall; `analysis.tsv`), as
the P6 family's were with eight layouts (an effect of a few percent is not resolved). The largest resident set
is the same within 0.4 % for every kind but nospesh `attr_o_bind` (0.985, interval 0.971 to 0.995, the head
smaller); six rows' RSS intervals lie below 1 (the attribute kinds; the head smaller by 0.1 to 1.5 %), none
above. The unpadded pair alone
(the last column) can mislead: at spesh `attr_o_bind` seconds it reads 1.162, 16 % from parity and 12.7 % from
that row's layouts mean (1.032), the largest distance from the layouts' mean of any row: the single-layout
figure the eight layouts exist to avoid. Recorded; the row has no bar.

### 5.13 The outcome of the second pass (Step 5)

**Every row with a condition passes; the gate passes.** The tree: 817a08d33's library + the held-back line.

| Row (spec 4.1) | Pass condition | Result |
|---|---|---|
| 5.2 the export set | equal | pass: 3050 a side (orcl 3052, dbgh 3051), every list as the first pass's |
| 5.3 `diff.sh` all and p6opaque, four settings; the census | exit 0 for both; equal | pass |
| 5.4 unit tests, four selections and `-Doptimize=safe`; the dump test | every step passes | pass: 411/423, 415/427 with the dump |
| 5.5 the collector oracle | exit 0 | pass, 8/8 |
| 5.6 nqp and Rakudo `make test` | the control's per-file verdicts | pass |
| 5.7 the spectest (roast `9d4a9873ce59`, six runs) | zero new failures | pass: six identical lists |
| 5.8 `cleanup.sh` plain and `--stress`, 20 runs | every run passes but OB61 | pass, 240/240 |
| 5.9 Perl `Configure.pl --zig`, nqp `make test` | builds; the head's results | pass |
| 5.10 ASan with LeakSanitizer on the control | no report but the recorded | pass: no report |
| 5.11 the safe head under valgrind, in podman | no invalid read or write; leaks as the control's | pass: no invalid access; the same thread-TLS leak on both sides (H1) |
| 5.12 cost: instructions per kind; wall and RSS over eight layouts | recorded, no bar | recorded |

One hunt, short: the valgrind row's one-block difference in autoviv's possibly-lost count (5.11), H1 written
first and confirmed by three more runs a side (7 to 9 blocks on each side). The C reference is `817a08d33`
(po-interlude.md section 4, fifth run). Step 6 follows.

### 5.14 Step 6: the held-back line committed

The traces records committed first (the last pointer before the line: the layouts' build rows), then the line
alone: **`555370bb3` "Build P6opaque from its Zig port by default"**, `git show --stat`: `build/sources.list | 1 +`
and nothing else. After it `git diff --stat` prints nothing (the tree: `? traces` for the submodule's untracked
files and the two untracked paths, as throughout).

A default build of that commit, `po-d-base` (`po-raw/build.sh "po-d-base"`, no options; 16:37:47, exit 0, 46 s,
load 0.46; `moar --version` "2026.11-799-g555370bb3"; `evidence2/default/check.txt`): the marker reads VMArray,
P6int, P6num, P6str and **P6opaque Zig**; it boots nqp (`say(42)`); its export list, **3050** names, is
byte-identical to `po-o-base`'s (`evidence2/default/exports-po-d-base.txt` against `evidence2/exports/`).


## 6. Task 8 code fix wave

```
Date:      2026-12-16 (CET)
MoarVM:    zig-p6opaque at bce81db8a (six commits after bf860f1c5: 52b1f16cd, 7bf7c1154, b169c3420, a3d188b9d,
           5bb5ebb22, bce81db8a); the tree clean but for the traces pointer
Sides:     control po-c-base (-Dzig-reprs=VMArray,P6int,P6num,P6str), head po-o-base (no option: the default
           builds P6opaque from Zig since 555370bb3), and po-f-base (-Dzig-reprs=false), all three rebuilt at
           bce81db8a through po-raw/build.sh (builds.tsv, 17:42:42 to 17:44:00; exit 0; 46 s, 39 s, 39 s)
Runner:    as section 5
Scripts:   po-raw/fixwave/verify.sh (the gate's stages exports, maketest, unit and diff, cut down; master.log)
Raw:       po-raw/fixwave/
```

What the fix wave changed, in the order of its commits: `MIN_VERSION` 24 and the dead version tests in the C
(52b1f16cd) and in the Zig mirror (7bf7c1154); two comments in the C (b169c3420); `repr.Ops`'s doc comment
(a3d188b9d); the two `elems` calls through another REPR's table (5bb5ebb22); the comprehension review's
findings, the names and the citations (bce81db8a).

### 6.1 `MIN_VERSION` 24

The sites that tested the format version, all removed. What `grep -rn 'root\.version' src` still finds is
serialization.c alone: the writer's `root.version = CURRENT_VERSION` (1399) and the reader's read of the
version and its range check with the message (2131-2135); "Pick header size by version" (2137) is a comment
with no branch under it. No REPR other than P6opaque and CPointer tested a version:

| Site | What it was |
|---|---|
| `src/6model/serialization.c` | `#define MIN_VERSION 23` -> 24 |
| `P6opaque.c` `serialize_repr_data` | `if (writer->root.version >= 24)` before the uint box slot is written |
| `P6opaque.c` `deserialize_repr_data`, first pass | `if (reader->root.version >= 24)` before the uint box slot is checked |
| `P6opaque.c` `deserialize_repr_data`, second pass | `if (>= 24) ... else repr_data->unbox_uint_slot = -1` |
| `CPointer.c` `deserialize` | `if (reader->root.version >= 19) ... else MVM_serialization_read_int64` (left behind by upstream e80869eb6) |
| `p6opaque/serial.zig` | the three mirrors of the P6opaque.c tests (writer, `checkRow`, second pass) |

`MVM_serialization_read_int64` has no caller left and stays (declared in serialization.h, exported: the export
set is unchanged, 6.3). The message for a file that is too old is the one a version outside the range already
had. `minver/min-version-probe.nqp` gives `nqp::deserialize` a blob that holds only a version:

| Version | Before (`po-o-base` at 6ac64ec3b) | After (`po-c-base`, `po-o-base`, `po-f-base` at bce81db8a, the same lines) |
|---|---|---|
| 22 | Unsupported serialization format version 22 (current version is 24) | the same |
| 23 | Serialized data shorter than header (< 72 bytes): past the version check | **Unsupported serialization format version 23 (current version is 24)** |
| 24 | Serialized data shorter than header (< 72 bytes) | the same |
| 25 | Unsupported serialization format version 25 (current version is 24) | the same |

What this MoarVM writes (`minver/written-version-probe.nqp`: `nqp::serialize`'s text begins `GAAAAEgA` on all
three prefixes): **version 24**. What is on disk (`precomp/versions.txt`, made by `precomp/scversion.py`, read
only): every bytecode file found is version 24 and none is 23: nqp's stage0 (11), nqp's built files (12), the
nqp runner's (12), the installed runner's nqp and Rakudo files (51), Rakudo's in-tree bytecode (22), Rakudo's
four in-tree precompilation caches (28) and `~/.raku` (59). So nothing built here is refused, and no cache
has to be made again.

### 6.2 The u32 JIT probe: not real, nothing changed

The question: `sp_p6oget_u32` in `src/jit/x64/emit.dasc` (895) is `| mov TMP3d, [TMP2d];`, a 32-bit register
as the base of the address. With the address-size prefix (`67 44 8b 02`, `mov r8d,[edx]`) the read would go
through the low 32 bits of the pointer and fail for an object above 4 GiB.

DynASM does not emit the prefix (`u32probe/encoding.txt`, made by `u32probe/encoding.sh`):

- the action list of the generated emit.c has, for the three arms, `4c 8b 02` (`mov TMP3, [TMP2]`),
  `4c 63 02` (`movsxd TMP3, dword [TMP2]`) and **`44 8b 02`** (`mov TMP3d, [TMP2d]`): `mov r8d, DWORD PTR
  [rdx]`, a 32-bit read through the full 64-bit pointer, zero-extended into r8;
- the bundled `3rdparty/dynasm/dasm_x86.lua` has no address-size prefix at all (no `addr32`, no `0x67`): it
  takes a 32-bit register as a valid base and uses only its number;
- line 895 is the only bracketed 32-bit register in emit.dasc;
- the JIT's own dumps of the probe (`MVM_JIT_DUMP_BYTECODE=1`; the two frames with the read are kept,
  `u32probe/jit-<side>/moar-jit-0106.bin` and `-0107.bin`): `lea rdx,[rcx+0x28]; mov r9,[rcx+0x18]; lea
  r10,[r9+0x10]; test r9,r9; cmovne rdx,r10; 44 8b 02 mov r8d,DWORD PTR [rdx]; mov [rbx+0x10],r8`; one
  `44 8b 02` in each frame and no `67 44 8b 02`, the same bytes on `po-o-base` and `po-c-base`.

The probe (`u32probe/u32-probe.nqp`; types made by hand, since NQP's `has uint32` gives `sp_p6oget_u`; the reads
in subs of their own, so that the type is known and the hook lowers them: `sp_p6oget_u32` and `sp_p6oget_i32`
three times each in the spesh log) reads a uint32 and an int32 attribute 300000 times from an object whose
address is above 4 GiB (2417803758432) and from one with a replaced body, with `MVM_SPESH_BLOCKING=1`, the JIT
on and `MVM_JIT_DISABLE=1`, on `po-o-base` and `po-c-base` (both at 6ac64ec3b; the JIT's source is unchanged
since): the four outputs are the same bytes (u32 sums 1200000036900000 = 4000000123 x 300000 and
1288490188500000 = 4294967295 x 300000; i32 sums -600000036900000 and -300000). **No fix, no OB row.** The
`d` on the base register is misleading to a reader and harmless.

### 6.3 The checks, at bce81db8a

| Check | Result |
|---|---|
| `verify.sh exports` (`fixwave/exports/`) | `po-c-base`, `po-o-base`, `po-f-base`: **3050** names each, every list byte-identical to the second pass's (`evidence2/exports/`) |
| `verify.sh maketest`, nqp `make test` (`fixwave/maketest/`, 17:45:13 to 17:45:47) | `po-c-base` and `po-o-base`: exit 0, Files=150, Tests=13746, Result: PASS; each probe maps the side's libmoar.so. nqp loads its own precompiled files (version 24) |
| `verify.sh unit` (`fixwave/unit/`, 17:45:47 to 17:54:35) | the four selections: exit 0, 93/93 steps, **411/423** tests (12 skipped) each; the head with `-Doptimize=safe -Dstrip=false`: exit 0, 411/423; the head with `-Ddebug-helpers=true`: exit 0, **415/427** |
| `verify.sh diff`, `diff.sh --programs=p6opaque`, `--settings="spesh nospesh spesh-async nojit"`, `po-c-base` against `po-o-base` (`fixwave/diff/`, 17:54:35 to 18:00:09) | **exit 0**: identical, cross-read identical, spesh census identical (attrs 1480, autoviv 60, box 523, mixin 196, errors 119 lines), the four settings print the same lines |
| the same with `--programs=all` (18:00:09 to 18:14:44) | **exit 0**: identical, cross-read identical, spesh census identical (p6int 1855, p6num 178, p6str 133, p6-raku 490 lines) |
| `census.txt` (`dump-fix/census-check.sh` against `evidence2/diff/`) | the 27 census files of the base equal to the head's; no stderr file non-empty; all 174 census files and first outputs the same bytes as the second pass's (so the serialized bytes of `p6opaque-serial`, `p6-serial` and `serial` are unchanged) |
| `zig fmt --check src/zig build.zig build/zig tools/zig` | exit 0 |
| gcc 16.2.1 on the changed C, in a copy of the source, not linked (`fixwave/gcc/`: `gcc-compile.sh`, `summary.txt`) | under libatomic_ops (`--no-c11-atomics --no-mimalloc`) and under C11 atomics, `-Werror` before the Makefile's `-Wall -Wextra`: serialization.o, P6opaque.o, CPointer.o and P6bigint.o compile, exit 0, **0 warnings** in both (the copy was made of the tree that the six commits then recorded) |
| Rakudo, in-tree `./rakudo-m -e 'say 42; ...'` (`fixwave/rakudo/`) | `po-o-base` and `po-c-base`: prints 42, exit 0, maps the side's libmoar.so, `$*VM.version` v2026.11.808.gbce.81.db.8.a. The 1003 files of Rakudo's four in-tree precompilation caches and `~/.raku` have the same times and sizes after the two runs as before: nothing was written |

The Raku programs of `diff.sh` (`p6opaque-mixin`, `diff-raku`, `p6-raku`) run Rakudo's CORE setting on both
sides with `RAKUDO_NO_PRECOMPILATION=1`, so the rows above also hold Rakudo's own bytecode to the new minimum.
Not run in the fix wave: Rakudo's `make test`, the spectest, the oracle, the full-cleanup runs, ASan and
valgrind (no change of the fix wave reaches them that the checks above do not: the C change is two dead
branches and a constant, the Zig changes are comments, names and the two `elems` calls of 6.4).

### 6.4 Beyond the listed findings

`5bb5ebb22`: while writing down which spelling stands where for a call through another REPR's table (the
comprehension review's F11), `elems` turned out to be a slot a REPR may leave NULL: `MVMContinuation.c` (94)
has NULL there. P6opaque calls it for a delegate (`delegate.zig` `elems`) and for the lists of the attribute
protocol (`layout.zig` `elemsOf`); the C calls through the NULL pointer at both, which faults, and the Zig
unwrapped the slot (`.?`), illegal behaviour in a release build. Both now go through `moar.nullDeref(0)`, as
the other slots a REPR may leave NULL do. Not registered: whether a P6opaque whose delegate, or whose
attribute protocol's list, is an MVMContinuation is an OB row is the author's ruling (the C's call through
NULL is the same before and after).

`layout.zig` asserts more than it did (all three slot lists and all six slot fields are signed 16 bits), so
that its comment (F6) claims nothing the compiler does not check.

### 6.5 OB240: MVMContinuation's `elems`, fixed in the C

```
Date:      2026-12-16 (CET)
MoarVM:    zig-p6opaque at a24d8401c (d66b807a7, the C; a24d8401c, the Zig comments and the three unit rows)
Prefixes:  po-c-base, po-o-base, po-f-base rebuilt at a24d8401c through a copy of po-raw/build.sh that logs
           outside traces (fixwave/elems/builds/build.sh.diff; rows appended to po-raw/builds.tsv), 18:31:51
           to 18:33:54
Scripts:   fixwave/elems/verify.sh (master.log), run-repro.sh, null-slots.sh, gcc-compile.sh
Raw:       po-raw/fixwave/elems/ (the diff outputs and the gcc copy of the source are not kept)
```

The author's ruling on 6.4 (2026-12-16): keep the Zig's fault, fix the C too; registered as **OB240**
(`cfix-open-bugs.md`). `d66b807a7` puts `MVM_REPR_DEFAULT_ELEMS` in the `elems` slot of `MVMContinuation.c`
(94), as every other table without elements has; `a24d8401c` brings the Zig comments that named the table up
to it (comments only: `layout.zig`, `delegate.zig`, `repr.zig`, `vmarray/elements.zig`) and adds the three
unit rows. The two `moar.nullDeref(0)` calls of `5bb5ebb22` stay: a table without `elems` still faults there
as the C's call through NULL does, and no core table is one.

Repro (`fixwave/elems/continuation-elems.nqp`, one case per process, `run-repro.sh`; spesh and nospesh):
`nqp::elems` of a continuation; of a P6opaque whose positional or associative delegate is one;
`nqp::composetype` with one as the class list, a parent list or an attribute list; `nqp::splice` with one as
the source.

- Before, at `bce81db8a` (`before.tsv`): 48 of 48 runs exit 139 on `po-o-base`, `po-c-base` and `po-f-base`;
  under gdb (`before-gdb.txt`) the C faults with pc 0 from `MVM_interp_run`, the Zig P6opaque in libmoar
  reading address 0 (`moar.nullDeref`).
- After, at `a24d8401c` (`after.tsv`): 48 of 48 exit 0; every case prints `DIED This representation
  (MVMContinuation) does not support elems (for type BOOTContinuation)`.

Other NULL slots (`null-slots.sh`, `null-slots-before.txt`, `null-slots-after.txt`): of the slots `reprs.c`
has a default function for (`elems` and the attribute, box, positional and associative groups, 38 a table),
`elems` was the only NULL in MVMContinuation's table. Over the 47 core tables, one other is NULL: P6opaque's
`ass_funcs.get_value_storage_spec`, in the C and the Zig table alike, which nothing in `src` calls. It is
left, and a unit row holds the whole statement (`repr_ops_test.zig`). The table's other 13 NULLs are slots
without a default, whose callers test them, with one exception: repossession's `change_type`
(`serialization.c` `repossess`, 3785), called without a test of the slot when the STable read from the file is
not the object's, while 46 of the 47 tables (all but P6opaque's) leave it NULL. Registered as **OB241**, a
candidate: read only, not run and not reproduced. The author ruled (2026-12-16): reproduce, then fix in the
C if real; it was real, and is fixed in the C at `ea0aff227` (6.6).

Three unit rows fail without the C change (`unit-red/`: `590e944be` with the Zig changes of `a24d8401c` in the tree, before `d66b807a7`;
411/426, 3 failed, `signal .SEGV`, "REPR 25 (MVMContinuation) elems: null"): `reprconv_test.zig`,
`p6opaque_test.zig` and `repr_ops_test.zig`.

Checks at `a24d8401c` (`verify.sh`, `master.log`, 18:31:51 to 18:56:07):

| Check | Result |
|---|---|
| builds (`builds/builds.tsv`) | `po-c-base`, `po-o-base`, `po-f-base`: exit 0 (47 s, 38 s, 38 s); `moar --version` "2026.11-812-ga24d8401c" |
| exports (`exports/`) | **3050** names each, byte-identical to the fix wave's (6.3) |
| nqp `make test` (`maketest/`) | `po-c-base` and `po-o-base`: PASS, Files=150, Tests=13746 |
| `unit.sh`, four selections (`unit/`) | 93/93 steps, **414/426** each (12 skipped; the three new rows) |
| `diff.sh` p6opaque and all, four settings, c vs o (`diff/`) | exit 0 both; census 27 equal, 174/174 the same bytes as the fix wave's (`census.txt`) |
| gcc `-Werror -Wall -Wextra` on `MVMContinuation.o`, both atomics settings (`gcc/out/summary.txt`) | 0 warnings, not linked |
| `zig fmt --check` (`fmt/`) | exit 0 |

Not run at this point: Rakudo `make test`, the spectest, the oracle, the full-cleanup runs, ASan and
valgrind (see section 7).

### 6.6 OB241: repossession's `change_type`, reproduced and fixed in the C

```
Date:      2026-12-16 (CET)
MoarVM:    zig-p6opaque at ea0aff227 (the C and the unit row)
Prefixes:  po-c-o241 (-Dzig-reprs=VMArray,P6int,P6num,P6str) and po-o-o241 (default), built at ea0aff227
           through a copy of po-raw/build.sh that logs outside traces and runs under MemoryMax=6G
           (fixwave/ob241/builds/build.sh.diff), 20:03:39 to 20:05:04; "before" on po-c-base and po-o-base
           at a24d8401c, not rebuilt
Scripts:   fixwave/ob241/verify.sh and verify-diff.sh (master.log), run-repro.sh, run-probe.sh, gcc-compile.sh
Raw:       po-raw/fixwave/ob241/ (the diff outputs and the gcc copy of the source are not kept)
```

The author's ruling on OB241 (2026-12-16): reproduce, then fix in the C if real. It is real. No op changes the STable of an object whose REPR has no `change_type` (`rebless` and `sp_rebless` test the slot; the repro's `rebless.guard` case throws "This REPR cannot change type"), and the writer writes the object's own STable, so no consistent set of files holds such a row. But a row names its target by the owning context's handle and an index, and the reader takes whatever the context of that handle holds there: a dependency built again under the same handle with an object of another type at the index reaches the call.

Repro (`fixwave/ob241/repossess-change-type.nqp`, one case per process, `run-repro.sh`; spesh and nospesh): a context repossesses an object of its owner; a mutant of the owner is read under the owner's handle; the repossessing blob is read.

- Before, at `a24d8401c` (`before.tsv`): the five cases with a VMArray, VMHash, P6int or P6bigint object under a VMArray row and a VMArray object under a P6opaque row exit 139 in 20 of 20 runs on `po-c-base` and `po-o-base`; under gdb (`before-gdb-po-c-base.txt`, `before-gdb-po-o-base.txt`) pc 0, called by `call *0x158(%rcx)` in a static function of libmoar under `MVM_serialization_deserialize` (0x158 is the offset of `change_type`, `offset/offset.txt`). The two controls with a P6opaque object in the slot are refused by P6opaque's `change_type`, and the unmutated case repossesses the VMArray object.
- After, at `ea0aff227` (`after.tsv`): 36 of 36 runs without a signal; the five cases throw "Object type conflict detected during deserialization: repossession slot 0 gives an object of type ArrayOne (VMArray) the type OriginalArray, and that REPR cannot change type." with the hint of the STable layout conflict; the controls and the unmutated case are as before.

`ea0aff227` reads the STable and refuses the row through `fail_deserialize` before the body is cleared, where the call was made after it. A refusal after the clear leaves a zeroed body, and a zeroed P6bigint body is a big integer with a null pointer: `after-clear-probe.nqp` reads a P6bigint target after the refusal (`probe-after.tsv`, target `bigint`: the value is read back; `probe-before.tsv`: exit 139 in the call itself). The same program shows the state with P6opaque's own refusal, which at `ea0aff227` still came after the clear (target `holder`: exit 139 on the read, before and after); that is OB242, fixed in 6.7. The Zig is unchanged but for the unit row: repossession is not ported, and nothing in the Zig calls `change_type` through a table.

One unit row fails without the C change (`unit-red/`: `9f1acb3dd` with the row in the tree; 414/427, 1 failed, `signal .SEGV`): `serialization_demand_test.zig`, an array of another VMArray type or a boxed integer at the owner's index is refused, keeps its elements or its value, and the reader is removed; the array written is repossessed as before.

Checks at `ea0aff227` (`verify.sh`, `verify-diff.sh`, `master.log`, 20:03:39 to 20:27:26):

| Check | Result |
|---|---|
| builds (`builds/builds.tsv`) | `po-c-o241`, `po-o-o241`: exit 0 (46 s, 39 s); `moar --version` "2026.11-816-gea0aff227" |
| exports (`exports/`) | **3050** names each, byte-identical to the fix wave's of `po-c-base` and `po-o-base` (6.3) |
| nqp `make test` (`maketest/`) | `po-c-o241` and `po-o-o241`: PASS, Files=150, Tests=13746 |
| `unit.sh`, four selections (`unit/`) | 93/93 steps, **415/427** each (12 skipped; the new row) |
| `diff.sh` p6opaque and all, four settings, c vs o (`diff/`) | exit 0 both; census 27 equal, 174/174 the same bytes as the fix wave's (`census.txt`) |
| gcc `-Werror -Wall -Wextra` on `serialization.o`, both atomics settings (`gcc/out/summary.txt`) | 0 warnings, not linked |
| `zig fmt --check` (`fmt/`) | exit 0 |

Not run at this point: Rakudo `make test`, the spectest, the oracle, the full-cleanup runs, ASan and valgrind.

### 6.7 OB242 and OB243: what `repossess` refuses, before the clear

```
Date:      2026-12-16 (CET)
MoarVM:    zig-p6opaque at d248b4d82 (the C: 335804518, e35468d15; the unit rows: d248b4d82)
Prefixes:  po-c-o241 (-Dzig-reprs=VMArray,P6int,P6num,P6str) and po-o-o241 (default), rebuilt at d248b4d82
           through a copy of po-raw/build.sh that logs outside traces (fixwave/ob242-243/builds/build.sh.diff);
           "before" on the same two at ea0aff227
Scripts:   fixwave/ob242-243/verify.sh (master.log, 20:46:25 to 21:09:50), run-probes.sh, run-mixin.sh,
           run-repro.sh, gcc-compile.sh
Raw:       po-raw/fixwave/ob242-243/ (the diff outputs and the gcc copy of the source are not kept)
```

The author's rulings (2026-12-16): the move of OB241's read is accepted; the two candidates found beside it are fixed in the C; OB242's remainder is registered as open. Both are reached as OB241 is: the row was written for another object than the reader finds at the handle and index.

OB242. `repossess` cleared the object (`gc_free`, memset) and then called `change_type`. P6opaque's refusal therefore left the zeroed body, and a zeroed flattened P6bigint is a big integer without its digits.
- The fix: `335804518` calls `change_type` before the clear.
- P6opaque is unchanged: both `change_type` functions (C and Zig) test everything before they change anything.
- The cost: for a taken row whose type grows, the clear frees the replaced body `change_type` made, and the object's deserialize makes it again.
- `after-clear-probe.nqp`, target `holder` (`before.tsv`, `after.tsv`): before, "New type OriginalOpaque for BigHolder is not a mixin type" and exit 139 on the read; after, the same refusal and the value read back, on both prefixes.
- `mixin-taken.nqp` (a taken row that changes the type to a larger mixin, with big integers in both parts) prints the same lines before and after (`mixin-before.tsv`, `mixin-after.tsv`).

Every refusal `repossess` makes for an object row now comes before that row's clear, in this order
(`serialization.c` `repossess`; corrected in Task 8 Step 4, the list first written here had OB243's two
together before `read_object_table_entry`):
1. the slot range;
2. `install_object_repos` for an empty slot, or the unexpected object for a filled one;
3. a type object in the slot (OB243);
4. `read_object_table_entry`;
5. the row of a type object (OB243), which needs the flag that read returns;
6. OB241's;
7. `change_type`.

After the clear only `worklist_add_index` runs, and it does not throw.

What remains: a cleared object waits on the worklist, and it is still found cleared if the load stops before its turn. That happens on a refusal of a later row (target `later-row`: exit 139 on the read, before and after), on a throw in the work loop before its turn, or on a throw in its own deserialize. The author ruled this registered as open (OB242's state row). Recorded beside it in Task 8 Step 4 (the
scoped re-review's M-2, not ruled): a refusal at step 3 or later finds the object of an empty slot already
re-homed by `install_object_repos` (its context and index the failing context's, a backup on
`repo_conflicts` if another context had re-homed it), so it stays claimed by a context whose reader is gone;
P6opaque's own refusal did the same before.

OB243. The clear ran `gc_free` on whatever the slot held, and on a type object it reads past the header. `e35468d15` refuses a type object in the slot, and a type object's row over an object, before anything is cleared.
- `type-object-in-slot.nqp`, before (`before.tsv`): exit 139 in 16 of 16 runs with a type object of a VMArray, VMHash or P6opaque type of the row's type, or of a P6opaque type of another, in the slot (the four runs with a VMArray type object of another type exit 1: OB241's test refused them). gdb shows `mi_free` of the next cell's context tag, or `MVM_str_hash_demolish` (`before-gdb-typeobject.*.txt`).
- After: exit 1 with "repossession slot 0 targets a type object (...)" in 20 of 20 runs. The case OB241 refused before is now refused by this test, which comes first.
- A type object's row over an object is made by no writer. A unit child with a hand-made table shows it (before: "Read past end of serialization data buffer", the array emptied; `unit-ob243-before-each/`).
- That the writer makes no row for a type object is established by reading the write barrier's sites.

Two unit rows fail without the C changes (`unit-red/`: the C of `ea0aff227` with the rows, 415/429, 2 failed):
- OB242's: the attribute reads "something else";
- OB243's: the first child is not refused.

Checks at `d248b4d82` (`verify.sh`, exit 0):

| Check | Result |
|---|---|
| builds (`builds/builds.tsv`) | `po-c-o241`, `po-o-o241`: exit 0 (47 s, 39 s); "2026.11-819-gd248b4d82" |
| OB241's repro (`ob241-after.tsv`) | 36 runs, no signal, as in 6.6 |
| probes (`after.tsv`), mixin (`mixin-after.tsv`) | as above |
| exports (`exports/`) | **3050** names each, byte-identical to the fix wave's (6.3) |
| nqp `make test` (`maketest/`) | both PASS, Files=150, Tests=13746 |
| `unit.sh`, four selections (`unit/four/`) | 93/93 steps, **417/429** each (12 skipped; the two new rows) |
| `diff.sh` p6opaque and all, four settings, c vs o (`diff/`) | exit 0 both; census 27 equal, 174/174 the same bytes as the fix wave's |
| gcc `-Werror -Wall -Wextra` on `serialization.o`, both atomics settings | 0 warnings, not linked |
| `zig fmt --check` | exit 0 |

Rakudo's three settings load on both prefixes (`rakudo-load-smoke.tsv`). Rakudo `make test`, the spectest, the oracle, the full-cleanup runs and ASan were not run at this point; they run in §7.

## 7. Final tree: the gate's rows at `d248b4d82`

```
Date:      2026-12-17 (CET), 13:08-14:25
MoarVM:    zig-p6opaque at 419bae1b7 and 1bd77f5e4, two commits that move the traces pointer after d248b4d82:
           `git diff --stat d248b4d82 1bd77f5e4 -- . ':!traces'` is empty. The library's C is e35468d15's (the
           seventh C reference, po-interlude.md section 4); since the second pass (section 5) the fix waves
           changed it by 52b1f16cd, b169c3420, d66b807a7, ea0aff227, 335804518, e35468d15 (sections 6-6.7)
Sides:     control po-c-base (-Dzig-reprs=VMArray,P6int,P6num,P6str, P6opaque in C), head po-o-base
           (-Dzig-reprs=...,P6opaque, the default selection since 555370bb3); the same tree
Roast:     9d4a9873ce59181809ab05b9b60995bbcb9d1430 (fetched 2026-12-17 13:08:09 CET, unchanged since the fifth
           C reference run; evidence3/spectest-roast.txt)
Runner:    as section 5
Scripts:   po-raw/evidence3/stage.sh (a copy of evidence/stage.sh; its header lists the changes: six prefixes,
           a head ASan twin po-o-asan, PO_SPECTEST_ORDER base head head base, the ASan programs' stdout compared
           with PO_ASAN_REFERENCE = the diff.sh outputs of 6.7 at d248b4d82, kept outside traces), run stage by
           stage with PO_EVIDENCE_NAME=evidence3
Raw:       po-raw/evidence3/<stage>/ (master.log)
```

The library changed after the second pass, so the rows that the fix waves' checks (6.3, 6.5-6.7: exports,
`diff.sh` and the census, unit tests, nqp `make test`) did not run are run again here. A first start of the
builds stage at a24d8401c (2026-12-16 19:46) was stopped on the hold for OB241 after one build (`po-c-orcl`,
its row in builds.tsv); none of its records are used. Nothing else ran beside these stages: the zig build
processes were sampled every 30 s during the spectest, and there were none.

### 7.1 The prefixes

`stage.sh builds`, 13:08:28-13:14:25 (`evidence3/builds/`), through `po-raw/build.sh`, at 419bae1b7:

| Prefix | Options | Exit | Time | 1-min load before |
|---|---|---|---:|---:|
| `po-c-base` | control | 0 | 49 s | 0.07 |
| `po-o-base` | head | 0 | 38 s | 0.56 |
| `po-c-orcl` | control, `-Dgc-debug=1` | 0 | 48 s | 0.83 |
| `po-c-asan` | control, `-Dasan=true` | 0 | 108 s | 1.29 |
| `po-o-orcl` | head, `-Dgc-debug=1` | 0 | 40 s | 1.07 |
| `po-o-asan` | head, `-Dasan=true` | 0 | 72 s | 1.19 |

Each `moar --version` "2026.11-820-g419bae1b7", JIT; each boots nqp (`say(42)`; the two ASan prefixes through
`kba-zz`'s nqp-m). The marker (`marker.txt`): `po-c-base` and `po-c-orcl` P6opaque C, `po-o-base` and `po-o-orcl`
all five Zig. `po-c-base` and `po-o-base` export 3050 names each, byte-identical to 6.5's lists
(`builds/exports.txt`).

### 7.2 The collector oracle

`stage.sh oracle`, 13:17:06-13:32:40 (`evidence3/oracle/`), `po-c-orcl` against `po-o-orcl`, group a:

| Volume | Set | Tier | Exit | Seconds | Load before | Log lines | Raw logs |
|---|---|---|---|---|---|---|---|
| 10,000 | plain | 1 | 0 | 36 | 1.08 | 55 | same |
| 10,000 | plain | 2 | 0 | 37 | 1.17 | 55 | same |
| 10,000 | bad | 1 | 0 | 36 | 1.45 | 55 | same |
| 10,000 | bad | 2 | 0 | 37 | 1.25 | 55 | same |
| 100,000 | plain | 1 | 0 | 196 | 1.20 | 361 | same |
| 100,000 | plain | 2 | 0 | 197 | 1.05 | 361 | same |
| 100,000 | bad | 1 | 0 | 197 | 1.08 | 362 | same |
| 100,000 | bad | 2 | 0 | 198 | 1.05 | 362 | same |

**Pass condition: exit 0. Pass, 8 of 8.**

### 7.3 nqp and Rakudo `make test`

`stage.sh maketest`, 13:32:40-13:40:45 (`evidence3/maketest/`):

| Project | Prefix | Exit | Time | Load | Files / tests | Result |
|---|---|---|---|---|---|---|
| nqp | po-c-base | 0 | 18 s | 1.09 | 150 / 13746 | PASS |
| nqp | po-o-base | 0 | 17 s | 1.12 | 150 / 13746 | PASS |
| rakudo | po-c-base | 2 | 164 s | 1.28 | 600 / 11182 | FAIL (1 file) |
| rakudo | po-o-base | 2 | 166 s | 1.19 | 600 / 11182 | FAIL (1 file) |

The per-file verdict lists are byte-identical between the sides (nqp 150, rakudo 600), and `po-c-base`'s to the
sixth C reference run's `po-b-base` lists (the seventh run); Rakudo's one failing file on both is
`t/04-nativecall/02-simple-args.t` 17-18, TODO passed `xx-fixed-in-rakuast.rakutest` 71-72 on both.
**Pass condition: the control's per-file verdicts. Pass.**

### 7.4 The spectest

`stage.sh spectest`, 13:40:45-14:12:52, base `po-c-base`, head `po-o-base`, base head head base (peak 5.87-6.15
GB, `oom` and `oom_kill` 0; the 1-minute load waited below 2.0; no `raku` or `moar` process before any run):

| Run | Side | Start | Load before (1, 5, 15) | Exit | Files / tests | Failing files | Wall | Peak RSS |
|---|---|---|---|---|---|---|---|---|
| 1 | base | 13:42:45 | 1.05 3.56 2.64 | 2 | 1365 / 138712 | S03-sequence/misc.t | 360.90 s | 781,264 kB |
| 2 | head | 13:50:47 | 1.89 12.22 8.99 | 2 | 1365 / 138712 | S03-sequence/misc.t | 360.80 s | 784,156 kB |
| 3 | head | 13:58:49 | 1.94 14.01 12.81 | 2 | 1365 / 138712 | S03-sequence/misc.t | 360.08 s | 780,052 kB |
| 4 | base | 14:06:51 | 1.79 14.13 15.02 | 2 | 1365 / 138712 | S03-sequence/misc.t | 360.45 s | 781,084 kB |

- **The four verdict lists are byte-identical** (`lists-summary.txt`), and equal to the sixth C reference run's
  `po-b-base` list. No file fails on one side only.
- `S03-sequence/misc.t` (planned 33, ran 32), every run; TODO passed `S02-types/native.rakudo.moar`, every run.
- One SIGSEGV per run in `coredumpctl` (13:48:07, 13:56:07, 14:04:10, 14:12:11), each the NativeCall test's own
  `strdup(int64)` child, on both sides alike.
- Wall medians: base 360.67 s, head 360.44 s (head/base 0.999); peak RSS 1.001; user 0.999, system 0.997
  (`analysis.txt`; not a timing comparison).

**Pass condition: zero new failures against the control. Pass.**

### 7.5 The full-cleanup runs

`stage.sh cleanup`, 14:12:52-14:16:04 (`evidence3/cleanup/runs.tsv`): `tools/bench/gc/cleanup.sh --runs=20`,
then `--stress --runs=20`:

| Side | Programs | Total | Exit | Load before |
|---|---|---:|---:|---:|
| po-c-base | plain | 60/60 | 0 | 1.91 |
| po-o-base | plain | 60/60 | 0 | 1.81 |
| po-c-base | `--stress` | 60/60 | 0 | 1.72 |
| po-o-base | `--stress` | 60/60 | 0 | 1.80 |

No run failed; OB61's signature was not seen, 0 of 120 a side. **Pass condition: every run passes, apart from
OB61's signature. Pass.**

### 7.6 The Perl `Configure.pl --zig` build

`stage.sh perl`, 14:16:04-14:17:40 (`evidence3/perl/`): a source copy (`git archive` of 1bd77f5e4, no working
tree change; `source-copy.txt`) in the scratch directory, `po-p-perl` removed first, `perl Configure.pl
--zig=/usr/bin/zig --prefix=.superpowers/pb/po-p-perl && make -j12 install` under `MemoryMax=10G`: exit 0,
17 s; the copy removed after; the checkout not touched.

| Check | Result |
|---|---|
| `moar --version` | `This is MoarVM version 2026.11 built with JIT support` (the copy has no git) |
| `nqp-m -e 'say(42)'` | `42` |
| `MVM_zig_repr_ops` | all five Zig, as `po-o-base` (`po-c-base`: P6opaque C) |
| Exports | 3050, equal to `po-o-base`'s (diff exit 0) |
| nqp `make test` | Files=150, Tests=13746, PASS; per-file verdicts identical to `po-o-base`'s of 7.3 |

**Pass condition: builds, and the same results as the zig build's head. Pass.**

### 7.7 ASan with LeakSanitizer, both sides

`stage.sh asan` with `PO_ASAN_PREFIX=po-c-asan` (14:17:40-14:21:20) and `po-o-asan` (14:21:20-14:24:48)
(`evidence3/asan/<prefix>/`), each in a fresh scratch work tree:

| Side | nqp built against it | nqp `make test`, leaks on | The p6opaque programs, spesh and nospesh (12 runs) | Reports |
|---|---|---|---|---|
| `po-c-asan` | exit 0, 47 s | Files=150, Tests=13746, PASS | exit 0 each; stdout the same as 6.7's control output | none |
| `po-o-asan` | exit 0, 46 s | Files=150, Tests=13746, PASS | exit 0 each; stdout the same | none |

`probe.txt` on each side: both runners map that side's libmoar.so. **Pass condition: no report other than those
recorded on the C reference. Pass: no report on either side.** This is the first ASan row on the head: the
gate's passes ran it on the control only (3.9, 5.10).

### 7.8 The outcome at the final tree

**Every row passes.** The tree: `d248b4d82` (library C `e35468d15`).

| Row | Pass condition | Result |
|---|---|---|
| 7.1 the prefixes | build and boot | pass: six prefixes; `po-c-base`, `po-o-base` 3050 exports, as 6.5's |
| 7.2 the collector oracle | exit 0 | pass, 8/8 |
| 7.3 nqp and Rakudo `make test` | the control's per-file verdicts | pass; the control's equal to `0db6c385c`'s (seventh C reference) |
| 7.4 the spectest (roast `9d4a9873ce59`, four runs) | zero new failures | pass: four identical lists, equal to `0db6c385c`'s |
| 7.5 `cleanup.sh` plain and `--stress`, 20 runs | every run passes but OB61 | pass, 240/240 |
| 7.6 Perl `Configure.pl --zig`, nqp `make test` | builds; the head's results | pass |
| 7.7 ASan with LeakSanitizer, control and head | no report but the recorded | pass: no report |
| the head's unit tests on `-Doptimize=safe` and with `-Ddebug-helpers=true` (run in Task 8 Step 4, below) | exit 0 | pass: 417/429 and 421/433 |

The rows not repeated here hold from the fix waves' checks at `d248b4d82`: the export set, `diff.sh` all and
p6opaque on four settings with the census, and the unit tests in four selections (6.7). The unit tests of the
head on `-Doptimize=safe` and with `-Ddebug-helpers=true` had last run at `bce81db8a` (6.3), before the six
new unit rows and the C of 6.5-6.7, which the first wording of this paragraph did not say (the scoped
re-review's M-5); they were run again at the final tree in Task 8 Step 4 (below). Valgrind and the cost row
were not run again (not required at the final tree). No hunt.

**The head's unit tests on safe and with the dump, at the final tree** (2026-12-17 14:36:44-14:39:54,
`po-raw/evidence3/unit-safe-dbgh/`, `master.log`): `po-raw/unit.sh` as in 6.3, with
`PO_UNIT_SELECTIONS="VMArray,P6int,P6num,P6str,P6opaque"`, each zig build under `systemd-run --user --scope
-p MemoryMax=10G` (unit.sh's own), `ulimit -c 0`, the 1-minute load below 2.0 before each; nothing else ran.

| Selection | Options | Tree (`commit.txt`) | Exit | Time | Load before | Build Summary | repr-test |
|---|---|---|---|---:|---:|---|---|
| head | `-Doptimize=safe -Dstrip=false` | `ecd9a58e0`, no diff: the code of `d248b4d82` | 0 | 104 s | 0.20 | 93/93 steps; **417/429** (12 skipped) | 239/239 |
| head | `-Ddebug-helpers=true` | `ecd9a58e0` + the uncommitted `docs/zig-build.md` and `serialization.c` comment of Step 4 (`013ea0d97`, `849f6949b`; the C change is comment lines only) | 0 | 86 s | 1.97 | 93/93 steps; **421/433** (12 skipped) | 243/243 |

Both as expected: the safe head equals the four default selections' 417/429 of 6.7, and the dump adds its
four tests (415/427 at `bce81db8a` + the six rows). gc-test 62 pass, 5 skip; shim-test 13; hash-str-test 103
pass, 7 skip, in both. **Pass.**
