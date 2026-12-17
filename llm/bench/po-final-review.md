# P6opaque port: the Task 8 reviews and their disposition

Task 8 of the P6opaque Zig port (plan `traces/llm/plans/2026-12-11-zig-p6opaque-repr.md`), preserved at Step 5
on 2026-12-17. The three reviews follow verbatim, each as its reviewer handed it back to the controller
(extracted from the session transcript, the `handbackReportText` of each hand-back; nothing edited):

1. the whole-branch review (Step 2, Opus, `0db6c385c..bf860f1c5`, traces `1ee392cdd..58b40c019`), 2026-12-16;
2. the comprehension check (Step 3, Opus, a fresh reader given only `src/zig/6model/reprs/P6opaque.zig` and
   `src/zig/6model/reprs/p6opaque/`), 2026-12-16;
3. the scoped re-review (Step 4, Opus, `bf860f1c5..ecd9a58e0`, traces `58b40c01..8770a75d`), 2026-12-17.

Line numbers and file states inside the reviews are those of the commits they reviewed. The last section,
"Disposition", says how each finding was closed. The controller's ledger is `po-ledger.md`.

## Whole-branch review (Task 8 Step 2): zig-p6opaque `0db6c385c..bf860f1c5`, traces `1ee392cdd..58b40c019`

This review was read-only: I built nothing, ran nothing, edited nothing and committed nothing. The work was split across five read-only subagents: the OB register, the C as a whole, the Zig as a whole, and two audits of the records' arithmetic. I did the constraints, the NULL table, the docs and the four reported inconsistencies myself, and spot-checked the subagents' key claims.

**Verdict:** there are no Critical findings. The code is sound against the spec, the rulings and the standing rule. Every fixed OB is fixed in the C, and in the Zig wherever the Zig has that code. Nothing open has a partial fix, and no Zig code reproduces a recorded bug on purpose. Every pass/fail claim of both gate passes is backed by the raw data.

What remains for the fix wave:
- one documentation defect in `repr.zig`;
- one unruled compatibility question in the reader;
- several wrong or stale numbers and texts in the records;
- a set of Minor items.

---

### Critical
None.

### Important

**I1. `Ops` lost its doc comment; it now heads `ZigReprOps`.**
- Where: `src/zig/6model/repr.zig:140-200`, commit `8f3ef42b1`.
- Evidence: `ZigReprOps`'s `///` block (180-191) follows `Ops`'s `///` block (140-179) with no blank line between them. Zig therefore attaches the whole run to `pub const ZigReprOps` (192), and `pub fn Ops` (200) has no doc comment. `Ops` is the central comptime table builder, so the comptime documentation rule is broken. Behaviour is not affected.
- Fix: move lines 180-198 above line 140 (or below `Ops`), with a blank line between the two blocks.

**I2. The X5 box-slot check refuses a version-23 row whose int box target is an unsigned P6int. This is unruled and needs a fixture to confirm.**
- Where: `src/6model/reprs/P6opaque.c:1546-1573`, and the Zig twin `src/zig/6model/reprs/p6opaque/serial.zig:411-425`.
- What I confirmed: `MIN_VERSION` is still 23 (`serialization.c:14`). An unsigned P6int now reports `BP_UINT64` (`P6int.c:12`). The check requires `BP_INT` in the int slot.
- What I took from the C subagent without checking: version 24 (upstream b34604a62) added `unbox_uint_slot` and the `BP_UINT64` primitive together. If so, a v23 file stored an unsigned P6int box target in `unbox_int_slot`, and that row loaded at the base but is refused at HEAD.
- Real-world impact is small: precompiled files are keyed by compiler id.
- Fix: the author rules. Either accept `BP_UINT64` in the int slot when `reader->root.version < 24` (C and Zig alike), or record the drop of that v23 case as a ruling.

**I3. `po-interlude.md` §4's opening is stale (confirmed).**
- Lines 274-286 still say "Four runs.", "**The C reference commit is `d82d6761b`**" and "The fourth run tested … po-c-base".
- The heading (268), the blockquote (270-272), the fifth run (605-666), E7, `po-base.md`'s header and the Outcome all name `817a08d33`.
- Line 283 also names "`9aba135de`" without "+ the held-back line".
- Fix: say "Five runs", add the fifth run's sentence (OB234/235/237/238, at `6ac64ec3b` + the held-back line, clean), make the bold line `817a08d33`, then drop the blockquote's caveat.

**I4. `po-spesh.md` §3 (280-282, also line 137) says `repr.zig` needed "Nothing" (confirmed).**
- `8f3ef42b1` adds 20 lines (`ZigReprOps`) to `repr.zig`. §13 uses the type but never says the file changed. E4 already states it correctly.
- Fix: "Nothing for the hook (to `dbc6059c5`); the marker (§13, `8f3ef42b1`) added `ZigReprOps`."

**I5. Two cost-summary statements are wrong, in `po-evidence.md` §5.12 and in the plan's Outcome.**
- "Intervals 4 to 10 points wide" (`po-evidence.md:1497`, plan line 361). The `interval_width` column of `po-raw/cost/layouts/analysis.tsv` runs from 0.0207 (spesh `autoviv_obj` seconds) to 0.1008 (nospesh `startup_raku` wall); I recomputed this. Fix: "2 to 10".
- "The unpadded pair alone differs from the layouts' mean by up to 16 %" (`po-evidence.md:1502`, plan line 363). 1.162 is unpadded head over unpadded control, i.e. its distance from parity. Against that row's layouts mean of 1.0315 it is 12.7 %, the largest of any row. Fix: reword one way or the other.

**I6. `po-spesh.md` §9, "The probe again" (571-574): "nine lines changed in each log extract" should be seven.**
- A diff of `out-8d4f9bac0/` against `out-73015a25d/` gives seven `sp_get_*`→`decont_*` lines per side: four outer-lexical, three call-result.
- Nine is §12's po-f-base count, which counts something else.

**I7. OB232's state row is stale (confirmed).**
- `cfix-open-bugs.md:504` still says the shape "waits for the author's confirmation".
- E5 (spec line 732) and the ledger (`progress.md:53`) record the acceptance on 2026-12-15.
- Fix: add a state row: "fixed 607172f42, be0cf7b22; shape accepted by the author 2026-12-15".

### Minor

**Code and comments**
- **Stale C line citations in the Zig, from the later `P6opaque.c` changes.** The cited text is right; only the numbers moved. Renumber them, or cite by function name.
  - `spesh.zig` (most arms are 6-10 lines off; the two citations of the signed unbox arm, 559 and 604, also disagree with each other; HEAD has 2557-2621).
  - `attrs.zig` lines 5, 256, 269, 279, 289, 316.
  - `box.zig` lines 182 and 214.
  - `table.zig` (2757-2827 → 2768-2837).
  - `dump.zig:5` (→ 2981-3143).
  - `P6opaque.zig:100`: the NULL table's "(1586-1590)" should be 1587-1591.
  - `serial.zig:75` ("1203-1276"; the function starts at 1204).
  - `layout.zig` realData cites `P6opaque.h 113-116`; it is 109-112, and was wrong from the start.
  - In the test file: around lines 4004, 4088, 4441 and 4544.
