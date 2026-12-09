# The other known bugs, Task 6: four small entries and three found beside them

Task 6 of "the other known bugs" (spec `traces/llm/specs/2026-12-07-known-bugs-design.md`), implemented
2026-12-09 on MoarVM branch `zig-known-bugs` from `f5430b127` as ruled by the owner the same day
(`kb-small-proposal.md`, "The owner's answers (2026-12-09)": S1 W2'; S2 B with the reviewer's two texts; S3
as proposed, the frame item in; S4 OB120 and OB122 in) with the review's findings applied
(`kb-reviews.md`, "Task 6, the proposal before the owner's rulings, reviewed 2026-12-09", I1 to I6 and m1 to
m10). nqp `0a9a097f8`, Rakudo `96e42c25eb` (unchanged).

Every statement is marked **[ran]** (a program ran; output kept, path given) or **[read]**. Paths are
relative to `traces/llm/bench/`; outputs are under `kb-small-raw/fix/` (home directory as `<home>`), the
programs under `ob-repro/KB6-small/fix/`.

Prefixes (`.superpowers/pb/`, `pb-base-raw/build.sh` with `PB_BUILD_MAX_LOAD=12`; `builds/builds.tsv`):

| prefix | options | commit |
|---|---|---|
| `kbs-c4` | `-Dzig-reprs=false` | `bcf8e4a22` (last) |
| `kbs-zz` | (default) | `bcf8e4a22` |
| `kbs-a4` | `-Dzig-reprs=false -Dasan=true` | `bcf8e4a22` |
| `kbs-nm` | `-Dmimalloc=false` | `bcf8e4a22` |
| `kbs-d4` | `-Doptimize=debug -Dzig-reprs=false` (the assertion of OB24 is compiled in) | `bcf8e4a22` |
| `kbs-nb` | `-Dmimalloc=false`, the deliberate "before" of OB25 | `f5430b127` |

The "before" of the rows is `kbm-c4`/`kbm-zz`/`kbm-a4` (Task 4's fix wave, `eff2c4952`, the same C as
`f5430b127`) and the kept outputs of Step 0 (`kb-small-raw/summary.tsv`, `kb5-*`, `240095695`).

## 1. Per item

| item | commit | test, and whether it failed before | rows changed |
|---|---|---|---|
| OB25 (S1 W2') | `3d570cf61` | `alloc_wrappers_test.zig` (repr-test): six zero-byte requests to the four wrappers, each compiled by the C compiler (new probes in `layout_probe.c`) and by translate-c, and `MVM_calloc(2**63, 2)` (a product that wraps to 0, I1) panics in a forked child. Built `-Dmimalloc=false` it **failed before** on both sides (glibc's `realloc(p, 0)` frees and returns NULL) **[ran]** `unit-dev/ob25-before-nomimalloc*.log`; on mimalloc it passed before (`ob25-before-default.log`); passes after (`ob25-after-nomimalloc.log`). I6: the shim row below | `ob25-shim-*`: before (`kbs-nb`) all four programs panic at start-up, after (`kbs-nm`) all four run. `ob25-nqp`/`ob25-raku` unchanged on c4/zz/a4 |
| OB35 (`_Alignof`) | `7f2ba3cc4` | `alignof_test.zig`: `ALIGNOF(t)` against the padding before `t` in a named struct and against `@alignOf`, for the eleven types `src/` applies it to. In the safe build (`-Doptimize=safe -Dstrip=false`) it **trapped before** in the first probe ("Undefined Behavior Sanitizer: Alignment, null, or object-size error") **[ran]** `unit-dev/ob35-before-safe.log`; passes after (`ob35-after-safe.log`). m3: eleven `_Static_assert`s in `src/moar.c` (every build compiles it), each on a named probe struct `mvm_align_probe_<name>` | none (not observable without a sanitizer) |
| OB42 + OB120 (S3, S4) | `bf4c75589` | the KB6 row `ob42-snapshot`, which **failed before**: 0 objects of type SpeshCandidate (kept `kb5-*` rows) | `ob42-snapshot` on c4/zz/a4: 56 SpeshCandidate objects, verdict "fixed (every reference is described)"; `ob42-spesh-log` unchanged (56 specialisations) |
| OB24 strike comment + assertion, OB121 refusal (S2 B) | `56a479c10` | `fix/ob121/` rows: a fresh box put into the slot a unit repossesses right after a collection, and the same box after two forced collections (I4); the same for an STable of a hand-made context (I3). **Before** (`kbm-*`) all four loaded, the young ones read **[ran]** `ob121-before/`; after, young refused with R1 / R1s and the slot keeps the box untouched, old loads **[ran]** `ob121/` | `ob121-*` (new); KB2 `run.sh` `first` (2 cases), section 4 |
| OB122 (S4) | `bcf8e4a22` | `nfa_deserialize_test.zig`: an NFA allocated old reads a row whose fates are a young object of the context; the NFA must be on the remembered set. With NFA.c's change taken out it **failed** (`unit-dev/ob122-before-default.log`); passes with it | none |

