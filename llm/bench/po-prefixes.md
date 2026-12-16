# po prefixes: the runner and the builds of the P6opaque campaign (Task 1)

```
Date:       2026-12-11 (CET)
Plan:       traces/llm/plans/2026-12-11-zig-p6opaque-repr.md, Task 1 Steps 2-3
MoarVM:     branch zig-p6opaque at 0db6c385c ("traces: register after OB141"), the tree clean but for the
            untracked .superpowers/ and tools/lib/MAST/Ops.rakumod (never committed)
Memory:     every build under systemd-run --user --scope -q -p MemoryMax=10G (build.sh)
Where:      <MoarVM>/.superpowers/pb/po-*/; logs and builds.tsv in po-raw/
Script:     po-raw/build.sh (pb-base-raw/build.sh with the record destination changed to po-raw/; sh -n clean)
```

## The runner (Step 2)

| What | Commit | Note |
|---|---|---|
| nqp | `aedc16465` (branch zig-hash-strategies) | `nqp --version` of the installed runner reports `2026.11-19-g0a9a097f8` (the runner was built before the checkout's later commits) |
| rakudo | `96e42c25eb` (branch zig-build-spec) | |
| roast (`<rakudo>/t/spec`) | `9d4a9873c` | detached at origin/master as left by the last campaign, not fetched here (no spectest in this task); its unstaged changes are not this task's |
| runner moar | `2026.11-420-g41a4d2b3d` | `/tmp/claude-1000/tune-zig-prefix` is a symlink to `.superpowers/p6/runner` (`p6-prefixes.md`) |

`/tmp/claude-1000/tune-zig-prefix/bin/nqp-m -e 'say(42)'` and `<rakudo>/rakudo-m -e 'say 42'` both print 42; no
rebuild was needed.

The probes run the runner's `nqp-m` with `LD_LIBRARY_PATH` at a prefix's `lib/` (the runner's RUNPATH gives
way to it). The AddressSanitizer prefix needs an nqp-m linked with the sanitizer's runtime: the one installed
in `.superpowers/pb/kba-zz` (`kb-asan.md`), whose own nqp libraries it uses.

## The builds (Step 3)

One at a time; `PB_BUILD_MAX_LOAD=12` (development builds). `builds.tsv`:

| Prefix | Options | Exit | Time | 1-min load before | `moar --version` |
|---|---|---|---|---|---|
| `po-r-base` | (default) | 0 | 45 s | 0.07 | 2026.11-663-g0db6c385c, JIT |
| `po-r-asan` | `-Dasan=true` | 0 | 108 s | 0.61 | the same |
| `po-r-dbug` | `-Doptimize=debug` | 0 | 7 s | 1.00 | the same |
| `po-f-base` | `-Dzig-reprs=false` | 0 | 38 s | 1.08 | the same |

`po-r-dbug`'s 7 s is the Zig cache: its `libmoar.so` has debug info and is not stripped (checked with `file`).
Each prefix boots nqp (`say(42)`; the ASan one through the `kba-zz` nqp-m).

**Exports of `po-r-base`:** 3047 (`nm -D --defined-only lib/libmoar.so | awk '{print $3}' | sort`, in
`po-raw/exports-po-r-base.txt`).

## Task 7 (the gate), Step 1: the eight prefixes at cfff11084 + the held-back line

2026-12-15, `po-raw/evidence/stage.sh builds` (po-raw/build.sh, one at a time, `PB_BUILD_MAX_LOAD=12`: none of
these builds is timed, and the cost row's builds are made separately at the default 2.0; po-evidence.md). The
tree: MoarVM `cfff11084` with the held-back line (R11) in `build/sources.list`; the library's source is the C
reference's, `d82d6761b`. Rows in `builds.tsv` (15:41:59 to 15:48:23) and `po-raw/evidence/builds/builds.tsv`:

| Prefix | Options | Exit | Time | 1-min load before | REPRs in Zig (the library's `MVM_zig_repr_ops`) |
|---|---|---|---|---|---|
| `po-c-base` | `-Dzig-reprs=VMArray,P6int,P6num,P6str` | 0 | 50 s | 0.08 | VMArray, P6int, P6num, P6str; P6opaque C |
| `po-c-orcl` | the same, `-Dgc-debug=1` | 0 | 48 s | 0.60 | the same |
| `po-c-asan` | the same, `-Dasan=true` | 0 | 109 s | 0.86 | (not read: the library needs the sanitizer's runtime first) |
| `po-o-base` | `-Dzig-reprs=VMArray,P6int,P6num,P6str,P6opaque` | 0 | 40 s | 1.55 | all five |
| `po-o-orcl` | the same, `-Dgc-debug=1` | 0 | 41 s | 1.28 | all five |
| `po-o-safe` | the same, `-Doptimize=safe -Dstrip=false` | 0 | 69 s | 1.30 | all five |
| `po-o-dbgh` | the same, `-Ddebug-helpers=true` | 0 | 39 s | 1.48 | all five |
| `po-f-base` | `-Dzig-reprs=false` | 0 | 38 s | 1.37 | none |

Every `moar --version`: "2026.11-762-gcfff11084", JIT. Each boots nqp (`say(42)` through the runner's nqp-m;
po-c-asan through the `kba-zz` nqp-m): `po-raw/evidence/builds/boot.txt`. The marker readings are
`po-raw/evidence/exports/marker.txt` (`po-raw/evidence/marker.py`). Exports: po-evidence.md, the exports row.

## After the gate's stop: three prefixes at d362b00b2 + the held-back line

2026-12-15, `po-raw/build.sh` at its default load bound, after the fixes of OB234 (`9d6ce945b`) and OB235
(`d362b00b2`); po-evidence.md section 4. Rows in `builds.tsv` (19:37:21 to 19:42:04):

| Prefix | Options | Exit | Time | 1-min load before | REPRs in Zig (the library's `MVM_zig_repr_ops`) |
|---|---|---|---|---|---|
| `po-c-asan` | `-Dzig-reprs=VMArray,P6int,P6num,P6str -Dasan=true` | 0 | 107 s | 0.05 | (not read) |
| `po-c-base` | `-Dzig-reprs=VMArray,P6int,P6num,P6str` | 0 | 47 s | 0.93 | VMArray, P6int, P6num, P6str; P6opaque C |
| `po-o-base` | `-Dzig-reprs=VMArray,P6int,P6num,P6str,P6opaque` | 0 | 39 s | 0.97 | all five |

Every `moar --version`: "2026.11-771-gd362b00b2", JIT. The base pair boots nqp (`say(42)`); exports 3050 each,
equal to the lists of the gate (`po-raw/evidence/fixes/exports/`). The other prefixes of the gate are still
the library of `cfff11084`.

## After the review of OB234's fix: three prefixes at 87cc76f7e + the held-back line, and po-p-perl

2026-12-15, `po-raw/build.sh` at its default load bound, after the held big integer was moved to the safe
point (`c4e847233`, `87cc76f7e`) and `set_uint`'s bound changed (`ec1848876`); po-evidence.md section 4.1.
Rows in `builds.tsv` (20:59:55 to 21:03:14; the two rows before them, 20:57:10 and 20:57:57, are `po-c-asan`
and `po-c-base` at `ec1848876`, built for the growth measurement and since built over):

| Prefix | Options | Exit | Time | 1-min load before | REPRs in Zig (the library's `MVM_zig_repr_ops`) |
|---|---|---|---|---|---|
| `po-c-base` | `-Dzig-reprs=VMArray,P6int,P6num,P6str` | 0 | 47 s | 0.61 | VMArray, P6int, P6num, P6str; P6opaque C |
| `po-c-asan` | the same, `-Dasan=true` | 0 | 107 s | 0.46 | (not read) |
| `po-o-base` | `-Dzig-reprs=VMArray,P6int,P6num,P6str,P6opaque` | 0 | 39 s | 0.97 | all five |

Every `moar --version`: "2026.11-775-g87cc76f7e", JIT. `a09dc3288`, HEAD after them, adds test files only.
The base pair runs nqp's stage0 (`say(6 * 7)`); exports 3050 each, equal to the lists of the gate
(`po-raw/evidence/fixes-deferred/exports/`).

`po-p-perl` was removed and built again from a copy of HEAD's tree (`a09dc3288` + the held-back line) by
`perl Configure.pl --zig=/usr/bin/zig` and `make -j12 install` (`po-raw/evidence/fixes-deferred/perl/`): exit
0, all five REPRs Zig, exports 3050, `moar --version` "2026.11" (the copy has no git). It is no longer the
gate's library of row 3.8.

The other prefixes of the gate (`po-c-orcl`, `po-o-orcl`, `po-o-safe`, `po-o-dbgh`, `po-f-base`) are still the
library of `cfff11084`.

## After the last rulings: three prefixes at 01d8fc6c9 + the held-back line, and po-p-perl

2026-12-15, `po-raw/build.sh` at its default load bound, after OB234 went back to the free at once (reverts
`c853263d2`, `a9b1c57f2`, `52d07eb51`) and a big integer's body became one word to write and to read (OB238,
`19ac7e214`, `01d8fc6c9`); po-evidence.md section 4.2. Rows in `builds.tsv` (23:30:49 to 23:32:14; the three
rows before them, 22:52:55 to 22:54:21, are the same prefixes at `59a1c0a37`, built over):

| Prefix | Options | Exit | Time | 1-min load before | REPRs in Zig (the library's `MVM_zig_repr_ops`) |
|---|---|---|---|---|---|
| `po-c-asan` | `-Dzig-reprs=VMArray,P6int,P6num,P6str -Dasan=true` | 0 | 108 s | 0.64 | (not read) |
| `po-c-base` | `-Dzig-reprs=VMArray,P6int,P6num,P6str` | 0 | 46 s | 1.58 | VMArray, P6int, P6num, P6str; P6opaque C |
| `po-o-base` | `-Dzig-reprs=VMArray,P6int,P6num,P6str,P6opaque` | 0 | 39 s | 1.41 | all five |

Every `moar --version`: "2026.11-784-g01d8fc6c9", JIT: HEAD's library. The base pair runs nqp's stage0
(`say(6 * 7)`); exports 3050 each, equal to the lists of the gate
(`po-raw/evidence/fixes-single-store/exports/`).

`po-p-perl` was removed and built again from a copy of the same tree by `perl Configure.pl --zig=/usr/bin/zig`
and `make -j12 install` (`po-raw/evidence/fixes-single-store/perl/`), as in the section above.

The other prefixes of the gate (`po-c-orcl`, `po-o-orcl`, `po-o-safe`, `po-o-dbgh`, `po-f-base`) are still the
library of `cfff11084`.

## After the review of the one-word body: three prefixes at 2683329be + the held-back line, and po-p-perl

2026-12-16, `po-raw/build.sh` at its default load bound, after the body's store became a release and its load
an acquire (`b981f199a`), bigintops.c's operations came to read each operand's body once (`f5457bcd1`) and
`sp_p6oget_bi` lost its expression template (`2683329be`), all OB238; po-evidence.md section 4.3. Rows in
`builds.tsv` (09:17:19 to 09:19:46):

| Prefix | Options | Exit | Time | 1-min load before | REPRs in Zig (the library's `MVM_zig_repr_ops`) |
|---|---|---|---|---|---|
| `po-c-asan` | `-Dzig-reprs=VMArray,P6int,P6num,P6str -Dasan=true` | 0 | 108 s | 0.12 | (not read) |
| `po-c-base` | `-Dzig-reprs=VMArray,P6int,P6num,P6str` | 0 | 49 s | 1.17 | VMArray, P6int, P6num, P6str; P6opaque C |
| `po-o-base` | `-Dzig-reprs=VMArray,P6int,P6num,P6str,P6opaque` | 0 | 38 s | 0.81 | all five |

Every `moar --version`: "2026.11-788-g2683329be", JIT: HEAD's library. The base pair runs nqp's stage0
(`say(6 * 7)`); exports 3050 each, equal to the lists of the gate
(`po-raw/evidence/fixes-acquire/exports/`).

`po-p-perl` was removed and built again from a copy of the same tree by `perl Configure.pl --zig=/usr/bin/zig`
and `make -j12 install` (`po-raw/evidence/fixes-acquire/perl/`), as in the sections above.

The other prefixes of the gate (`po-c-orcl`, `po-o-orcl`, `po-o-safe`, `po-o-dbgh`, `po-f-base`) are still the
library of `cfff11084`.

## After the review of the release and the acquire: three prefixes at 817a08d33 + the held-back line, and po-p-perl

2026-12-16, `po-raw/build.sh` at its default load bound, after the small arms of `sp_add_I`, `sp_sub_I` and
`sp_mul_I` came to load each operand's body once in the interpreter and the x64 emitter (`5ba35fe37`) and the
body helpers lost their arms for 32-bit pointers (`817a08d33`), both OB238; po-evidence.md section 4.4. Rows
in `builds.tsv` (11:22:24 to 11:23:49):

| Prefix | Options | Exit | Time | 1-min load before | REPRs in Zig (the library's `MVM_zig_repr_ops`) |
|---|---|---|---|---|---|
| `po-c-asan` | `-Dzig-reprs=VMArray,P6int,P6num,P6str -Dasan=true` | 0 | 108 s | 0.50 | (not read) |
| `po-c-base` | `-Dzig-reprs=VMArray,P6int,P6num,P6str` | 0 | 46 s | 1.00 | VMArray, P6int, P6num, P6str; P6opaque C |
| `po-o-base` | `-Dzig-reprs=VMArray,P6int,P6num,P6str,P6opaque` | 0 | 39 s | 1.22 | all five |

Every `moar --version`: "2026.11-791-g817a08d33", JIT: HEAD's library. The row of `po-o-base` before these
three (11:19:49, "2026.11-789-gb9077e9ce", 47 s) is a trial build of the working tree before the two commits
were made; the prefix was built again at `817a08d33`. The base pair runs nqp's stage0 (`say(6 * 7)`); exports
3050 each, equal to the lists of the gate (`po-raw/evidence/fixes-fast-arms/exports/`).

`po-p-perl` was removed and built again from a copy of the same tree by `perl Configure.pl --zig=/usr/bin/zig`
and `make -j12 install` (`po-raw/evidence/fixes-fast-arms/perl/`), as in the sections above.

The other prefixes of the gate (`po-c-orcl`, `po-o-orcl`, `po-o-safe`, `po-o-dbgh`, `po-f-base`) are still the
library of `cfff11084`.