- **Unused `const std = @import("std");`** in `p6opaque/attrs.zig:11`, `body.zig:12`, `box.zig:15`, `delegate.zig:14` and `table.zig:7`.
- **`p6/shared.zig:454` `decontIsAFetch` hand-copies `MVM_6model_container_decont_is_a_fetch`** (`containers.h:115-125`). It is defined once, so it is not duplicated in the Zig. In the same file `noteTypeUsed` calls the C inline through translate-c. Either call `c.MVM_6model_container_decont_is_a_fetch`, or say in the doc comment why it is copied. Whether translate-c translates it needs a build.
- **The deliberate copies of open bugs are not marked in the Zig.** `delegate.zig:34-55` copies OB203's type-object path (allowed by R20), and `serial.zig:521-538` has OB209's two throws inside the serializer's gen2 window. Add a one-line pointer to the OB at each.
- **`test/p6opaque_test.zig:4232-4235` `printBigIntegerOf`** reads a live P6bigint body field by field, not through `loadBigIntegerBody`. It is test-only and single-threaded, but out of step with OB238's rule.
- **`P6bigint.c:196-201`: the comment is wrong.** It says `MVM_p6bigint_get_uint64` serves callers "whose caller found a big integer", but `get_uint` (212-214) calls it without testing. Reword.
- **`serialization.c:1398` and `:1442`: `tc->serialization_writer` is overwritten and then cleared, not saved and restored.** A nested serialize would lose the outer writer, a leak only on a later throw. No such path was found. Keeping the previous value in a local and putting it back would close it.
- **`MVM_serialization_unwind_writer` (`serialization.h:272-278`) does not lower `allocate_in_gen2`.** This is OB74/OB209, registered and open; the reader's unwinder does restore its gen2 count. Noted only as the natural place if the author wants a fix.
- **The `_bu` arms are unreachable.** The `box_u`/`unbox_u` P6bigint arms (`P6opaque.c:2449-2480`, `2621-2690`) and their interpreter and JIT code cannot be reached (R4/R13 kept them). Consider a one-line "unreachable through compose and the reader (R4)" at each arm.

**Spec and plan text**
- **E5's OB222 row says "(C and VMArray's Zig)".** `c4238bbb2` touches only `NativeRef.c` and a test, and the register says "no Zig line has the fixed code". Reword to: the check is in `NativeRef.c` and covers both VMArrays.
- **OB225's commit lists mix C and Zig.** The Outcome's "OB225 in C" includes `b0d6c6d90` (tests only) and `4c15b2a89` (Zig comments only). E5's "What changed" column lists `4c15b2a89` but not `b0d6c6d90`. Name the C commits (`f398ebefa`, `01f6c438a`, `143455958`, `0bbe7c736`) separately from the Zig and test commits.
- **The reverts are listed in the wrong pairing.** The Outcome's Task 7 row and E5's OB234 row read "c4e847233, 87cc76f7e, a09dc3288 reverted by c853263d2, a9b1c57f2, 52d07eb51". Per git the pairing is the reverse order: c853263d2 reverts a09dc3288, a9b1c57f2 reverts 87cc76f7e, 52d07eb51 reverts c4e847233. `po-evidence.md` §4.2 has it right.
- **Outcome rows:**
  - Task 1's only commit, `073598196`, is itself a pointer-only commit, against the table's own rule.
  - Task 5 cites "C reference `d82d6761b` (fourth run) (`po-spesh.md`)"; that run is in `po-interlude.md` §4.
  - "Census equal … on four settings": census files exist for the spesh setting only.
  - Task 1's "(3,047 exports)" reads as covering po-f-base too; only po-r-base's list was taken.
- **Open lists.** The Outcome's and E5's lists omit residuals the register keeps open:
  - OB238's review item M2 (`gc_free`/`gc_cleanup` read a dead body with no NULL test; "not ruled");
  - OB225's case of a container spec set after specialisation;
  - OB211's other no-check sites (R7).

  List them, or say there that they are recorded residuals of fixed rows.
- **Wrong roast fetch time.** `po-evidence.md:1138` and `po-interlude.md:620` say "11:59:58". `po-raw/cref5/spectest-roast.txt` says 12:00:05 CET; the commit agrees.

**Other records**
- **`po-interlude.md`**
  - Line 127 says nqp `make test` passed "after each fix from row 5 on". Row 7 (X1, `25405f5d1`) has no `maketest/` in `po-raw/t2/x1/` (confirmed). The plan required `make test` only after a new op, so this is a record over-claim, not a missed check.
  - Line 629: the fifth run's KB load "0.9-1.3" should be 0.9-1.1.
  - Stray `po-raw/t2/dump-after/`: a copy of `ob67-before/` that no record cites.
- **`po-evidence.md`**
  - `attr_s_read` nospesh 0.9855 should be 0.9854, so the Outcome's "str 1.4 to 1.9 %" should start at 1.5.
  - §3.3 names one commit for all three unit runs; `safe` and `dbgh` record `c4ea2526e`. Both are pointer commits, so the library is the same.
  - The marker readings for `po-o-dbgh` and `po-f-base` (§5.1), and cref4/cref5's "po-f-base all C", have no `marker.txt` in the raw data.
  - §5.2's "every list … equal to cstr-d82d6761b's" is too broad: cstr holds four lists.
- **`po-port.md`**
  - The Step 2 line table is at `b28bfe3db`, not the measured `5ee2908fd` (P6opaque.zig 157 lines, port 2663 at that commit).
  - Line 151 "four rows" is stale.
  - R33 is not mentioned, though the Outcome cites it there.
- **`po-spesh.md`**
  - Builds named by commit alone inside the held-back span: lines 83-85, 447, 555-556, 829, 968, 1324, 1486-1487.
  - §10 (line 647) names no build.
  - Citations of `ob-repro/P6O-decont-container/out/` now point at overwritten data; repoint them to `out-8d4f9bac0/` and `out-7eecc5948/`.
  - Header line 8, "no C file … changes in this task", is false for §§11-13.
  - Line 375 "about ten lines" (the marker commit added 75 lines in 7 files); line 1259 over-claims "every selection"; line ~1071 omits `p6_support.zig` from `b0d6c6d90`'s files.
- **`po-base.md`**
  - §8.1 says "not registered here"; it is OB220.
  - §10.2: the "+37" breakdown is 33 + 4, and "most other lines changed their key" is wrong (93 of 332 moved).
  - The line numbers are `f95602a80`'s; say so in the header.
- **`po-prefixes.md`**
  - It stops at the `817a08d33` rebuild and has nothing on the second-pass prefixes at `6ac64ec3b`, nsml and lay at `39730a27e`, or `po-d-base` at `555370bb3`.
  - Its closing line is stale.
  - `po-raw/build.sh` records only `git rev-parse HEAD`, so `builds.tsv` cannot show the held-back line; say so.
- **Untracked files in traces.** 19 zero-byte build logs (`po-raw/po-{c,o}-lay1..8.out`, `po-*-nsml.out`, `po-d-base.out`) and four `ob-repro/KB2-repossession/out-part2-final*` directories. The `evidence*/diff/` outputs are untracked on purpose, per `po-evidence.md:1188`.

**Outside the range, for awareness**
- **`src/jit/x64/emit.dasc:895`** (upstream f7d6a0828, unchanged here): `mov TMP3d, [TMP2d]` for `sp_p6oget_u32` addresses through a 32-bit register, which would truncate a heap pointer above 4 GiB. That the gate's hot uint32 reads passed suggests it is not reached, or that DynASM encodes it harmlessly. It needs a JIT run of a hot `getattr_u` on a uint32 attribute. If it reproduces, it gets registered under the standing rule.
- **`vmarray/elements.zig:44-47`** (unchanged) says the C's bugs "are kept and cited, not fixed". That predates the standing rule; reword it if no live case remains.

---

### The four inconsistencies the docs writer reported
- **OB232 state row:** confirmed stale (I7).
- **`po-spesh.md` §3 "needed nothing":** confirmed (I4).
- **`po-interlude.md` §4 "Four runs" / `d82d6761b`:** confirmed (I3).
- **OB209 and OB203 in no list:** already resolved at HEAD. Both are in the Outcome's "Open after the campaign" (plan 365-366) and in E5's "Registered and not fixed" (spec 739-740). The two lists agree, except that OB61 appears only in the Outcome. The remaining gap is the unlisted residuals named above.