### 1.1 OB25 (W2')

`src/core/alloc.h`: `MVM_malloc` and `MVM_calloc` keep their path; only when the allocator gives NULL and the
size (malloc) or the count or the size (calloc, `num == 0 || size == 0`, never the product: I1) is 0 do
they ask once more, for one byte (a call of themselves); else the panic as before. `MVM_realloc` and
`MVM_recalloc` ask for `size ? size : 1`; a NULL then is always a panic. A comment above the four says
why. Nothing in the callers changed. Zig: none (the Zig code calls translate-c's translation of the same
inline functions; the `mvmRemap` trap of the review's point 1 is gone with it).

I6 **[ran]** (`fix/shim/`, `run-fix.sh shim kbs-nb kbs-nm`). `fix/null-for-zero.c` is an `LD_PRELOAD` shim
whose `malloc(0)`, `calloc` with a count or a size of 0 and `realloc(NULL, 0)` return NULL and whose
`realloc(p, 0)` frees and returns NULL (everything else goes to glibc's `__libc_*`), counting the NULLs:

| program | `kbs-nb` (before) | `kbs-nm` (after) |
|---|---|---|
| nqp `say("hello from nqp")` | exit 1, "MoarVM panic: Memory allocation failed; could not allocate 0 bytes", 1 NULL given | exit 0, "hello from nqp", 1261 NULLs given (and absorbed) |
| `ob25/strtocodes-empty.nqp` | the same panic | exit 0, four "returned; elems 0", 1722 NULLs |
| `ob25/empty-inputs.nqp` | the same panic, 0 steps | exit 0, 50 steps, none DIED, 1985 NULLs |
| `ob25/strtocodes-empty.raku` | the same panic | exit 0, the five `()` lines, 5795 NULLs |

The first zero-byte request is not `bytecode.c` 712 as the proposal read it but earlier: a gdb backtrace on
`kbs-nb` under the shim stops in `MVM_string_ascii_decode` called from `MVM_6model_bootstrap` (the census's
`ascii.c` 14, "only before the empty string constant exists") **[ran]**, by hand, not kept. Either way the
VM did not start.

### 1.2 OB35

`src/moar.h`: a third branch for `defined __GNUC__ || __STDC_VERSION__ >= 201112L` defines
`ALIGNOF(t)` as `_Alignof(t)` and `MVM_ALIGNOF_IS_C11_ALIGNOF`; the `HAVE_ALIGNOF` branch stays, with a comment
that `__alignof__` is the preferred alignment (8 for 64-bit types on 32-bit x86); the MSVC branch is
unchanged; the padding form is left for a compiler that is none of these, its comment naming OB35.
`src/moar.c`: under `MVM_ALIGNOF_IS_C11_ALIGNOF`, `MVM_CHECK_ALIGNOF(name, t)` defines
`struct mvm_align_probe_<name> { char c; t h; }` and `_Static_assert(ALIGNOF(t) == offsetof(...))` for
`void *`, `MVMObject *`, `MVMint64/32/16/8`, `MVMnum64/32`, `AO_t`, `MVMNativeCallBody`, `MVMP6bigintBody`.
`src/zig/gc/allocation.zig` 42: the comment now says `_Alignof` (it said `__alignof__`) and the line numbers
of `moar.h`. `layout_probe.c`'s older comment on ALIGNOF is put in the past tense.

Checks **[ran]**, by hand: `gcc` and `clang` `-fsyntax-only -std=gnu99` of `src/moar.c` with the build's
includes, x86-64 and `-m32`: exit 0 each; the preprocessed file has eleven `_Static_assert(_Alignof(...`;
a control file with `__alignof__(long long)` against the padding fails under `gcc -m32` ("static assertion
failed"). The build's own config header was x86-64's in the `-m32` runs, so they check the asserts, not a
32-bit build.

### 1.3 OB42 and OB120

`MVMSpeshCandidate.c`: the table names `describe_refs`, which now describes, in `gc_mark`'s order, the type
tuple (`type_tuple[i].type` "Spesh type tuple type", `.decont_type` "Spesh type tuple deconted type", for
`i < cs->flag_count` when `type_tuple` is set), then the spesh slots and the inlines as before.
`MVMStaticFrameSpesh.c`: `describe_refs` describes the statistics, the argument guard through
`MVM_spesh_arg_guard_gc_describe` (m6: kept by node index, without a text, as the owner's "as proposed"
reads) and each `spesh_candidates[i]` as "Spesh candidate". `heapsnapshot.c`'s frame item: the frame's
`spesh_cand` ("Spesh candidate") and, in its extra, `exit_handler_result` ("Exit handler result", m7).

Row **[ran]** (`fix/rows/`, `run-fix.sh rows`; per reference text, lists of references as the PB-F reader
groups them), the same on c4, zz and a4: 56 SpeshCandidate (0 before), verdict fixed; lists naming "Spesh
type tuple type" 33, "deconted type" 0 (no container argument in the program; NULLs are skipped), "Spesh
slot entry" 34, "Spesh inlined static frame" 17; StaticFrameSpesh 1033 objects, 22 lists naming "Spesh
candidate" (0 before), 20 with references by index (the guard). `fix/rows/compare-kb5.txt`: of 15 rows, 12
the same, 3 changed: `ob42-snapshot` on c4, zz, a4.

### 1.4 OB24 and OB121 (B)

`src/6model/serialization.c`:
- `deserialize_object` has a comment that states the argument (every entry into `work_loop` raises
  `allocate_in_gen2`; the object is `root_objects[i]` of the rooted context; a repossessed object is refused
  if young; m8's wording for what the reader allocates beside) and `assert(obj->header.flags2 &
  MVM_CF_SECOND_GEN)` (Debug builds only: `-DNDEBUG` otherwise).
- `refuse_young_repossession_targets`, called after `collect_param_interns` and before the STable loop (I2):
  for each row whose dependency index is valid, it looks at what the original slot already holds (object or
  STable, I3), without a demand, and refuses a young one through `fail_deserialize` with
  `Object repossession slot %u targets an object that is not in the old generation` or
  `STable repossession slot %u targets an STable that is not in the old generation`.

A slot that is empty is filled by a demand later (which allocates old, or throws as before); a row with an
invalid dependency index, slot or type is left to `repossess`, which refuses it with its existing texts. So
the refusal's place in the order of refusals is: after the header, dependencies and interns, before any
repossession.

Rows **[ran]** (`fix/ob121/`, `fix/ob121-before/`):

| row | `kbm-*` (before) | `kbs-c4`, `kbs-zz`, `kbs-a4`, `kbs-d4` |
|---|---|---|
| object, young | loaded; the fresh box got "set by KB6RB" | refused: "Object repossession slot 4 targets an object that is not in the old generation"; slot holds the fresh box, value (none) |
| object, old | loaded | loaded, value "set by KB6RB" |
| STable, young | loaded | refused: "STable repossession slot 3 targets an STable that is not in the old generation" |
| STable, old | loaded | loaded |

`kbs-d4` is the Debug build: its nqp start-up and the loads of these rows passed the new assertion.

### 1.5 OB122

`NFA.c` `deserialize`: `MVM_ASSIGN_REF(tc, &(root->header), body->fates, ...)`. The three NativeCall.c
stores the entry names went through `MVM_ASSIGN_REF` already, since `09c79e33e` (Task 4) **[read]**
(`git show 09c79e33e`). The Zig `deserialize` functions (VMArray, P6str) store through `moar.assignRef`
**[read]**.

## 2. Unit tests

**[ran]** `pb-evidence-raw/task7/unit.sh kb-small-raw/fix/unit` at `bcf8e4a22`:

| selection | exit | tests | repr-test | shim-test |
|---|---|---|---|---|
| test-default | 0 | 354/366 passed (12 skipped) | 176/176 | 13/13 |
| test-vmarray (`-Dzig-reprs=VMArray`) | 0 | 354/366 (12 skipped) | 176/176 | 13/13 |
| test-none (`-Dzig-reprs=false`) | 0 | 354/366 (12 skipped) | 176/176 | 13/13 |

`zig fmt --check` exit 0. repr-test had 172 tests at `f5430b127` (Task 4's fix wave): 4 new tests here
(`alloc_wrappers_test.zig` 2, `alignof_test.zig` 1, `nfa_deserialize_test.zig` 1).

The development runs that show each test failing first are in `kb-small-raw/fix/unit-dev/` (README there).

## 3. Suites

nqp's suite on `kbs-zz` **[ran]** (`pb-maketest-driver.sh` `nqp:kbs-zz`, `kb-small-raw/fix/suites/`):
`Files=150, Tests=13746`, `Result: PASS`, exit 0, 17 s; the per-file verdicts are identical to the E wave's
(`kb-ewave-raw/suites/nqp-kbe-zz.list`).

## 4. KB2 rows (the reader)

**[ran]** `kb-small-raw/fix/kb2-rows.sh` (KB2 `run.sh` and `run-part2.sh` on `kbs-zz`, and on `kbs-a4` with
the ASan runner and options of `kb-ewave-raw/rows.sh`, part 2 with a leak pass), compared by
`compare-rows.py`:

| rows | against | pairs | the same | changed |
|---|---|---|---|---|
| `run.sh`, zz | `kb-ewave-raw/rows/kb2-rows` (kbe) | 162 | 158 | 4: `first` P6opaque, both cases, both settings |
| `run.sh`, a4 | kbe | 162 | 158 | 4: the same |
| `run-part2.sh`, zz | kbe | 26 | 24 | 2: `fresh` (E5's `<unknown>`, Task 4's fix wave `eff2c4952`, not this task) |
| `run-part2.sh`, a4 plain and leak | kbe | 52 | 48 | 4: `fresh` and `leak fresh` (E5) |
| `run.sh`, zz / a4 | `kb-p6opaque-raw/tip/rows` (kb5) | 162 / 162 | 158 / 158 | the same 4 `first` rows |
| `run-part2.sh`, zz / a4 | kb5 | 26 / 52 | 14 / 28 | 12 / 24: the E wave's (E1, E2) and E5's, as the E wave's record has them |

No AddressSanitizer or LeakSanitizer report in this task's KB2 outputs.

**The `first` rows change because of this task.** KB2's `first` case (Task 3's P9, `first/use-first.nqp`)
makes the context `kb2-first-layout-a` by hand with a fresh type (`nqp::newtype`, its STable in the nursery)
and then deserializes a context that repossesses that STable: exactly OB121's STable case. Before, "loaded
without an exception"; now "refused: STable repossession slot 0 targets an STable that is not in the old
generation", in the control ("process 3 attributes") and in the "not composed" case alike. The same program
with two `nqp::force_gc()` before its `nqp::createsc('kb2-first-layout-b')` (a copy, in a temporary
directory) gives exactly the old output in both cases **[ran]** (`kb2/first-with-two-collections.txt`). The
MultiDimArray `first` case is unchanged: its program collects before the load. I did not edit the KB2
program (another task's row); see section 6.

## 5. KB6 rows, everything

`kb-small-raw/fix/`: `rows/` (c4, zz, a4), `ob121/` (c4, zz, a4, d4), `ob121-before/` (kbm-c4, kbm-zz,
kbm-a4), `shim/` (kbs-nb, kbs-nm), each with `summary.tsv`. Rows compared with the kept Step 0 outputs:
only `ob42-snapshot` changed (1.3). `compare-kb6.py` is the comparison (Step 0's summary has the case first,
which `compare-rows.py` does not read).

## 6. What I am unsure about

- **KB2 `first` (section 4).** The owner's ruling B refuses what this test did, so the change is what B
  says; but the brief said nothing may change in KB2 because of the reader. The row's purpose (a
  repossession that gives a type its first layout) survives with two collections in the program; whether
  to amend KB2's `use-first.nqp` (another task's row) is the owner's or the controller's call. Rakudo's or
  nqp's own loads do not do this (by reading, the proposal's 2.4; nqp's suite passes).
- **"Exit handler result"** (m7) is a new snapshot text that is not among the three the owner ruled on
  (S3). I added it because the review asked for it with the frame item; it can be taken out alone.
- **m6**: the guard's references stay by index, without a text. A text would be a fourth new string.
- **OB121's timing**: the young row is deterministic only because the program collects right before it
  makes the box and the load allocates less than a nursery; it passed on all four prefixes, once each.
- **The refusal pass reads another context's slots without its mutex**, as `MVM_sc_get_object`'s fast path
  does; a slot another thread fills at that moment is seen empty and goes to the demand (old).
- **OB25's unit test on mimalloc passes before and after**; its failing-first is only in the
  `-Dmimalloc=false` build, which `unit.sh` does not run. The test's first version also showed that LLVM
  drops a translated wrapper's `calloc` when the result is discarded (unit-dev README); no Zig code
  discards a wrapper's result **[ran]** (`grep '_ = c.MVM_(malloc|calloc|realloc|recalloc)'` in `src/zig`:
  none; 29 calls outside the tests).
- **`kbs-nm` is the default REPR selection only**; the review's I6 named C REPRs too. Not built.
- OB35's 32-bit claim rests on `-fsyntax-only -m32` with the x86-64 config header and the review's
  `alignof-forms.c`; no 32-bit build.
- Not run: the safe unit test at the last commit (only at `7f2ba3cc4`, where OB35 was committed; later
  commits do not touch `moar.h`, the probes or the test), the census (`KB6_CENSUS`), Rakudo suites,
  valgrind, instruction counts.

## 7. Register notes (not entered)

- **OB25**: fixed on `zig-known-bugs` (`3d570cf61`, W2'): the four wrappers never return NULL for 0 bytes.
  Before/after with an `LD_PRELOAD` shim whose `malloc(0)` is NULL on `-Dmimalloc=false` builds: before, MoarVM
  panics at start-up (the first zero-byte request is `ascii.c` 14, from `MVM_6model_bootstrap`); after, nqp
  and Raku run (`kb-small.md` 1.1).
- **OB35**: fixed (`7f2ba3cc4`): `_Alignof` on GCC, Clang and C11 compilers, eleven compile-time checks in
  `moar.c`; the safe unit test trapped before.
- **OB42**: fixed with OB120 (`bf4c75589`); as registered it was incomplete: no candidate reached a snapshot.
- **OB120**: fixed (`bf4c75589`): candidates, the guard's STables (by index) and a frame's `spesh_cand`
  and exit handler result are in a snapshot.
- **OB24**: strike (`56a479c10`: comment and Debug assertion on `deserialize_object`; the argument is the
  comment's and the proposal's 2.4).
- **OB121**: fixed (`56a479c10`): a load whose repossession table names a young object or STable is refused
  before any repossession; the outcome depends on whether the target has survived two collections (I4).
- **OB122**: fixed (`bcf8e4a22`) for NFA.c; NativeCall.c's three stores were fixed by `09c79e33e` (Task 4).

## 8. New entries

- **OB170. A refusal of `repossess` after the first row leaves the earlier rows repossessed** (added
  2026-12-09; the review's I2 asked for the note). In `MVM_serialization_deserialize` the STable rows are
  taken over one by one (slot set, context changed, `being_repossessed`), then the object rows (body freed
  with `gc_free` and zeroed, type changed). A row that `repossess` refuses ("Invalid object repossession slot
  %u encountered", "Object repossession slot %u already held an unexpected object", "STable conflict detected
  during deserialization.", "Unknown repossession type", or `locate_sc`'s "Invalid dependencies table index")
  leaves every earlier row as it made it, under E2's rule that a refused load stays as it was: objects a
  program holds emptied and owned by a context whose load failed. Read. Shared C. Not in a task.
- **OB171. `MVM_calloc`'s panic for a count and size whose product wraps names 0 bytes** (added 2026-12-09).
  The panic prints `num * size`, which wraps: `MVM_calloc(2**63, 2)` reports "could not allocate 0 bytes"
  **[ran]** (`alloc_wrappers_test.zig`'s wrapping test expects exactly that text). Misleading only. Shared C.

## 9. Runs for the evidence job

- `sh ob-repro/KB6-small/fix/run-fix.sh <out> rows <c4> <zz> <a4>` and `... ob121 <c4> <zz> <a4> <d4>` on the
  evidence prefixes; `... shim <before> <after>` on a pair of `-Dmimalloc=false` builds (before: any commit
  before `3d570cf61`; C REPRs too if wanted, I6).
- `kb-small-raw/fix/kb2-rows.sh <abs-out>` (prefix names inside: `kbs-zz`, `kbs-a4`), or KB2's scripts on the
  evidence prefixes: only the `first` P6opaque rows and E5's `fresh` text change against the E wave.
- The safe unit tests at the last commit (`zig build unit-test -Doptimize=safe -Dstrip=false`), and a
  `-Dmimalloc=false` unit run (the only one in which `alloc_wrappers_test.zig` can fail).
- The census (`KB6_CENSUS=only sh ob-repro/KB6-small/run.sh <out>`) needs a Debug prefix with mimalloc (the
  `kb5-d4` configuration); after OB25 the wrappers still pass 0 to mimalloc (W2' keeps the path), so the
  census's zero-byte requests stay; it no longer measures the fix.
- Full suites (nqp on c4 and Debug, Rakudo), valgrind, instruction counts (W2' adds a test only on a NULL
  result for malloc/calloc, and one `size ? size : 1` per realloc).

## 10. Files

- MoarVM: `src/core/alloc.h`, `src/moar.h`, `src/moar.c`, `src/6model/reprs/MVMSpeshCandidate.c`,
  `src/6model/reprs/MVMStaticFrameSpesh.c`, `src/profiler/heapsnapshot.c`, `src/6model/serialization.c`,
  `src/6model/reprs/NFA.c`, `src/zig/gc/allocation.zig`, `src/zig/test/layout_probe.c`,
  `src/zig/6model/repr_test.zig`, `src/zig/6model/test/{alloc_wrappers,alignof,nfa_deserialize}_test.zig`.
- traces: this file; `ob-repro/KB6-small/fix/` (`run-fix.sh`, `null-for-zero.c`, `ob121/`);
  `kb-small-raw/fix/` (`rows/`, `ob121/`, `ob121-before/`, `shim/`, `kb2/`, `kb2-rows.sh`, `compare-kb6.py`,
  `suites/`, `unit/`, `unit-dev/`).


## Note after the review (2026-12-09)

The KB2 program `ob-repro/KB2-repossession/first/use-first.nqp` was edited after this record was
written: traces `c0882cb` adds two `nqp::force_gc()` before the second context, so its types are old
when the context that repossesses them loads (OB121's refusal, ruling S2 B, refuses fresh types by
design). Where sections 4 and 6 say the program was not edited, read this. With the edit, its rows on
`kbs-*` equal those on `kbm-*` (review: `kb-reviews.md`, "Task 6, the fix", KB2 amendment).

The review's m2: the refusal pass reads another context's slots without its mutex, as
`MVM_sc_get_object`'s fast path does; two threads mutating one context during a load can slip a
`scsetobj` past it (a Debug build then aborts on the assertion). nqp misuse only, not reproduced.

## Follow-up after the reviews (2026-12-09)

A small wave on three findings: items 1 and 2 belong to Task 4 (the review "Task 4, the fix wave", m1 and m2;
the record is `kb-nativecall.md`), item 3 to this task (the review "Task 6, the fix", m1). One commit each, on
`zig-known-bugs` after `fb1712ed7`; Task 5's follow-up (OB56/OB181, `3b7c7aca3`) came in the same wave and is
recorded in `kb-spesh.md`, "After the review". Outputs: `kb-small-raw/followup/` (each file is named
below).

| item | commit | test | fails before? |
|---|---|---|---|
| 1. P3's num switches (Task 4) | `bf75537bf` | `nativecall_rows_test.zig` "a cast to a num box of a width the cast has no case for is an internal error (P3)" | yes, both arms (`unit-dev/item1-before-default.log`) |
| 2. The leak test (Task 4) | `670251bf2` | the initialize-slot case of "a read or a refusal after the first attribute leaves no block behind" | yes, with either free taken out (below) |
| 3. OB25's cold path (Task 6) | `c294d9bb7` | `alloc_wrappers_test.zig`, unchanged | not a behaviour change; passes, both sides |

**1.** `nativecall_cast`: the num switch of the P6opaque arm and that of the P6num arm have `case 64:` reading
8 bytes with a `break`, and a `default` that throws "Internal error: unhandled target type", as the integer
switches since `af27d16a8`. The test gives a P6num STable a table whose `get_storage_spec` answers a num of
16 bits, and casts 8 bytes through it to a bare P6opaque type and to a P6num type composed to 64; both arms
are checked in one run so a failure names each. Before **[ran]**: the P6opaque arm read 8 bytes and the box
then failed ("P6opaque: must compose  before allocating"); the P6num arm read 8 bytes and returned a box.
After: both the internal error (`unit-dev/item1-after-default.log`).

**2.** The initialize-slot refusal's row has 8,000 classes (each a reference to the test's class key and a
null name map) and 8,000 initialize slots (each 7998, a pointer attribute without an STable; 8,000 is the
reader's bound, the number of attributes). The other four cases are as they were. **[ran]**, the free taken
out of `free_read_struct_repr_data` in the working tree only (not committed; the file was put back and
`git diff` showed nothing):

| `free_read_struct_repr_data` | test | case 3 (initialize slot) | log |
|---|---|---|---|
| without the free of `name_to_index_mapping` | new | fails: "blocks left: about 128 KiB (131168 bytes)" | `unit-dev/item2-no-map-free.log` |
| without the free of `initialize_slots` | new | fails: "about 32 KiB (32864 bytes)" | `unit-dev/item2-no-slots-free.log` |
| without both frees | old (at `bf75537bf`) | passes | `unit-dev/item2-old-test-no-both-frees.log` |
| as committed | new | passes | `unit-dev/item2-after.log` |

The dimension refusal's case was left with no classes or slots (the review named the initialize-slot case;
LeakSanitizer covers the dimension refusal, the review's `tail-byte-a4-leak.txt`).

**3.** `MVM_malloc` and `MVM_calloc` call `MVM_malloc_after_null(size)` / `MVM_calloc_after_null(num, size)`
when the allocator gives NULL, and return what it returns. Both are in `exceptions.c` beside
`MVM_panic_allocation_failed`, `MVM_PUBLIC`, and declared in `alloc.h` with `MVM_ALLOC_COLD`, a macro of
`alloc.h` that is `__attribute__((cold, noinline))` under `__GNUC__` (GCC, Clang, zig cc) and empty
otherwise. `src/` has no cold or noinline macro (`MVM_NO_RETURN` does not fit: these return); noinline is
needed because the default build links with LTO, which could inline them back. W2' is unchanged: the
helpers do what the wrappers did (`size == 0` retries `MVM_malloc(1)`; `num == 0 || size == 0` retries
`MVM_calloc(1, 1)`; otherwise panic with `size` / `num * size`); a NULL from the retry comes back to the
helper with a size of 1 and panics with 1, as before. `MVM_realloc` and `MVM_recalloc` are not touched.
`alloc_wrappers_test.zig` passes on both sides with mimalloc (`unit/`) and with `-Dmimalloc=false`
(`unit-dev/item3-after-nomimalloc.log`); the retry itself runs only under the shim (below).

Measured **[ran]** (`item3-sizes.tsv`; stripped `libmoar.so`, `objdump -d`, `grep -c` of `call` lines to each
symbol, as the review counted; no `jmp` to the panic anywhere). `kbf-c4b`/`kbf-zzb` are builds of
`670251bf2` (before item 3), `kbf-c4m`/`kbf-zzm` of `c294d9bb7` (item 3, without Task 5's follow-up; built
from the committed `exceptions.c`):

| prefix | commit | bytes | panic calls | `mi_malloc` calls | `mi_calloc` calls | `MVM_malloc_after_null` | `MVM_calloc_after_null` |
|---|---|---|---|---|---|---|---|
| `kbm-c4` (before Task 6) | `eff2c4952` | 11,397,976 | 1068 | 6 | 96 | - | - |
| `kbs-c4` (Task 6) | `bcf8e4a22` | 11,441,064 | 1243 | 15 | 96 | - | - |
| `kbf-c4b` | `670251bf2` | 11,454,056 | 1240 | 15 | 96 | - | - |
| `kbf-c4m` | `c294d9bb7` | 11,433,720 | 401 | 7 | 97 | 634 | 294 |
| `kbf-c4` | `3b7c7aca3` | 11,433,720 | 401 | 7 | 97 | 634 | 294 |
| `kbf-zzb` | `670251bf2` | 11,450,568 | 1235 | 15 | 96 | - | - |
| `kbf-zzm` | `c294d9bb7` | 11,430,552 | 400 | 7 | 97 | 633 | 294 |
| `kbf-zz` | `3b7c7aca3` | 11,430,552 | 400 | 7 | 97 | 633 | 294 |

So item 3 takes 20,336 bytes off `libmoar.so` (c4; 20,016 on zz), about half of Task 6's 43,088: the rest
of Task 6's growth (about 22,750 bytes, counting Task 5's 12,928 and item 1's 64 between `kbs-c4` and
`kbf-c4b`) is the call to the helper at each site, which before Task 6 was a call to the panic in the same
place, and whatever else Task 6 added; I did not take it apart further. The 401 panic calls left are
realloc's, recalloc's and the direct callers'; the 928 helper calls are the malloc and calloc sites. That
401 + 928 = 1329 is more than `kbm-c4`'s 1068 single panic calls; why (more inlined sites, or another
inlining by LTO) I did not look into. The extra `mi_calloc` call is the helper's own retry.

### Runs at the last commit (`3b7c7aca3`)

Prefixes **[ran]** (`pb-base-raw/build.sh`, `PB_BUILD_MAX_LOAD=12`): `kbf-c4` (`-Dzig-reprs=false`), `kbf-zz`,
`kbf-a4` (`-Dzig-reprs=false -Dasan=true`), `kbf-nm` (`-Dmimalloc=false`), `kbf-d4` (`-Doptimize=debug
-Dzig-reprs=false`, for Task 5's follow-up), all exit 0. A first build of c4, zz, a4 at `c294d9bb7` was
stopped (the working tree changed during it) and rebuilt; those prefixes were overwritten.

- **Unit tests** (`unit.sh kb-small-raw/followup/unit`): test-default, test-vmarray, test-none each exit 0,
  359/371 passed (12 skipped), repr-test 181/181, shim-test 13/13; `zig fmt --check` exit 0. repr-test had
  176 at `bcf8e4a22`; 181 now (Task 5's 4 and item 1's 1).
- **KB6 shim rows** (`run-fix.sh followup/shim shim kbf-nm`): all four run, exit 0: hello (1263 zero-byte
  requests answered NULL), `strtocodes-empty.nqp` (1724), `empty-inputs.nqp` (50 STEP lines, 1977),
  `strtocodes-empty.raku` (5794). `kbs-nm`: 1261, 1722, 1985, 5795; the same results.
- **KB4 rows** (`KB4_ONLY=rows run.sh`; `followup/kb4/rows/` on `kbf-c4`, `followup/kb4/rows-asan/` on
  `kbf-a4` with `kba-zz`'s nqp and `detect_leaks=0:allocator_may_return_null=1`, as `kbm-run.sh`): 28 rows
  each (14 cases, both settings), identical, prefix aside, to the rows cases of `kb-nativecall-raw/fix-wave/`
  `nqp/` (`kbm-c4`) and `nqp-asan/` (`kbm-a4`); no sanitizer report.
- **nqp `make test`** (`pb-maketest-driver.sh followup/suites nqp:kbf-zz`): `Files=150, Tests=13746`,
  `Result: PASS`, exit 0, 17 s; the per-file verdict list equals `fix/suites/nqp-kbs-zz.list`.

### Unsure

- The cold path's retry (a NULL for 0 bytes) is exercised only by the shim rows; the unit test reaches the
  helpers only through the wrapping calloc's panic.
- `MVM_ALLOC_COLD` is empty for MSVC: there the helpers are out of line only because they are in another
  file (no LTO across `exceptions.c` assumed). Not built.
- Item 1's test fakes the storage spec; no REPR reports a num of another width today.
