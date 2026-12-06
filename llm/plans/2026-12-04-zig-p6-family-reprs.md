# P6int, P6num and P6str in Zig Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Run the gates the rebase of 2026-12-02 skipped; then implement P6int, and after it P6num and P6str as one batch, in Zig behind the same C symbols and layouts through the existing vtable builder, each selectable against its C file, shown identical in behaviour (also on a safety-checked build) and not worse in time or memory; and record what each cost.

**Architecture:** `-Dzig-reprs` becomes a selection (`true`, `false`, or a list of REPR names) over the lines of `[zig-reprs]` in `build/sources.list`. The control of every comparison is the same commit built with `-Dzig-reprs=VMArray` (Zig collector, Zig array, the family in C). Each REPR has a thin file (`src/zig/6model/reprs/P6int.zig` and so on: declaration, allocator, table from `repr.Ops`, exports) over export-free code in `src/zig/6model/reprs/p6/`, where what the three C files share is written once and the per-width switches are generated from one table per REPR. The C REPRs' behaviour is recorded first (differential programs, serialization bytes, table dumps, a boxing benchmark's spread) and the Zig REPRs are held to those records.

**Tech Stack:** Zig 0.17.1 (`/usr/bin/zig`), the `translate_c` package; nqp (branch `zig-hash-strategies`, 0a9a097f8) and rakudo (branch `zig-build-spec`, 96e42c25eb) in the checkouts above MoarVM; `tools/bench/repr/diff.sh`; `tools/bench/gc/` (`oracle.sh`, `ab.sh`, `cleanup.sh`, `profile.sh`); `tools/bench/timev.py`; the VMArray campaign's drivers in `traces/llm/bench/` (`va-oracle-driver.sh`, `va-crc-ab-driver.sh`, `va-spectest-driver.sh`, `va-maketest-driver.sh`, `va-prefixes-raw/build.sh`) as templates.

**Spec:** `traces/llm/specs/2026-12-04-zig-p6-family-reprs-design.md` (section numbers below refer to it). Executors read it in full before their task, and `src/6model/reprs/P6int.c`, `P6num.c`, `P6str.c` with their headers.

## Global Constraints