### What I verified
- **Commit hygiene:**
  - All 139 MoarVM and 83 traces commits are authored by ab5tract <ab5tract@raku.org>.
  - Each ends with Co-Authored-By (Fable 5.2 or Opus 5.5) and the Claude-Session line, as its last two lines.
  - No `.superpowers/` path and no `tools/lib/MAST/Ops.rakumod` in any commit of either range.
- **The held-back line:**
  - `build/sources.list` changes only in `555370bb3`, which adds exactly that one line and nothing else.
  - The string appears in no earlier commit; the docs commit `325212caf`, which comes later, quotes it.
  - The working tree is clean apart from `? traces` and the two untracked paths.
- **Allocator rule:** no `MVM_malloc`/`calloc`/`realloc`/`free` call, and no libc allocation, under `src/zig/6model/reprs/`; the only hits are in comments.
- **Names:** new Zig code uses snake_case with explicit names. The only short names are the conventional `tc`, `st`, `mi` and `c`; the only camelCase consts are two function aliases in tests.
- **Comptime documentation:** every comptime construct in the p6opaque files has a doc comment. The one exception is `Ops`, finding I1.
- **NULL table** (`P6opaque.zig:60-131`), re-read field by field against HEAD's C:
  - compose (`P6opaque.c:963-975`, 1029-1036, 1159);
  - the reader (1304-1647: first pass with no allocation; `P6OMAX(n,1)` tables; `auto_viv_values` NULL when the flag is 0; `unbox_slots` only for a taken pair; the end mark with only the class key set; the five tables allocated after the refusals, which free with them still NULL);
  - `free_repr_data` and `gc_free_repr_data` (221-249: no clear of `st->REPR_data`);
  - `gc_mark_repr_data`, `get_boxed_ref`, `get_bigint_offset` and the writer;
  - the exchange (`serialization.c:2861-2931`: a pointer swap only) and `p6opaque_layout_differs` (2702-2730: offsets and flattened STables untested, name maps tested).

  Every row and every "what goes by the table" claim holds; only the 1586-1590 line reference is off by one.

  The Zig reader (`serial.zig:291-488`) follows the same order and NULL-ness.
- **The standing rule:** all 39 OBs (OB201-OB239) were checked against C and Zig at HEAD, and every cited fix hash is in range and touches what it claims.
  - OB225 at every site: the P6int/P6num/P6str/P6opaque C hooks, the P6 family's Zig hooks, `optimize.c`, and Zig `spesh.zig:736`. CPointer, CStruct, MVMHash, NativeRef, VMArray, P6bigint, CStr, `jit/graph.c`, args/disp and `optimize_decont` were all checked; none lowers a container decont.
  - OB234/237/238: every C, interpreter and x64-JIT reader of a live P6bigint body does one acquire load; every writer goes through the release store. The only Zig readers, `spesh.zig:581` and `dump.zig:192`, use `loadBigIntegerBody`; no Zig code writes a body. No same-thread use-after-free from freeing at once.
  - OB239: no partial fix. The only `.expr` changes in the range are isrwcont and the removal of the `sp_p6oget_bi` template.
- **C as a whole:**
  - No `MVM_OP_*` number changed; ops 974-976 are appended; `MVM_op_counts` is 977.
  - The M10 real_data hop in the interpreter and the JIT.
  - OB67/R24, OB81/R23, OB221-223, X2/X5/X6/X8, OB216's concrete checks.
  - OB235 is cleared on success, saved and restored by the nested runloop, and freed after `run_handler`.
  - The dump fixes; zigimpl/build.zig/Configure.pl.
- **Zig as a whole:**
  - Every vtable function's messages, throw order, R7/R8 handling, GC hooks, serialization format, `copy_to` and `change_type` match HEAD's C.
  - The hook matches arm by arm: comments byte for byte, `%ld` reproduced, the decline on a known negative big value (R14), `box_n` limited to 64-bit P6num.
  - The dump matches the C's format with the OB228-OB231 fixes.
  - R35's 64-bit asserts are in place.
  - E3's gating, the marker and `expectLinkedTableAsSelected` in all five REPRs' table tests.
  - No test pins a bug's behaviour.
- **Records:**
  - Both gate passes recomputed from `po-raw/`: exports 3050/3051/3052/2476; units 411/423 and 415/427; oracle 8/8; `make test` lists; spectest medians 1.010 and RSS 1.005, with identical lists; cleanup 240/240; ASan; valgrind including H1; every median and ratio of the instructions table (range 0.981-1.038); every layouts row; exactly six RSS intervals below 1.
  - All five C reference runs (walls, RSS, lists, KB rows, `make test`).
  - Task 4/5/6 counts: repr-test 221/221, the 1952 bytes, export counts, line tables.
  - b6250b905..f9781d4a8 is exactly 18 commits.
  - The cross-record export and repr-test sequences agree.
  - What could not be checked: the `coredumpctl` SIGSEGV times and some unkept scratch runs, which have no raw files.
- **Docs:**
  - `docs/zig-build.md` checked against the code: the option table; OB232's build shape; the marker and its five nulls; root.zig's refusal of a selected REPR without a field; the `DEBUG_HELPERS` and `--debug` pass-through; the four `dump_tests`; `marker.py`; the `_Static_assert` in `P6bigint.h`; the cost figures (0.966-1.032, the 1.5 % RSS case).
  - `tools/bench/repr/README.md`: the `--ops=p6opaque` behaviour against `spesh-census.py`; the `uint.negative` results against `po-raw/base`; the run times against §5.3; `po-base.md` §10.5.
  - I found nothing inaccurate in either.

### Needs a run to confirm
- I2: a v23 fixture with a uint box target.
- Whether translate-c exposes `MVM_6model_container_decont_is_a_fetch`.
- The `emit.dasc:895` aside.
- All runtime claims (OB238's race, OB225/233(a) effects, OB232's link, the ASan and LSan results for OB234/235) are taken from the records; only their code was checked here.

---

## Documentation review: the P6opaque Zig port's comptime constructs

I read only `src/zig/6model/reprs/P6opaque.zig` and the ten files under `src/zig/6model/reprs/p6opaque/`. I opened no imported file. Three imported generics stay partly unanswered from these files' text alone: `repr.Ops`, `shared.exportSymbols` and `moar.rootN`. Each gap is listed as a finding below.

Overall the documentation is good. Almost every comptime construct has a "Generates ..." comment, and most of them are correct and enough on their own. There is one Important finding (F1, an allocator claim in compose.zig that is wrong) and 17 Minor ones.

### Construct list

Each entry gives what the construct produces, then the verdict on its comment: does one exist, is it correct, is it enough.

**P6opaque.zig**
- **:152 `Source`**
  - Produces: a type whose `get()` returns `moar.mvm_allocator`. It is passed to every `comptime Source` parameter and generates nothing itself.
  - Comment: yes, correct, enough. Why the port is generic over it at all is unclear (F2).
- **:160 `opaque_table.Repr(Source).table`**
  - Produces: one instantiation of `Repr`, which is a namespace holding `declaration` and `table: MVMREPROps = repr.Ops(declaration)` in static storage. The pointer to that table is what gets exported.
  - Comment: yes, correct. The rules `repr.Ops` follows are not stated anywhere here (F5).
- **:178 `exports`**
  - Produces: a comptime tuple of 7 pairs (symbol name, function pointer).
  - Comment: yes. "The other five" is confusing (F14).
- **:190 `comptime { shared.exportSymbols(...) }`**
  - Produces: 7 `@export`s under the header's names. A "check" against the header happens. Visibility depends on lto, which I only inferred from dump.zig.
  - Comment: yes, but not enough (F3).

**table.zig**
- **:39 `Repr(comptime Source)`**
  - Produces, per Source: a struct with `declaration` and `table`.
  - Four slot functions are generated per Source:
    - `compose`, via `Compose(Source)`
    - `deserialize_repr_data`, via `ReprDataReader(Source)`
    - `gc_free` and `gc_free_repr_data`, via `Frees(Source)`
  - `type_object_for` is generated per table.
  - Comment: yes, correct, enough. I checked every claim against the code.
