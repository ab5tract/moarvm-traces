# p6 prefixes: the runner and the builds of the P6 family campaign

```
Toolchain:  Zig 0.17.1 (/usr/bin/zig)
Memory:     every build under systemd-run --user --scope -q -p MemoryMax=10G
Hygiene:    rm -f src/gen/config.h src/gen/config.c src/gen/config.o before every zig build; 1-minute load under 2.0
            (polled every 60 s); pgrep -a -x raku / moar empty before each long run
MoarVM:     branch zig-p6-family, created from zig-hash-engine at 41a4d2b3d ("traces: P6 family spec and plan");
            everything in "Task 1, the base" below is built from that commit with a clean tree
nqp:        branch zig-hash-strategies at 0a9a097f8 (the checkout above MoarVM)
rakudo:     branch zig-build-spec at 96e42c25eb (the checkout above nqp); roast (t/spec) at fb1d87214, as pinned,
            nothing to check out
Where:      <MoarVM>/.superpowers/p6/ (below "p6/"); build logs and builds.tsv in p6/builds/, copied to
            p6-prefixes-raw/
Script:     p6-prefixes-raw/build.sh (va-prefixes-raw/build.sh with this destination, MemoryMax=10G and
            explicit names)
```

## The runner

**What the in-tree wrappers start.** `<nqp>/nqp-m` and `<rakudo>/rakudo-m` are small compiled launchers, not
scripts. `strings` on them shows that both exec `/tmp/claude-1000/tune-zig-prefix/bin/moar` (RUNPATH
`//tmp/claude-1000/tune-zig-prefix/lib`); `rakudo-m` also passes
`--libpath=/tmp/claude-1000/tune-zig-prefix/share/nqp/lib`, so it needs nqp installed there, and
`nqp-m` loads `nqp.moarvm` by a relative name, so it works only from the nqp checkout. The Makefiles and
`config.status` of both checkouts name the same prefix. `tools/bench/repr/diff.sh`, `tools/bench/gc/cleanup.sh`,
`tools/bench/hash-ab.sh` and `tools/bench/t/hash-stats.t` have that path as their default as well. The path did
not exist (`/tmp/claude-1000` held only session directories).

**What was chosen.** The runner's files live in `p6/runner/` (in the checkout, so a reboot does not remove
them), and `/tmp/claude-1000/tune-zig-prefix` is a symbolic link to that directory. MoarVM was installed with
`--prefix /tmp/claude-1000/tune-zig-prefix`, so the strings baked into the runner's `moar`, into nqp's and
rakudo's launchers and into the scripts' defaults are the ones earlier campaigns had, and nothing in nqp,
rakudo or `tools/bench` had to be re-pointed. After a reboot the one thing to restore is the link:

    ln -s <MoarVM>/.superpowers/p6/runner /tmp/claude-1000/tune-zig-prefix

Not chosen: the installed set at `.superpowers/rebase-work/prefix-nqp-port` as the runner. Its moar is the
port at 9c8084085, not this branch's base, and the in-tree launchers and the spectest's `make` do not start it;
it would serve only scripts that take `--nqp=`. Also not chosen: reconfiguring nqp and rakudo against a path
under `p6/`, which would have changed the default every script carries.

The plan's Step 2 said `make install` in nqp and, if the check failed, `make` in rakudo. Both checkouts'
Makefiles dated from 2026-11-02, before their branches were rebased onto upstream (2026-12-02), so each was
reconfigured first with its own `config.status` (the same arguments as before; Configure cleans the tree, so
both were rebuilt from scratch).