- Branch `zig-p6-family` from `zig-hash-engine` at 7ded61e9a or later, in the main checkout `/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM`. **No git worktrees.** Address every repository with `git -C <absolute path>`. Records go in the `traces/` submodule under `llm/bench/p6-*`; commit there first, then the pointer commit in MoarVM. Never add `.superpowers/` or `tools/lib/MAST/Ops.rakumod`. No `git stash`, `reset --hard` or `clean`. Nothing is pushed; nothing is merged.
- **Models (the user's instruction, 2026-12-04):** implementers Fable, every reviewer Opus.
- **Layouts are defined once, in C.** No file under `src/**/*.h` changes, and no C file of the library changes. `src/zig/test/layout_probe.c` (test-only) may gain probes. The eight structs (`MVMP6intBody`, `MVMP6int`, `MVMP6intREPRData`, `MVMP6numBody`, `MVMP6num`, `MVMP6numREPRData`, `MVMP6strBody`, `MVMP6str`) are used through `moar.c`; comptime asserts pin their sizes and the offset of each `body.value`.
- **No behaviour change.** Error messages (byte-identical), the serialization format, exported names and signatures, the specialised instructions and their operands are the C's. A difference between widths or between the three REPRs in the C is kept and listed in `p6-differences.md`, never smoothed. A defect in the C is kept, added to `traces/llm/bench/cfix-open-bugs.md` and reported.
- **`src/zig/6model/repr.zig` is not expected to change.** A change it needs is reported to the controller before it is made.
- **Allocator rule (spec 5.5).** In `src/zig/6model/reprs/**` there is no direct `MVM_malloc`/`MVM_calloc`/`MVM_realloc`/`MVM_free` call. P6int and P6num each declare one allocator, `moar.mvm_allocator`; P6str allocates nothing.
- **Null and alignment.** A parameter is an optional pointer wherever the C passes NULL (the meta-object at boot, `root` in the serializers' getter calls, a null string). A `data` pointer may point inside another object's body: no cast asserts an alignment the C does not require.
- **Comptime documentation rule (VMArray spec 6).** Every comptime construct carries a doc comment saying what it generates in terms of the result, with a worked expansion where it helps. No line-by-line translation: a per-width `switch` written out by hand, or a function copied between two of the three REPRs, is a defect.
- **Names:** explicit variable names in snake_case in new and touched code.
- **Builds:** `rm -f src/gen/config.h src/gen/config.c src/gen/config.o` before every `zig build`; 1-minute load under 2.0 before every build, test run or benchmark round (poll every 60 s; record the value); before a long run check `pgrep -a -x raku; pgrep -a -x moar; cat /proc/loadavg` for another session's work; everything that can grow under `systemd-run --user --scope -q -p MemoryMax=10G <cmd>`; kill by PID only, never `pkill -f`/`pgrep -f`; no foreground `sleep` (wait on a PID or a file).
- **Prefixes** under `<MoarVM>/.superpowers/p6/`, equal-length names within a comparison, each rebuilt at the commit being compared:

  | Name | Options | Used by |
  |---|---|---|
  | `b-zz-base`, `b-zz-orcl` | default; with `-Dgc-debug=1` | Task 1, the port |
  | `b-cc-base`, `b-cc-orcl` | `-Dzig-gc=false`; with `-Dgc-debug=1` | Task 1, C collector and C REPRs |
  | `p6-c-base`, `p6-c-orcl`, `p6-c-strs` | `-Dzig-reprs=VMArray`; with `-Dgc-debug=1`; with `-Dgc-debug=1 -Dnursery-size=524288` | the control |
  | `p6-i-base` | `-Dzig-reprs=VMArray,P6int` | Task 3 |
  | `p6-n-base`, `p6-n-orcl`, `p6-n-strs` | default; with the same extra options as the control | the family's head |
  | `p6-s-base` | default with `-Doptimize=safe -Dstrip=false` | the safety-checked head |

  Scripts reach a side through `LD_LIBRARY_PATH=<P>/lib`. The runner (the `moar`, `nqp-m` and `rakudo-m` every script starts) is set up in Task 1.
- **Measurement:** interleaved rounds, rotated side order, medians of five runs per round, spread as the min and max of round medians, load recorded before every run, nothing judged from one run. Spectest recipe: `TEST_JOBS=24 python3 tools/bench/timev.py <out>.time make -o spectest_update spectest` in the rakudo checkout, roast at the latest upstream commit (fetched and checked out before a comparison, the same commit for all its runs, recorded; the user, 2026-12-04; the base gates of Task 1 first ran at fb1d87214 and were re-run), `.precomp` removed before each run, order base head head base base head.
- **Gate (spec 7 and 8):** any differing differential, serialization or oracle output, a changed export set, a failing unit test, a safe-mode panic left unsorted or a new suite failure stops the campaign for a report. So does a crc-getter wall or RSS ratio head/control outside the control's spread after one re-run of that setting, a spectest wall or RSS ratio outside the control's spread and above 1 percent, or a boxing-benchmark ratio without the specialiser outside the larger of the control's spread and 2 percent after one re-run. The one known suite failure is `t/04-nativecall/02-simple-args.t` tests 17-18 (OB15a), on every build. **Boxing benchmark, added 2026-12-05 after Task 2:** the control's per-kind spread without the specialiser is 1.7 to 7.2 percent (`p6-bench-control.md`), so the per-kind wall bar stays as worded but is weak; Task 5 also records the seven group sums and, per kind, user-space instruction counts of head against control (one process per kind under `perf stat`), and a kind whose instruction count rises by more than 2 percent is explained in `p6-cost.md` or fixed.
- **Hygiene:** `zig fmt --check src/zig build.zig build/zig tools/zig` clean; `sh -n` on touched shell; test output pristine. Exports: `nm -D --defined-only <P>/lib/libmoar.so | awk '{print $3}' | sort` equal between head and control (3,037 names on the rebased port's build of 2026-12-02; Task 1 records the count at the base).
- **Commit messages:** imperative subject, a body with the reasoning, then the attribution lines exactly as the dispatching session gives them.

## Review Focus

1. **A native value inside another object's body.** P6opaque and CStruct call the box functions with a `data` pointer into their own bodies, next to other attributes and at the offset their layout gives. Expected: the value read and written exactly, the neighbouring bytes untouched, no alignment panic in a safe build. Unit tests (Tasks 3 and 4, Step 1) and the P6opaque sections of the differential programs (Task 2).
2. **Values at the edge of a width.** For integers: each width's minimum and maximum, one past each, `-1`, `2**63`, `2**64 - 1`, through both the signed and the unsigned functions of a type of either signedness. For nums: NaN, negative zero, the infinities, the largest num32, a value num32 rounds. Expected: exactly the C's truncation, extension and rounding. Task 2 Step 1; Tasks 3 and 4 Step 1.
3. **A type composed in an unusual way.** `bits` of 1, 2, 4 and 0; each C type code; a value the C rejects (3, 128, the long double code); a value that only fits after narrowing to 16 bits; `integer` present without `bits`; a failed compose followed by use of the type; a second compose. Expected: the C's messages and the C's resulting storage spec, including after a failure. Task 2 Step 1.
4. **A string box across generations.** A P6str object in the old generation given a string that lives in the nursery, then a collection; and a collection that moves the string of a live box. Expected: the box still reads the string (the write barrier and the mark both hold). Task 4 Step 1.
5. **A type that comes from a precompiled file.** Its REPR data is built by `deserialize_repr_data`, not `compose`. Expected: the same storage spec and behaviour as the composed type, on either build reading the other's bytes, including P6num's acceptance of integer widths there. Task 2 Step 2; Task 5 Step 3.

---

### Task 1: Branch, the base gates and the selection switch

**Files:**
- Modify: `build/zig/options.zig` (`ReprSelection`, `zigReprs`, the option's type and help text, tests)
- Modify: `build/zig/sources.zig` (`applyZig` takes the selection; unknown-name error; tests)
- Modify: `build/zig/zigimpl.zig` (`zig_opts` carries the selected names; `checkRootImports` checks the selected lines)
- Modify: `build.zig` (the two call sites, and any other reader of `opts.zig_reprs`)
- Modify: `src/zig/root.zig` (one conditional import per REPR name; header comment)
- Modify: `build/sources.list` (the `[zig-reprs]` comment describes the three forms)
- Create: `traces/llm/bench/p6-prefixes.md`, `p6-prefixes-raw/build.sh`, `p6-base.md`, `p6-base-raw/`, the drivers `p6-oracle-driver.sh`, `p6-crc-ab-driver.sh`, `p6-spectest-driver.sh`

**Interfaces:**
- Produces: `options.ReprSelection = union(enum) { all, none, names: []const []const u8 }`; `options.zigReprs(allocator, zig_impl: bool, zig_gc: bool, given: ?[]const u8) !ReprSelection`: `null` gives `.all` when both are on and `.none` otherwise; `"true"` gives `.all`, `"false"` gives `.none`; anything else is split on commas into `.names` (an empty name is `error.ZigReprsEmptyName`); `.all` or `.names` asked for with either off is `error.ZigReprsNeedsZigGc` (the existing message). `Options.zig_reprs: ReprSelection`.
- Produces: `sources.applyZig(allocator, raw, zig_gc: bool, zig_reprs: ReprSelection)`: keeps the `[zig-reprs]` entries the selection names, a name being the base name of the entry's Zig file without `.zig`; a name that matches no entry is `error.ZigReprsUnknownName`, reported by `build.zig` with the name and the known names.
- Produces: the `zig_options` module's `zig_reprs` is the list of selected names (`[]const []const u8`); `src/zig/root.zig` imports `6model/reprs/<Name>.zig` only if `<Name>` is in it. If `std.Build.Step.Options` cannot carry that type, one boolean per line (`zig_repr_VMArray`) is the fallback; say which in the report.
- Produces: the runner and the prefixes `b-zz-base`, `b-zz-orcl`, `b-cc-base`, `b-cc-orcl`, `p6-c-base`.

- [ ] **Step 1: Branch.** `git -C <MoarVM> checkout -b zig-p6-family zig-hash-engine`.
- [ ] **Step 2: The runner.** Find what the in-tree wrappers start (`<MoarVM>/../nqp-m`, `<MoarVM>/../../rakudo-m`); the prefix they were configured against (`/tmp/claude-1000/tune-zig-prefix` in earlier campaigns) no longer exists. Rebuild it at that path from the branch base (`zig build install --prefix <that path>`), `make install` in `<MoarVM>/..` (nqp at 0a9a097f8), check `./rakudo-m -e 'say 42'` in `<MoarVM>/../..` (rakudo at 96e42c25eb), else `make` there. `git -C <rakudo>/t/spec rev-parse --short HEAD` is fb1d87214, else check it out (superseded 2026-12-04: roast is moved to the latest upstream commit, see Global Constraints). An installed set of the same three commits exists at `<MoarVM>/.superpowers/rebase-work/prefix-nqp-port` and may serve the nqp-only scripts (`--nqp=`). Record paths, commits, commands, durations and loads in `p6-prefixes.md`.
- [ ] **Step 3: Build the four base prefixes** with `p6-prefixes-raw/build.sh` (from `va-prefixes-raw/build.sh`; destination `<MoarVM>/.superpowers/p6/`). Record the export count of `b-zz-base`.
- [ ] **Step 4: The base gates (spec 8.1),** control `b-cc-*` (C collector, C REPRs), head `b-zz-*` (the port):
  - `tools/bench/gc/oracle.sh` group a, 8 cells (`crc-sequential.raku` at 10,000 and 100,000, plain and `--bad-packages`, tiers 1 and 2), through `p6-oracle-driver.sh`: 8 of 8 exit 0. First `oracle.sh --base=b-cc-orcl --head=b-cc-orcl --volume=10000` exits 0 (the toolchain repeats).
  - `tools/bench/gc/ab.sh --rounds=7 --runs=5 --volume=100000`, plain and `--bad-packages`, through `p6-crc-ab-driver.sh`: head/control wall and RSS beside the control's spread.
  - the spectest, six runs in the order base head head base base head, through `p6-spectest-driver.sh`: the failures of each run, wall and peak RSS ratio of medians, the control's min-max. A file that fails on one side only is re-run alone 20 times on both sides and classified.
  - Record in `p6-base.md`, raw data in `p6-base-raw/`. **New failures, or a ratio outside the control's spread and above 1 percent, stop the campaign: report to the controller and do not start Step 5.**
- [ ] **Step 5: Failing tests** for the selection. In `options.zig`:

```zig
test "zig-reprs: true, false, a list of names, and the Zig collector rule" {
    var arena = std.heap.ArenaAllocator.init(std.testing.allocator);
    defer arena.deinit();
    const a = arena.allocator();
    try std.testing.expectEqual(ReprSelection.all, try zigReprs(a, true, true, null));
    try std.testing.expectEqual(ReprSelection.all, try zigReprs(a, true, true, "true"));
    try std.testing.expectEqual(ReprSelection.none, try zigReprs(a, true, true, "false"));
    try std.testing.expectEqual(ReprSelection.none, try zigReprs(a, true, false, null));
    try std.testing.expectEqual(ReprSelection.none, try zigReprs(a, true, false, "false"));
    const selection = try zigReprs(a, true, true, "VMArray,P6int");
    try std.testing.expectEqual(@as(usize, 2), selection.names.len);
    try std.testing.expectEqualStrings("VMArray", selection.names[0]);
    try std.testing.expectEqualStrings("P6int", selection.names[1]);
    try std.testing.expectError(error.ZigReprsNeedsZigGc, zigReprs(a, true, false, "true"));
    try std.testing.expectError(error.ZigReprsNeedsZigGc, zigReprs(a, true, false, "VMArray"));
    try std.testing.expectError(error.ZigReprsEmptyName, zigReprs(a, true, true, "VMArray,"));
}
```

  In `sources.zig`: with two `[zig-reprs]` lines `X` and `Y`, `.all` drops both C files from `core` and returns both entries; `.none` keeps both and returns none; `.{ .names = &.{"Y"} }` drops only `Y.c` and returns only `Y`'s entry; `.{ .names = &.{"Z"} }` is `error.ZigReprsUnknownName`. Run `zig build test`; expected: compile errors for the missing names.
- [ ] **Step 6: Implement** as in Interfaces. `-Dzig-reprs` is read with `b.option([]const u8, ...)`; its help text states the three forms.
- [ ] **Step 7: Verify.** `zig build test` and `zig build unit-test` pass. `zig build -Dzig-reprs=Nope` fails naming `Nope` and listing `VMArray`. `zig build -Dzig-gc=false -Dzig-reprs=VMArray` fails with the collector message. Build `p6-c-base` (`-Dzig-reprs=VMArray`) and compare with a default build of the same commit in a scratch prefix of equal name length: `cmp` of the two `libmoar.so`, or, if the config string differs, equal export lists and `.text` sizes; record which; remove the scratch prefix. `-Dzig-reprs=false` still builds and passes `zig build unit-test`. `zig fmt --check` clean.
- [ ] **Step 8: Commit** (traces first, then MoarVM with the pointer).

### Task 2: The C REPRs' records

**Files:**
- Create: `tools/bench/repr/p6int-diff.nqp`, `p6num-diff.nqp`, `p6str-diff.nqp`, `p6-diff.raku`, `p6-serial.nqp`, `p6-box-bench.nqp`
- Modify: `tools/bench/repr/diff.sh` (a `--programs=vmarray|p6|all` option, default `vmarray` so that existing calls are unchanged), `tools/bench/repr/README.md`
- Create: `src/zig/6model/test/p6int_vtable_c.tsv`, `p6num_vtable_c.tsv`, `p6str_vtable_c.tsv`
- Create: `traces/llm/bench/p6-differential.md`, `p6-differential-raw/`, `p6-differences.md`, `p6-bench-control.md`, `p6-bench-raw/`, the driver `p6-bench-driver.sh`

**Interfaces:**
- Consumes: `p6-c-base` (rebuilt if the tip moved), the runner.
- Produces: `diff.sh --programs=p6 --base=PREFIX --head=PREFIX --out=DIR [--runs=K]` with the exit codes it has today (0 identical, 1 differs and names the first line, 2 a side does not repeat, 64 misuse), over the four `p6` programs and the serialization cross-read of `p6-serial.nqp`.
- Produces: `p6-box-bench.nqp` prints one line per kind, `<kind> <seconds>`, for the kinds `box_i`, `unbox_i`, `box_u`, `unbox_u`, `box_n`, `unbox_n`, `box_s`, `unbox_s`, `attr_i8` to `attr_i64`, `attr_u8` to `attr_u64`, `attr_n32`, `attr_n64`, `attr_s` (read and bind each); `p6-bench-driver.sh BASE HEAD ROUNDS` runs it interleaved on both sides, without the specialiser (`MVM_SPESH_DISABLE=1`) and with it, and prints per kind the ratio of medians and the min-max of round medians.
- Produces: the three table dumps, in the format of `src/zig/6model/test/vmarray_vtable_c.tsv`.

- [ ] **Step 1: Write the differential programs.** Every output line is `<case name>: <result>`; a caught exception prints `<case name>: DIED <message>`; nothing printed varies from run to run. Types are made with `nqp::newtype(nqp::null(), '<REPR>')` and `nqp::composetype` (the idiom of `tools/bench/repr/vmarray-diff.nqp`, lines 44-52). Coverage:
  - **P6int:** compose with `bits` 1, 2, 4, 8, 16, 32, 64, signed and unsigned, and the C type codes -1 to -8; the Review Focus 3 cases; for each type `nqp::objprimspec`, `objprimbits`, `objprimunsigned`; `box_i`/`unbox_i`/`box_u`/`unbox_u` and `decont_i`/`decont_u` with the Review Focus 2 values, each also inside a loop of at least 100,000 iterations whose result is a checksum (so the specialised and compiled code runs); `BOOTInt` values inside and outside the int cache range; `isint` on a box, a type object and other objects; `nqp::clone` of a box; a P6opaque class with one attribute of every width and signedness between two attributes of other kinds, each bound and read (`bindattr_i`/`getattr_i`, the `_u` forms), also in a long loop.
  - **P6num:** compose with `bits` 32 and 64, the C type codes -1 to -3, the rejected values and the Review Focus 3 cases that apply; the primitive spec operations; `box_n`/`unbox_n`/`decont_n` with the Review Focus 2 values (print nums as their bits, so NaN payloads and negative zero show), in long loops too; `isnum`; `clone`; P6opaque attributes of `num32` and `num64`.
  - **P6str:** `box_s`/`unbox_s`/`decont_s` of the empty string, a short string, a string with combining characters, a long string, and the null string; `isstr`; `clone`; a P6opaque `str` attribute; long loops; a loop that boxes strings and forces collections (`nqp::force_gc`) while holding the boxes, then reads them all back.
  - **`p6-diff.raku`:** what nqp cannot reach: CStruct classes with `int8` to `int64`, `uint8` to `uint64`, `num32`, `num64` and `Str` members, written and read; `nativesizeof` of the native types; native references (`nqp::getattrref_*`) on the P6opaque attributes.
- [ ] **Step 2: Write `p6-serial.nqp`** on the pattern of `vmarray-serial.nqp`: one serialization context per case, holding a type of each P6int width and signedness, each P6num width, a P6str type, and boxed values of each (Review Focus 2 values); hex output; `--read=FILE` deserializes another run's blobs and prints each type's primitive spec and each value. Review Focus 5.
- [ ] **Step 3: Extend `diff.sh`** as in Interfaces; `sh -n` clean; a `--programs=vmarray` run against `p6-c-base` on both sides still exits 0.
- [ ] **Step 4: Record the control.** `diff.sh --programs=p6 --base=p6-c-base --head=p6-c-base` exits 0. If it exits 2, find the unrepeatable case, remove the varying text from the output, not the case, and rerun. Count the distinct `DIED` messages against the `MVM_exception_throw_adhoc` sites of the three C files (two in `P6int.c`, two in `P6num.c`, none in `P6str.c`): each is reached, or the record names the unreachable one and why.
- [ ] **Step 5: Coverage check, by hand.** For each function in the three C tables and each arm of each `switch`, `p6-differential.md` names a case that reaches it. One no case reaches is added or listed with the reason.
- [ ] **Step 6: `p6-differences.md`.** From the C text, before any Zig exists: every place where the widths of one REPR, or two of the three REPRs, do different things. Start from the candidates of spec 5.3 and confirm or correct each by running it on `p6-c-base`. Each entry: file and line, what happens, the differential case that shows it, the decision "kept". Also the one-line result of the search of spec 5.5 (no code outside the three files allocates or frees their REPR data, or the sites).
- [ ] **Step 7: The table dumps.** Record the three C tables with `dumpOps` (`src/zig/6model/repr.zig`) from a build where they are still C, as `vmarray_vtable_c.tsv` was recorded (see `repr_ops_test.zig`).
- [ ] **Step 8: The benchmark and the control's spread.** Write `p6-box-bench.nqp` and `p6-bench-driver.sh`. Size each loop so that a kind takes 1 to 3 seconds without the specialiser. Run `p6-bench-driver.sh p6-c-base p6-c-base 7` (control against itself): record per kind the spread without the specialiser and with it in `p6-bench-control.md`. This spread, or 2 percent if larger, is the bar of Task 5.
- [ ] **Step 9: Commit** (traces, then MoarVM).

### Task 3: P6int in Zig

**Files:**
- Create: `src/zig/6model/reprs/P6int.zig`, `src/zig/6model/reprs/p6/` (the shared file and P6int's; names the implementer's)
- Create: `src/zig/6model/test/p6int_test.zig`
- Modify: `src/zig/6model/repr_test.zig` (import the test file), `src/zig/6model/test/repr_ops_test.zig` (P6int's half compares against `p6int_vtable_c.tsv`, not `c.MVMP6int_initialize`)
- Modify: `src/zig/test/layout_probe.c` (sizes and offsets of P6int's three structs)
- Modify: `build/sources.list` (`src/zig/6model/reprs/P6int.zig: src/6model/reprs/P6int.c`), `src/zig/root.zig` (its import)
- Create: `traces/llm/bench/p6-int.md`

**Interfaces:**
- Consumes: Task 2's records; `repr.Ops`; `moar.mvm_allocator`, `moar.root`, `moar.assignRef`.
- Produces: exports `MVMP6int_initialize`, `MVMP6int_set_int`, `MVMP6int_get_int`, `MVMP6int_is_unsigned` with the header's signatures, checked at comptime against translate-c's externs as `VMArray.zig` checks its ten.
- Produces, for Task 4: in `p6/`, the shared pieces of spec 5.4, each generic at comptime over the REPR's types: the type-object constructor (with or without REPR data), the unbox rewrite into `sp_get_*`, `deserialize_stable_size`, the REPR data's allocate and free over an allocator given at comptime. Their doc comments say what P6num and P6str will pass.

- [ ] **Step 1: Failing unit tests** in `p6int_test.zig`, on a booted VM: the built table against `p6int_vtable_c.tsv`; for every legal `bits` (1, 2, 4, 8, 16, 32, 64) and both signednesses, `set_int`/`get_int`/`set_uint`/`get_uint` with the Review Focus 2 values on a box, and on an 8-byte window in the middle of a 24-byte buffer filled with a marker (Review Focus 1: the bytes outside the width written are untouched, also at an odd offset); `copy_to` per width; `get_storage_spec` for a composed type, a type whose `bits` is 0 and an STable with NULL REPR data; the REPR data's allocate and free under `std.testing.allocator`. Paths that throw are not unit-tested (the differential covers them). Run `zig build unit-test`: expected to fail to compile.
- [ ] **Step 2: Implement.** The width table (64, 32, 16, 8, each with its signed and unsigned union member; every other `bits` stored as 8) and the one generated switch; the five operations generic over it; `type_object_for`, `compose` (with the narrowing and the store-before-check of `p6-differences.md`), `get_storage_spec`, the four serialization functions, `gc_free_repr_data`; the spesh hook with one body for the two box rewrites and one for the four unbox rewrites; comptime asserts on the layouts. The allocate slot is `&c.MVM_gc_allocate_object`.
- [ ] **Step 3: Boot first.** Add the `sources.list` line and the root import; build `p6-i-base` (`-Dzig-reprs=VMArray,P6int`); `LD_LIBRARY_PATH=<p6-i-base>/lib <runner nqp-m> -e 'say(42)'` prints 42 before anything else is run. On a crash, a Debug build (`-Doptimize=debug`) gives the trace.
- [ ] **Step 4: Verify.** `zig build unit-test` with the default, with `-Dzig-reprs=VMArray,P6int`, with `-Dzig-reprs=VMArray` and with `-Dzig-reprs=false`: all pass. The same four with `-Doptimize=safe -Dstrip=false`: no panic (a panic is sorted by the rule of spec 7 item 7 and reported). Exports of `p6-i-base` equal `p6-c-base`'s. nqp's suite under `p6-i-base` passes. `diff.sh --programs=p6 --base=p6-c-base --head=p6-i-base` exits 0, and `--programs=vmarray` too. `zig fmt --check` clean.
- [ ] **Step 5: Record** in `p6-int.md`: the results of Step 4, lines of Zig and of tests, anything `repr.zig` needed, anything built differently from the spec. **Step 6: Commit.**

### Task 4: P6num and P6str in Zig, as one batch

**Files:**
- Create: `src/zig/6model/reprs/P6num.zig`, `src/zig/6model/reprs/P6str.zig`, their files in `src/zig/6model/reprs/p6/`
- Create: `src/zig/6model/test/p6num_test.zig`, `p6str_test.zig`
- Modify: `src/zig/6model/repr_test.zig`, `src/zig/test/layout_probe.c` (P6num's three structs, P6str's two), `build/sources.list` (two lines), `src/zig/root.zig` (two imports)
- Modify: `src/zig/6model/reprs/p6/` shared file, only to add the box rewrite P6num and P6str share (`sp_fastcreate` then a bind) and what Task 3 could not know
- Create: `traces/llm/bench/p6-num-str.md`

**Interfaces:**
- Consumes: Task 3's shared pieces; `moar.worklistAdd` for P6str's mark.
- Produces: exports `MVMP6num_initialize`; `MVMP6str_initialize`, `MVMP6str_set_str`, `MVMP6str_get_str`, checked against the headers.

- [ ] **Step 1: Failing unit tests.** P6num: the table against `p6num_vtable_c.tsv`; `set_num`/`get_num` for `bits` 32 and 64 (and a `bits` the C stores as 64) with the Review Focus 2 values compared as bits, on a box and inside a marker-filled buffer; `copy_to`; `get_storage_spec` with its default cases; the REPR data under the testing allocator. P6str: the table against `p6str_vtable_c.tsv`; `set_str`/`get_str` with a string and with the null string, on a box and on a slot inside a buffer with a P6opaque-like root; Review Focus 4 (an old-generation box given a nursery string, a collection, the box reads the same characters; a collection that moves the string of a rooted box); `copy_to` between two boxes; `get_storage_spec` returns the one static spec.
- [ ] **Step 2: Implement** both, reusing Task 3's shared pieces and keeping each difference of `p6-differences.md` (P6num's `compose` leaves `bits` alone without the key; its `deserialize_repr_data` accepts the integer widths and keeps the "int size" message; its unbox rewrite fires for `bits` 0; P6str has a mark and no `describe_refs`). A change to a shared piece that alters what P6int does is not allowed; one that only adds a parameter P6int passes a constant for is, and P6int's tests and differential are re-run.
- [ ] **Step 3: Boot first,** as Task 3 Step 3, on a default build (`p6-n-base`, all four in Zig), and on `-Dzig-reprs=VMArray,P6num` and `-Dzig-reprs=VMArray,P6str` in a scratch prefix (each REPR alone works without the other two).
- [ ] **Step 4: Verify.** `zig build unit-test` with the default, with each single-REPR selection, with `-Dzig-reprs=VMArray` and with `-Dzig-reprs=false`; the default and one single-REPR selection again with `-Doptimize=safe -Dstrip=false`: all pass, no panic. Exports of `p6-n-base` equal `p6-c-base`'s. nqp's suite under `p6-n-base` passes. `diff.sh --programs=all --base=p6-c-base --head=p6-n-base` exits 0. `zig fmt --check` clean.
- [ ] **Step 5: Record** in `p6-num-str.md`, as Task 3 Step 5, plus how many lines the two took from the shared file and how many they added to it. **Step 6: Commit.**

### Task 5: Evidence, gate, cost record and docs

**Files:**
- Create: `traces/llm/bench/p6-oracle.md`, `p6-suites.md`, `p6-spectest.txt`, `p6-crc-ab.md`, `p6-bench.md`, `p6-safe.md`, `p6-cleanup.md`, `p6-whole-system.md`, `p6-cost.md`, the driver `p6-maketest-driver.sh`, raw data beside them
- Modify: `docs/zig-build.md` (the switch's three forms; the family in the REPR section; how the shared pieces are used), `tools/bench/repr/README.md`
- Modify: comments in `src/zig/6model/test/vmarray_elements_test.zig`, `vmarray_serial_test.zig` and `src/zig/6model/reprs/vmarray/kinds.zig` that call `-Dzig-reprs=false` "the C control"
- Modify: the spec (an `Errata` section, if anything was built differently) and this plan (`Outcome`)

**Interfaces:**
- Consumes: every prefix and every earlier record. Control `p6-c-*` (`-Dzig-reprs=VMArray`), head `p6-n-*` (default), all rebuilt at the tip.

- [ ] **Step 1: Rebuild** `p6-c-base`, `p6-c-orcl`, `p6-c-strs`, `p6-n-base`, `p6-n-orcl`, `p6-n-strs`, `p6-s-base` at the tip; append to `p6-prefixes.md`.
- [ ] **Step 2: The differentials and the oracle.** `diff.sh --programs=all --base=p6-c-base --head=p6-n-base` (default runs) exits 0. `oracle.sh` group a, 8 cells, base `p6-c-orcl`, head `p6-n-orcl`: 8 of 8 exit 0. Record in `p6-oracle.md`.
- [ ] **Step 3: The whole-system check.** Build nqp from three copies, twice with the control's moar and once with the head's; the control repeats byte for byte, and the head's `.moarvm` files equal the control's (the method of `va-whole-system.md`). If the control does not repeat, record that and let the per-case comparison of `p6-serial.nqp` stand alone. Record in `p6-whole-system.md`.
- [ ] **Step 4: Suites.** `zig build test` and `zig build unit-test` at the tip with the default, `-Dzig-reprs=VMArray` and `-Dzig-reprs=false`; nqp's suite and rakudo's `make test` under `p6-c-base` and `p6-n-base`; rakudo's `make test` under the two stress prefixes. The same names and verdicts per pair; OB15a's two tests the one failure. Record in `p6-suites.md`.
- [ ] **Step 5: The safety-checked build (spec 7 item 7).** Under `p6-s-base`: `zig build unit-test -Doptimize=safe -Dstrip=false`, nqp's suite, and `diff.sh --programs=all --base=p6-c-base --head=p6-s-base --runs=1`. No panic, exit 0. Record in `p6-safe.md`, with each panic met along the way and how it was sorted.
- [ ] **Step 6: Spectest A/B.** Six runs, order base head head base base head, control `p6-c-base`, head `p6-n-base`. Wall and peak RSS ratio of medians, the control's min-max, the failures per run; a one-sided failure is re-run alone 20 times on both sides and classified. Record in `p6-spectest.txt`.
- [ ] **Step 7: crc-getter A/B.** `ab.sh --rounds=7 --runs=5 --volume=100000`, plain and `--bad-packages`. Head/control wall and RSS beside the control's spread; outside it, one re-run of that setting, both reported. Record in `p6-crc-ab.md`.
- [ ] **Step 8: The boxing benchmark.** `p6-bench-driver.sh p6-c-base p6-n-base 7`. Per kind, without the specialiser: head/control against the bar (the larger of the control's spread from `p6-bench-control.md` and 2 percent); with the specialiser, recorded only. Outside the bar: one re-run, both reported. Record in `p6-bench.md`.
- [ ] **Step 9: If a gate reading misses,** stop and report before changing code. With the controller's ruling: per-REPR head builds (`-Dzig-reprs=VMArray,P6int` and so on) to find which REPR; then unstripped builds of control and head and a comparison of the sizes (`nm -S`) and call shapes (`objdump -d`) of that REPR's box functions and of `MVMP6int_set_int`'s and `MVMP6str_set_str`'s call sites in `serialization.c`.
- [ ] **Step 10: Cleanup.** `cleanup.sh --prefix=<P> --runs=20` on `p6-c-base` and `p6-n-base`: all pass. `--stress --runs=100` on `p6-c-strs` and `p6-n-strs`: every failure classified from its core; a background thread at an unmapped address under `MVM_interp_run` with the main thread in `MVM_gc_global_destruction` is OB13 and is counted, not chased. Record in `p6-cleanup.md`.
- [ ] **Step 11: The cost record** (`p6-cost.md`, spec 5.6): for P6int alone (Task 3) and for the batch (Task 4), lines of Zig, of tests and of tools (`git diff --stat` per task), lines in the shared file and who uses each piece, subagent runs and review rounds (from the ledger), elapsed time per task; the VMArray figures beside them (`va-ledger.md`, the VMArray plan's Outcome); whether `repr.zig` changed.
- [ ] **Step 12: Docs and outcome.** `docs/zig-build.md`; the reworded comments; this plan's Outcome table (each gate, its number, pass or miss); the spec's Errata. **Step 13: Commit** (traces, then MoarVM).

### Task 6: Final whole-branch review and hand-back (controller)

- [x] **Step 1: Whole-branch review** (Opus) of `zig-hash-engine..zig-p6-family` and the traces range, against the spec: the constraints above, the anti-goals of spec 2 (above all shared code that changes what one REPR does), every record's arithmetic.
- [x] **Step 2: The comprehension check** (Opus, a fresh agent given only `src/zig/6model/repr.zig`, `src/zig/6model/reprs/P6int.zig`, `P6num.zig`, `P6str.zig` and `src/zig/6model/reprs/p6/`, no spec, plan or C file): for each comptime construct, write what it produces. The controller compares each answer with the code's actual output; a wrong or missing answer is a documentation finding.
- [x] **Step 3: Fix wave** for Critical and Important findings and the documentation findings; scoped re-review.
- [x] **Step 4: Preserve** the ledger and the review as `traces/llm/bench/p6-ledger.md` and `p6-final-review.md`; report to the user with the Outcome table and the cost record. No merge, no push.

## Outcome

(Filled in at Task 5 Step 12, 2026-12-05. Control `p6-c-*` is `-Dzig-reprs=VMArray` (P6int, P6num and P6str in
C), head `p6-n-*` the default build (all four REPRs in Zig), `p6-s-base` the head with `-Doptimize=safe
-Dstrip=false`; all seven prefixes built at MoarVM eed2b308b, the tip of `zig-p6-family` for code. Roast
8a08413a1609a4a54a1d6e3998d2ae02cde96fc1 (origin/master when fetched, 2026-12-05 08:04). Records and raw
files in `traces/llm/bench/`; `p6-evidence.md` is the index, with the task's departures from this plan.
**One gate misses, the boxing benchmark's per-kind bar; by Step 9 the campaign is stopped there for a
ruling.** Task 6 ran on 2026-12-05: the whole-branch review (ready to hand back, minors), the comprehension
check (no wrong answer; twelve documentation findings), the review of the records and the hunt, the fix
wave, and its scoped re-review (approved with minors; one important finding on the layouts record's bound,
corrected). The reviews are in `p6-final-review.md`, the rulings in `p6-ledger.md`. Code tip of the branch
after it: MoarVM 90dbf8897, with comments, tests and docs changed since eed2b308b, one `pub` and two named
constants. **The user's ruling, 2026-12-06: "1. accept the miss; 2. merge; 3. push"** (ledger R23): the
benchmark's miss is accepted, `zig-p6-family` is merged into `zig-hash-engine` and both repositories are
pushed.)

| gate | result | pass | record |
|---|---|---|---|
| differential programs, head vs control | `diff.sh --programs=all` exit 0, identical in both settings, 3 runs a side: 116 runs, every stderr empty; the spesh census equal (P6int 1,519 lines, P6num 178, P6str 133, p6-raku 490) | pass | `p6-oracle.md` 1 |
| serialization, both directions | in the same run: `vmarray-serial` 196 lines and `p6-serial` 106 identical, each side reading the other's bytes as the writer does | pass | `p6-oracle.md` 1 |
| collector oracle, 8 cells | 8 of 8 same. Kept: 16 raw logs, one of each side per cell (`p6-oracle-raw/oracle/`), equal pair by pair. Compared when it ran and not kept: all three runs of each side per cell, 24 pairs, none differing (`p6-oracle.md` 2 says so; the logs of the other runs were not copied) | pass | `p6-oracle.md` 2 |
| exports equal | 3,037 names (the base pair and the safe head) and 3,039 (the two `-Dgc-debug=1` pairs): head = control in each of the three pairs, the safe head = the control, and the lists equal to Task 1's | pass | `p6-prefixes.md`, "Task 5, Step 1" |
| unit tests, three selections | `zig build test` with the default, `-Dzig-reprs=VMArray` and `-Dzig-reprs=false`: exit 0, 107 of 107 steps, 297 of 309 tests passed and 12 skipped, `repr-test` 119; `unit-test` 93 of 93; `zig fmt --check` exit 0 | pass | `p6-suites.md` 1 |
| safety-checked build | `unit-test -Doptimize=safe -Dstrip=false` exit 0; nqp's suite under `p6-s-base` PASS; `diff.sh --programs=all --runs=1` against the control exit 0, identical; no panic. The one safe trap of the campaign was Task 3's layout probe (OB35), sorted there | pass | `p6-safe.md` |
| whole-system check | nqp built three times, twice under the control and once under the head: the 45 `.moarvm` files byte-identical in all three pairs | pass | `p6-whole-system.md` |
| suites: same names and verdicts | nqp's suite PASS under control, head and safe head (150 files, 13,746 tests, the three per-file lists equal); Rakudo's `make test` under the two base and the two stress prefixes: 600 files, 11,182 tests, the four lists equal, the one failure `t/04-nativecall/02-simple-args.t` 17-18 (OB15a) on all four | pass | `p6-suites.md` 2, 3 |
| spectest wall / RSS, head/control | wall **0.978** (head 334.06 s, below the control's range 337.93-341.61: outside it on the low side, not above 1 %); RSS **0.996** (792,096 kB, inside 787,724-797,540); 1,365 files and 138,712 tests in each of six runs, no failure, the six per-file lists equal | pass | `p6-spectest.txt` |
| crc-getter plain, wall / RSS | wall **1.004** (7.24 s inside the control's 7.20-7.31), RSS **1.001** (inside); no re-run needed | pass | `p6-crc-ab.md` |
| crc-getter `--bad-packages`, wall / RSS | wall **1.007** (7.63 s inside 7.54-7.66), RSS **1.005** (inside); no re-run needed | pass | `p6-crc-ab.md` |
| boxing benchmark without the specialiser, per kind, head/control against the larger of the control's spread and 2 % | **four kinds above the bar in the run and in the one re-run:** `attr_n32_bind` 1.050 and 1.047 (bar 2.00 %), `attr_n64_bind` 1.024 and 1.045 (2.03 %), `attr_s_bind` 1.100 and 1.106 (5.22 %), `attr_s_read` 1.074 and 1.097 (3.99 %); for each the head's round median is above the control's in 14 rounds of 14. `attr_u64_bind` above in the re-run only (1.013, 1.027; 2.54 %); `attr_i8_bind` below both times (0.958, 0.961: the head faster); 24 kinds within both times | **MISS, accepted by the user 2026-12-06** | `p6-bench.md` 3; what the miss is: `p6-bench-hunt.md` (ruling R16); the same comparison over eight layouts a side, where the four kinds together read 0.995 (0.958 to 1.031) without the specialiser and 0.990 (0.953 to 1.026) with it: `p6-bench-layouts.md` (ruling R19; with the wider interval computed after the re-review, 0.952 to 1.038 and 0.947 to 1.034). Neither changes this row |
| cleanup, plain | 60 of 60 on control and on head | pass | `p6-cleanup.md` |
| cleanup, `--stress`, 100 runs a program | control 299 of 300, head 300 of 300; the one failure (`blocked.nqp`, run 86, on the control) has OB13's signature and is counted, not chased | classified | `p6-cleanup.md` |

Recorded beside the gates (evidence, no stop rule):

- **Instruction counts** (user space, one process per kind, three runs a side): head/control 0.99988 to
  1.00292 without the specialiser and 0.99998 to 1.00178 with it. **No kind rises by 2 percent.** The two
  that rise at all, `box_s` and `attr_s_bind`, are one more instruction per call of `MVMP6str_set_str`
  (`p6-cost.md` 7).
- **Group sums** without the specialiser, run and re-run, beside the control's spread: all 30 kinds 1.0095
  and 1.0117 (1.46 %); the binds 1.0229 and 1.0231 (2.00 %: outside); P6str's kinds 1.0541 and 1.0528
  (2.59 %: outside); the other four groups inside (`p6-bench.md` 4).
- **With the specialiser** (no bar): the same four kinds 1.07 to 1.17, the signed integer attribute kinds
  0.935 to 0.986, the same instruction counts (`p6-bench.md` 7).
- **The cost record** (`p6-cost.md`): 1,906 lines added under "REPR code" (1,902 are the family's own seven
  files; 4 are lines added to the array's `vmarray/kinds.zig` and `vmarray/spesh.zig`), 2,882 of tests,
  4,049 of tools; 6 implementer runs and 5 review rounds to the end of Task 5's code, against 14 and 16 for
  VMArray (with the hunt, the fix wave, the three final reviews and the re-review: 8 and 9, `p6-cost.md` 1); the headers
  and the library's C unchanged; `repr.zig` with no code change (its doc comments were corrected in the fix
  wave, `p6-cost.md` 4).

### For the controller and the user (nothing here was acted on)

1. **The benchmark's miss wants a ruling.** The four kinds do the same work on both sides: the instruction
   counts are equal to 0.15 percent, the branches and mispredicted branches equal, and the functions they
   call in the REPRs are instruction for instruction the C's (`MVMP6str_set_str` has one instruction more).
   The same instructions take 2 to 11 percent more time in the head's library, in every round. What differs
   is where code and tables sit in the library; which difference matters was not found, and whether it
   belongs to the Zig REPRs' placement or is what any change of layout does to these kinds was not
   measured (`p6-bench.md` 6). No code was changed, no per-REPR build made; `p6-i-base` is kept. The
   choices as the evidence leaves them: (a) the hunt of Step 9 (per-REPR builds, unstripped builds, where
   the cycles go); (b) first a control with the C REPRs and a changed layout, to learn what layout alone
   does to these kinds on this machine, since without it (a) cannot tell a placement that can be fixed
   from an accident; (c) accept the reading as it is, on the instruction counts and the whole-program
   gates (spectest 0.978, crc-getter inside the control's range).
2. **crc-getter, inside the gate but with a direction:** the head's round median is above the control's
   in 12 rounds of 14 (plain and `--bad-packages` together), by about half a percent. The gate passes; the
   difference is probably real, and is of the kind of item 1 (`p6-crc-ab.md`).
3. **Spectest system time** does not rise in run order this time (2404, 2337, 2316, 2419, 2365, 2334 s;
   it goes with the side), but every run is 287 to 390 s above the highest of the base gate's series of
   the same night, on both sides. Not chased, as ruled (`p6-spectest.txt`).
4. **OB13 once more,** on the control (1 of 100 stress runs of `blocked.nqp`); the head's 300 pass.
5. **Six core dumps during the spectest,** one per run, are a test's own child (`S29-os/system.t`, a
   NativeCall `strdup(0)` that is meant to die of SIGSEGV); the test passes in all six runs.