- **:57 `declaration`**
  - Produces: a comptime struct that `repr.Ops` reads by reflection. It holds the name, the ID, and the slots under the C names, with nested `attr_funcs`, `box_funcs`, `pos_funcs` and `ass_funcs`.
  - Comment: yes. Partly unanswerable (F4, F5).
- **:64 `body.typeObjectFor(&table)`**
  - Produces: a comptime self-reference to the table.
  - Comment: yes, correct.
- **:127 `repr.Ops(declaration)`**
  - Produces: a comptime-built `MVMREPROps` value.
  - Comment: yes. Defaults and errors for undeclared slots are not covered (F5).

**layout.zig**
- **:65 comptime assert block**
  - Produces no code. It gives compile errors unless:
    - the body is one pointer at offset 0, right after the `MVMObject` header;
    - `attribute_offsets` is `u16*`, `initialize_slots` is `i16*`, `unbox_slots` is `u16*`, and `NameMap.slots` is `u16*`;
    - `storage_spec` is held by value;
    - pointers are 8 bytes and 64 bits.
  - Comment: yes, but it overclaims and leaves things out (F6).
- **:91 `requireReprData(st, comptime function)`**
  - Produces: inline code at each of about 25 sites, namely the unwrap plus the comptime message `"P6opaque <function>: no REPR data"`.
  - Comment: yes, correct, enough.
- **:114–116 comptime asserts in `loadBigIntegerBody`**
  - Produces: compile errors unless `MVMP6bigintBody` is 8 bytes, the same size as `usize`, with `u` at offset 0.
  - Comment: covered by the function's doc. Enough.
- **:220 `box_slot_kinds`**
  - Produces: a 4-entry comptime table of (field, name, primitive):
    - int → `BP_INT`
    - uint → `BP_UINT64`
    - num → `BP_NUM`
    - str → `BP_STR`
  - Comment: yes, correct, enough. The "native int" and "int box" message forms are both verified.
- **:282 `allocZeroed(comptime T, count)`**
  - Produces: an inline call, per site, of `moar.allocZeroed(count*@sizeOf(T))`, cast to `[*]T`.
  - Comment: yes, correct.
- **:295 `freeBlock(allocator, block: anytype)`**
  - Produces: per pointer type, a cast to bytes and `rawFree(bytes[0..0], .@"1", …)`. Null does nothing.
  - Comment: yes. One claim is inaccurate (F7).
- **:316 `Blocks(comptime Source)`**
  - Produces, per Source: `alloc`, `free`, `unboxSlots` and `freeReprData`.
    - `alloc` gets one copy per element type: `u16`, `i16`, `[*c]MVMSTable`, `Obj`, `NameMap` and `[*c]MVMString`.
    - `free` gets one copy per pointer type.
  - `Frees`, `Compose` and `ReprDataReader` all share this one instantiation.
  - Comment: yes, with a namespace sketch. Correct and enough.

**body.zig**
- **:30 `typeObjectFor(comptime this_repr)`**
  - Produces: one `callconv(.c)` function per table, with the table's address baked in.
  - Comment: yes, correct.
- **:139 `Frees(comptime Source)`**
  - Produces: `gcFree` and `gcFreeReprData` per Source.
  - Comment: yes, correct.

**compose.zig**
- **:45 `Compose(comptime Source)`**
  - Produces: one `compose` per Source.
  - Comment: yes, but wrong about which allocator makes the tables (F1).
- **:89 `@splat(-1)` of length `box_slot_kinds.len`**
  - Produces: a local array of four entries.
  - Comment: yes.
- **:159 `inline for` over `box_slot_kinds`**
  - Produces: four unrolled compare-and-refuse blocks. Each has a comptime message, `"Duplicate box_target for native int|uint|num|str: …"`.
  - Comment: yes, correct, enough.
- **:233 `inline for` with `@field` stores**
  - Produces: four stores, into `unbox_int_slot` through `unbox_str_slot`.
  - Comment: yes, correct.
- **`"…" ++ c.PRId64 ++ "…"` format strings** (compose, serial and dump)
  - Produces: comptime format literals with the platform's printf length modifier.
  - Comment: none. It is a standard idiom, so not a finding, except the nit at compose.zig:184 (F18).

**serial.zig**
- **:259 `delegate_slot_kinds`**
  - Produces: a 2-entry comptime table: (`pos_del_slot`, "positional delegate") and (`ass_del_slot`, "associative delegate").
  - Comment: yes. It does not say the table is unrolled (F17).
- **:268 `ReprDataReader(comptime Source)`**
  - Produces: one `deserializeReprData` per Source.
  - Comment: yes. It has the same small allocator inaccuracy as F1.
- **:411 `inline for` over `box_slot_kinds`**
  - Produces: four checks. Each has a comptime name, "int box" through "str box", reads its own field, and compares against its primitive.
  - Comment: yes, correct.
- **:430 `inline for` over `delegate_slot_kinds`**
  - Produces: two checks.
  - Comment: yes ("as above").

**delegate.zig**
- **:87 `positionalDelegate(comptime function)`**
  - Produces: inline code per site, at `at_pos`, `bind_pos`, `set_elems`, `push`, `pop`, `unshift`, `shift` and `osplice`, with that name in the panic.
  - Comment: yes, correct.
- **:95 `associativeDelegate`**
  - Produces: the same, per site, at `at_key`, `bind_key`, `exists_key` and `delete_key`.
  - Comment: yes.

**spesh.zig**
- **:97 the `Access` enum and its three inline functions on `comptime access`**
  - Produces constants:

    | | object | handle | name |
    |---|---|---|---|
    | get | 1 | 2 | 3 |
    | bind | 0 | 1 | 2 |

  - Comment: yes, correct. I checked it against the operand layouts the comment gives.
- **:175 `knownAttribute`** and **:190 `dropNameAndHandle`**
  - Produces: two copies each, one for get and one for bind.
  - Comment: yes.
- **:209 `referenceAttribute(comptime access)`**
  - Produces: two copies. The `switch (access)` is pruned to a single arm in each.
  - Comment: yes, correct. The vc/vt and mixin choice was verified.
- **:243–307 `Native`, `NativeArm` and `nativeArm(comptime access, comptime native)`**
  - Produces: eight comptime records.
    - Opcodes come from `@field(c, "MVM_OP_sp_p6o" ++ verb ++ "_" ++ letter [++ "32"])`.
    - The REPR ID is P6int, P6num or P6str.
    - `asks_width` is false only for str.
    - `comments_before_deciding` is true only for get int and get uint.
  - Comment: yes. The table in the comment matches the code row for row. The text says "ten arms", though (F8).
- **:317 `nativeAttribute(comptime access, comptime native)`**
  - Produces: eight copies, with `comptime nativeArm` folded in and `if (access == .bind)` pruned.
  - Comment: yes, correct.
- **:372 `soleBoxTarget(comptime slot_field)`**
  - Produces: inline copies for `unbox_int_slot`, `unbox_uint_slot`, `unbox_num_slot` and `unbox_str_slot`.
  - Comment: yes.
- **:391 `bigIntegerBoxOp(comptime signedness)`**
  - Produces: two functions. Each picks between its plain form and its `_ic` form: `sp_fastbox_bi` or `sp_fastbox_bi_ic`, and `sp_fastbox_bu` or `sp_fastbox_bu_ic`.
  - Comment: yes, correct.
- **:420 `boxBigInteger(comptime signedness)`**
  - Produces: two copies. A tuple destructure fixes the slot field and the comment text for each.
  - Comment: yes, correct. The six operands were verified.
