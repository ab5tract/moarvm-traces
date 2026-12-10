# The other known bugs: the evidence at the tip (Task 8)

Spec `traces/llm/specs/2026-12-07-known-bugs-design.md`, Task 8 ("the three builds at the tip plus the safe
and the stress builds; the reproductions of every entry; the differential; the suites; the spectest on the
latest roast against the start; the full-cleanup runs against the control; the register's state table; the
candidates list"). Run on 2026-12-10 from 09:27 CET by one agent (Opus), evidence and records only: no file
under `src/`, `build/` or `tools/` was changed. The shape is `pb-evidence.md`'s.

Raw files: `kb-evidence-raw/` (copies of `<MoarVM>/.superpowers/pb/kbt/`, which is not committed, with the
MoarVM checkout written `<MoarVM>` and the home directory `<home>`). Drivers: `kb-evidence-raw/master.sh`
(stages, made from `kb-repossession-raw/evidence-tip.sh` and `pb-evidence-raw/master.sh`; start, end and
exit of each stage in `master.log`), `job3.sh` (roast, spectest, then the later stages), `valgrind.sh`
(the container), `compare-summary.py` (the row comparisons), `collect.sh`, `upstream-apply.sh`.

Marks: **[ran]** a run of this job; **[read]** from reading code or records.

SUMMARY-TO-FILL

## 1. The builds, and the exports [ran]

MoarVM branch `zig-known-bugs`. The builds were made from the working tree at HEAD `584e20e69`, whose only
change against `518e404b5` (the last commit that changes `src/`) is the `traces` pointer (`git diff --stat
518e404b5 584e20e69`: `traces | 2 +-`). So every library has the code of `518e404b5`, and `moar --version`
says `2026.11-642-g584e20e69`. No MoarVM commit was made until the end of the runs, so the version string
did not move under `zig build test`. Zig 0.17.1. nqp checkout `aedc16465`; Rakudo checkout `96e42c25eb`
(`start-state.txt`).

Eleven prefixes under `.superpowers/pb/`, built one at a time by `pb-base-raw/build.sh` with
`PB_BUILD_MAX_LOAD=12` (`builds.tsv`, full logs in `build-logs/`), 09:28 to 09:36:

| prefix | options | seconds | load before | libmoar.so bytes | `.text` bytes | exports |
|---|---|---:|---:|---:|---:|---:|
| `kbt-c4` | `-Dzig-reprs=false` | 45 | 0.21 | 11,436,920 | 2,417,711 | 3046 |
| `kbt-c3` | `-Dzig-reprs=VMArray` | 38 | 0.72 | 11,433,880 | 2,414,783 | 3046 |
| `kbt-zz` | (default) | 37 | 0.91 | 11,433,880 | 2,414,735 | 3046 |
| `kbt-a4` | `-Dzig-reprs=false -Dasan=true` | 107 | 0.95 | 56,489,248 | 5,430,879 | 2472 |
| `kbt-az` | `-Dasan=true` | 72 | 1.08 | 56,366,056 | 5,387,807 | 2472 |
| `kbt-d4` | `-Doptimize=debug -Dzig-reprs=false` | 6 | 1.02 | 29,970,128 | 5,308,794 | 3048 |
| `kbt-sf` | `-Doptimize=safe -Dstrip=false` (the safe build) | 66 | 2.46 | 38,496,144 | 2,750,690 | 3046 |
| `kbt-cs` | `-Dzig-reprs=false -Dgc-debug=1 -Dnursery-size=524288` (stress, control) | 48 | 1.80 | 11,527,592 | 2,505,791 | 3048 |
| `kbt-zs` | `-Dgc-debug=1 -Dnursery-size=524288` (stress, head) | 39 | 2.23 | 11,523,720 | 2,502,159 | 3048 |
| `kbt-gs` | `-Dzig-gc=false -Dzig-reprs=false -Dgc-debug=1 -Dnursery-size=524288` (stress, the C collector) | 38 | 1.63 | 11,530,648 | 2,508,191 | 3048 |
| `kbt-nm` | `-Dmimalloc=false` (for OB25's shim) | 40 | 1.42 | 10,982,896 | 2,075,279 | 2449 |

The start, run only: `pb2-c4`, `pb2-c3`, `pb2-zz` (`e866e80ad`; `.text` 2,369,637, 2,361,525, 2,361,701;
3037 exports each). Every tip library boots nqp through the runner and reports its own prefix
(`exports/boot.txt`; the two AddressSanitizer ones through `kba-zz`'s `nqp-m`).

**Exports** (`exports/exports-cmp.txt`, `exports-differences.txt`):

- `kbt-zz` against `kbt-c4`, `kbt-c3`, `kbt-sf`: identical lists (3046). `kbt-zs` against `kbt-cs` and
  `kbt-gs`: identical (3048: the 3046 and `MVM_gc_debug_find_region`, `MVM_gc_debug_log_collection`, as
  in every gc-debug build). `kbt-d4` has two more. `kbt-nm` has 597 fewer (mimalloc's `mi_*`), and the two
  AddressSanitizer libraries have the same 597 fewer and 23 of their own.
- **Against the start: nine symbols added, none removed**, the same nine in the three selections:
  `MVM_calloc_after_null`, `MVM_malloc_after_null` (OB25, `c294d9bb7`'s cold path),
  `MVM_nativecall_deserialize_struct_repr_data`, `MVM_nativecall_inlined_bind`,
  `MVM_nativecall_inlined_get` (Task 4), `MVM_p6opaque_box_keeps_value` (Task 5),
  `MVM_serialization_layout_differs`, `MVM_serialization_unwind_reader_entries` (Task 2 and the E wave),
  `MVM_thread_sleep` (Task 9, OB13's fix). Which commit added each is **[read]** from their names and the
  task records, not from a bisection.
- `.text` grew from the start by 48,074 bytes (`-c4`), 53,258 (`-c3`) and 53,034 (default).

## 2. Unit tests [ran]

`kb-task7-raw/unit.sh` (`zig build unit-test --summary all`, the three selections, `MemoryMax=10G`, load
under 2.0 before each), three times; outputs `unit/`, `unit-safe/`, `unit-nomimalloc/` (each `unit.tsv`,
the three logs, `commit.txt`):

| run | default | `-Dzig-reprs=VMArray` | `-Dzig-reprs=false` |
|---|---|---|---|
| plain | exit 0, 65 s: 93/93 steps; 361/373 passed, 12 skipped | the same, 64 s | the same, 65 s |
| `-Doptimize=safe -Dstrip=false` | exit 0, 78 s: 361/373, 12 skipped | the same, 86 s | the same, 86 s |
| `-Dmimalloc=false` | exit 0, 62 s: 357/373, 16 skipped | the same, 65 s | the same, 63 s |

Roots in each plain and safe run: repr-test 183 of 183, gc-test 62 pass 5 skip, shim-test 13, hash-str-test
103 pass 7 skip, which is the last wave's count at `518e404b5` (`kb-last-wave.md`, "OB188, the reader").
With `-Dmimalloc=false` repr-test is 179 pass, 4 skip: four of its tests skip themselves without mimalloc
(which four was not looked up). `zig fmt --check src/zig build.zig build/zig tools/zig`: exit 0
(`unit/fmt.txt`). The safe logs have no panic (they ran; the step counts are the plain runs').

## 3. The reproductions [ran]

Stage `rows-tip` (09:49 to 10:51) on the tip builds, stage `rows-start` (10:55 to 11:18) on the start builds
`pb2-c4`, `pb2-c3`, `pb2-zz` with the same programs (traces at `8f3acfd`, the branch's tip). Each set's
summary was compared by `compare-summary.py` (rows matched by the prefix's last two letters, setting and
case; prefix names inside outputs written `P-..`) with the latest kept "after" outputs of the task that
owns it; outputs `rows/`, `rows-start/`, comparisons `rows-compare/`.

### 3.1 The tip against the kept "after" outputs

| set (script) | builds | reference (latest after) | rows | the same | changed, and why |
|---|---|---|---:|---:|---|
| PB, the interlude (`PB-run.sh`) | c4 c3 zz | `ob-repro/pb-out-task7` (`pb2-*`) | 75 | 75 | 0 |
| OB44 (`OB44-*/run.sh`, `run-rakudo.sh`) | c4 c3 zz | `kb-p6opaque-raw/tip/ob44` (`kb5-*`) | 162 + 36 | all | 0 (files equal, prefix aside) |
| OB44 repossession (`run-repossess.sh`) | c4 c3 zz | `OB44-*/out-repossess` (`kb1-*`) | 6 | 6 | 0 |
| KB2 (`run.sh`) | c4 c3 zz | `kb-ewave-raw/rows` (`kbe-*`) | 324 | 324 | 0. Against Task 6's `kbs-zz` 4 `first:` rows differ, as the review's edit of `use-first.nqp` (traces `c0882cb`) says they should: they are the E wave's again |
| KB2 part 2 (`run-part2.sh`) | c4 c3 zz | `kb-ewave-raw/rows`; Task 6's `kb-small-raw/fix/kb2` | 52; 26 | 48; 26 | 4 against the E wave: the `fresh` row names the context `'<unknown>'` (E5, `eff2c4952`, the owner 2026-12-09) |
| KB2 under AddressSanitizer | a4 az | E wave (`kbe-a4`); Task 6 (`kbs-a4`) | 162 + 52 | as above | the same 4 `first` and 4 `fresh` rows; `kbt-az` equals `kbt-a4` row for row (162, 52); no sanitizer report |
| KB2 Debug | d4 | `kb-p6opaque-raw/tip/rows` (`kb5-d4`) | 162 + 26 | 162 + 14 | the 12 part-2 rows of the E wave (`demand`, `load` and `fresh`; OB72, E1, E2, E5), which `kb5` predates; every Debug row equals `kbt-c4`'s |
| KB3 (`run.sh`, `run-raku.sh`) | c4 zz | `kb-last-wave-raw/rows/kb3` (`kbw2-*`) | 258 + 26 | all | 0 |
| KB3 under AddressSanitizer | a4 az | `kb-ewave-raw/rows/kb3-asan` (`kbe-a4`) | 157 (a4) | 155 | 2: `big-4200` and `big-8187` with the specialiser now read every slot right (exit 0; it was exit 66 and a SEGV, and wrong values): OB63, Task 5. Against `kb5`: those and the 4 `name-count` rows of the E wave (E3's text). `kbt-az` gives the same; no report |
| KB3 Debug | d4 | `kbt-c4` | 129 | 129 | 0 |
| KB5 nqp and Raku (`kb-spesh-raw/fix/rows.sh`'s parts) | c4 zz | `kb-last-wave-raw/rows/kb5` | 200 + 36 | all | 0 |
| KB5 under AddressSanitizer | a4 az | the same (`kbw2-a4`) | 100 + 18 | all | 0; `kbt-az` equals `kbt-a4`; no report |
| KB5 probes (`probes.sh`) | c4 zz | `kb-spesh-raw/fix/probes-after.txt` | 64 lines | 60 | 4 lines of `ob56-await-migrates.raku`: "resumed on another thread" 176, 183, 173, 181 of 200 (167 to 185 before): a count of the scheduler, not a result; the backtrace is 10 frames on both |
| KB4 nqp (`run.sh`, all cases) | c4 zz | `kb-nativecall-raw/fix-wave/nqp` (`kbm-*`) | 228 | 228 | 0 (and its 28 `rows` equal "OB188, the reader"'s) |
| KB4 nqp under AddressSanitizer: all; `rows` with leaks on; `leaks` | a4 | the fix wave's | 114; 28; 6 | all | 0 |
| KB4 Raku (`fix/run-fix.sh`) | c4 zz | `kb-last-wave-raw/ob188-reader/raku` (`kbz-c4`); the fix wave's | 170; 340 | 160; 320 | 10 and 20, every one a heap address or the work directory's path only: with those written alike, 170 of 170 equal |
| KB4 Raku under AddressSanitizer, leaks off; on | a4 | "the reader" (`kbz-a4`); the fix wave's (`kbm-a4`) | 85; 85 | 85; 83 | 2 with leaks on: the same known leaks (`fix-inline-rules.raku`, `second-inline-struct-pointer-owner.raku`; `kb-nativecall.md`, the 7 leak cases), one allocation of 8 bytes fewer each (39,984 for 39,992; 159,960 for 159,968) |
| KB2 `fresh` through Task 4's form (`KB2_ONLY=fresh`) | c4 zz | the fix wave's | 4 | 4 | 0 |
| Rakudo `t/04-nativecall`; nqp `t/nativecall` | zz, a4 | (the base) | 31 files, 518 tests | | only `02-simple-args.t` 17-18 fail (OB15a), on both; nqp PASS on both; no sanitizer line |
| KB6 (`fix/run-fix.sh rows`, `ob121`) | c4 zz a4 az d4 | `kb-small-raw/fix/rows`, `ob121` | 15 + 20 | all | 0 (the `-az` rows have no reference: all exit 0) |
| KB6 shim (OB25 with `malloc(0)` NULL) | `kbs-nb` (before), `kbt-nm` | `kb-small-raw/fix/shim`, `followup/shim` | 8 | 4 | the before rows exit 1 as recorded; on `kbt-nm` all four exit 0, and only the shim's count of zero-byte requests moved (1,261 or 1,263 to 1,266, and so on) |
| the last wave's probes (OB182, OB32, OB183, OB189) and spesh logs | c4 zz | `kb-last-wave-raw/probes-after.txt` (`kbw2-*`) | 761 lines | all but timings | 0, apart from "compilation took N us" |
| OB188 (`run-ob188.sh`) | c4 zz a4 az | `kb-last-wave-raw/ob188-reader/ob188-after.txt` | 9 lines + 3 | all | 0: "Serialization error: CStruct's attribute 2 is an inlined CArray with a member type of REPR P6str." for the get and the bind on each (`a99a98ddc`); the probes file's older lines (the bind's refusal of `619ec4a51`) are not the reference |
| the last wave's probes under AddressSanitizer | a4 az | the same file's `kbw2-a4` lines | | all | 0 (`ob32-contexts` not run here); no report |
| OB56 (`run-ob56.sh`, 10 runs each) | d4, a4 and az (`kba-zz`'s `rakudo-m`), zz | `kb-spesh-raw/followup/ob56` | 40 | | 40 of 40 exit 0 with `ok 10`; no sanitizer summary |

**So every changed row is one of: E5's text, the E wave's (against `kb5`), OB63's fix (against the E wave),
the scheduler's count, heap addresses and paths, the shim's request count, or the leak split.** None is
unexplained.

### 3.2 The start against the tip

The same programs on `pb2-*` (the start) and on `kbt-*`, the ordinary selections only (no start build has
AddressSanitizer or Debug). Addresses, PIDs and work paths written alike (`rows-compare/start-vs-tip.tsv`
and one `start-vs-tip-*.txt` per set, which lists every changed row):

| set | rows | the same | changed | exits at the start | exits at the tip |
|---|---:|---:|---:|---|---|
| PB (the interlude) | 75 | 75 | 0 | 0:75 | 0:75 |
| OB44 nqp | 162 | 96 | 66 | 0:108, 139:54 | 0:162 |
| OB44 Rakudo | 36 | 12 | 24 | 0:18, 139:18 | 0:36 |
| OB44 repossession | 6 | 0 | 6 | 139:6 | 0:6 |
| KB2 | 486 | 156 | 330 | 0:420, 1:12, 134:6, 139:48 | 0:396, 1:90 |
| KB2 part 2 | 78 | 24 | 54 | 0:48, 3:6, 139:24 | 0:48, 1:30 |
| KB3 nqp | 258 | 106 | 152 | 0:184, 1:4, 124:4, 139:66 | 0:250, 1:8 |
| KB3 Raku | 26 | 8 | 18 | 0:16, 139:10 | 0:22, 1:4 |
| KB5 nqp | 200 | 110 | 90 | 0:168, 1:10, 139:22 | 0:196, 1:4 |
| KB5 Raku | 36 | 18 | 18 | 0:30, 1:1, 135:1, 139:4 | 0:36 |
| KB4 nqp | 228 | 104 | 124 | 0:212, 1:12, 139:4 | 0:176, 1:52 |
| KB4 Raku | 340 | 94 | 246 | 0:266, 1:24, 134:12, 139:38 | 0:272, 1:68 |
| KB2 `fresh` (Task 4's form) | 4 | 0 | 4 | 139:4 | 0:4 |
| KB6 | 10 | 8 | 2 | 0:10 | 0:10 |
| KB6 ob121 | 10 | 6 | 4 | 0:10 | 0:10 |

At the start 321 rows end in a signal (139, 134, 135) or a time limit (124); at the tip none does. The exits
of 1 at the tip are refusals (the texts each task's record gives). The last wave's probes at the start
(`rows-start/last-wave-probes.txt`): OB182 "wrong rounds 200000 of 200000" in every setting, the type-object
`elems` and unbox rows as `kb-last-wave.md` records them before its fix. That each changed row is the
change its task intended is **[read]**: this job compared the tip with the kept "after" outputs (3.1), which
the task records held to their before; it did not judge the 1,138 changed start rows one by one.

## 4. The differentials [ran]

`tools/bench/repr/diff.sh --programs=all` (three runs a side, both settings, the serialization cross-reads,
the specialiser's census), one at a time, 11:18 to 11:55:

| base | head | exit | seconds | result |
|---|---|---:|---:|---|
| `kbt-c4` | `kbt-zz` | **0** | 438 | identical: C against Zig at the tip |
| `kbt-c3` | `kbt-zz` | **0** | 443 | identical |
| `kb5-c4` (tip of 2026-12-09) | `kbt-c4` | 1 | 437 | 11 changed lines, below |
| `kb5-zz` | `kbt-zz` | 1 | 439 | the same 11 lines |
| `pb2-zz` (start) | `kbt-zz` | 1 | 437 | below |

Lines per program at the tip: diff-nqp 11,128; diff-raku 2,497; serial 205; devirt 10; p6int 2,684; p6num
551; p6str 195; p6-raku 956; p6-serial 178.

`kb5` to the tip, both selections, the same lines in each of the three runs:

- p6int, 6 lines, both settings: `intcache.{0,1,7,13,14}.bootint.box_u: 0` now `1` and
  `opaque.tracked.u64` now prints `18446744073709551613` where it printed `-3`. The first is D9 (Task 5: the
  integer cache now gives `box_u` of a small value the cached object); the second OB182 (`coerce_u_s`).
- p6-raku, 5 lines: `cstruct.accessors` reads the uint64 member as `18446744073709551615` (was `-1`; OB182's
  printing or OB111), and `native.variadic.unsigned8.{128,255}.{ld,lu}` print `128` and `255` (were `-128`,
  `-1` and their unsigned 64-bit forms): OB34 (Task 4).
- The census differs in every program only by the literal kind: `liti16` is now `litui16` where an
  attribute offset or an object size is the operand (OB63, `d35bbc898`, the oplist); with the two written
  alike, 0 lines differ.

These attributions are **[read]** (from the line names and the records), the lines are a run.

The start to the tip adds OB44's lines: p6int `opaque.stub.{1,2,4,8,16,32}.mixin` and the num stub line
of p6num now read `b=77/77 extra=0/0` where the start read `b=0/0 extra=77/77` (the stub-laid-out class),
and the census's `sp_fastcreate` of `StubRead*` allocates 40 bytes where the start allocated 48. diff-nqp,
diff-raku, serial, devirt, p6str and p6-serial are identical between the start and the tip.

Raw: `diff/` (each comparison's log, the libraries each side mapped, the load, and every changed line of
every output and census file, `*-changed-lines.txt`; the 39 MB output directories are not committed).

## 5. The suites [ran]

`pb-maketest-driver.sh` (12:10 to 12:27; each run's probe shows the library of its prefix; `suites/`):

| suite | build | exit | summary | verdict list against the base's (`pb-base-raw/suites/`, `pb0-zz`) |
|---|---|---:|---|---|
| nqp (CI's `prove`) | `kbt-c4` | 0 | Files=150, Tests=13746, PASS (17 s) | equal |
| nqp | `kbt-zz` | 0 | the same (17 s) | equal |
| nqp | `kbt-d4` (Debug) | 0 | the same (48 s) | equal |
| nqp | `kbt-sf` (safe) | 0 | the same (17 s) | equal |
| Rakudo `make test` | `kbt-c4` | 2 | Files=600, Tests=11182, FAIL (121 s) | equal: OB15a's `02-simple-args.t` only |
| Rakudo `make test` | `kbt-zz` | 2 | the same (120 s) | equal |
| Rakudo `make test` | `kbt-d4` (Debug) | 0 | Files=600, Tests=11182, **PASS** (411 s) | one line differs: `02-simple-args.t` passes (OB15a does not show on a Debug build, as at `kb5-d4`) |

At `kb5-d4` (`kb-p6opaque.md` 11) the Debug Rakudo suite crashed in `26-channel-closed-promise-race.t`
(OB56's race); at the tip it passes. In the suites' outputs: 0 lines with any of the campaign's refusal texts
("P6opaque's layout needs an object of", "missing attribute name", "changed while the type was composed",
"Incompatible attribute layouts", "is already composed", "must compose", "Serialization error", "already
built", "Internal error: an inlined member"), 0 with "oops" or "AddressSanitizer"; "panic" only as the name of
`t/nqp/114-pod-panic.t` (`suites/lists-cmp.txt`). A refusal that a caller caught leaves no text: the search
says only that none reached an output.

**The nqp and the Rakudo builds under the tip's library** (`pb-survey-raw/run-survey.sh`, copies of the
checkouts under the work directory, `builds-under-kbt-zz/`): nqp `make clean; make` exit 0 (12:29:20 to
12:29:37), Rakudo build exit 0 (12:29:39 to 12:33:12), each mapping `kbt-zz`'s library; full logs kept
(48 and 137 lines).

**AddressSanitizer suites** (`kb-asan-raw/run-suites.sh kbt-az`, `KBA_TEST_MEMORY=16G`, its memory guard,
4 test jobs, `detect_leaks=0`; 12:38 to 13:12; `asan-suites/`):

| stage | exit | seconds | reports | result |
|---|---:|---:|---:|---|
| nqp build | 0 | 47 | 0 | |
| nqp test | 0 | 16 | 0 | Files=150, Tests=13746, PASS |
| nqp install | 0 | 2 | 0 | |
| Rakudo build | 0 | 464 | 0 | |
| Rakudo test | 2 | 1488 | **0** | Files=600, Tests=11182, FAIL: `02-simple-args.t` only (OB15a) |

Against the earlier tip's lists (`kb-p6opaque-raw/tip/asan-suites/`) one line differs:
`t/02-rakudo/26-channel-closed-promise-race.t` was `notok` there (OB56's report, `run_handler`) and is `ok`
now. **OB56: gone** in this run and in the 40 runs of section 3. **OB61** (`t/12-rakuast/sub.rakutest`, kept
open by the owner) passed in this one run, as it did at `kb5-az`; one run says nothing of a rate of one in
five.

## 6. Spectest on the latest roast [ran]

`git fetch origin` in `<Rakudo>/t/spec` at 11:55:30 (it reached the remote: `FETCH_HEAD` written then, and
`git ls-remote origin master` gives the same commit); `origin/master` is
**`9d4a9873ce59181809ab05b9b60995bbcb9d1430`** ("Add test for https://github.com/rakudo/rakudo/issues/6972",
2026-12-06), the commit roast was already at, so `git checkout --detach origin/master` changed nothing
(`spectest/roast.txt`). Both sides record `9d4a9873c` (`spectest/runs.log`).

`pb-spectest-driver.sh <out> pb2-zz kbt-zz`: per side `make -o spectest_update spectest`, `TEST_JOBS=24`,
`MemoryMax=24G`, the `.precomp` directories removed first, a probe that `./rakudo-m` maps the side's
library, no `raku` or `moar` process before either run; one after the other:

| side | start | load before (1, 5, 15 min) | exit | harness summary | wall | peak RSS |
|---|---|---|---:|---|---|---:|
| `pb2-zz` (start) | 11:55:31 | 0.92 1.07 1.08 | 2 | Files=1365, Tests=138712, FAIL | 5:38.94 | 789,584 kB |
| `kbt-zz` (tip) | 12:03:10 | 1.91 11.69 7.94 | 2 | Files=1365, Tests=138712, FAIL | 5:35.48 | 799,128 kB |

- **The two verdict lists (1,365 files) are byte-identical** (`cmp` exit 0), and equal to the interlude's tip
  list at the same roast (`pb-evidence-raw/spectest/pb1-zz.list`). No file differs, so none was run again.
- Both fail one file, `t/spec/S03-sequence/misc.t`: the one `pb-evidence.md` section 9 explains (a roast test
  newer than the Rakudo checkout). It is Rakudo's against this roast, not this campaign's.
- Wall 0.990 of the start's, peak RSS 1.012; no bar. The tip's run began 2 minutes after the start's ended,
  with the 5-minute load still at 11.69 from it (the driver waits for the 1-minute load only).

## 7. Full cleanup [ran]

`tools/bench/gc/cleanup.sh`, as `pb-evidence.md` section 10: `moar --full-cleanup` of nqp on the three
programs, `MemoryMax=8G`, `timeout 60`; a run passes when it exits 0 and its last line is `main returning`.
Control: the C REPRs (`kbt-c4`, `kbt-cs`), as the earlier evidence; added: the C collector, `kbt-gs`
(`-Dzig-gc=false -Dzig-reprs=false`). 12:33 to 12:38 (`cleanup/`):

| prefix | runs | running.nqp | blocked.nqp | three.nqp | total | load before |
|---|---|---:|---:|---:|---:|---:|
| `kbt-c4` (control) | plain, 20 | 20/20 | 20/20 | 20/20 | 60/60 | 1.32 |
| `kbt-zz` (head) | plain, 20 | 20/20 | 20/20 | 20/20 | 60/60 | 1.29 |
| `kbt-cs` (control, C REPRs) | `--stress`, 100 | 100/100 | 100/100 | 100/100 | 300/300 | 1.23 |
| `kbt-zs` (head) | `--stress`, 100 | 100/100 | 100/100 | 100/100 | 300/300 | 1.46 |
| `kbt-gs` (control, C collector) | `--stress`, 100 | 100/100 | 100/100 | 100/100 | 300/300 | 1.11 |

`coredumpctl list` since the stage's start: "No coredumps found". OB13's crash (1 in 300 at the interlude's
tip; 29 in 12,500 unfixed in `kb-ob13.md`) did not show: 0 in 900 stress runs here, after 0 in 10,000 at
`b40c6b0e6` (`kb-ob13.md` section 11). At these counts 0 against 0 is only consistent with the fix.

SECTIONS-TO-FILL
