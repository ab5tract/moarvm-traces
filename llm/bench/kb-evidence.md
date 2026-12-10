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

**Summary.** At the tip (`518e404b5` code): eleven builds exit 0; unit tests pass (361/373, 12 skipped; safe
the same; `-Dmimalloc=false` 357/373); every reproduction row equal to its kept "after" output or explained
(3.1); start to tip, 321 signal or timeout rows become 0; the differentials show only the campaign's fixes
(D9, OB182, OB34, OB63's operand, OB44); nqp suites pass, Rakudo fails only OB15a (Debug passes); the
AddressSanitizer suites have 0 reports, OB56 gone; spectest on roast `9d4a9873c` byte-identical verdicts
start and tip (one Rakudo-vs-roast failure); full cleanup 1,020 of 1,020; instruction counts move only
`box_u` (+20 a box, D9); cost rows as section 9; valgrind in the container 0 errors in 1,116 runs, every row as on the ordinary build, OB60's report gone without its suppression (section 10). **No new failure.**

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

## 8. Instruction counts [ran]

`pb-bench-instructions.sh` (the earlier campaigns' recipe: `perf stat -e instructions:u`, 3 runs a row, the
median; `spesh` and `nospesh`), start `pb2-zz` against tip `kbt-zz`, 13:12 to 13:24, the 1-minute load 1.26
to 1.43 before each row (`instructions/load.log`). The recipe's summariser accepts only prefixes whose name
begins with `pb`, so it left `kbt-zz` out of its `instructions.tsv`; `kb-evidence-raw/instructions-summary.py`
reads the same per-run files and writes `instructions-all.tsv` and `comparison.tsv` (per iteration: the
difference of the medians over the row's iterations; "apart": the two sides' three-run ranges do not
overlap). No bar.

| setting | row | start | tip | ratio | per iteration |
|---|---|---:|---:|---:|---:|
| spesh | startup | 155,061,704 | 155,782,153 | 1.00465 | - |
| spesh | `box_i` | 22,629,585,948 | 22,655,970,190 | 1.00117 | +1.055 |
| spesh | **`box_u`** | 21,662,175,904 | 22,157,940,068 | **1.02289** | **+19.831** |
| spesh | `box_n` | 20,365,986,558 | 20,379,052,345 | 1.00064 | +0.261 |
| spesh | `box_s` | 17,751,226,175 | 17,764,868,172 | 1.00077 | +0.273 |
| nospesh | startup | 116,350,471 | 117,062,175 | 1.00612 | - |
| nospesh | **`box_u`** | 29,083,598,518 | 29,484,148,436 | **1.01377** | **+16.022** |
| nospesh | `box_i` | 29,832,823,981 | 29,836,059,105 | 1.00011 | +0.129 |

Every other row (the unboxes, and the 46 attribute bind and read rows of both settings) is within
-0.04 to +0.13 instructions an iteration (`comparison.tsv`). `box_u` is the one row that moved: about 20
instructions a box with the specialiser on and 16 with it off. D9 (`769c141bd`: `box_u` of 0 to 14 gives the
int cache's object, tested as unsigned) adds a test and a cache lookup on this path; that it is D9 and not
another commit is **[read]**, not bisected. The start's `box_u` was the one box without a cache test, so the
tip's is the same shape as `box_i`'s.

## 9. Cost rows [ran]

`kb-spesh-raw/evidence-cost.sh` (Task 5's E3 rows; `perf stat -r 5`, instructions) start `pb2-c4` against
tip `kbt-c4`, and `pb2-zz` against `kbt-zz`, 13:24 to 13:26 (load before 1.24); then the earlier task's
200,000 `42 but R` mixins in Raku on all four, and `kb-repossession-raw/start-cost.py` (wall and peak RSS of
`rakudo-m -e ''`, 60 rounds) on `pb2-zz`, `kb5-zz` (Task 5's tip) and `kbt-zz` (`cost/`). No bar.

| row (fix) | `pb2-c4` | `kbt-c4` | ratio | `pb2-zz` | `kbt-zz` | ratio |
|---|---:|---:|---:|---:|---:|---:|
| P1 (OB23) positional and associative ops, lego JIT | 2,340.9M | 2,378.6M | 1.0161 | 2,329.5M | 2,361.3M | 1.0136 |
| P1 (OB23) the same, expression JIT | 2,408.1M | 2,448.1M | 1.0166 | 2,395.3M | 2,433.5M | 1.0159 |
| P2 (OB29) box/unbox pairs, 64-bit type | 1,933.7M | 1,933.3M | 0.9998 | 1,934.4M | 1,931.2M | 0.9983 |
| **P2 (OB29) box/unbox pairs, 8-bit type** | 1,932.1M | 2,706.2M | **1.4007** | 1,935.2M | 2,704.5M | **1.3976** |
| P3 (D9) `box_u` through `MVM_repr_box_uint` | 1,389.6M | 1,223.4M | 0.8804 | 1,407.2M | 1,246.2M | 0.8856 |
| P3 (D9) `box_u` in JIT-compiled code | 644.5M | 538.3M | 0.8351 | 643.4M | 535.1M | 0.8317 |
| P8 (OB113) Raku `--> uint` into a scalar | 1,671.0M | 1,685.1M | 1.0084 | 1,673.6M | 1,686.6M | 1.0078 |
| P8 (OB111) native calls returning an unsigned long | 2,980.6M | 2,970.6M | 0.9966 | 2,976.7M | 2,981.9M | 1.0018 |
| P9 (OB56) throws and rethrows | 12,939.7M | 12,957.6M | 1.0014 | 12,973.2M | 12,965.7M | 0.9994 |
| P11 (OB63) KB3's rebless loop, 1 attribute | 1,201.7M | 1,295.8M | 1.0783 | 1,203.1M | 1,297.1M | 1.0781 |
| P11 (OB63) the same, 8 attributes | 1,245.8M | 1,782.8M | 1.4310 | 1,247.3M | 1,785.1M | 1.4312 |
| P11 (OB63) the same, 64 attributes | 1,365.1M | 5,616.5M | 4.1143 | 1,365.2M | 5,615.7M | 4.1134 |
| `rakudo-m -e ''` | 820.0M | 833.4M | 1.0163 | 821.3M | 834.1M | 1.0156 |
| 200,000 `42 but R` (Raku) | 50,333.8M | 50,448.4M | 1.0023 | 50,350.7M | 50,468.1M | 1.0023 |

- **The rebless rows** are Task 3's layout check in `change_type` (`63d873e2a`, the comparison of the shared
  classes' names as strings), not OB63: `kb-p6opaque.md` 11.1 measured the same three rows `kb4-c4` to
  `kb5-c4` as 1,206.9M to 1,293.7M, 1,249.3M to 1,788.0M and 1,367.3M to 5,679.6M; the tip is within 1% of
  those after-figures. The row's label ("P11") is the program's origin (KB3's loop with OB63's JIT ops).
- **P2's 8-bit row, +40% (+774M)**: the cost of OB29's fix by construction (`5ca80115c` keeps a box/unbox
  pair whose box type is narrower than 64 bits, so that loop now boxes and unboxes where the start removed the
  pair and computed a wrong value); the 64-bit row is unchanged. **[read]** for the cause: no row of the start
  is right to compare with, and no earlier record has this row's numbers.
- **D9's rows fall** 12% and 17%: the cached object is no allocation.
- **The mixins**: +114.6M c4 and +117.4M zz (+0.23%, about 575 a mixin); at `kb5-c4` Task 3 measured
  +58M (+0.12%) for its check alone. The rest is later than Task 3 or other than its check; not attributed.
- **`rakudo-m -e ''`**: +1.6% (Task 3's check measured +1.2% at `kb5-c4`).

Wall and peak RSS of `rakudo-m -e ''` (60 rounds; one machine, no pinning, a rough figure):

| library | wall median (min, max) ms | peak RSS median (min, max) KiB |
|---|---|---|
| `pb2-zz` (start) | 85.0 (81.6, 88.1) | 120,748 (119,436, 123,112) |
| `kb5-zz` (Task 5's tip) | 85.9 (82.8, 90.8) | 122,644 (119,764, 123,016) |
| `kbt-zz` (tip) | 86.1 (82.7, 89.5) | 122,754 (120,924, 123,348) |

The tip against Task 5's tip: the same within the spread. Against the start: +1.3% wall, +1.7% RSS median,
both within the start's range.

## 10. Valgrind in the container [ran]

`kb-evidence-raw/valgrind.sh` (detached, PID 319330, from 13:28:54; `KBV_ROOT=<MoarVM>/.superpowers/kbt-valgrind`,
image `localhost/kbv-ubuntu2404`, the recipe of `kb-valgrind.md`). Builds `kbt-vzz` and `kbt-vc4` at
`518e404b5`, nqp for both and Rakudo for `kbt-vzz`: all exit 0 (13:28 to 13:38).

| set | runs | valgrind errors | against the ordinary build's rows (`kbv-rows-compare.py --without-valgrind`, `kbt-zz`/`kbt-c4`) |
|---|---:|---|---|
| KB2 `run.sh`, 81 rows, both settings, both prefixes | 324 | 0 in 324 | same 81 of 81 in each of the four prefix-settings |
| the same, specialiser on, `MVM_SPESH_BLOCKING=1` | 162 | 0 | not compared (no blocking reference row set) |

**Not finished when this record was written** (the job was still running at the hand-back): part2 (the
OB72 rows, which reported at `kb5` in `kb-p6opaque.md` 11.3), KB3 with a case limit of 1800 s (OB63's
rows), OB60's spesh-only blocking run with the `merge_graph-realloc-of-zero-bytes` suppression removed,
and the KB4 Raku programs. Their outputs will be under `$KBV_ROOT/work/` (`valgrind-steps.log`). OB60's
register row stays "evidence pending" until that run is read.

**The rest of the valgrind job, 2026-12-10** (read after the job ended at 15:32: `valgrind-steps.log`,
every step exit 0; nothing rerun). Each set summarised with `kbv-summarise.py <set>/*.txt` (the per-case
error blocks; the shim runs valgrind with `-q`, so a case without a report prints no valgrind line and
there is no per-case "ERROR SUMMARY"), then `kbv-rows-compare.py --without-valgrind <ordinary summary>
<set>/summary.tsv kbt-vzz=kbt-zz kbt-vc4=kbt-c4`, the ordinary summaries `.superpowers/pb/kbt/rows/kb2-part2`,
`kb3`, `kb2-rows` **[ran: the two scripts; read: the outputs]**. The sets used traces `7f20539` (part2),
`e05242b` (part2 blocking, KB3) and `1a9d5f8` (KB3 blocking, OB60): `git diff 7f20539 1a9d5f8` of
`ob-repro/KB2-repossession`, `KB3-p6opaque`, `KB4-nativecall` and `kb-valgrind-raw` is empty, so every set
ran the same scripts **[ran]**. Copies, home written `<home>`: `kb-evidence-raw/valgrind/<set>-summary.tsv`,
`-reports.tsv`, `-compare.txt`, `-times.tsv`, `-log.txt`, `kb4-raku-summary.tsv`, `kb4-raku-exits.txt`,
`valgrind-steps.log`, and the two KB2 compares (`kb2-compare.txt`, `kb2-blocking-compare.txt`).

| set | runs under valgrind | valgrind errors | against the ordinary build's rows | wall (zz + c4) |
|---|---:|---|---|---|
| part2 `run-part2.sh`, 13 rows, both settings (`part2-*`) | 52 | 0 in 52 | same 13 of 13 in each of the four prefix-settings (20 runs exit 1: the script's refusals, as on the ordinary build) | 101 + 100 s |
| the same, specialiser on, blocking (`part2-blocking-*`) | 26 | 0 | no blocking reference: against the non-blocking ordinary rows, same 13 of 13 on each prefix | 57 + 58 s |
| KB3 `run.sh`, case limit 1800 s, 129 rows a prefix (`kb3-*`) | 250 (258 rows; the 8 `unbox: the list ...` rows are `p6opaque-row.py`, no VM) | 0 in 250 | same 258 of 258 (64 + 65 a prefix; 8 runs exit 1, the `big-8188`/`big-8200` refusals, as ordinary); no row ended at the limit: the slowest, `big-8187`, 325 s | 1816 + 1765 s |
| the same, specialiser on, blocking (`kb3-blocking-*`) | 126 (130 rows, 4 of them `p6opaque-row.py`; and the 4 `p6opaque-row.py` rows of the other setting) | 0 | no blocking reference: against the non-blocking ordinary rows, same 134 of 134 (65 + 2 a prefix) | 372 + 370 s |
| OB60: KB2 `run.sh`, specialiser on, blocking, **no suppression file** (`ob60-nosupp-*`) | 162 | **0 in 162, no block of any kind** | against the non-blocking ordinary rows, same 81 of 81 on each prefix; `ob60-nosupp-reports.tsv` is byte-identical to the suppressed blocking set's `kb2-blocking-reports.tsv` | 251 + 252 s |
| KB4 Raku: `fix-refresh.raku`, `fix-inline-rules.raku`, `fix-inline-members.raku` with its 12 `.cases` lines, `kbt-vzz`, specialiser on (`kb4-raku-*`) | 14 | 0: every run "ERROR SUMMARY: 0 errors from 0 contexts (suppressed: 0 from 0)" | same 14 of 14 against `kb4-raku/summary.tsv`'s `kbt-zz` specialiser-on rows (exit 0 and the program's lines; compared by a one-off reading of the files, the valgrind lines left out) | 7 min in all |

The KB2 sets of the first table, compared the same way again: 324 of 324 same; the blocking set against the
non-blocking ordinary rows, 162 of 162 same. **In the whole job: 1,116 runs under valgrind, 0 errors**
(486 KB2, 78 part2, 376 KB3, 162 OB60, 14 KB4). One cosmetic slip in the blocking sets' not-run rows:
the case name of the two part2 "then the context's slots" rows reads `KB2_SC_HANDLE=not run
(KBV_KB2_SPESH_ONLY)`, because `run-part2.sh` takes the handle from an earlier case's output, which was the
shim's "not run" line; those rows are not run and not compared.

What it shows against the earlier valgrind records **[read]**:

- **OB60** (`4132b9f5a`): with `kbv.supp` left off (`valgrind.sh`'s `KBV_VALGRIND` replaces the whole
  command line, without `--suppressions`; no log line records the command, **[read]** from the script),
  the 162 specialiser-on runs report nothing. Before the fix the same report, `realloc() with size 0` in
  `merge_graph`, was on 71 of the 72 specialiser-on rows of the unsuppressed set (`kb-valgrind.md` 8),
  and every suppressed run showed it suppressed ("suppressed: 6 from 2" on `clean/small.nqp`, blocking).
  Here the KB4 runs, which keep the suppression and print their summaries, show "suppressed: 0 from 0"
  with the specialiser on. **OB60's report is gone.**
- **OB72**: the four rows that reported its null read at `kbx-*` and `kbw-*` (`kb-p6opaque.md` 11.3: "demand:
  the reader's own refusal inside a demand", the two "then the context's slots" rows, "fresh: an empty slot
  ..."; 24 runs there) have 0 errors in every prefix-setting here, with and without blocking, and the
  ordinary build's refusals (exit 1) or exit 0.
- **OB63**: the `big-4200` and `big-8187` rows with the specialiser on (with and without blocking, both
  prefixes), which reported JIT reads and writes at `kbx-*`, have 0 errors and exit 0 here, and `big-8187`
  ends within the 1800 s limit on every prefix-setting.

## 11. The register: proposed state table [read, from the runs above]

Not edited (the brief). Each row below is "fixed on `zig-known-bugs` (commits as the register has them),
review and evidence pending" today; the proposal is the text after the arrow, with the run that shows it.
"Equal to the kept after" means section 3.1 (every row equal or the differences explained there);
"changed from the start" section 3.2.

| bug | proposed state | the run at the tip |
|---|---|---|
| OB23 | fixed; evidence Task 8 | KB5 `ob23` rows (120; 15 ops on a type object, each "... requires a concrete object", `atpos_o`/`atkey_o` return null as ruled), on `kbt-c4` and `kbt-zz`, all settings, and their AddressSanitizer rows: equal to the kept after; cost P1 +1.4 to 1.7% (section 9) |
| OB25 | fixed; evidence Task 8 | KB6 `ob25-nqp`/`ob25-raku` rows exit 0; the shim rows on `kbt-nm` (`-Dmimalloc=false`): 1,266 to 5,794 requests for 0 bytes answered with NULL, every program exit 0, where `kbs-nb` (the C before) panics "could not allocate 0 bytes" (exit 1) |
| OB29 | fixed; evidence Task 8 | KB5 `ob29` rows (nqp 6, Raku 4): int8 128 gives -128, uint16 65537 gives 1, num32 0.1 rounded, before and after 200,000 calls; probe `review/ob29-bool-path.nqp` 0 and 0; cost P2 8-bit +40% (section 9) |
| OB31 | fixed; evidence Task 8 | KB5 `ob31` rows: "Cannot use dispatcher-track-attr on a native attribute narrower than 64 bits (attribute $!b is 8 bits)" |
| OB32 | fixed; evidence Task 8 | KB5 `ob32` rows ("the dispatch returned 5"); last-wave probe `ob32-contexts.nqp` (the uint outcome into five register kinds) equal to the kept |
| OB33 | fixed; evidence Task 8 | KB5 `ob33` rows: `captureposarg_u` gives 5 for a uint argument and 6 for an int one |
| OB35 | fixed; evidence Task 8 (compile time) | the `_Static_assert`s of `moar.c` hold in all eleven builds (GCC/Clang via Zig, Debug, safe, ReleaseFast, AddressSanitizer); the unit tests, section 2. No run can show more |
| OB42 | fixed; evidence Task 8 | KB6 `ob42-snapshot`: 56 SpeshCandidate objects, "verdict: fixed (every reference is described)", 0 references by index |
| OB46 | fixed; evidence Task 8 | KB5 `ob46` rows: before compose 1, after compose specialised and direct both 10 |
| OB56 | fixed; evidence Task 8 | `26-channel-closed-promise-race.t` 40 of 40 runs exit 0 `ok 10` (`kbt-d4`, `kbt-a4`, `kbt-az`, `kbt-zz`, 10 each); the AddressSanitizer Rakudo suite has it `ok` (was `notok`); the Debug Rakudo suite passes (crashed in it at `kb5-d4`) |
| OB60 | see section 10 | valgrind, KB2's specialiser rows with the suppression removed |
| OB63 | fixed; evidence Task 8 | KB5 `ob63` rows (nqp 52, Raku 24), the 4,200-attribute rows all "the bound string"; KB3's big rows; KB3 AddressSanitizer: the two big rows that the E wave's kept output had failing now pass (section 3.1); census `liti16` to `litui16` only (section 4) |
| OB72 | fixed; evidence Task 8 | KB2 `fresh` rows (4, exit 139 at the start, 0 at the tip) and part2's `fresh` rows: "No object at index 1 of serialization context '<unknown>': the slot is empty and the context has no reader ..." caught |
| OB82 | fixed; evidence Task 8 (unit only) | E4's unit test (alignment 0 refused) passes in the three selections, plain and safe; no Raku or nqp program reaches it (no REPR reports an alignment of 0) |
| OB110 | fixed; evidence Task 8 | KB5 `ob63` `big-pea-4200` and `big-create-4200` rows: every round trip right (the start: "MoarVM oops in spesh thread") |
| OB111 | fixed; evidence Task 8 | KB5 Raku `ob111` rows; cost P8 0.997 to 1.002 |
| OB113 | fixed; evidence Task 8 | probe `review/ob111-sibling-return-u.raku`: into a scalar 18446744073709551615, spesh and nospesh, c4 and zz, after 200,000 calls too |
| OB117 | fixed; evidence Task 8 | probe `revision/atkey-u-typeobj.nqp`: "atkey_u requires a concrete object (got a BOOTHash type object instead)" |
| OB120 | fixed; evidence Task 8 | KB6 `ob42-snapshot`: 1,033 StaticFrameSpesh objects, 22 lists that name a candidate or guard, "verdict: fixed" |
| OB121 | fixed; evidence Task 8 | KB6 `ob121` rows: young targets refused ("... targets an object/STable that is not in the old generation"), old targets loaded; the handle row equal |
| OB122 | fixed; evidence: read only | no row can show a missing write barrier; the gc-debug stress runs (900, section 7), the suites and the AddressSanitizer suites pass. The owner may want "fixed (read)" |
| OB143 | fixed; evidence: read only | a race no row reproduces; KB2's part2 `demand` rows (a throw inside a demand, the reader removed) equal to the kept after, the suites pass. As OB122 |
| OB151 | fixed; evidence Task 8 | `fix-wave/ob151-sc-rows.sh "kbe-zz kbt-zz kbt-c4" "kbt-zz kbt-c4"` (run for this record, `ob151/`): 48 reads of 24 files, pads 0 to 7, all "read; elems 3", including the eight files `kbe-zz` wrote before Task 4 (Task 4's reader refused six of them); the unit rows of `nativecall_rows_test.zig` |
| OB181 | fixed; evidence Task 8 | the 20 AddressSanitizer runs of OB56 (`kbt-a4`, `kbt-az`, LeakSanitizer on): no "SUMMARY: AddressSanitizer" line in any (the unfixed `kbj-a4` leaked in 10 of 10, `kb-spesh.md`) |
| OB182 | fixed; evidence Task 8 | last-wave probe `ob182-coerce-us.nqp` equal to the kept; diff `p6int` `opaque.tracked.u64` and `p6-raku` lines print unsigned (section 4); at the start 200,000 of 200,000 rounds wrong |
| OB183 | fixed; evidence Task 8 | last-wave probes `elems-typeobj-hot.nqp` (died 200,000, "elems requires a concrete object") and `elems-concrete-hot.nqp` (600,000 of 600,000) on c4 and zz, with their spesh logs |
| OB188 | fixed; evidence Task 8 | the OB188 rows and the reader lines (section 3.1) equal to the kept; KB4 rows |
| OB189 | fixed; evidence Task 8 | last-wave probes `unbox-typeobj-hot.nqp`, all eight ops: on a type object died 200,000 with the op's text; on a boxed value 200,000 of 200,000 give 7 |

## 12. Candidates for upstream [ran: apply; read: the rest]

`kb-upstream-candidates.md` has the five rows of Tasks 1 and 2; not edited here. The owner's ruling of
2026-12-07 stands: no new upstream pull requests for now. `kb-evidence-raw/upstream-apply.sh` checked, for
each of the 95 commits from `8ca3f7528` to `518e404b5` that change C outside `src/zig/`, whether its diff of
those files applies to upstream's tree `fcbdd7ab7` (the port's merge base), alone and stacked on the earlier
ones that applied (temporary index files only; `upstream/apply.tsv`):

- **43 apply alone** (and stacked). Among them every Task 5 fix but OB56/OB63/OB25's second commit (OB23
  `b65a073ba`, OB29 `5ca80115c`, OB31, OB32, OB33, OB46, OB60, OB110, OB111/OB113 `8c0728fcd`, D9
  `769c141bd`), OB13 `c0c9064c5`, OB182, OB183, OB121, OB122, OB25 `3d570cf61`, OB35, OB42/OB120, Task 4's
  OB101/OB104 refresh, OB91, OB96, OB106, OB92, OB83, OB34, OB57, OB108, and Task 2's `bfdd27f90`, `3bd9ddd23`,
  `76fdc99f5`, `39ab3df93`.
- **29 apply only stacked** on earlier ones (OB56 `a4c6e3718` + `3b7c7aca3` + `b40c6b0e6`, OB63 `d35bbc898`,
  OB72 `542683e4d`, OB143, OB151, OB188's two, the struct-reader series, P6opaque's compose and
  `change_type` series).
- **23 apply neither way**: they touch port-only lines (the P6 family's stub width and `composed`,
  `6model.h`'s `type_has_been_used`, the repossession exchange built on them, OB189's `1d24998c6` on the P6
  family's lowering) or follow one that did not apply. Each needs rewriting on upstream's text first.

"Applies" is textual only: nothing was compiled or tested against upstream, and whether upstream has each
defect is the register's column, not this check. A proposed order for the candidates file, when the owner
reopens upstream work: the 43 that apply alone, one pull request an area as the VMArray interlude did
(spesh/JIT: Task 5's; serialization: OB121, OB122, `bfdd27f90`; nativecall: Task 4's; allocation: OB25,
OB35), then the stacked series with their bases.

## 13. Departures and slips

- **More prefixes than the brief's seven**: `kbt-d4` (Debug, for OB56 and the Debug suite), `kbt-cs`,
  `kbt-zs`, `kbt-gs` (the three stress builds of section 7; the brief's "stress" read as these) and `kbt-nm`
  (`-Dmimalloc=false`, the shim rows of OB25). All built at `PB_BUILD_MAX_LOAD=12`.
- **The instruction summariser** skipped `kbt-zz` (prefix pattern); worked around by
  `instructions-summary.py`, section 8. The recipe itself was not changed.
- **The spectest's second side** began with the 5-minute load at 11.69 (the driver waits for the 1-minute
  load only); its wall is no measurement to lean on.
- **`master.log`'s last line** reads "done: kbt-gs 100 --stress" (the cleanup stage's `set --` replaced the
  arguments); every stage ran, as the log's start and end lines show; `master.sh` corrected afterwards.
- **OB151's rows** were not in the brief's list of reproductions run by `master.sh`; run by hand afterwards
  (section 11).
- **The upstream check** and some row comparisons were run by hand during the rows stage; their scripts are
  in `kb-evidence-raw/`.
- `builds.tsv` holds rows of earlier campaigns' `kbt-*` names at other paths; only the 2026-12-10 rows are
  this job's.

## 14. Not done

- **OB13's rate loop** at the tip (`kb-ob13.md`'s `rate.sh` writes into `.superpowers/ob13/`, which is
  run-only for this job, and 5,000 runs take about 24 minutes). The 900 stress runs of section 7 (0 crashes)
  are the tip's only OB13 figure.
- **OB61** beyond the one AddressSanitizer suite run (it passed).
- rr: not needed, not run.

## 15. Corrections after the final review

Added on 2026-12-10 for the final review's m8 (`kb-final-review.md`, read on the raw files). The sections
above are not rewritten; these three sentences overclaim:

- **Section 7**, "At these counts 0 against 0 is only consistent with the fix": wrong twice. The two stress
  "controls" (`kbt-cs`, `kbt-gs`) are built at the tip and carry OB13's fix, so no run of this job is an
  unfixed control. And at the unfixed rate (29 in 12,500, `kb-ob13.md`) 0 in 900 happens about one time in
  eight. The support for OB13's fix is `kb-ob13.md` section 11's 0 in 10,000 at `b40c6b0e6`; the 900 runs
  here only agree with it.
- **Section 8**, "every other row ... within -0.04 to +0.13" and "`box_u` is the one row that moved": three
  other rows moved in `comparison.tsv`: `spesh box_i` +1.055 instructions an iteration, the two sides'
  ranges apart (in the table above, but not in the sentence); `nospesh attr_n32_read` -0.076; `startup`
  +0.47% (spesh) and +0.61% (nospesh). `box_u` is the one row that moved by more than about one
  instruction an iteration.
- **Section 11**, OB42 and OB120, "every reference described": true of the verdict line, but `summary.tsv`
  still counts 20 StaticFrameSpesh lists that refer by index. That is the argument guard's form, kept by
  design under the owner's S3; the register's rows say so.