- **:450 and :470 `StoredNative` and `boxNative(comptime native)`**
  - Produces two copies:
    - num: `unbox_num_slot`, `sp_bind_n`, and a check for a 64-bit P6num;
    - str: `unbox_str_slot`, `sp_bind_s_nowb`, and the value-facts lookup.
  - Comment: yes, correct. The operand shuffle was verified.
- **:577 `bigIntegerUnboxDecision(comptime signedness)`**
  - Produces: two copies.
  - Comment: yes, correct for every fold, decline and emit case.
- **:622 `unboxBigInteger(comptime signedness)`**
  - Produces two copies:
    - signed: `unbox_int_slot` and `sp_p6oget_bi`, with `get_and_use_facts` called up front;
    - unsigned: `unbox_uint_slot` and `sp_p6oget_bu`, with `get_facts` plus `use_facts` only where it rewrites.
  - Comment: yes, correct.
- **:737 the opcode switch**
  - Produces: dispatch to the instantiations above.
  - Comment: yes, in the module header.

**dump.zig**
- **:282 comptime `@export`**
  - Produces: `dumpP6opaque` exported as `MVM_dump_p6opaque`. It is skipped when `builtin.is_test`, and its visibility is protected under lto.
  - Comment: yes, correct. The reason for "protected" is deferred to gc/worklist.zig (F16).

### Findings

**F1 (Important). compose.zig:42–44**
- The comment says "whose tables are blocks of `layout.Blocks(Source)`". That is wrong for four of them: the ReprData block (:217), `flattened_stables`, `auto_viv_values` and the name map (:222–226) all come from `layout.allocZeroed`, which is the VM's allocator whatever `Source` is.
- All of them are freed through `Source`, though. A reader would believe a different Source works for compose.
- serial.zig:264–267 has the same flaw, but only for the ReprData block (:291).
- Suggested text: "`Compose(Source).compose` is the function of the vtable's `compose` slot. The tables it allocates unzeroed are blocks of `layout.Blocks(Source)`. The REPR data block and the tables the C callocs (`flattened_stables`, `auto_viv_values`, the name map) come from `layout.allocZeroed`, the VM's allocator. All of them are freed through `Source`, which is why `Source` must hand out the VM's allocator. Generates that one function per `Source`."

**F2 (Minor). table.zig:19–24 and P6opaque.zig:151**
- No comment says why the REPR is generic over `Source` when every Source must return the VM's allocator, and both callers pass the same one.
- Suggestion: add one sentence giving the reason for the parameter.

**F3 (Minor). P6opaque.zig:188–189**
- From the text alone I cannot tell:
  - what `exportSymbols` checks, and what happens on a mismatch;
  - what the `"P6opaque.zig"` argument is for;
  - what `lto` does.
- Suggested text: "Generates, per entry, `@export(fn, .{ .name = symbol, .visibility = protected under -Dlto, else default })` after a compile-time check that the function's type equals the translate-c type of the header's declaration (a mismatch is a compile error naming this file)." Adjust this to whatever shared.zig really does.

**F4 (Minor). table.zig:49–52**
- "The five after them are not declared and get those defaults" has two problems: the five slots are not named, and "those defaults" could mean either the plain defaults or the NO_MULTIDIM ones.
- Suggestion: name the five slots, and say "get `repr.Ops`'s plain defaults".

**F5 (Minor). table.zig:43–47**
- The general rule of `repr.Ops` is not stated:
  - whether a misspelled slot name is a compile error;
  - which undeclared slots get defaults and which get null;
  - why some slots hold `&c.MVM_...` while others hold a bare function.
- Suggestion: one sentence covering each of these.

**F6 (Minor). layout.zig:60–64**
- "The three slot lists and the slot fields are 16 bits" overclaims. Only `initialize_slots` is asserted among the slot lists, and no `unbox_*_slot` or `*_del_slot` field is asserted.
- The 64-bit pointer assert at :75 is not mentioned at all.
- Suggestion: say exactly what is asserted, and add "pointers are 8 bytes (a 32-bit build does not compile)".

**F7 (Minor). layout.zig:286–292**
- "The one free of the P6opaque files" is not true. `body.zig:226` uses `moar.freeAtSafepoint`, and dump.zig uses `clearAndFree`.
- The comment also does not say that the alignment `.@"1"` is not the block's real alignment.
- Suggested text: "The one immediate free of a raw block (a replaced body another thread may read goes to `moar.freeAtSafepoint`). The length (0) and alignment (1) passed are not the block's; the VM's allocator ignores both."

**F8 (Minor). spesh.zig:263–264**
- The comment says "ten arms that differ in what this returns", but the function returns eight distinct records, matching the table's eight rows.
- Suggestion: correct the count, or map the C's ten arms onto the eight rows.

**F9 (Minor). compose.zig:109–110**
- "The class key is read in the second pass" sits right next to a line that reads the key, so the line looks dead.
- Suggested text: "Stored by the second pass; read here too so that a throw from the read comes in this pass, before anything is allocated."

**F10 (Minor). P6opaque.zig:117–122**
- The list of code that tests `auto_viv_values` leaves out the specialiser's `getattr_o` arm (spesh.zig:217).
- Suggestion: add "and the specialiser's `getattr_o` arm".

**F11 (Minor). `orelse moar.nullDeref(0)`**
- It appears in body.zig at 59, 77, 104, 155 and 326, in attrs.zig at 89, 136 and 172, in delegate.zig:75, and in serial.zig:513.
- Nothing in these files says what it does, what the 0 means, or why other sites use `.?` instead.
- Suggestion: add a single note, for example in the layout.zig header.

**F12 (Minor). serial.zig:78**
- `MVM_gc_allocate_gen2_default_clear` before the throw has no comment.
- Suggestion: say that the serializer allocates in gen2 while it runs, and that a throw must clear that first, as the C does (if that is the reason).

**F13 (Minor). compose.zig:331–332 and serial.zig:484–488**
- What `shared.noteTypeUsed`'s mark is for, and who reads it, is not stated.
- Suggestion: one sentence on its consumer.

**F14 (Minor). P6opaque.zig:173–177**
- "The other five" follows a sentence that names only one of the seven symbols.
- Suggestion: "`MVMP6opaque_initialize` hands out the table; `MVM_P6opaque_at_pos` is …; the other five …".

**F15 (Minor). Throughout**
- References to rulings (R7, R8, R14), to "the twin tests", and to "the census of tools/bench/repr" mean nothing to a new reader.
- Most places restate the content, so the harm is small.

**F16 (Minor). dump.zig:277–279 and P6opaque.zig:191**
- Why the exports are protected under lto is deferred to gc/worklist.zig.
- Suggestion: a half-sentence giving the reason inline.

**F17 (Minor). serial.zig:258**
- The comment does not say the table is unrolled over.
- Suggested text: "… The loop over it is unrolled (`inline for`), so each iteration reads its own field."

**F18 (nit). compose.zig:184**
- There is a trailing `++ ""` concatenation.

### Unclear non-comptime code

- **F11, F12, F13 and F9** above.
- **The `waste` arrays** (body.zig:255; attrs.zig:26, 33, 167 and 285): nothing says that `MVM_exception_throw_adhoc_free` frees this null-ended list of C strings before it throws.

### Naming