| step | when (start) | command | duration | 1-min load before | result |
|---|---|---|---|---|---|
| link | 2026-12-04 20:55 CET | `ln -s <MoarVM>/.superpowers/p6/runner /tmp/claude-1000/tune-zig-prefix` | | | |
| moar | 2026-12-04 20:55:40 CET | `build.sh "/tmp/claude-1000/tune-zig-prefix"` (`zig build install --prefix` that path, default options) | 48 s | 0.10 | exit 0; `moar --version`: "This is MoarVM version 2026.11-420-g41a4d2b3d built with JIT support" |
| nqp | 2026-12-04 20:56:43 CET | `sh config.status` (under 1 s), then `make install` in nqp | 19 s | 0.71 | exit 0; `nqp --version`: "This is nqp version 2026.11-19-g0a9a097f8 built on MoarVM version 2026.11-420-g41a4d2b3d"; `./nqp-m -e 'say(42)'` in the checkout prints 42 |
| rakudo, check | 2026-12-04 20:57:07 CET | `./rakudo-m -e 'say 42'` | | | failed, as expected of a build from November: "Missing or wrong version of dependency 'gen/moar/stage2/QAST.nqp' (from 'gen/moar/Pod.nqp')" |
| rakudo | 2026-12-04 20:57:07 CET | `sh config.status` (5 s, load 1.07), then `make` in rakudo | 217 s | 1.30 | exit 0; `./rakudo-m -e 'say 42'` prints 42; "Welcome to Rakudo v2026.11-51-g96e42c25eb ... Built on MoarVM version 2026.11-420-g41a4d2b3d" |
| rakudo | 2026-12-04 21:01:05 CET | `make install` in rakudo (as the VMArray campaign's runner had) | 15 s | 1.03 | exit 0; `/tmp/claude-1000/tune-zig-prefix/bin/raku -e 'say 42'` prints 42 |

`git status --short` in nqp and in rakudo is empty after the builds (everything generated is ignored).
Roast: `git -C <rakudo>/t/spec rev-parse --short HEAD` is fb1d87214.

How a side is chosen: every script sets `LD_LIBRARY_PATH=<prefix>/lib`, which the loader searches before the
launchers' RUNPATH, so the runner's own `libmoar.so` is used only when no side is named. The runner's library
has the same export list as `b-zz-base` (3,037 names) and the same `.text` size (2,360,533 bytes); it is the
same commit and options under another prefix string.

## Task 1, the base: four prefixes at 41a4d2b3d

`sh traces/llm/bench/p6-prefixes-raw/build.sh` (no arguments: the list of four), one at a time. Record:
`p6-prefixes-raw/builds.tsv` (a row is stamped when its build ends), the one load wait in
`p6-prefixes-raw/builds.log`, the export lists `p6-prefixes-raw/exports-*.txt`.

| prefix | built (completion) | time | load before | options | exports | `.text` bytes | file bytes |
|---|---|---|---|---|---:|---:|---:|
| b-zz-base | 2026-12-04 21:01:57 CET | 34 s | 1.03 | (defaults: Zig collector, Zig array) | 3,037 | 2,360,533 | 11,359,256 |
| b-zz-orcl | 2026-12-04 21:02:44 CET | 47 s | 1.35 | `-Dgc-debug=1` | 3,039 | 2,441,637 | 11,443,048 |
| b-cc-base | 2026-12-04 21:04:21 CET | 37 s | 0.74 (after one 60 s wait at 2.02) | `-Dzig-gc=false` (C collector; the REPR switch then defaults to off, so C array too) | 3,037 | 2,366,629 | 11,366,152 |
| b-cc-orcl | 2026-12-04 21:04:59 CET | 38 s | 0.91 | `-Dzig-gc=false -Dgc-debug=1` | 3,039 | 2,448,709 | 11,450,920 |

- `moar --version` on all four: "This is MoarVM version 2026.11-420-g41a4d2b3d built with JIT support".
- **`-Dzig-gc=false` builds and boots at this commit** (the rebase record had left it unrun). Each of the four
  boots nqp through the runner (`LD_LIBRARY_PATH=<P>/lib /tmp/claude-1000/tune-zig-prefix/bin/nqp-m -e
  'say(42)'` prints 42, and `nqp::backendconfig()<prefix>` is the side's own prefix), and a probe through
  `<rakudo>/rakudo-m` shows it maps the side's `libmoar.so`.
- Exports (`nm -D --defined-only <P>/lib/libmoar.so | awk '{print $3}' | sort`): **3,037 names at the base**
  (`exports-b-zz-base.txt`); `b-cc-base` has the same list (`cmp` silent). The two gc-debug lists are equal
  to each other (3,039: the base list plus `MVM_gc_debug_find_region` and `MVM_gc_debug_log_collection`, as
  every gc-debug build has had).
- The port's library is 6,096 bytes of `.text` smaller than the C control's at the default options, and
  7,072 bytes smaller with `-Dgc-debug=1`.
- The prefix names have equal length within each pair, as `oracle.sh` and `ab.sh` require.

## Task 1, the switch: `-Dzig-reprs` as a selection, at f41000a00

MoarVM f41000a00 ("Make -Dzig-reprs a selection: true, false or a list of REPR names"), one commit on
41a4d2b3d. `zig_options.zig_reprs` is **the list of selected names** (`[]const []const u8`;
`std.Build.Step.Options` carries that type, so the per-line boolean fallback was not needed). The generated
module of a default build reads `pub const zig_reprs: []const []const u8 = &[_][]const u8{ "VMArray", };`, that
of `-Dzig-reprs=false` an empty list.

Raw: `p6-prefixes-raw/switch/` (the logs named below), `p6-prefixes-raw/cmp-p6-c-base-p6-x-base.txt`.

**Step 5, the tests first.** With the new tests in `build/zig/options.zig` and `build/zig/sources.zig` and no
implementation, `zig build unit-test` fails to compile them (`step5-failing-unit-test.log`):
"options.zig:180:33: error: use of undeclared identifier 'ReprSelection'", "sources.zig:434:51: error: use of
undeclared identifier 'reprName'", "sources.zig:460:13: error: use of undeclared identifier
'unknownReprNameMessage'". (The plan says `zig build test`; `unit-test` is the part of it that compiles these
files' tests, and it was run alone so that nothing was installed.)

**Step 7, verification** (each after `rm -f src/gen/config.*`, under MemoryMax=10G, 1-minute load 0.32-1.89):

| Command | Result |
|---|---|
| `zig build unit-test --summary all` | exit 0, 93 of 93 steps. Linked roots: shim-test 12 pass, hash-str-test 103 pass 7 skipped, gc-test 62 pass 5 skipped, repr-test 76 pass. Build helpers: `sources.zig` 16 tests (13 before, 3 new), `options.zig` 3 (the REPR one rewritten), `zigimpl.zig` 2 (1 new); `zig test` on the first two alone: "All 19 tests passed" (sources' 16 with the 3 of the options file it now imports) and "All 3 tests passed" |
| `zig build test --summary all` | exit 0, 107 of 107 steps (`moar --version`, the nqp stage0 smoke test, the forced-JIT run, the unit tests) |
| `zig build unit-test -Dzig-reprs=VMArray` | exit 0, 93 of 93 steps, **every step served from the cache of the default build**: the build system sees the same inputs for the two |
| `zig build unit-test -Dzig-reprs=false` | exit 0, 93 of 93 steps; shim-test 12, hash-str-test 103 (7 skipped), gc-test 62 (5 skipped), repr-test 76: 253 of 265, 12 skipped, the numbers of the rebase record and of stage B |
| `zig fmt --check src/zig build.zig build/zig tools/zig` | clean |
| `sh -n` on `build.sh`, `master.sh` and the three drivers | clean |

The builds that must fail (`step7-failing-builds.log`; each stops at configure time with exit 1):

| Command | Message |
|---|---|
| `zig build -Dzig-reprs=Nope` | `-Dzig-reprs: no [zig-reprs] line of build/sources.list is named 'Nope' (known names: VMArray)` |
| `zig build -Dzig-gc=false -Dzig-reprs=VMArray` | `-Dzig-reprs needs -Dzig-impl=true and -Dzig-gc=true (the Zig REPRs call the Zig collector)` |
| `zig build -Dzig-reprs=VMArray,Nope`, `-Dzig-reprs=vmarray` | the first message, naming 'Nope' and 'vmarray' |
| `zig build -Dzig-reprs=VMArray,`, `-Dzig-reprs=` | `-Dzig-reprs has an empty REPR name; give true, false, or REPR names separated by commas (-Dzig-reprs=VMArray)` |
| `zig build -Dzig-gc=false -Dzig-reprs=true`, `-Dzig-impl=false -Dzig-reprs=VMArray` | the collector message |

Also tried by hand and put back: with the name in `src/zig/root.zig` changed to `reprSelected("VMArrayX")`, a
default configure stops with "src/zig/root.zig does not have the line `if (reprSelected("VMArray")) _ =
@import("6model/reprs/VMArray.zig");`", and `-Dzig-reprs=false` still configures (the check covers the selected
lines).

### `p6-c-base`, and `-Dzig-reprs=VMArray` against the default

`sh traces/llm/bench/p6-prefixes-raw/build.sh "p6-c-base -Dzig-reprs=VMArray" "p6-x-base"`; `p6-x-base` is a
scratch prefix (the default options, a name of equal length), compared and then removed.

| prefix | built (completion) | time | load before | options | exports | `.text` bytes | file bytes |
|---|---|---|---|---|---:|---:|---:|
| p6-c-base | 2026-12-04 22:40:05 CET | 45 s | 1.24 | `-Dzig-reprs=VMArray` | 3,037 | 2,360,533 | 11,359,256 |
| p6-x-base (scratch, removed) | 2026-12-04 22:40:41 CET | 36 s | 1.44 | (defaults) | 3,037 | 2,360,533 | 11,359,256 |

- `moar --version` on both: "This is MoarVM version 2026.11-421-gf41000a00 built with JIT support".
- `cmp` of the two `libmoar.so`: **not byte-identical, by the config string only.** `cmp -l` lists five
  differing bytes (offsets 2436069, 2481252, 2514886, 2622788, 3990187), each `c` (octal 143) in one file and
  `x` (170) in the other: the five places the install path is baked into the library (`strings -a` finds each
  prefix's own name five times). Nothing else differs and the files have the same size.
- So, by the plan's fallback: export lists equal (3,037 names each, `cmp` of the sorted lists silent, and equal
  to `exports-base.txt`) and `.text` sizes equal (2,360,533 bytes each). Both also have `b-zz-base`'s file
  size and `.text` size. That is all that was measured against `b-zz-base`: equal sizes. The two files are
  builds of different commits and are not equal in content (`cmp -l` of `b-zz-base` and `p6-c-base` lists
  1,566,735 differing bytes, `p6-prefixes-raw/step0/cmp-b-zz-base-p6-c-base-f41000a00.txt`), and nothing is
  concluded here about what the commit changed in the compiled code.
- With the cache hits above this is as strong as it gets short of an install to one path: the selection
  `VMArray` and the default give the same library at this commit.
- `p6-c-base` boots: `nqp-m -e 'say(42)'` through the runner prints 42, and `<rakudo>/rakudo-m` maps its
  `libmoar.so` and prints 42.

## Task 2, Step 0: the review's fixes at 5d2d09091, and `p6-c-base` rebuilt there

MoarVM 5d2d09091 ("Tighten two checks of the -Dzig-reprs selection") changes `build/zig/zigimpl.zig` and
`build/zig/sources.zig` only. Raw: `p6-prefixes-raw/step0/`.

| What | Result |
|---|---|
| The new tests before the fix: `zig build unit-test --summary all` (`failing-unit-test.log`) | exit 1; "42/45 tests passed (3 failed)": `hasLine` fails at the commented-out line (the function still searched for a substring), and the duplicate-name test fails in both test binaries that hold `sources.zig` with "expected error.ZigReprsDuplicateName, found" the parsed lists. The test of a name given twice in the selection passed from the start: it records what the code did already |
| After the fix: `zig build unit-test --summary all` (`unit-test.log`) | exit 0, 93 of 93 steps, 45 of 45 of the tests that ran (the linked roots were served from the cache) |
| `zig build test --summary all` (`test.log`) | exit 0, 107 of 107 steps |
| `zig build -Dzig-reprs=Nope` | exit 1, `-Dzig-reprs: no [zig-reprs] line of build/sources.list is named 'Nope' (known names: VMArray)` |
| `zig build -Dzig-gc=false -Dzig-reprs=VMArray` | exit 1, `-Dzig-reprs needs -Dzig-impl=true and -Dzig-gc=true (the Zig REPRs call the Zig collector)` |
| By hand and put back: a second `[zig-reprs]` line `src/zig/6model/other/VMArray.zig: src/6model/reprs/P6int.c` | configure stops, exit 1: `build/sources.list: more than one [zig-reprs] line is named 'VMArray' (src/zig/6model/reprs/VMArray.zig, src/zig/6model/other/VMArray.zig); -Dzig-reprs selects a line by that name, so each needs its own` |
| By hand and put back: the import line of `src/zig/root.zig` commented out (`// if (reprSelected("VMArray")) ...`) | configure stops, exit 1, with the "does not have the line" message (before the fix a commented-out line passed) |
| `zig fmt --check src/zig build.zig build/zig tools/zig` | clean |

Loads before these runs: 0.18 to 0.68. The last four rows' output was read on the terminal and is not in a
file.

The drivers (`p6-oracle-driver.sh`, `p6-crc-ab-driver.sh`, `p6-spectest-driver.sh`) now refuse `BASE` equal
to `HEAD` with exit 64 unless `P6_ALLOW_SAME_SIDE=1` is set; `p6-crc-ab-driver.sh` runs every setting and
exits 1 if `ab.sh` failed for any; `p6-base-raw/master.sh` stops at the first stage that exits non-zero and
then does not write `done`. `sh -n` is clean on the four. Checked: each driver with the same name twice
exits 64 with the message; a copy of the crc driver with `ab.sh` replaced by a stub that fails for
`--bad-packages` exits 1 after running both settings, exits 0 when the stub passes, and runs with
`P6_ALLOW_SAME_SIDE=1` and the same side twice; a copy of `master.sh` whose oracle stage is a stub that exits
1 stops there with exit 1 and no `done`. **The base gates were not re-run** with the changed scripts.

`p6-c-base` was rebuilt at 5d2d09091, so that the control of Task 2's records names the commit it is
compared at: `sh traces/llm/bench/p6-prefixes-raw/build.sh "p6-c-base -Dzig-reprs=VMArray"`.

| prefix | built (completion) | time | load before | options | exports | `.text` bytes | file bytes |
|---|---|---|---|---|---:|---:|---:|
| p6-c-base | 2026-12-04 22:53:45 CET | 47 s | 0.33 | `-Dzig-reprs=VMArray` | 3,037 | 2,360,533 | 11,359,256 |

`moar --version`: "This is MoarVM version 2026.11-423-g5d2d09091 built with JIT support". Its export list is
equal to `exports-base.txt` (`cmp` silent). `nqp-m -e 'say(42)'` through the runner prints 42 and
`nqp::backendconfig()<prefix>` is `p6-c-base`'s path. The runner and the four `b-*` prefixes were not rebuilt.

## What exists after Task 1

| Path under `<MoarVM>/.superpowers/p6/` | What | Commit |
|---|---|---|
| `runner/` (`/tmp/claude-1000/tune-zig-prefix` links to it) | moar, nqp, rakudo: what every script starts | MoarVM 41a4d2b3d, nqp 0a9a097f8, rakudo 96e42c25eb |
| `b-zz-base`, `b-zz-orcl` | the port, default; with `-Dgc-debug=1` | 41a4d2b3d |
| `b-cc-base`, `b-cc-orcl` | `-Dzig-gc=false`; with `-Dgc-debug=1` | 41a4d2b3d |
| `p6-c-base` | `-Dzig-reprs=VMArray`, the campaign's control | f41000a00 after Task 1; rebuilt at 5d2d09091 in Task 2, Step 0 (above) |
| `builds/`, `switch/`, `base-evidence/` | build logs and export lists; the switch's logs; the raw output of the base gates (copied to `p6-prefixes-raw/` and `p6-base-raw/`) | |

The runner's moar is the base commit's (41a4d2b3d), and every script loads a side's library over it; a later task that changes what the `moar` executable itself does
would rebuild the runner.

## Not done here, and things to know

- `docs/zig-build.md` still describes the boolean switch and quotes the old `root.zig` block (lines 34 and
  728-750); the plan gives that file to Task 5.
- The stale defaults in `tools/bench` (`/tmp/claude-1000/tune-zig-prefix/...`) were left as they are; the link
  makes them true again.
- A duplicate name in the list (`-Dzig-reprs=VMArray,VMArray`) is accepted and selects the line once. Names
  are not trimmed: a space after a comma makes an unknown name.

## Task 5, Step 1: the seven prefixes of the evidence, at eed2b308b

MoarVM eed2b308b ("Reword the comments that tie the C array to -Dzig-reprs=false"): the tip after Task 5's
Step 0 (6af1bf7e1, comments and one test) and the rewording of seven comments, which the plan puts in Step 12
and which was committed first so that every prefix is built from the tree the branch ends with (the later
commits of the task change `docs/`, `tools/bench/repr/README.md` and the traces pointer only). Tree clean
(`git status --short`: the two untracked paths that are never added). One call, one build at a time:

    sh traces/llm/bench/p6-prefixes-raw/build.sh "p6-c-base -Dzig-reprs=VMArray" "p6-n-base" \
        "p6-c-orcl -Dzig-reprs=VMArray -Dgc-debug=1" "p6-n-orcl -Dgc-debug=1" \
        "p6-c-strs -Dzig-reprs=VMArray -Dgc-debug=1 -Dnursery-size=524288" \
        "p6-n-strs -Dgc-debug=1 -Dnursery-size=524288" "p6-s-base -Doptimize=safe -Dstrip=false"

Raw: `p6-prefixes-raw/task5/` (`builds-rows.tsv`, `prefixes.tsv` with each library's version line, SHA-256
and size, `text-sizes.tsv`, `exports-cmp.txt`, the head's two export lists, `boot.txt`).

| prefix | built (completion) | time | load before | options | exports | `.text` bytes | file bytes |
|---|---|---|---|---|---:|---:|---:|
| p6-c-base | 2026-12-05 08:01:59 CET | 44 s | 0.14 | `-Dzig-reprs=VMArray` | 3,037 | 2,360,533 | 11,359,256 |
| p6-n-base | 08:02:36 | 37 s | 0.61 | (defaults: the array and the three P6 REPRs in Zig) | 3,037 | 2,360,853 | 11,359,768 |
| p6-c-orcl | 08:03:23 | 47 s | 0.93 | `-Dzig-reprs=VMArray -Dgc-debug=1` | 3,039 | 2,441,637 | 11,443,048 |
| p6-n-orcl | 08:04:02 | 39 s | 1.15 | `-Dgc-debug=1` | 3,039 | 2,441,941 | 11,443,480 |
| p6-c-strs | 08:04:49 | 47 s | 1.12 | `-Dzig-reprs=VMArray -Dgc-debug=1 -Dnursery-size=524288` | 3,039 | 2,441,669 | 11,443,048 |
| p6-n-strs | 08:05:28 | 39 s | 1.90 | `-Dgc-debug=1 -Dnursery-size=524288` | 3,039 | 2,441,973 | 11,443,544 |
| p6-s-base | 08:06:34 | 66 s | 1.60 | `-Doptimize=safe -Dstrip=false` | 3,037 | 2,705,647 | 38,465,072 |

- `moar --version` on all seven: "This is MoarVM version 2026.11-437-geed2b308b built with JIT support".
- Exports (`nm -D --defined-only <P>/lib/libmoar.so | awk '{print $3}' | sort`): the head's list equals the
  control's in each of the three pairs, and the safe head's equals `p6-c-base`'s (`cmp` exit 0, four times).
  `p6-n-base`'s list is Task 1's `exports-base.txt` and `p6-n-orcl`'s is Task 1's `exports-gc-debug.txt`
  (`cmp` exit 0): 3,037 and 3,039 names, as at the branch base.
- The head's library is larger than the control's by 320 bytes of `.text` at the default options (2,360,853
  against 2,360,533) and by 304 with `-Dgc-debug=1` in both nursery sizes; the files differ by 512, 432 and
  496 bytes. `p6-c-base` has the file size recorded for it at f41000a00, 5d2d09091 and 9f4ea3b2c (11,359,256)
  and the `.text` size recorded at the first two.
- Each of the seven boots nqp through the runner: `LD_LIBRARY_PATH=<P>/lib
  /tmp/claude-1000/tune-zig-prefix/bin/nqp-m -e 'say(42 ~ " " ~ nqp::backendconfig()<prefix>)'` prints 42 and
  the side's own prefix (`boot.txt`).
- The names have equal length within each pair. The runner was not rebuilt (its moar is the branch base's,
  41a4d2b3d; every script loads a side's library over it), and `/tmp/claude-1000/tune-zig-prefix` was still
  the link to it. `p6-i-base` (`-Dzig-reprs=VMArray,P6int`, at 172aefdd6) and the four `b-*` prefixes
  (41a4d2b3d) were left as they were.
