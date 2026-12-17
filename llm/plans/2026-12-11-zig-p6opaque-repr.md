# P6opaque in Zig, after a C fix interlude: Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Fix in C every detected bug P6opaque's port would copy or depend on; record the fixed C's behaviour; then implement P6opaque in Zig (the specialiser hook last, the dump under `-Ddebug-helpers`) behind the same C symbols and layouts, selectable against its C file, shown to differ from the fixed C on none of the gate's checks; and record what it costs.

**Architecture:** A C interlude (records, an author-approved amendment, one fix commit per root cause, three new specialiser-only ops) produces the C reference. The baseline (vtable dump, `--programs=p6opaque` differential set, census, layout probes) is recorded there. The port is a root `src/zig/6model/reprs/P6opaque.zig` over `src/zig/6model/reprs/p6opaque/`, tested against the linked C table in one process (the P6 family's twin tests) before it boots. Its `[zig-reprs]` line stays uncommitted in the working tree until the gate passes (R11). Control and head are the same tree, `-Dzig-reprs=VMArray,P6int,P6num,P6str` against `...,P6opaque`.

**Tech Stack:** Zig 0.17.1 (`/usr/bin/zig`), the `translate_c` package; nqp (branch `zig-hash-strategies`) and rakudo (branch `zig-build-spec`) in the checkouts above MoarVM, commits recorded in Task 1; `tools/bench/repr/diff.sh`, `spesh-census.py`; `tools/bench/gc/oracle.sh`, `cleanup.sh`; `tools/bench/timev.py`; `tools/update_ops.raku`; the earlier campaigns' drivers in `traces/llm/bench/` as templates (`pb-base-raw/build.sh`, `kb-final-fixes-raw/unit.sh`, `ob-repro/maketest-driver.sh`, `p6-oracle-driver.sh`, `p6-spectest-driver.sh`, `p6-bench-layouts-raw/build-all.sh`).

**Spec:** `traces/llm/specs/2026-12-11-zig-p6opaque-repr-design.md` (section numbers and R1-R13 below refer to it). Executors read it in full before their task, and `src/6model/reprs/P6opaque.c` and `P6opaque.h`. Reviews: `traces/llm/egm/p6opaque-port/review/`.

## Global Constraints

- Branch `zig-p6opaque` from `zig-hash-engine` at `0db6c385c`, in the main checkout `/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM`. **No git worktrees.** Address every repository with `git -C <absolute path>`. Records go in the `traces/` submodule under `llm/bench/po-*` (raw output under `llm/bench/po-raw/`); commit there first, then the pointer commit in MoarVM. Commit by naming paths; never add `.superpowers/`, `tools/lib/MAST/Ops.rakumod`, or the held-back `build/sources.list` line before Task 7 Step 6. No `git stash`, `reset --hard`, `checkout --` or `clean`. Nothing is pushed; nothing is merged.
- **Models (the user, 2026-12-08):** implementers Fable (Opus until the Fable limit resets, 2026-12-13 08:00 Europe/Amsterdam); every reviewer Opus; every task that is shell monitoring (builds, suites, evidence runs, tool recipes) Opus.
- **The standing rule.** No detected bug is ported to Zig on purpose. A defect found in the C during the port is recorded in `traces/llm/bench/cfix-open-bugs.md`, reported, and fixed in the C and the Zig alike once the author rules it a bug; the port does not reproduce it meanwhile.
- **Layouts are defined once, in C.** The body, `MVMP6opaqueREPRData` and `MVMP6opaqueNameMap` keep their definitions and conventions (spec 3.4). In port commits (Tasks 4-6) no C file of the library changes, except `Configure.pl` in Task 6; interlude commits change C where the fix lives.
- **No behaviour change from the fixed C.** Error messages byte-identical; the serialization format; exported names and signatures (spec 3.6); the specialised instructions, their operands and the hook's comment text (spec section 2, "The census").
- **`src/zig/6model/repr.zig` is not expected to change.** A change it needs is reported to the controller before it is made.
- **Allocator rule (spec 3.5).** Under `src/zig/6model/reprs/` no direct `MVM_malloc`/`MVM_calloc`/`MVM_realloc`/`MVM_free` call: `moar.mvm_allocator`, `moar.allocZeroed`, `moar.freeAtSafepoint`.
- **NULL REPR data (R7, spec 3.7):** a check where the interlude added one; elsewhere an unwrap with the panic message `P6opaque <function>: no REPR data`.
- **Comptime documentation rule:** every comptime construct carries a doc comment saying what it generates. No line-by-line translation where the C repeats itself (the five layout loops share one step, spec 3.2).
- **Names:** explicit variable names in snake_case in new and touched code.
- **Builds:** `traces/llm/bench/po-raw/build.sh "<name> <options>" ...` (Task 1 Step 3; it removes `src/gen/config.*`, waits for the 1-minute load under 2.0 or `PB_BUILD_MAX_LOAD`, builds from the working tree under `MemoryMax=10G`, one row per build in `po-raw/builds.tsv`). `PB_BUILD_MAX_LOAD=12` only for development builds, never for one whose timing is measured. One heavy job at a time; before a long run check `pgrep -a -x raku; pgrep -a -x moar; cat /proc/loadavg`. Kill by PID only, never `pkill -f`/`pgrep -f`; no foreground `sleep`. `ulimit -c 0` in every script. Valgrind only in podman.
- **Prefixes** under `<MoarVM>/.superpowers/pb/`, equal-length names within a comparison, each rebuilt at the tree being compared:

  | Name | Options | Used by |
  |---|---|---|
  | `po-r-base` | default (before Task 4 the default is VMArray, P6int, P6num, P6str in Zig, P6opaque in C) | Tasks 1-3: the C build, each fix and its parent |
  | `po-r-asan`, `po-r-dbug` | `-Dasan=true`; `-Doptimize=debug` | Task 1 probes |
  | `po-f-base` | `-Dzig-reprs=false` | the mirror rule's pair (spec 1.4), unit runs |
  | `po-c-base`, `po-c-orcl`, `po-c-asan` | `-Dzig-reprs=VMArray,P6int,P6num,P6str`; with `-Dgc-debug=1`; with `-Dasan=true` | the control (Tasks 4-7) |
  | `po-o-base`, `po-o-orcl`, `po-o-safe`, `po-o-dbgh` | `-Dzig-reprs=VMArray,P6int,P6num,P6str,P6opaque`; with `-Dgc-debug=1`; with `-Doptimize=safe -Dstrip=false`; with `-Ddebug-helpers=true` | the head (Tasks 4-7) |

  Scripts reach a side through `LD_LIBRARY_PATH=<P>/lib`. The runner is the P6 family's (`.superpowers/p6/runner`, through the symlink `/tmp/claude-1000/tune-zig-prefix`), checked in Task 1. If a fix makes the runner's precompiled files unreadable, that is a finding: stop and report.
- **The held-back line (R11, spec 3.1).** From Task 4 Step 3 to Task 7 Step 6 the line `src/zig/6model/reprs/P6opaque.zig: src/6model/reprs/P6opaque.c` in `[zig-reprs]` of `build/sources.list` is in the working tree and nowhere else. Every build record of that span names "`<commit>` + the held-back line"; the ledger records the line's state at every hand-back. `git -C <MoarVM> diff --stat` shows exactly that one line before every commit and every evidence build of the span.
- **Measurement:** interleaved rounds, rotated side order, medians of five runs per round, spread as the min and max of round medians, load recorded before every run, nothing judged from one run. Spectest recipe: `TEST_JOBS=24 python3 tools/bench/timev.py <out>.time make -o spectest_update spectest` in the rakudo checkout, roast fetched and detached at `origin/master` before a comparison (the same commit for all its runs, recorded), `.precomp` removed before each run, order base head head base base head.
- **Hygiene:** `zig fmt --check src/zig build.zig build/zig tools/zig` clean; `sh -n` on touched shell; `python3 -m py_compile` on touched Python; test output pristine. Exports: `nm -D --defined-only <P>/lib/libmoar.so | awk '{print $3}' | sort`.
- **Commit messages:** imperative subject, a body with the reasoning, then the attribution lines exactly as the dispatching session gives them.

## Review Focus

1. **A crafted precompiled file.** A row with a NULL class key, a NULL name, a box slot holding a REPR compose would not put there, a non-inlined flattened slot, a 0-byte flattened slot on a read-aside. Expected: refused in the reader's first pass with the message the amendment gives, nothing allocated left behind (ASan clean). Tasks 2 and 4.
2. **Unsigned values at the edge.** `0`, `2**31 - 1`, `2**31`, `2**63 - 1`, `2**63`, `2**64 - 1` through `box_u` and `unbox_u`/`decont_u`, and `-1`, `-2**31`, `-2**63`, `-2**64` into uint, specialised and not. Expected: the same value or the same exception on every setting (R13, X12). Tasks 2, 3 and 5.
3. **A replaced body.** `does` many times on one object, a collection between each (the replaced body freed at a safepoint), then reads of every attribute kind, with and without the specialiser; a repossessed STable over a stub that already has objects. Expected: the values read back; OB81's refusal. Tasks 2-5.
4. **REPR data as compose and the reader build it.** The same types built by compose and by deserialization, compared field by field between C and Zig, NULL exactly where the C has it (R8). Task 4 (twin tests).
5. **The hook's arms.** Each arm reached by a census program, its instructions and comments identical to the C's. Task 5.

---

### Task 1: Branch, the tools, and the interlude's records

**Files:**
- Create: `traces/llm/bench/po-raw/build.sh` (a copy of `pb-base-raw/build.sh` with `builds.tsv` and `builds.log` under `po-raw/`), `traces/llm/bench/po-prefixes.md`
- Create: `traces/llm/bench/ob-repro/P6O-<item>/` (one per candidate of spec 1.1: `P6O-OB79`, `P6O-OB80`, `P6O-OB116`, `P6O-X1` ... `P6O-X10`, `P6O-X11-<function>` per site, `P6O-X12`, `P6O-L`, `P6O-OB67`, `P6O-OB81`, `P6O-M10`, `P6O-dump-leak`), each with its program, a `run.sh` and the outputs
- Modify: `traces/llm/bench/cfix-open-bugs.md`
- Create: `traces/llm/bench/po-interlude.md`; Modify: this plan (the amendment, Step 7)

**Interfaces:**
- Produces: the prefixes `po-r-base`, `po-r-asan`, `po-r-dbug`, `po-f-base`; a register entry per item; the amendment.

- [ ] **Step 1: Branch.** `git -C <MoarVM> checkout -b zig-p6opaque zig-hash-engine`; `git -C <MoarVM> rev-parse --short HEAD` is `0db6c385c`.
- [ ] **Step 2: The runner.** Record the commits of nqp and rakudo (`git -C <nqp> rev-parse --short HEAD`, `git -C <rakudo> rev-parse --short HEAD`) and of roast; `/tmp/claude-1000/tune-zig-prefix/bin/nqp-m -e 'say(42)'` and `<rakudo>/rakudo-m -e 'say 42'` print 42. Otherwise rebuild as `p6-prefixes.md` describes and record it. Into `po-prefixes.md`.
- [ ] **Step 3: The build script.** Copy `pb-base-raw/build.sh` to `po-raw/build.sh` and change only the record destination; `sh -n` clean. Build `po-r-base`, `po-r-asan`, `po-r-dbug`, `po-f-base`; record each row and the export count of `po-r-base`.
- [ ] **Step 4: Read `P6opaque.c` end to end** at `0db6c385c` with the candidate table of spec 1.1 beside it. A candidate whose site or description is wrong is corrected in `po-interlude.md`; a new candidate found while reading is added to the table there and given a probe.
- [ ] **Step 5: One probe per candidate.** Each probe's `run.sh` runs its program on `po-r-base`, `po-r-asan` and `po-r-dbug` (and, where the specialiser matters, with `MVM_SPESH_BLOCKING=1` and with `MVM_SPESH_DISABLE=1`), writing one output file per build and setting; a crafted precompiled file is built by the probe from a real one, with the edit described in its header. The M10 probe runs after OB81's fix (Task 2), not here; here it records whether a non-mixin object with a replaced body can be built at all.
- [ ] **Step 6: Register.** One entry per item in `cfix-open-bugs.md` (new OB numbers continue the register; OB67, OB79-OB81, OB116 get state rows), each with the probe's path and what it showed: reproduced (with the output) or not. Use the register's lookup-before-`setstate` pattern (rows with fewer than six `|` parts are state rows).
- [ ] **Step 7: The amendment.** Append to this plan, under Task 2, a table with one row per fix: item, root cause, the files changed, the unit row (file, test name, input, the exact message or value expected), and the expected differences of its before/after comparison. Candidates that did not reproduce, that a Rakudo or NQP test relies on, or whose fix has more than one defensible shape are listed separately with the evidence. **Stop: the amendment goes to the author through the controller; Task 2 starts only with it approved.**
- [ ] **Step 8: Commit** (traces: probes, register, `po-interlude.md`, `po-prefixes.md`, `po-raw/`, this plan; then the MoarVM pointer).

### Task 2: The interlude's fixes

**Files** (the amendment's rows decide which; this is the bound):
- Modify: `src/6model/reprs/P6opaque.c`, `src/6model/reprs/P6bigint.c`, `src/6model/containers.c`, `src/6model/serialization.c`
- Modify: `src/core/oplist`; regenerated and committed: `src/core/ops.h`, `src/core/ops.c`, `src/core/oplabels.h`, `lib/MAST/Ops.nqp` (`tools/lib/MAST/Ops.rakumod` regenerated, never added)
- Modify: `src/core/interp.c`, `src/spesh/facts.c`, `src/jit/graph.c`, `src/jit/x64/emit.dasc` (and `src/spesh/optimize.c` only under an M10 ruling)
- Modify (the mirror rule, only as the amendment lists): `src/zig/6model/reprs/P6int.zig`, `P6num.zig`, `P6str.zig`, `VMArray.zig`, files in `src/zig/6model/reprs/p6/` and `vmarray/`
- Modify: `src/zig/6model/test/p6opaque_test.zig`, `src/zig/6model/test/serialization_demand_test.zig`, `src/zig/6model/test/serialization_unwind_test.zig`
- Modify: `traces/llm/bench/cfix-open-bugs.md`, `traces/llm/bench/po-interlude.md`

**Interfaces:**
- Produces: the ops `sp_fastbox_bu .s w(obj) uint16 sslot uint16 r(uint64) :pure`, `sp_fastbox_bu_ic .s w(obj) uint16 sslot uint16 r(uint64) int16 :pure`, `sp_p6oget_bu .s w(int64) r(obj) uint16 :pure` (operand forms of `sp_fastbox_u[_ic]` and `sp_p6oget_bi`), appended after the last line of `src/core/oplist`. `sp_fastbox_bu` stores a value up to `2**31 - 1` as a small integer, a larger one as an `mp_int` from the uint64 (`MVM_p6bigint_store_as_mp_int`'s unsigned sibling, added to P6bigint.c if none exists). `sp_p6oget_bu` throws "Cannot unbox negative bigint into native unsigned integer" for a negative value and returns the uint64 otherwise.
- Produces: the C reference commit (Step 6).

- [ ] **Step 1: Per fix, in the amendment's order** (OB79/OB80, X5 and L, X10 in the reader; X12; OB116; X4; X1-X3, X6-X9 and the X11 sites as reproduced; the dump's leak; OB67; OB81): write the unit row; run `zig build unit-test` on the parent; it fails as the amendment says.
- [ ] **Step 2: Fix.** One commit per root cause. For the new ops: edit `oplist`, run `raku tools/update_ops.raku` in `<MoarVM>`, check that `git -C <MoarVM> diff --stat` shows only the expected generated files and that no existing `MVM_OP_*` number changed (`git diff src/core/ops.h | grep '^-#define MVM_OP_'` is empty); then interp.c, facts.c, graph.c and emit.dasc as for the `_bi` forms. Mirror any shared Zig in the same commit.
- [ ] **Step 3: Verify per fix.** The row passes; `zig build unit-test` passes in the selections default and `false`; the fix commit against its parent on `po-r-base` (rebuilt at each): `diff.sh --programs=all` and the KB2/KB3 rows (`traces/llm/bench/ob-repro/KB2-repossession/`, `KB3-p6opaque/`) differ exactly as the amendment's expected-differences list says. After a new op: nqp `make test` passes under `po-r-base` (the regenerated `lib/MAST/Ops.nqp`).
- [ ] **Step 4: M10.** After OB81's commit, run `P6O-M10` on `po-r-base`. No route to a non-mixin replaced body: register M10 closed by OB81. A route: stop and report the fix shapes (spec 1.2) to the author.
- [ ] **Step 5: Record** each fix in `po-interlude.md` (commit, row, comparison, the register's state row).
- [ ] **Step 6: The C reference.** At the last fix: rebuild `po-r-base`, `po-f-base`; KB2/KB3 rows; nqp and Rakudo `make test` through `ob-repro/maketest-driver.sh` re-pointed at `po-r-base`; the spectest (two runs, latest roast); record the commit as the C reference in `po-interlude.md`. Any new failure against `0db6c385c` (built as `po-r-base` at that commit for this comparison) stops the task for a report.
- [ ] **Step 7: Commit** (traces, then the MoarVM pointer).

#### Amendment (Task 1 Step 7, 2026-12-11): the fix rows

Written by Task 1 from its probes (`traces/llm/bench/po-interlude.md`; register OB201-OB216). **Not approved
yet: Task 2 starts only when the author has approved it** (Step 7's stop). Each row's unit test is new, in
the file named, built on the helpers that file has (`ReprDataRow`, `RowClass`, `RowName`, `writeRow`,
`readRowInChild`, `Types`, `newMixinType`, `changeTypeInChild`); "in a child" means the test's `childRun`
form, which compares the child's output. Messages are the exact text the fix adds; a new message is marked
**new** and is the author's to change. "Before/after" is the fix commit against its parent on `po-r-base`:
`diff.sh --programs=all` and the KB2/KB3 rows; the probe column says which `P6O-*` outputs change.

| # | Item | Root cause | Files | Unit row (file; test name; input; expected) | Before/after |
|---|---|---|---|---|---|
| 1 | OB79 (R3) | the reader stores a NULL class key; every walker stops at the first | P6opaque.c (first pass, 1362-1380) | `p6opaque_test.zig`; "the reader refuses a class key that is null"; a `ReprDataRow` of three reference attributes and the classes `{key A, slot 0}`, `{key null, slot 1}`, `{key C, slot 2}`, read in a child; **new** "Serialization error: P6opaque's class 1 of the name map has no class key." | diff.sh and KB2/KB3 unchanged; `P6O-OB79` edited case: load refused with that text |
| 2 | OB80 (R3) | the reader stores a NULL attribute name | P6opaque.c (first pass) | the same file; "the reader refuses an attribute name that is null"; one class `{key A, names: $!a slot 0, a null name slot 1}` (a `RowName` with the string index 0: `writeRow` gets a `null` name); **new** "Serialization error: P6opaque's name 1 of class 0 of the name map is null." | unchanged; `P6O-OB80` edited case refused, no specialiser oops |
| 3 | X5 (R4) | the box-slot check asks only "flattened" | P6opaque.c (after 1505-1519, with the tables) | the same file; "the reader refuses a box slot whose type does not box that kind"; rows of one flattened attribute: `types.bigint` in the uint box slot, an unsigned P6int (a new `Types` field `uint64`) in the int box slot, `types.str` in the num box slot; in a child each; **new** "Serialization error: P6opaque's uint box slot 0 is an attribute of REPR P6bigint, which compose would not make the uint box target." (the REPR name and kind vary); the rule is compose's (863-885: BP_INT int, BP_UINT64 uint, BP_NUM num, BP_STR str; a P6bigint is BP_INT) | unchanged; `P6O-X5` both edited cases refused; `P6O-OB116`/`P6O-X4` edited cases refused at load |
| 4 | X10 + L (spec 3, "the reader's first pass refuses a non-inlined flattened row") | the first pass never asks `inlineable` | P6opaque.c (1306-1318) | the same file; "the reader refuses a flattened type that is not inlineable"; a row of one attribute flattened as a composed P6opaque type (`newOpaqueType` + compose), read with `held_size` 0 (the read-aside case, where the size check is skipped) and with the type's size; **new** "Serialization error: P6opaque's attribute 0 is flattened as a type that is not inlineable (P6opaque)." | unchanged; `P6O-X10`/`P6O-L` edited cases refused with the new text instead of the size text. **Not reproduced as a wrong layout** (listed below too) |
| 5 | OB116 (R13) | `box_u` arm boxes the uint64 as signed | oplist (+ generated), interp.c, facts.c, jit/graph.c, emit.dasc, P6opaque.c 2342-2376, P6bigint.c (unsigned store helper if none) | no unit row (a spesh arm; the KB3/diff programs and the probe are its test): `P6O-OB116` | `P6O-OB116` spesh: 9223372036854775808 and 18446744073709551615; diff.sh census lists `sp_fastbox_bu[_ic]` where a uint box of a P6bigint type is hot (none of `--programs=all` has one: no difference expected); OB116's crafted route is also closed by row 3, so the probe is run on the parent of row 3 or with row 3 reverted locally (not committed) |
| 6 | X4 (R13) | `unbox_u` arm reads signed via `sp_p6oget_bi`; a known negative folds to its magnitude | as row 5; P6opaque.c 2510-2565 | none (spesh arm): `P6O-X4` | `P6O-X4` spesh: 2**63 and 2**64-1 read right; negative big: get_uint's message. **The small negative case depends on the X12 ruling (below)** |
| 7 | X1 | `mk_storage_spec` adds `CAN_BOX_INT` twice | P6opaque.c 719-726 | the same file; "the storage spec says once that a type with an int and a uint box target boxes an int"; compose `{int64 box target, uint64 box target}` and `{…, num64 box target}`; `can_box` == 1 and == 3 | unchanged; `P6O-X1`: `1, 0, 0` and `1, 2, 0` |
| 8 | X2 | `attribute_as_atomic` returns a flattened slot for an object kind | P6opaque.c 539-541 | the same file; "an atomic object operation on a flattened attribute is refused"; compose `{int8, int8}`, `attribute_as_atomic(MVM_reg_obj)` on slot 0 in a child; "Can only perform atomic operations on object or atomicint attributes" (the existing text) | unchanged; `P6O-X2` narrow/str: refused; cas: refused |
| 9 | X6 | `bind_attribute` copies from a type object's body | P6opaque.c 413-417 | the same file; "binding a type object into a flattened attribute is refused"; compose `{int64}`, `bind_attribute` of `types.int64` (the type object) in a child; **new** "P6opaque: cannot store a type object (of type int) into the flattened attribute '$!x' of type …" (the format of the mismatch text at 419) | unchanged; `P6O-X6` int/num/str refused, concrete unchanged |
| 10 | X7 | `box_n`/`unbox_n`/`decont_n` arms ignore the P6num width | P6opaque.c 2377-2408, 2566-2593 | none (spesh arm): `P6O-X7` | `P6O-X7` spesh: 1.5 and 2.5; census: no `sp_bind_n`/`sp_p6oget_n` for the num32 type; diff.sh unchanged (no num32 box target in `--programs=all`) |
| 11 | X8 | the atomic-int check passes a P6bigint | P6opaque.c 532-534 (add `REPR(attr_st)->ID == MVM_REPR_ID_P6int`) | the same file; "an atomic integer operation on a big-integer attribute is refused"; compose `{bigint box target}`, `attribute_as_atomic(MVM_reg_int64)` slot 0 in a child; "Can only do an atomic integer operation on an atomicint attribute" (existing) | unchanged; `P6O-X8` big: refused, int unchanged |
| 12 | X11 at `get_bigint_offset` (R7) | unchecked REPR data | P6opaque.c 2826-2834 (return 0 without REPR data) | the same file; "the big-integer offset of an uncomposed type is 0"; `MVM_p6opaque_get_bigint_offset` of `newOpaqueType(...)`.st == 0 | unchanged; `P6O-X11-get_bigint_offset` uncomposed spesh: no crash (the composed case still crashes: X13, below) |
| 13 | dump leak | three C strings not freed | P6opaque.c 2896-2907 (`DEBUG_HELPERS`) | none in Zig (not compiled); checked by a scratch `Configure.pl --debug` build that compiles, as Task 6 does | none (not compiled in any prefix) |
| 14 | OB67 (R6) | `value_desc_cont` reads `(char *)cont + offset` | containers.c 208-216, 332-347 (the spesh hook declines a type whose objects can have a replaced body: a mixin type, `is_mixin_type`), 364-376 | `p6opaque_test.zig`; "a container whose body was replaced reads its value from the new body"; `newMixinType` with a value_desc_cont spec (configured as the probe does, through `MVM_6model_get_container_config`), an object reblessed with `changeTypeInChild`, a value bound after; `fetch` returns the bound value | unchanged; `P6O-OB67`: decont/atomicload/loop read "new", no crash after the collections |
| 15 | OB81 (R6) | the exchange installs a row of another size over a stub that has objects | serialization.c `exchange_with_read_aside_stable` | `serialization_demand_test.zig`; "a repossession of another size over a sized stub with objects is refused"; a hand-made context with an STable stubbed with a size and `type_has_been_used`, no REPR data, and a read-aside STable of another size; **new** "Serialization error: the repossessed type %s already has objects of %u bytes and the row needs %u." | unchanged (`P6O-OB81`'s route is refused earlier, at the stub) |

**Order** (Step 1): rows 1-4 (the reader), then 5-6, 7-12, 13, 14, 15. X12 is not in it (below).

**Not fixed by this amendment: the author's ruling** (each with its evidence):

- **X12 (OB212): relied on.** R13 says `get_uint` throws for a negative small integer. Roast
  `S02-types/signed-unsigned-native.t` 60-70 assigns -1 to `uint8` ... `uint` and expects 255 ... 18446744073709551615;
  under gdb on `po-r-dbug` the path is P6bigint `get_uint` with the small value -1, from P6opaque `get_uint`
  (676) and `MVM_repr_get_uint` (reprconv.c 770) (`P6O-X12/out/gdb-rakudo-reliance.txt`). The fix as ruled
  would fail that test. Shapes: keep the wrap and make the big case wrap too (consistent with roast); or throw
  for both and change Rakudo's assignment to a uint (outside this campaign).
- **X4 (OB204), the negative case**: R13's `sp_p6oget_bu` "throws for a negative value"; the interpreter (X12)
  wraps a small negative. Row 6 makes the specialiser equal to whatever X12's ruling makes `get_uint`.
- **X3 (OB203): two shapes.** The delegate functions could auto-vivify the slot as `get_attribute` does (the
  `@!list` case would then work), or throw (a new message, as `die_no_pos_del`). Reproduced: segfaults on all
  five unbound cases (`P6O-X3/`).
- **M10 (OB214): reproduces before OB81.** Through `rebless` to a mixin type (`P6O-M10/`: hot `bool_I` reads 1
  with spesh, 0 without). R9 expected OB81 to close it; it does not. Shapes (spec 1.2): a `real_data` hop in
  `sp_bool_I`/`sp_add_I`/`sp_sub_I`/`sp_mul_I` (interp.c, the JIT's forms), or `optimize.c` declining the
  lowering for a mixin-capable type. The plan's Step 4 condition ("a route: stop and report") is met.
- **X13 (OB216): new, outside the spec's files.** `optimize_bigint_bool_op` (and `optimize_bigint_binary_op`) lower
  without a concreteness fact; a hot `bool_I` of a type object crashes with the JIT and without
  (`P6O-X11-get_bigint_offset/`, case composed). The one shape seen: decline unless the operands are known
  concrete. It touches `optimize.c`, which the plan allows only under an M10 ruling.
- **X6 (OB206), the message**: row 9's text is new.
- **Not reproduced**: X9 (OB209; neither throw reachable, `P6O-X9/out/source-check.txt`); X10 and L (OB210,
  OB213; refused by the size check, the read-aside half has no route; row 4 is the spec's fix and may be
  dropped); the X11 sites copy_to, box functions, delegates, get_boxed_ref, change_type, deserialize,
  offset_to_attr_idx (their `P6O-X11-*` probes; R7: no check where no probe reaches); OB81 on its route
  (`P6O-OB81/`, refused at the stub; row 15 is the spec's refusal in the exchange, tested by a unit row only).

**The author's rulings on the amendment (2026-12-11; spec R14-R19). The amendment is approved with them:**
- **X12 (OB212): not a bug** (R14). P6bigint `get_uint` stays as it is: a negative small integer wraps, a
  negative big one throws. No fix row. X4's `sp_p6oget_bu` copies exactly that; the `unbox_u`/`decont_u`
  arm declines the rewrite on a known negative *big* value (the op then throws as the interpreter does) and
  folds a known small negative to its wrapped value. Register OB212 closed as "not a bug (author)".
- **X3 (OB203): auto-vivify** (R15). The delegate functions vivify an unbound delegate slot as
  `get_attribute` does (332-358), then delegate. A new fix row in the amendment's order after X2; unit rows
  for the five reproduced cases, each now working as the vivified container does.
- **M10 (OB214): a `real_data` hop in the ops** (R16). `sp_add_I`, `sp_sub_I`, `sp_mul_I`, `sp_bool_I` follow
  `MVM_p6opaque_real_data` in `src/core/interp.c` and in the x64 JIT (`src/jit/x64/emit.dasc`,
  `src/jit/graph.c`). A new fix row after OB67; its unit or probe row is `P6O-M10`'s hot `bool_I` reading the
  same with and without the specialiser. Task 2 Step 4's stop is satisfied by this ruling.
- **X13 (OB216): in the interlude** (R17). `optimize_bigint_bool_op` and `optimize_bigint_binary_op` in
  `src/spesh/optimize.c` decline unless each operand has a known-concrete fact. `src/spesh/optimize.c` is
  added to Task 2's files. A new fix row after M10.
- **X6 (OB206): the proposed message is accepted** (R18).
- **Row 4 (X10 + L): kept** (R19), with its new message.

**The author's rulings after Task 2's fixes (2026-12-12; spec R20-R23):**
- **X3's type-object case (OB203 remainder): register only** (R20). A delegate bound to a type object stays
  open in the register; no fix in this campaign; the Zig copies the C there (the case is recorded, not
  reproduced on purpose by any test).
- **X3's nqp `@!list` case: the refusal is accepted** (R21). Auto-vivification applies only where the REPR
  has an auto-viv value; otherwise "Null does not support positional access".
- **OB217 (specialiser drops a write before a `try`): register only** (R22).
- **OB81's mechanism** (R23, after the review found the `type_has_been_used` test never set for P6opaque):
  `stub_object` in `src/6model/serialization.c` marks the type used (`MVM_6model_note_type_used`) when it
  allocates stub objects; the unit row no longer sets the flag by hand; the list in `6model.h` 362-386
  gains the new setter.

**The author's ruling after Step 6 stopped (2026-12-12; spec R24):** `S02-names/name.t` crashed on the head
only: the interpreter's `isrwcont` calls the container spec's `can_store` on a type object (the JIT's form
goes through `MVM_6model_container_iscont_rw`, which checks `IS_CONCRETE`), and `value_desc_cont_can_store`
reads past the type object, which OB67's `real_data` hop turned into a crash. Fix (R24): `isrwcont` in
`src/core/interp.c` calls `MVM_6model_container_iscont_rw`, and `src/6model/containers.c`'s value/descriptor
container functions refuse a non-concrete container (`can_store` gives 0); the `MVM_SPESH_GUARD_OP_DEREF_RW`
caller in `src/spesh/arg_guard.c` is checked and given the same test if it can see a type object. Registered
as new OB entries; then Step 6 runs again.

### Task 3: The C baseline

**Files:**
- Create: `tools/bench/repr/p6opaque-attrs.nqp`, `p6opaque-autoviv.nqp`, `p6opaque-box.nqp`, `p6opaque-mixin.raku`, `p6opaque-serial.nqp`, `p6opaque-errors.nqp`
- Modify: `tools/bench/repr/diff.sh`, `tools/bench/repr/README.md`, `tools/bench/repr/spesh-census.py`
- Create: `src/zig/6model/test/p6opaque_vtable_c.tsv`, `src/zig/6model/test/p6opaque_vtable_intended.tsv`
- Modify: `src/zig/test/layout_probe.c`
- Create: `traces/llm/bench/po-base.md`, `po-raw/base/`

**Interfaces:**
- Produces: `diff.sh --programs=p6opaque [--settings="<list>"]`; `--settings` values `spesh`, `nospesh`, `spesh-async`, `nojit` (spec section 2), default `spesh nospesh`; the existing exit codes. With the default settings and `--programs=vmarray|p6|all`, the output files are byte-identical to today's (checked in Step 4).
- Produces: `spesh-census.py SPESH_LOG PROGRAM_FILE [--ops=p6opaque]`; without `--ops`, byte-identical output to today's.
- Produces: layout probes `p6opaque_body_size`, and one `p6opaque_<struct>_<field>_offset` per field of `MVMP6opaqueBody`, `MVMP6opaqueREPRData`, `MVMP6opaqueNameMap`, plus each struct's size, in the naming of the existing probes.

- [ ] **Step 1: The programs,** as spec section 2 lists them. Every output line is `<case name>: <result>`; a caught exception prints `<case name>: DIED <message>`; each program exits 0 with nothing on stderr; nothing printed varies from run to run (the atomics case prints only the final total). Each specialised case runs in a loop of at least 100,000 iterations whose result is a checksum. Review Focus 2 and 3 values. `p6opaque-errors.nqp` reaches every `MVM_exception_throw_adhoc` site of `P6opaque.c` that a program can reach; the record lists the unreachable ones and why.
- [ ] **Step 2: `diff.sh`:** the `p6opaque` set (its program list, `serial_programs="p6opaque-serial"`, the census list = every p6opaque program but the serial one, the same-setting list = the same), the `command_of`, `serial_source_of`, `census_source_of` arms, and `--settings`. `--programs=all` is unchanged. `README.md` describes both. `sh -n` clean.
- [ ] **Step 3: `spesh-census.py --ops=p6opaque`** adds `const_i64`, `const_n64`, `const_s` to the kept instructions.
- [ ] **Step 4: Unchanged for the old sets.** On `po-r-base` against itself, `diff.sh --programs=all` before and after Steps 2-3 (the scripts at the parent commit, from `git show`, against the new ones): every output file identical.
- [ ] **Step 5: Repeatability on the C reference.** `diff.sh --programs=p6opaque --settings="spesh nospesh spesh-async nojit" --base=po-r-base --head=po-r-base` exits 0, run twice.
- [ ] **Step 6: The vtable dump** with `dumpOps` from `po-r-base` (P6opaque is C), as `p6int_vtable_c.tsv` was recorded; `p6opaque_vtable_intended.tsv` holds the one row `spesh null` for Task 4, in the same format.
- [ ] **Step 7: The layout probes** in `layout_probe.c`; `zig build unit-test` passes (the probes compile; their test comes in Task 4).
- [ ] **Step 8: Record** in `po-base.md` (the nqp and Rakudo used, every repeat, the coverage list of hook arms and error sites each program reaches). **Step 9: Commit.**

**The author's rulings after Task 3 (2026-12-13; spec R25-R26) and the review's follow-ups:**
- **OB220 (`MVM_repr_casattr_o` returns a C NULL witness for an unbound slot; VMNull never matches it):
  register only** (R25).
- **OB221 (the attribute atomics reach `attribute_as_atomic` on a type object, which reads past its end):
  fixed now** (R26): probe on `po-r-asan`, then a concreteness check where get/bind attribute already have
  one (the ops and/or the reprconv atomic entry points, and the NativeRef attribute atomics); a new C
  reference after a Step 6 rerun; the baseline's Steps 4-5 re-run at it.
- **Review follow-ups to Task 3:** `spesh-census.py --ops=p6opaque` also keeps an instruction whose comments
  include `unsupported in P6Opaque ` or are exactly `unboxed literal string` (the default arm and the string
  fold); the censuses are re-recorded. The unsigned P6bigint arms (`box_u`'s `sp_fastbox_bu[_ic]`,
  `unbox_u`/`decont_u`'s decline, fold and `sp_p6oget_bu`) are unreachable by any program (compose never
  makes the slot, X5 refuses it from a file): Task 5 gives them unit rows on the arm's decision (decline /
  fold(value) with the C's `%ld` comment text / emit) and Review Focus 5 holds for them by review and unit
  test only. Task 4 asserts pointer identity for the four `MVM_REPR_DEFAULT_*_NO_MULTIDIM` slots, and its
  layout test uses `offsetof(MVMP6opaque, body.replaced)` as the JIT does.

**After OB221 (2026-12-13; spec R27-R28):** OB221's two texts are accepted (R27). OB222 (the int atomics of a
positional or multidim reference hand a type object's absent body to `pos_as_atomic`) is fixed now in C and
in VMArray's Zig alike (R28): `MVM_nativeref_as_atomic_positional_i` / `_multidim_i` refuse a type object
with the concrete-object text `decont_i` of the same reference gives; then the Step 6 rerun.

**After OB222 (2026-12-13; spec R29-R30):** OB222's multidim text "atposnd_i requires a concrete object (got
a %s type object instead)" is accepted (R29). OB223 (the multi-index positional functions of `reprconv.c`
never check concreteness) is fixed now in OB23's shape (R30): `CHECK_CONCRETE` in `at_pos_multidim`,
`at_pos_2d`, `at_pos_3d` and the three bind forms; then the Step 6 rerun.

**After Task 3's follow-ups (2026-12-14; spec R31-R32):** OB224 (P6bigint keeps -2**31 small or big by origin,
so `unbox_u` wraps or refuses it) is a bug, register only (R31). OB81 is evidenced by its unit row in every
selection; the gate gets no KB row for it (R32). The C reference is `f95602a80` (Step 6's third run, clean);
the baseline to compare against is `po-base.md` section 10.

### Task 4: P6opaque in Zig, everything but the hook

**Files:**
- Create: `src/zig/6model/reprs/P6opaque.zig`; `src/zig/6model/reprs/p6opaque/layout.zig`, `compose.zig`, `serial.zig`, `body.zig`, `attrs.zig`, `box.zig`, `delegate.zig`
- Modify: `src/zig/moar.zig` (`allocZeroed`), `src/zig/root.zig` (the import), `src/zig/6model/repr_test.zig` (header 3-5), `src/zig/6model/test/p6opaque_test.zig`
- Working tree only: `build/sources.list` (the held-back line)
- Create: `traces/llm/bench/po-port.md`, `traces/llm/bench/po-raw/unit.sh`

**Interfaces:**
- Consumes: `repr.Ops`, `p6/shared.zig` (`exportSymbols`, 551), `moar.mvm_allocator`, `moar.freeAtSafepoint`, `moar.worklistAdd`, `moar.assignRef`; the C reference's records.
- Produces: `pub fn allocZeroed(byte_count: usize) [*]u8` in `src/zig/moar.zig` (over `c.MVM_calloc(1, byte_count)`; a doc comment says it is for REPR data the C allocates with `MVM_calloc`).
- Produces: exports `MVMP6opaque_initialize` and the six functions of `P6opaque.h` 137-144, checked at comptime against translate-c's externs, as `VMArray.zig` checks its own. The `spesh` slot NULL. `test_table` for the twin tests.
- Produces: `po-raw/unit.sh <output dir> [<extra options>]`: `zig build unit-test --summary all` per selection `false`, `VMArray,P6int,P6num,P6str`, `VMArray,P6int,P6num,P6str,P6opaque`, `P6opaque`, from `kb-final-fixes-raw/unit.sh` (one log per selection, `unit.tsv`).

- [ ] **Step 1: Failing tests** in `p6opaque_test.zig`: header rewritten (P6opaque is C or Zig by selection); the twin tests (spec 3.8) for compose (one type per attribute kind, with single and multiple inheritance, box targets of each primitive, positional and associative delegates, and each of compose's refusals in a child), the REPR-data reader (each type of the compose cases serialized and read back, and the crafted rows of Review Focus 1 in a child), the attribute, box and delegate functions on those types, `copy_to`, `change_type`; REPR data compared field by field, NULL where the C has it; the vtable test (`p6opaque_vtable_c.tsv` with `p6opaque_vtable_intended.tsv` applied, then exact); the layout-probe test (each probe against translate-c's `@offsetOf`/`@sizeOf`, as `p6int_test.zig` 210-229). Run `po-raw/unit.sh`: fails to compile.
- [ ] **Step 2: Implement** spec 3.2-3.7. The NULL table (per field, per path: compose, the reader, the exchange) is written from the C into `P6opaque.zig`'s header comment first, then followed.
- [ ] **Step 3: The held-back line.** Add it to `build/sources.list` in the working tree (not committed); add the import to `src/zig/root.zig` (committed). Build `po-c-base` and `po-o-base`. `LD_LIBRARY_PATH=<po-o-base>/lib <runner nqp-m> -e 'say(42)'` prints 42 before anything else is run; on a crash, a `-Doptimize=debug` build gives the trace.
- [ ] **Step 4: Verify.** `po-raw/unit.sh` passes in its four selections, and with `-Doptimize=safe -Dstrip=false` (no panic; a panic is fixed or reported). The twin tests pass in the control selection. Exports of `po-o-base` equal `po-c-base`'s. nqp `make test` under `po-o-base` passes. `diff.sh --settings=nospesh --base=po-c-base --head=po-o-base` exits 0 for `--programs=all` and `--programs=p6opaque`. `zig fmt --check` clean.
- [ ] **Step 5: Record** in `po-port.md` ("`<commit>` + the held-back line", the results, lines of Zig and of tests, anything `repr.zig` needed, anything built differently from the spec). **Step 6: Commit** by path (`git diff --stat` afterwards shows only the held-back line).

### Task 5: The hook

**Files:**
- Create: `src/zig/6model/reprs/p6opaque/spesh.zig`
- Modify: `src/zig/6model/reprs/P6opaque.zig` (the `spesh` slot), `src/zig/6model/test/p6opaque_vtable_intended.tsv` (emptied), `src/zig/6model/test/p6opaque_test.zig`
- Create: `traces/llm/bench/po-spesh.md`

**Interfaces:**
- Consumes: the Zig name lookup (`attrs.zig`), `moar.OpInfoHead`, the pattern of `vmarray/spesh.zig`; the fixed C hook (with R13's arms).

- [ ] **Step 1: Failing tests:** the vtable test with the intended list empty fails (`spesh` is NULL).
- [ ] **Step 2: Implement** from the fixed C, arm by arm, each comment string byte for byte (spec section 2).
- [ ] **Step 3: Verify.** Rebuild `po-c-base`, `po-o-base`. `diff.sh --programs=all` and `--programs=p6opaque` with `--settings="spesh nospesh spesh-async nojit"` exit 0 (the census equal, line for line). `po-raw/unit.sh` passes. Review Focus 2 and 5 cases reached (the census lists each arm).
- [ ] **Step 4: Record** in `po-spesh.md`. **Step 5: Commit.**

### Task 6: The dump, `-Ddebug-helpers` and the Perl pass-through

**Files:**
- Create: `src/zig/6model/reprs/p6opaque/dump.zig`
- Modify: `build/zig/options.zig` (the option, help text, test), `build/zig/zigimpl.zig` (the `zig_options` field, 67-76), `build.zig` (the repr-test root's options, 127-133 and 165), `src/zig/root.zig` (`if (zig_options.debug_helpers) _ = @import("6model/reprs/p6opaque/dump.zig");`), `src/zig/6model/test/p6opaque_test.zig` (the dump test, compiled only with the option), `Configure.pl` (`-Ddebug-helpers=true` in `zig_build_flags` with `--debug`, 869-874)
- Modify: `traces/llm/bench/po-spesh.md`

**Interfaces:**
- Produces: `-Ddebug-helpers=<bool>`, default false; `MVM_dump_p6opaque(tc, obj)` exported only with it.

- [ ] **Step 1: Failing test:** the dump on a mixed-in object with one attribute of every kind and a nested object (and a cycle), captured from stderr in a child; expected: the text the C's `dump_p6opaque` (2850-2969) prints for that object, written into the test from the C's format strings and confirmed once by `call MVM_dump_p6opaque(tc, obj)` under gdb on a scratch Perl `Configure.pl --debug` build (C P6opaque, `DEBUG_HELPERS` defined; recorded in `po-spesh.md`, the scratch prefix removed), byte for byte.
- [ ] **Step 2: Implement.** The dump's leak is not ported (the C was fixed in Task 2).
- [ ] **Step 3: Verify.** Build `po-o-dbgh`; `zig build unit-test -Ddebug-helpers=true -Dzig-reprs=VMArray,P6int,P6num,P6str,P6opaque` passes; `nm -D --defined-only` of `po-o-dbgh` is `po-o-base`'s plus `MVM_dump_p6opaque`. A Perl `perl Configure.pl --debug --zig=/usr/bin/zig --prefix=<scratch>` build of the tree exports `MVM_dump_p6opaque`; the scratch prefix is removed afterwards.
- [ ] **Step 4: Record. Step 5: Commit.**

### Task 7: The gate

**Files:**
- Create: `traces/llm/bench/po-evidence.md`, `po-raw/evidence/`, the drivers `po-raw/oracle-driver.sh`, `po-raw/spectest-driver.sh`, `po-raw/maketest-driver.sh` (from the P6 and ob-repro ones)
- Modify: `build/sources.list` (Step 6 only)

**Interfaces:**
- Consumes: every prefix of the control and head rows, rebuilt at one tree (the tip + the held-back line), recorded in `po-prefixes.md`.

- [ ] **Step 1: Rebuild** `po-c-base`, `po-c-orcl`, `po-c-asan`, `po-o-base`, `po-o-orcl`, `po-o-safe`, `po-o-dbgh`, `po-f-base` at the tree.
- [ ] **Step 2: Run each row of spec 4.1** with its tool and write its result and pass condition into `po-evidence.md` as it completes: differential and census; exports; `po-raw/unit.sh` (and on `-Doptimize=safe`); the dump test; `oracle.sh` (group a, 8 cells, as `p6-oracle-driver.sh`); nqp and Rakudo `make test`; the spectest (six runs); `cleanup.sh --runs=20` and `--stress --runs=20` on `po-c-base` and `po-o-base`; the Perl `--zig` build and its nqp `make test`; ASan on `po-c-asan` over the p6opaque programs and nqp `make test`; valgrind in podman on `po-o-safe` over the p6opaque programs; the cost row (instructions per kind under `perf stat`, spesh off and on; then wall and RSS over eight layouts a side by `p6-bench-layouts-raw/build-all.sh`'s method).
- [ ] **Step 3: On a failing row:** a hunt (spec 4.2): each hypothesis written in `po-evidence.md` before its build or probe, with the result. Three refuted: stop, report as 4.2 says, and hand the per-slot table question to the author (4.3). A placed cause is fixed (in the C and the Zig alike if it is a C bug, under the standing rule) and the affected rows re-run.
- [ ] **Step 4: The gate passes** when every row with a condition passes; the cost row is recorded.
- [ ] **Step 5: Record** the outcome table in `po-evidence.md`.
- [ ] **Step 6: Commit the held-back line** (`build/sources.list`) as its own commit, then `git -C <MoarVM> diff --stat` is empty; a default build of that commit equals `po-o-base`'s exports. Commit the records.

### Task 8: Docs and the whole-branch review (controller)

**Files:**
- Modify: `docs/zig-build.md` (P6opaque in the REPR list and the selection examples; `-Ddebug-helpers`; the line at 1207; "Adding the next REPR", 1318, with what this campaign found), `tools/bench/repr/README.md`
- Modify: the spec (an `Errata` section), this plan (`Outcome`)
- Create: `traces/llm/bench/po-final-review.md`, `traces/llm/bench/po-ledger.md`

- [x] **Step 1: Docs** as listed.
- [x] **Step 2: Whole-branch review** (Opus) of `zig-hash-engine..zig-p6opaque` and the traces range against the spec: the constraints above, the standing rule, the NULL table against the C, every record's arithmetic.
- [x] **Step 3: The comprehension check** (Opus, a fresh agent given only `src/zig/6model/reprs/P6opaque.zig` and `src/zig/6model/reprs/p6opaque/`): for each comptime construct, what it produces; a wrong or missing answer is a documentation finding.
- [x] **Step 4: Fix wave** for every Critical and Important finding and the documentation findings; a scoped re-review. The task ends when every finding is fixed or ruled on by the author.
- [x] **Step 5: Preserve** the ledger and the review as `po-ledger.md` and `po-final-review.md`; report to the user with the Outcome table and the cost record. No merge, no push.

## Outcome

Written at Task 8 Step 1 (2026-12-16), brought up to date with Task 8's code fix wave (`52b1f16cd` ...
`bce81db8a`, `po-evidence.md` section 6) and closed at Task 8 Step 5 (2026-12-17). P6opaque is in Zig, the hook and the dump included, and is the
default selection since `555370bb3`; the gate passed on its second pass. Where the built port differs from
the spec: the spec's Errata. MoarVM commits on `zig-p6opaque` (base `0db6c385c`), not counting the commits
that only move the traces pointer (Task 1's one commit is such a pointer); the records are under
`traces/llm/bench/`.

| Task | MoarVM commits | Result |
|---|---|---|
| 1 Records | none: `073598196` moves the traces pointer only (traces `c68dda3`) | prefixes `po-r-base`/`-asan`/`-dbug`, `po-f-base` at `0db6c385c` (`po-r-base`: 3,047 exports); one probe per candidate under `ob-repro/P6O-*`; OB201-OB216 registered; the amendment approved with R14-R19 (`po-interlude.md` sections 1-2) |
| 2 Interlude fixes | `b6250b905` ... `f9781d4a8` (18 fixes, one per root cause; new ops 974-976); fix wave `586313d49` (R23), `07e21f294`, `5b1767821`, `6b556bd1d`; R24 `f5e3e1b30`, `4af5a87b0` | each row failed on its parent and passed on its fix; each before/after comparison as the amendment listed; Step 6 stopped once (`S02-names/name.t`, OB218/OB219, R24), then clean: C reference `4af5a87b0` (`po-interlude.md` sections 3-5) |
| 3 C baseline | `31584addd`, `1e1430b5f`; R26-R30 `27e61ceb1`, `c4238bbb2`, `f95602a80`; review follow-ups `0e1f7633c`, `f8c28e96f`, `ac176277d` | six programs, `--settings`, `--ops=p6opaque`, the vtable dump, 31 layout probes; the old sets byte-identical; the P6opaque set repeatable on four settings; C reference `f95602a80` (third run) (`po-base.md`, section 10) |
| 4 The port but the hook | `ee56a12f8`, `3845fb5d0`, `f31c3b2bc`, `5ee2908fd`, `b28bfe3db`; fix wave `3e08f1f5d`, `abbf7a87e`, `0e7b92710` | twin tests pass in the control selection; repr-test 221/221 in four selections and on `-Doptimize=safe`; the head boots; exports equal (3,049); nqp `make test` passes; `diff.sh --settings=nospesh` exit 0 for all and p6opaque; R33 (`po-port.md`) |
| 5 The hook | `4b7e3a4d9`, `4707038b4`, `8d4f9bac0`, `ba87694e2`, `dbc6059c5`; P6 family siblings `fe93b36b6` (tests), `73015a25d` (the Zig hooks); OB225 in C `f398ebefa`, `01f6c438a`, `143455958`, `0bbe7c736`, with its tests `b0d6c6d90` and the Zig hooks' comments `4c15b2a89`; the marker `2e665f7dd`, `8f3ef42b1`; OB233 (a) `d652a39bc`, `d82d6761b` | the census (of the spesh runs; census files exist for spesh only) equal line for line, both sets, and the four settings print the same lines; every arm count equal to the C reference's; OB225 fixed at every site; `MVM_zig_repr_ops` (3,050 exports) (`po-spesh.md`); C reference `d82d6761b` (fourth run, `po-interlude.md` section 4) |
| 6 The dump | `781b57a8d` (red as a commit), `11c4e1901`, `fcf2d15e0`, `c1324b6d9`, `6c3b391cb`; fix wave `6a13e4869`, `1adadb866`, `d9ba7d382`, `a04c326bb` (OB228-OB231 in C), `607172f42`, `be0cf7b22` (OB232), `4c3ab3384`, `edc931716`, `7eecc5948` | the Zig dump prints the C's 1952 bytes under gdb; `-Ddebug-helpers=true` adds `MVM_dump_p6opaque` and nothing else; a Perl `--debug --zig` build links and exports it (`po-dump.md`) |
| 7 The gate | OB234 `9d6ce945b` (`c4e847233`, `87cc76f7e` and `a09dc3288`, reverted: `a09dc3288` by `c853263d2`, `87cc76f7e` by `a9b1c57f2`, `c4e847233` by `52d07eb51`; `8b47532f1`), OB235 `d362b00b2`, OB237 `ec1848876`, OB238 `19ac7e214`, `01d8fc6c9`, `59a1c0a37`, `b981f199a`, `f5457bcd1`, `2683329be`, `5ba35fe37`, `817a08d33`; the line `555370bb3` | first pass stopped at the ASan row (OB234, OB235); after the fixes the fifth C reference run, clean: **C reference `817a08d33`**; second pass: every row passes (`po-evidence.md` 5.13); the held-back line committed alone; a default build exports the head's 3,050 names with P6opaque Zig |
| 8 Docs and review | `325212caf` (docs/zig-build.md, tools/bench/repr/README.md); code fix wave `52b1f16cd` (`MIN_VERSION` 24), `7bf7c1154` (its Zig mirror), `b169c3420` (C comments), `a3d188b9d` (`repr.Ops`'s doc comment), `5bb5ebb22` (`elems` through another REPR's table; the author's ruling 2026-12-16, "Keep, fix C too": OB240), `bce81db8a` (the comprehension check's findings, names, citations); OB240 `d66b807a7` (MVMContinuation's `elems` = `MVM_REPR_DEFAULT_ELEMS`), `a24d8401c` (the Zig comments, three unit rows); OB241 `ea0aff227` (a repossession that needs `change_type` from a REPR without one is refused, before the clear), OB242 `335804518` (`change_type` before the clear), OB243 `e35468d15` (a type object in the slot, or a type object's row, refused), their unit rows `d248b4d82`; after the scoped re-review `013ea0d97` (docs/zig-build.md brought up to the fix waves, I-1) and `849f6949b` (the demand path's comment names the main loop's refusals, M-1; comment only); this Outcome, the spec's Errata and the records' fixes in traces | Steps 1-3 done (no Critical finding); Step 4: the code fix wave (`po-evidence.md` section 6: exports 3,050 on all three bases, nqp `make test`, unit tests 411/423 and 415/427, `diff.sh` exit 0 all and p6opaque, census equal, `zig fmt`, gcc `-Werror` on the changed C, Rakudo boots; the u32 JIT probe: not real) and the records' fixes; the I2 ruling: `MIN_VERSION` 24, a version-23 file is refused; OB240 fixed in the C and checked at `a24d8401c` (`po-evidence.md` 6.5: the seven cases throw where they faulted, 48 of 48; exports 3,050; nqp `make test`; unit tests 414/426; `diff.sh` exit 0, census equal), OB241, found by OB240's survey, reproduced and fixed in the C (`po-evidence.md` 6.6), and OB242 and OB243, found beside it, fixed in the C (6.7; OB242's remainder registered open by the author's ruling); the wave changed library C (`52b1f16cd`, `b169c3420`, `d66b807a7`), so the C reference ran a sixth time at `a24d8401c`, clean (`d66b807a7`), and after OB241-OB243 a seventh at `d248b4d82`, clean: **C reference `e35468d15`** (`po-interlude.md` section 4); the gate's rows at the final tree, `d248b4d82` (`po-evidence.md` section 7): oracle 8/8, nqp and Rakudo `make test`, four spectest runs identical, `cleanup.sh` 240/240, the Perl `--zig` build, ASan on both sides without a report, all pass; the scoped re-review of `bf860f1c5..ecd9a58e0`: no Critical, I-1 (the doc) and M-1 to M-5 fixed or recorded (M-2, `install_object_repos` re-homes the object of an empty slot before the row's refusals, recorded in OB242's open remainder, not ruled), the head's unit tests on safe and with the dump run again at the final tree, 417/429 and 421/433 (`po-evidence.md` 7.8); Step 5: the ledger `po-ledger.md`, the three reviews and their disposition `po-final-review.md`. **Task 8 DONE** 2026-12-17: every finding fixed, ruled by the author or recorded |

**The gate's second pass** (`po-evidence.md` section 5, at the library of `817a08d33` + the held-back line,
control `-Dzig-reprs=VMArray,P6int,P6num,P6str` against head `...,P6opaque`, roast `9d4a9873ce59`): exports
equal (3,050; 3,051 with the dump; 3,052 with `-Dgc-debug`); `diff.sh` all and p6opaque on four settings exit
0, census equal; unit tests 411/423 in four selections and on safe, 415/427 with the dump; oracle 8/8; nqp
and Rakudo `make test` with the control's verdicts; six spectest runs with byte-identical failing-file lists
(wall head/base 1.010, RSS 1.005, not a timing comparison); `cleanup.sh` 240/240, no OB61; the Perl `--zig`
build; ASan on the control without a report; valgrind on the safe head without an invalid access (one hunt,
H1 confirmed: the autoviv thread-TLS count varies 7 to 9 on both sides).

**The cost record** (`po-evidence.md` 5.12; recorded, no bar):

- *Instructions* (`perf stat` user instructions of the whole process, median of three, head over control):
  startups equal within 0.1 %; object attributes equal to the instruction; native reads 0.5 to 2 % fewer
  (str 1.5 to 1.9 %); int binds of 8 and 16 bits 0.4 to 1.1 % more; auto-vivification of a type object 0.9 %
  (nospesh) and 1.9 % (spesh) more, of an object 1.9 % and 3.8 % more; allocation on both nursery sizes 0.2 to
  0.3 % more; `does` and `but` 0.05 to 0.16 % more. Range 0.981 (spesh `attr_s_read`) to 1.038 (spesh
  `autoviv_obj`).
- *Wall and RSS over eight layouts a side* (five rounds a setting, bootstrap intervals): no kind's seconds or
  wall interval excludes 1 in either setting; the head's means lie between 0.966 (nospesh `attr_s_bind`) and
  1.032 (spesh `attr_o_bind`), intervals 2 to 10 points wide. The largest resident set is the same within
  0.4 % for every kind but nospesh `attr_o_bind` (0.985, the head smaller); six RSS intervals lie below 1,
  none above. The unpadded pair alone can mislead: at spesh `attr_o_bind` seconds it reads 1.162, 16 % from
  parity and 12.7 % from that row's layouts mean (1.032), the largest distance of any row.

**Open after the campaign** (register only or not ruled): OB61, OB203's type-object case (R20), OB209 (no
route), OB211's other sites without a check (R7: a check only where a probe reaches), OB217, OB220, OB224,
OB225's case of a type given its container spec after a routine was specialised (the hooks' decline leaves
no guard; by the code, not probed), OB226, OB227, OB233 (b), OB236, OB238's M2 (`gc_free` and `gc_cleanup`
of P6bigint read a dead body with no NULL test; registered in OB238's row, not ruled), the serialization writer of OB235's fix
(`tc->serialization_writer` is overwritten, not saved and restored, by a nested serialize; no nested path
found; not ruled), OB242's remainder (an object cleared by its repossession row and still found cleared when a later row is
refused, the work loop throws before its turn or its own deserialize throws; registered open by the author's
ruling 2026-12-16; and, recorded in Task 8 Step 4 and not ruled, the object of an empty slot that
`install_object_repos` re-homed to the context before the row was refused, which keeps it claimed after the load); OB239 out of scope (R34); OB234's race between
a reader and the free at once, accepted. The sixth C reference run (at `a24d8401c`) was clean and named
`d66b807a7`; the seventh (at `d248b4d82`, after OB241-OB243) was clean and names `e35468d15`.