- **camelCase:** there are no camelCase variables. A grep found none.
- **Less explicit snake_case names:**
  - `waste` → `strings_to_free`
  - in compose.zig:
    - `str_avc`, `str_ass_del`, `str_pos_del` (:52–56) → `str_auto_viv_container`, `str_associative_delegate`, `str_positional_delegate`
    - the local `mi` (:84) → `multiple_inheritance`
    - `info` (:65) → `attribute_protocol`
    - `type_obj` (:283) → `class_key`
    - `cur_type` (:274) → `class_index`; it indexes classes, so the current name misleads
    - `cur_obj_attr` → `num_object_attributes`
    - `cur_init_slot`, `cur_mark_slot`, `cur_cleanup_slot`, which differ from serial.zig's `cur_initialize_slot` and `cur_gc_mark_slot`
  - in body.zig: `old` and `new` (:210, :217) → `old_body_bytes`, `new_body`; `src` and `dest` (:70)
  - layout.zig:188 `past` → `bytes_past_alignment`
  - attrs.zig:31 `kind_desc` → `kind_name`
  - attrs.zig `result_reg` and `value_reg` → `result_register`, `value_register`
  - `name_cstr` and `c_name` → `encoded_name`
  - `orig_operands` → `original_operands`
  - spesh.zig:584 `big` → `big_integer`, as in dump.zig
  - `spec` → `storage_spec`, as in dump.zig
  - layout.zig:220, the field `native`, which holds a name → `native_name`
- **`tc` and `st`:** these are MoarVM-wide conventions and acceptable.

All of these are in `/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM/src/zig/6model/reprs/`.

---

## Scoped re-review, Task 8 Step 4: `bf860f1c5..ecd9a58e0` (traces `58b40c01..8770a75d`)

**Verdict:** the code waves are correct and the records agree with the raw data. I found no Critical finding. There is one Important finding: `docs/zig-build.md` was not updated after the waves, and it now contradicts the code and the records. There are five Minor findings. Once the docs are fixed, Step 4 can close.

### Critical
None.

### Important

**I-1. `docs/zig-build.md` is stale after the waves.** No commit in the range touches `docs/` or `tools/`.
- **:1014-1016** says "Declaring `null` empties a slot that has a default, as MVMContinuation.c's `elems` and P6opaque.c's `ass_funcs.get_value_storage_spec` are NULL in C". Since `d66b807a7` (OB240) this is false about the code at HEAD.
  - Suggested fix: name P6opaque's `get_value_storage_spec` only, as `repr.zig`'s file comment does now.
- **:1403-1415**, the list of what the port found later, stops at OB238. It also names "the C reference `817a08d33`", but the C reference is now `e35468d15` (po-interlude §4, Errata E7, the plan's Outcome).
  - Suggested fix: add OB240-OB243 and `MIN_VERSION` 24, and name `e35468d15`.
- **:1528-1537** (the evidence paragraph) still describes only §5. It says "AddressSanitizer on the control"; §7 has since run ASan on both sides at the final tree.
  - Suggested fix: add one sentence for §7.
- What still agrees: 3,050 exports (and 3,051 / 3,052) match the code. No `MIN_VERSION`, format-version or unit-test counts appear in either doc. `tools/bench/repr/README.md` needs no change.

### Minor

**M-1. The order of refusals in po-evidence §6.7 does not match the code.** The list puts "OB243's two" before `read_object_table_entry`. In `serialization.c` (3783-3809) the row-concreteness refusal (OB243 b) needs the read and comes after it. The real order is: slot range, install or unexpected object, type object in slot, the read, row of a type object, OB241, `change_type`.
- The demand-path comment at `serialization.c:3451-3455` ("still run change_type, the body clear, and the worklist add") also leaves out the refusals the main loop now makes.

**M-2. On a refusal, `install_object_repos` has already re-homed the target, and the register does not say so.**
- For an empty slot it runs before every new refusal. It sets the object's SC and index to the failing context and pushes the backup onto `repo_conflicts`. After a refused load, the dependency's object stays claimed by a context whose reader is gone.
- This is not new: the old P6opaque `change_type` refusal did the same. `e35468d15`'s message mentions the backup, but OB242's open row (cfix-open-bugs) records only the "cleared" state.
- Suggested fixes:
  - add this to OB242's open row; or
  - split the locate step out of `install_object_repos`, so that the refusals come before the re-homing.
- Another shape for the list in OB242's row: the OB241 and OB243 tests (type object in the slot, no `change_type`, row concreteness) could join the existing pre-pass `refuse_young_repossession_targets`, which runs before any row is cleared. That would close the `later-row` repro for refusals of those kinds, where the dependency's slot is already filled.

**M-3. Errata E4 is incomplete.** It names `a3d188b9d` as the only `repr.zig` change beyond `ZigReprOps`. `a24d8401c` also changed `repr.zig`'s file comment (the MVMContinuation line). Comment only, but the plan says to report any `repr.zig` change.

**M-4. Errata E5 calls OB238's M2 "Not registered".** The OB238 row in `cfix-open-bugs.md` carries it under "Left: ... the first review's M2, known and not ruled". Suggest "registered in OB238's row, not ruled".

**M-5. §7.8 says too much about the unit rows.** It says the rows not repeated "hold from the fix waves' checks at d248b4d82 or at an earlier commit of the same Zig". But the `-Doptimize=safe` and `-Ddebug-helpers` unit runs last ran at `bce81db8a` (§6.3). That was before the six new unit rows and before the `serialization.c` changes. Either say so in §7.8, or re-run those two selections at `d248b4d82`.

Optional: no unit row covers a successful repossession that changes the type to a larger mixin through the reordered path. On that path `gc_free` now runs under the new STable, on the replaced body that `change_type` made. `mixin-taken.nqp` covers it (the same output before and after, on both prefixes), along with the spectest and `make test`. So this is a suggestion only.

### What I verified

**1. The review's findings and the comprehension findings.**
- I1 is fixed (`a3d188b9d`: `Ops` has its own doc comment again).
- I2 is fixed as ruled (`MIN_VERSION` 24).
- I3-I7: `5cca5901` covers po-interlude §4, po-spesh's `repr.zig` wording and "seven" log lines, the cost wording (2-10 points, 12.7 %), and OB232's state.
- Comprehension F1-F18, the comment on the `waste` list, and every name in the naming list: each one checked at HEAD and fixed. No old names are left.

**2. The new C.**
- `repossess`: every refusal goes through `fail_deserialize(tc, NULL, reader, ...)`, the same path as the refusals that were already there. The reader is freed, `sc->body->sr` is set to NULL, and the `allocate_in_gen2` count is restored by the reader entries.
- `orig_obj` is in gen2 (the OB121 pre-pass, or a demand that allocates in gen2). STables are gen2. P6opaque's `change_type` makes no GC-heap allocation on a successful path (`allocate_replaced_body` is `MVM_calloc`; P6bigint's `initialize` stores only). So there is no unrooted-local hazard. The STable read was already done while `orig_obj` was live before these changes.
- Calling `change_type` before `gc_free` is sound:
  - `gc_free` then uses the new type's cleanup slots on the replaced body;
  - `allocate_replaced_body` copies the `mp_int` pointers and frees the old block as bytes;
  - the memset clears `replaced`;
  - `deserialize` allocates the body again.
  - It also stops the `initialize` of new slots from leaking.
- The row flag is read correctly: `packed & OBJECTS_TABLE_ENTRY_IS_CONCRETE` (0x80000000) into an `MVMint32`, which is nonzero. This is the same pattern as `stub_object`.
- Owners in `owned_objects` are always concrete (`current_object` is set only for concrete objects), so the OB243 refusal cannot refuse a legitimate row.
- `MIN_VERSION`: at `bf860f1c5` the only version tests were CPointer.c:90 and P6opaque.c 1234, 1370 and 1461, all removed. None remain anywhere under `src`. The Zig test constants are all 24. `MVM_serialization_read_int64` has no caller and stays exported.
- `MVMContinuation.c` now uses `MVM_REPR_DEFAULT_ELEMS`. Of the 47 tables, only P6opaque's `get_value_storage_spec` is still NULL among the slots that have a default function, and nothing calls it. 46 of 47 tables leave `change_type` NULL. The interpreter's two rebless ops and the x64 `sp_rebless` (emit.dasc 3414-3416) all test the slot.

**3. Zig.**
- The non-comment lines of `bce81db8a` are pure renames, the dropped `++ ""`, the removed unused `std` imports, the stronger compile-time asserts, and a test helper that reads through `loadBigIntegerBody`.
- `decontIsAFetch` now calls the static inline C function, which has the same switch.
- `5bb5ebb22`: `orelse moar.nullDeref(0)` (which never returns) replaces `.?`. No `.?` is left on a slot that may be NULL.
- I spot-checked about 25 line citations in `P6opaque.c` and `P6opaque.h` at HEAD (box, delegate, layout, body, serial, spesh inner arms, table 2765-2834, dump 2982-3133, P6opaque.h 109-112, 1582-1586, 2580/2586, 2598/2670). All are exact, and `P6opaque.c` has not changed since `bce81db8a`.
- Every comment I checked is accurate against the code, including the "eight arms" and the callers of `MVM_p6bigint_get_uint64`.

**4. Unit rows.**
- Each row tests what it claims, and every case that crashed before its fix runs in a forked child (`childRun`).
- `repr_ops_test` needs no fork, and its count of 38 slots per table is right.
- The red runs in the raw data agree: 411/426 with 3 failing, 414/427 with 1, 415/429 with 2.

**5. Records.** I re-derived all of these from the raw files and they match:
- the §7.4 medians and ratios (0.999 wall, 1.001 RSS), and the cref6 ones (1.010, 1.009);
- peak memory (6.02-6.27 GB and 5.87-6.15 GB);
- the spectest lists from evidence3 and the make-test lists, which are byte-identical to cref6's `po-b-base` lists;
- cref7's KB rows (0 differing lines; `po-b-base` identical to the sixth run);
- the cleanup runs (240 of 240);
- the unit counts: 411/423 → 414/426 → 415/427 → 417/429;
- the OB240 repro (48 of 48: 8 cases × 2 settings × 3 prefixes);
- the OB241 repro (20 of 20 before, 36 of 36 after);
- the OB242 and OB243 tallies (`holder` 139 → 0, `later-row` 139 both before and after; type objects 16 crashes and 4 refusals → 20 of 20 refused; mixin output the same before and after);
- the register's line citations at the commits they name.

The Errata, the Outcome and the register agree on the open lists, apart from M-4.

**6. Commit hygiene.** All 20 MoarVM commits and all 8 traces commits are authored and committed by ab5tract <ab5tract@raku.org>. Each has the Co-Authored-By line and the exact Claude-Session line. None touches `.superpowers/` or `tools/lib/MAST/Ops.rakumod`. Each pointer commit's subject names the traces commit it points at.

**7. Docs.** See I-1. Everything else agrees with the code.

### Files
- /home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM/docs/zig-build.md (lines 1014-1016, 1403-1415, 1528-1537)
- /home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM/src/6model/serialization.c (3451-3455, 3740-3830)
- /home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM/traces/llm/bench/po-evidence.md (§6.7 refusal list, §7.8)
- /home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM/traces/llm/specs/2026-12-11-zig-p6opaque-repr-design.md (E4, E5's last paragraph)
- /home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM/traces/llm/bench/cfix-open-bugs.md (OB242's state row)

---

## Disposition

How each finding of the three reviews was closed, as of Task 8 Step 5 (2026-12-17). MoarVM commits are on
`zig-p6opaque`; traces commits are in `traces/`. "Fixed" names the commit; "ruled" gives the author's ruling;
"recorded" says where the finding is kept without a change. The author's rulings in Task 8, all 2026-12-16
but the last:

- I2: raise `MIN_VERSION` to 24;
- the u32 JIT (the whole-branch review's aside on `emit.dasc:895`): probe, fix if real; it was not real;
- `5bb5ebb22` (the code wave's change beyond the listed findings): keep, fix the C too (OB240);
- OB241: reproduce, then fix the C; then, on the fix, the move of the STable read before the clear accepted;
- OB242 and OB243: fix both in the C;
- OB242's remainder: register it as open (2026-12-17).

### The whole-branch review (Step 2)

Important:

| Finding | Disposition |
|---|---|
| I1 `Ops` lost its doc comment to `ZigReprOps` | fixed, `a3d188b9d` (no code); Errata E4 |
| I2 the X5 check refuses a version-23 row with an unsigned P6int int box target | ruled: `MIN_VERSION` 24. Fixed, `52b1f16cd` (C: the constant, P6opaque.c's version tests, CPointer.c's arm below 19), `7bf7c1154` (the Zig mirror in `serial.zig`); a version-23 file is now refused with the range message; every bytecode file found here is version 24 (`po-evidence.md` 6.1). The v23 fixture the review asked for is moot: no version-23 row is read |
| I3 `po-interlude.md` section 4's opening stale | fixed, traces `5cca5901` (five runs, `817a08d33`); later brought on to the sixth and seventh runs with their records (C reference `e35468d15`) |
| I4 `po-spesh.md` says `repr.zig` needed nothing | fixed, traces `5cca5901` ("nothing for the hook; the marker added `ZigReprOps`") |
| I5 the cost summary's interval widths and the unpadded pair's 16 % | fixed, traces `5cca5901` (2 to 10 points; 16 % from parity, 12.7 % from the row's layouts mean), in `po-evidence.md` 5.12 and the plan's Outcome |
| I6 "nine lines" should be seven | fixed, traces `5cca5901` (`po-spesh.md` section 9, by a diff of the kept outputs) |
| I7 OB232's state row stale | fixed, traces `5cca5901` (shape accepted by the author 2026-12-15) |

Minor, code and comments:

| Finding | Disposition |
|---|---|
| stale C line citations in the Zig | fixed, `bce81db8a` (every range at that commit's numbering, and a range inside the hook or the reader names its function); the re-review spot-checked about 25 and found them exact |
| unused `std` imports in five files | fixed, `bce81db8a` |
| `decontIsAFetch` copies `MVM_6model_container_decont_is_a_fetch` | fixed, `bce81db8a` (translate-c hands the static inline function over; the Zig calls it) |
| the deliberate copies of open bugs not marked | fixed, `bce81db8a` (`delegate.zig` points at OB203/R20, `serial.zig` at OB209) |
| `printBigIntegerOf` reads a body field by field | fixed, `bce81db8a` (through `layout.loadBigIntegerBody`) |
| `P6bigint.c`'s comment on `MVM_p6bigint_get_uint64`'s callers | fixed, `b169c3420` (comment only) |
| `tc->serialization_writer` overwritten, not saved and restored, by a nested serialize | recorded: not registered, not ruled (Errata E5, the Outcome's "Open after the campaign"); no nested path found |
| `MVM_serialization_unwind_writer` does not lower `allocate_in_gen2` | recorded: it is OB74/OB209, registered and open; no change |
| the `_bu` arms unreachable | fixed, `b169c3420` (the C hook's arms say so, kept by R4) and `bce81db8a` (the Zig's) |

Minor, spec and plan text, and the other records: every item fixed in traces `5cca5901`, checked against
`po-raw/` and git before the text changed:

- E5's OB222 row (the check is in `NativeRef.c` and covers both VMArrays); OB225's commits split into C, Zig
  and tests; the revert pairs as git shows them; the Outcome's rows (Task 1's pointer-only commit, Task 5's
  C reference in `po-interlude.md` section 4, the census of the spesh runs only, `po-r-base`'s 3,047); the
  open lists (OB238's M2, OB225's late container spec, OB211's other sites); the roast fetch time
  (12:00:05 CET);
- `po-interlude.md`: row 7 (X1) has no `maketest/` record, said so; the fifth run's KB load 0.9-1.1;
  `po-raw/t2/dump-after/` removed (byte-identical to `ob67-before/`, cited by nothing);
- `po-evidence.md`: `attr_s_read` 0.9854 (and "str 1.5 to 1.9 %"); 3.3's commits per directory
  (`aa674b11a` for `four/`, `c4ea2526e` for `safe/` and `dbgh/`); the marker readings that were not saved
  said so; 5.2's comparison with `cstr-d82d6761b` narrowed to the four lists it holds;
- `po-port.md`: the line table at `b28bfe3db`; "four rows" brought up to date; R33 named;
- `po-spesh.md`: the held-back line named beside every build inside its span; section 10's build named; the
  `out/` citations repointed to the kept `out-<commit>/` directories; the header's "no C file changes"
  limited to sections 1-8; "about ten lines" against the 75 that were built; "every selection" narrowed to
  the three prefixes; `p6_support.zig` named among `b0d6c6d90`'s files;
- `po-base.md`: 8.1 names OB220 (R25); 10.2's +37 is 33 + 4, and 93 of the 332 old lines changed a line
  number; the header's line numbers: sections 1-9 cite `4af5a87b0`, section 10 `f95602a80` (the finding said
  `f95602a80` for all; the header states the split);
- `po-prefixes.md`: every prefix since the second pass, and that `builds.tsv` cannot show the held-back line;
- untracked files: the zero-byte build logs deleted (they were never tracked); the four
  `ob-repro/KB2-repossession/out-part2-final*` directories and the `evidence*/diff/` outputs stay untracked on
  purpose and are never committed.

Outside the range:

| Finding | Disposition |
|---|---|
| `emit.dasc:895` `mov TMP3d, [TMP2d]` | ruled: probe, fix if real. Not real: DynASM emits `44 8b 02` (`mov r8d, [rdx]`, a 32-bit read through the 64-bit pointer), no `67` prefix; a JIT run above 4 GiB reads the right values on both sides (`po-evidence.md` 6.2). No change, no OB row |
| `vmarray/elements.zig` says the C's bugs are kept | fixed, `bce81db8a` (it states the standing rule) |

The docs writer's four inconsistencies: three are I3, I4 and I7 above; OB209 and OB203 were already in both
open lists. "Needs a run": I2's fixture is moot under the ruling; translate-c does expose
`MVM_6model_container_decont_is_a_fetch` (`bce81db8a` builds and its unit tests pass); the `emit.dasc` aside
was probed (above).

Found by the code wave beyond the listed findings, and what followed from it:

| Finding | Disposition |
|---|---|
| `5bb5ebb22`: `elems` through another REPR's table is a slot MVMContinuation.c left NULL | ruled: keep the Zig's fault, fix the C too. OB240 fixed, `d66b807a7` (`MVM_REPR_DEFAULT_ELEMS`), the Zig comments and three unit rows `a24d8401c` (`po-evidence.md` 6.5) |
| OB241 (OB240's survey): `repossess` calls `change_type` through a slot 46 of 47 tables leave NULL | ruled: reproduce, then fix the C; the move accepted. Reproduced (SIGSEGV 20/20), fixed `ea0aff227` (`po-evidence.md` 6.6) |
| OB242 (beside OB241): the clear came before `change_type`'s refusal | ruled: fix in the C. Fixed for the row's own refusals, `335804518`, unit row `d248b4d82`; the remainder registered open by ruling (`po-evidence.md` 6.7) |
| OB243 (beside OB241): `gc_free` on a type object in the slot; a type object's row over an object | ruled: fix in the C. Fixed, `e35468d15`, unit row `d248b4d82` (`po-evidence.md` 6.7) |

### The comprehension check (Step 3)

| Finding | Disposition |
|---|---|
| F1 (Important) `compose.zig`'s and `serial.zig`'s allocator claim | fixed, `bce81db8a` |
| F2 why the REPR is generic over `Source`; F3 what `exportSymbols` does; F16 why the exports are protected under lto | fixed, `bce81db8a` ("each generic says why it is one and what it generates") |
| F4 the five undeclared slots named; F5 the rules of `repr.Ops` | fixed, `bce81db8a` (`table.zig`) |
| F6 the layout asserts and the 64-bit assert; F7 `freeBlock` "the one free"; F11 `orelse moar.nullDeref(0)` | fixed, `bce81db8a` (`layout.zig` asserts all three slot lists and all six slot fields, says which frees do not go through `freeBlock`, and states the two spellings of a call through another REPR's table) |
| F8 "ten arms" | fixed, `bce81db8a` (the comment's count matches the eight records; the re-review found "eight arms" accurate) |
| F9 the class key read in the first pass; F10 the hook's `getattr_o` among the readers of `auto_viv_values`; F12 the gen2 clear before the throw; F13 `noteTypeUsed`'s consumer; F17 the unrolled loop | fixed, `bce81db8a` |
| F14 "the other five" exports; F15 rulings and terms that mean nothing to a new reader | fixed, `bce81db8a` (the root file says who calls each export and has a glossary of the records' names) |
| F18 the trailing `++ ""` | fixed, `bce81db8a` |
| the `waste` arrays unexplained | fixed, `bce81db8a` (renamed `strings_to_free`, with a comment) |
| the naming list | fixed, `bce81db8a` (`storage_spec`, `native_name`, `encoded_name`, `strings_to_free`, `class_index`, `num_object_attributes`, `result_register` and the rest); `tc` and `st` stay, as the review allowed; the re-review found no old name left |

### The scoped re-review (Step 4)

| Finding | Disposition |
|---|---|
| I-1 `docs/zig-build.md` stale after the waves | fixed, `013ea0d97`: the null-slot example names P6opaque.c's `ass_funcs.get_value_storage_spec` alone; the list of what the port found adds OB240-OB243 and `MIN_VERSION` 24 (`52b1f16cd`, the author's ruling) and names the C reference `e35468d15` (the seventh run); the evidence paragraph says section 5 ran at `817a08d33` and adds section 7. The rest of the file and `tools/bench/repr/README.md` were read again for the waves' changes: nothing else stale |
| M-1 the order of refusals in `po-evidence.md` 6.7; the demand path's comment | fixed: 6.7's list in the code's order (the slot range; install or the unexpected object; a type object in the slot; `read_object_table_entry`; the row of a type object; OB241; `change_type`), checked against `serialization.c` `repossess` (traces, with this file); the comment, `849f6949b`: comment lines only (`git diff --stat`: one file, 5 insertions, 2 deletions; `git diff -w` changes lines inside the comment alone); no C reference run, as a comment changes no code |
| M-2 `install_object_repos` re-homes the object of an empty slot before the row's refusals | recorded, not ruled: in OB242's open remainder (its state row in `cfix-open-bugs.md`), Errata E5 (its OB242 row and the open list), the plan's Outcome (Task 8's row and "Open after the campaign") and `po-evidence.md` 6.7. Not new: P6opaque's own refusal did the same before. The two shapes the reviewer proposed, neither tried: split the locate step out of `install_object_repos` so that the refusals come before the re-homing; or move OB241's and OB243's tests into the pre-pass `refuse_young_repossession_targets`, which would also close `later-row` for refusals of those kinds |
| M-3 Errata E4 omits `a24d8401c`'s change to `repr.zig` | fixed: E4 names it (the file comment's MVMContinuation line; comments only) |
| M-4 E5 calls OB238's M2 "Not registered" | fixed: "registered in OB238's row, not ruled", in E5 and the Outcome's open list |
| M-5 7.8 over-claims the safe and debug-helpers unit runs | fixed: both run again at the final tree (`po-raw/evidence3/unit-safe-dbgh/`): `-Doptimize=safe -Dstrip=false` 93/93 steps, 417/429 (12 skipped), exit 0, at `ecd9a58e0` with no diff (the code of `d248b4d82`); `-Ddebug-helpers=true` 93/93, 421/433, exit 0, with Step 4's doc and comment edits in the tree; 7.8 says what ran where |
| Optional: a unit row for a successful repossession that changes the type to a larger mixin through the reordered path | recorded as a suggestion, not added: `mixin-taken.nqp` covers the path (the same output before and after OB242's fix, on both prefixes), with the spectest and `make test` |
