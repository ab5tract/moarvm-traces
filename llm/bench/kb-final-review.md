# The other known bugs: the final review of the whole branch

One report by an Opus reviewer at Task 8 of `llm/specs/2026-12-07-known-bugs-design.md`, on 2026-12-10.
It read MoarVM `8ca3f7528..584e20e69` (branch `zig-known-bugs`, code at `518e404b5`, 138 commits), nqp
`aedc16465`, and traces up to `e05242b` (the records `kb-*.md`, the register, the evidence). The review was
read-only for `src/`: nothing was built, and no MoarVM commit was made. The probe ran on the evidence's kept
prefixes (`kbt-zz`, `kbt-c4`, `kbt-d4`, and the start's `pb2-zz`), one process at a time, beside the
valgrind job (PID 319330), which was left alone. The probe and its outputs are in
`ob-repro/KB-final-review/` (`run.sh`, `use-fr.nqp`, `FRLazyB.nqp`, `KBP2A.nqp` copied from KB2 part 2,
`*-report-*.txt`, `gdb.txt`; the home directory is written `<home>`).

Marks: **RUN** for a run of this review; **READ** for reading code or records.

**Verdict: ready after fixes.** No Critical finding. Four are Important:

- I1 is a memory-safety defect in code that this branch's fixes made reachable. It has a one-line fix.
- I2 is a registered open entry that a run shows to be a segmentation fault, not the "read only" entry the
  register has. It needs a register update and the owner's word on whether this campaign fixes it.
- I3 and I4 are records that spec goals 4 and 5 require and that are not yet written.

The rest is Minor. Every owner ruling I compared is in the code word for word. No C fix with a Zig twin
lacks its mirror. The generated files, the build files and the commit hygiene are sound.

## Findings

### I1. Important, RUN. An exception thrown inside the serialization reader is allocated in the old generation, and its origin is stored without a write barrier

**Where.**

- `src/core/exceptions.c:1016` allocates the exception with `MVM_repr_alloc_init`. It does this while
  `tc->allocate_in_gen2` is still raised by every entry into the reader that the throw abandons. Since the
  E wave and OB53 (`76fdc99f5`, `3a656277e`), the count is put back only by
  `MVM_serialization_unwind_reader_entries`, after `run_handler` (`exceptions.c:1072`, `serialization.c:3295`).
- `fail_deserialize` (`serialization.c:1543-1554`) no longer lowers the count before it throws. At
  `8ca3f7528` it did lower it, once.
- `exceptions.c:1032` then stores `ex->body.origin = tc->cur_frame` as a plain store. The message beside it
  goes through `MVM_ASSIGN_REF` (1030).

**What goes wrong.** When the current frame is a young heap frame, an old object now points at a young one,
and the write barrier was never told. The next nursery collection moves or frees the frame and does not
update `origin`. A later backtrace of the caught exception then reads a stale frame.

K21 (`b40c6b0e6`) put the barrier on the same store in `MVM_exception_throwobj` (`exceptions.c:839-841`). The
ad-hoc path has no barrier.

**Probe.** The probe is `ob-repro/KB-final-review/run.sh`:

1. A unit's P6int row is damaged with KB2 part 2's `damage-own.py`, in one of two modes:
   - `repr-data`: P6int's own "Unsupported int size" throw.
   - `row-start`: `fail_deserialize`'s "Invalid dependencies table index".
2. The type is read lazily from a method that takes a closure first, so its frame is a young heap frame.
3. The program catches the exception and does 400,000 small allocations.
4. Then it calls `nqp::backtracestrings`.

| build, setting, mode | with the allocations | without them (`FR_ROUNDS=0`) | frame on the call stack until the throw (`box_stack`) |
|---|---|---|---|
| `kbt-zz` spesh and nospesh, `repr-data` | **exit 139** | exit 0, 10 frames | exit 0 |
| `kbt-zz` spesh and nospesh, `row-start` | **exit 139** | exit 0, 10 frames | nospesh exit 0 (spesh: I2) |
| `kbt-c4`, `row-start` | **exit 139** both settings | | |
| `kbt-zz`, without the backtrace (`FR_NO_BACKTRACE=1`) | exit 0 (`repr-data` both; `row-start` nospesh) | | |
| `pb2-zz` (the start), `repr-data` | spesh 139; nospesh **exit 0** | | |

Under gdb (`gdb.txt`, `kbt-zz` nospesh `repr-data`), the crash is a SIGSEGV in
`MVM_exception_backtrace_line`, called from `MVM_exception_backtrace_strings` and the interpreter.

**What the branch changed.** The plain store is upstream's. But at the start, OB53 left the thread
allocating in the old generation after such a catch, so no nursery collection ran and the stale pointer was
never reached: `pb2-zz` nospesh exits 0. Putting the count back is right (OB53), and it is what exposes the
store.

For a refusal that `fail_deserialize` makes in a single entry, the start also made the exception young, and
the tip makes it old.

These are exactly the paths that the E wave's rows present as "the program goes on" after a caught failed
load. No register entry has this.

**Fix.** Write the origin with `MVM_ASSIGN_REF(tc, &(ex->common.header), ex->body.origin, tc->cur_frame)`
at `exceptions.c:1032`. Alternatively, allocate the exception with the gen2 count of the outermost entry put
back first. Then rerun this probe on both builds; it is small enough to become a row of `run-part2.sh`.

The defect is in the throw path that `3a656277e` and `3b7c7aca3` edited, and it follows from `76fdc99f5`'s
decision to leave the count raised until the unwinder. It is in the lines a listed fix rewrote. It is shared
C, and there is no Zig twin.

### I2. Important, RUN. OB78 is a segmentation fault: the half-read type stays in its slot, the interpreter uses it, and the specialiser dereferences its null WHAT

**What happens in the `row-start` case.** The throw comes from `deserialize_stable`, inside
`MVM_serialization_demand_object`. Before that, `stub_object` has already stored the type object in the
slot (`serialization.c:2321-2338`), with the stub STable, which has no HOW, no WHAT and no REPR data. After
the reader is removed (E2), `MVM_sc_get_object` (`sc.c:217-221`) hands that type object back with no
exception, since `sc_working` is 0 and the slot is not empty.

The probe with `FR_SECOND=1` (`out4-report-row-start.txt`) shows this:

- **The interpreter accepts the half-read type.** On `kbt-zz` and `kbt-c4`, in both settings, calling the
  same method again after the catch gives "second box: 9": `box_i` and `unbox_i` succeed through a P6int
  STable whose row was refused.
- **The specialiser crashes.** On `kbt-d4` spesh (`gdb.txt`), the thread "spesh optimizer" gets SIGSEGV at
  `src/spesh/facts.c:96`, in `decont_facts`. It was called from `MVM_spesh_inline_try_get_graph_from_unspecialized`
  for `box`. The fact there has `in_facts->type == 0x0` with `KNOWN_TYPE` set: `object_facts`
  (`facts.c:70`) took `STABLE(obj)->WHAT` of the stub, which is NULL. The same crash is exit 139 on `kbt-zz`
  spesh, with or without the backtrace.
- **The `repr-data` mode is different.** There the second call is refused as E1 says ("No object at index 3
  ... the slot is empty and the context has no reader"). P6int's throw comes in `stub_stable`, before the
  object is stubbed, so the slot is still empty.

**What the records say.** The register has OB78 as "open, narrowed ... read only", with the consequence "a
half-read object in use". The unwinder's comment (`serialization.c:3275-3277`) says "a load that throws is
refused whole, whatever threw". For a slot that was stubbed before the throw, that is not so. `kb-ewave.md`
3 and 9 say it in words ("a lookup of such a slot returns the stub"). Nothing records the specialiser's
crash, or that a refused type is used by the interpreter.

**What to do.** Raise OB78's evidence to "reproduced (this probe)" and give its consequence as a
segmentation fault in the specialiser, reachable from nqp after a caught failed demand. Reword the comment
at 3275. Put to the owner whether a fix belongs in this campaign. The spec's non-goal leaves an off-list
defect to the owner's word. Two candidate fixes:

- a refusal also empties the slots it stubbed in this entry;
- `MVM_sc_get_object` treats a type object with a null `STABLE(obj)->WHAT` as empty.

### I3. Important, READ. The register's state table was not brought up to date for Task 4, D9 and D12 (spec goal 5)

`cfix-open-bugs.md`'s state table still gives "open" for entries that this branch fixed:

| line | entry | state given | fixed by |
|---|---|---|---|
| 262 | OB34 | open | `8faa5b78e` |
| 267 | OB39 | CStruct, CPPStruct, CUnion, CArray and MultiDimArray open | `421911eac` |
| 276 | OB48 | open | `09c79e33e` |
| 283, 285-287 | OB55, OB57, OB58, OB59 | open | `09c79e33e`, `24ae5d051`, `0ab69ded5` |
| 311-337 | OB83-OB89, OB91-OB93, OB96, OB101-OB104, OB106-OB108 | "open; fix proposed" or "not in a task yet" | the commits of `kb-nativecall.md` 7 |

OB41 at line 269 is "open", though the ruling struck its member half (`kb-nativecall-proposal.md:1957`).

Seventeen of Task 4's nineteen fix commits are named nowhere in the register, for example `2995079a3`,
`b977cdeca`, `6c60d4c6e` and `bc2251242`. `p6-differences.md:47` and `:50` still give D9 and D12 as "open,
for the next campaign", though `769c141bd` and `2995079a3` fix them.

`kb-nativecall.md` 7 and 9.4 already hold the notes, and they were never applied. `kb-evidence.md` 11
proposes no state for any of these rows, so the hand-back table would leave them wrong.

### I4. Important, READ. `kb-upstream-candidates.md` lists the five commits of Tasks 1 and 2 only (spec goal 4)

Goal 4 says each C fix is "listed in `bench/kb-upstream-candidates.md`". `kb-evidence.md` 12 has sorted all
95 C commits (43 apply alone, 29 stacked, 23 neither) and proposes an order. That material belongs in the
file. As it stands, the file says nothing of Tasks 3 to 7, the E wave or the last wave.

### Minor

**m1. P6opaque's reader marks types used before its refusals (READ).** P6opaque's `deserialize_repr_data`
marks every flattened type as used in its second pass (`P6opaque.c:1386`), before the table checks that can
refuse the row (1491-1519). The struct reader marks only after its checks (`nativecall.c:958-961`; its
comment says "then the marks of P1"). A row that P6opaque refuses, or a repossessed row refused by the layout
comparison, therefore leaves its flattened types marked as used. That can refuse a later first compose of
such a type. Effect: a wrong refusal after a damaged file, with no memory error. To make the two readers
alike, move the marks to just before `st->REPR_data = repr_data` (1576).

**m2. Stale state on Task 3 and Task 2 rows (READ).** The register rows of Task 3 and of Task 2's second part
still say "valgrind and the spectest still to run". These are OB22, OB43, OB53, OB54, OB62, OB64-OB66 and
OB68-OB71 (`cfix-open-bugs.md:250, 271, 281-282, 290-299`). The spectest has run (`kb-evidence.md` 6), and
valgrind is partial (10). Section 11 does not cover these rows.

**m3. Rows that name only part of a fix (READ).**
- OB56 (`:284`) names `a4c6e3718` only; the fix is also `3b7c7aca3` (OB181) and `b40c6b0e6` (K21).
- OB25 (`:253`) names `3d570cf61` only, without `c294d9bb7`.
- OB13 (`:238`) points to "rate at the committed tip in the evidence job", but the evidence job did not run
  the rate loop (`kb-evidence.md` 14). The figure at the tip is `kb-ob13.md` 11's 0 in 10,000 at
  `b40c6b0e6`.

**m4. Texts never shown to the owner (READ).**
- OB188's two reader refusals: "Serialization error: %s's attribute %"PRId64" is an inlined %s with a member
  type of REPR %s." and "... is an inlined %s without a member type." (`nativecall.c:818`, `:822`). "yes on
  OB188" ruled the behaviour, not the words. The spec's "Left to the builder" keeps refusal texts from the
  builder.
- Smaller, internal ones:
  - `nativecall.c:1462/1631` "Internal error: an inlined member of a %s". A damaged file reaches it, as the
    last wave's review n2 noted.
  - `nativecall.c:1477`, and its bind twin.
  - `P6opaque.c:1028/1117` "the attribute protocol of %s changed while the type was composed". It is marked
    "decided by me" in `kb-p6opaque.md:534`.

**m5. Ruling Q1g (i-b)'s test is not kept (READ).** The ruling asked that the two writer properties ("REPR
data last in a row", "rows contiguous") be proved by a test. `kb-nativecall.md` 2 proved them with a probe
in a scratch prefix that was then removed. If a later writer change breaks either property, the dimension
tail (`nativecall.c:615-638`, `865-876`) would be misread without any error. A unit test that serializes a
struct type and checks `stables_row_end` would keep the proof.

**m6. OB189 was the controller's call (READ).** OB189 (`1d24998c6`, the P6 family's unbox lowering of a type
object) has no ruling of its own. It was taken as "OB183's siblings" under "fix OB183", but it lies outside
OB183's lines. The fix is right, and C and Zig alike. The record should say it was the controller's call,
and the commit subject does not name OB189.

**m7. Header gaps found but never registered (READ).** The last wave's review o3 found that
`build/Makefile.in` HEADERS lacks these headers. They are upstream's, and they have no register entry:
- `core/nativecall_dyncall.h`
- `core/nativecall_libffi.h`
- `spesh/dead_bb_elimination.h`
- `strings/shiftjis.h`
- `strings/unicode_ops.h`
- `6model/reprs/MVMStaticFrame.h`
- `core/oplabels.h`

**m8. Overclaims in the evidence (READ, on the raw files).**
- Section 7 says "0 against 0 is only consistent with the fix". Two things are wrong with that:
  - The two "control" stress builds (`kbt-cs`, `kbt-gs`) are built at the tip and carry OB13's fix.
  - At the unfixed rate (29 in 12,500) 0 in 900 happens about one time in eight.

  The support is `kb-ob13.md`'s 0 in 10,000.
- Section 8 says "every other row ... within -0.04 to +0.13" and "box_u is the one row that moved". But
  `comparison.tsv` has `nospesh attr_n32_read` at -0.076, `spesh box_i` at +1.055 ("apart"), and `startup`
  at +0.47% and +0.61%.
- Section 11, OB42/OB120: "every reference described" holds by the verdict line, but `summary.tsv` still
  counts 20 StaticFrameSpesh lists that refer by index (the guard's form, kept by S3). Say "by design".

**m9. Runs not made (READ).**
- Rakudo `make test` on the safe build (`kbt-sf`).
- The AddressSanitizer suites on `kbt-a4` (only `kbt-az` ran).
- The OB13 rate loop.
- Valgrind's part 2, KB3, OB60 and KB4, which were still running at this review. OB60 stays "evidence
  pending" until that run is read.

Section 14 names some of these. None of them is needed for I1 to I4.

**m10. Stale C line references in Zig comments (READ).** K23 (`518e404b5`) brought the C line references of
`p6/*.zig` and `vmarray/*.zig` up to date. References elsewhere in `src/zig` still point at lines this branch
moved:
- `gc/atomic.zig:1,55-110` and `gc/test/atomic_test.zig:11` (moar.h 333-365, now from 344)
- `gc/collect.zig:55` (moar.h:136, now 147)
- `gc/debug.zig:3` and `gc/test/small_test.zig:351` (moar.c:175-185)
- `gc/test/orchestrate_test.zig:351` (moar.c:730-746, +27)
- `moar.zig:326` (alloc.h:80-88, `MVM_free_at_safepoint` now at 105)
- `6model/test/repr_ops_test.zig:470` (P6int.c:367-409, the table now at 405)

These are comments only.

## Checked and sound

**The owner's rulings, word for word (READ).**
- Task 2's layout-conflict text (`serialization.c:3047-3048`), and P3's reuse of the old conflict text.
- The comparison covers the ten REPRs (`serialization.c:2686-2743`).
- E1's three texts with E5's `<unknown>` (`serialization.c:3326`).
- E3 and E4 (`P6opaque.c:1364`, `:848`).
- P6opaque's M1 to M13, with the limits 65,528 / 32,768 / 65,535 (`P6opaque.c:54-56`).
- Every ruled text of Task 4's section 4, and Q1d. The texts of options that were not ruled are absent.
- S2's texts and S3's labels.
- Q3 (OB31, `P6opaque.c:2729`).
- Q5 on 39 ops in `reprconv.c`.
- Q4's nqp commit `aedc16465`, which touches `t/nativecall/01-basic.t` only.
- OB182, OB183 and OB188 as ruled.

No behaviour change in the range lacks a ruling or a clear defect fix, apart from m6 and the texts of m4.

**The serialization reader as a whole (READ, at `518e404b5`).** Five tasks changed it: Task 2, Task 3, Task 4,
the E wave (with OB143) and Task 6's OB121. I read their changes together.

- **Every refusal leaves the same way.** It goes either through `fail_deserialize`, which takes the reader
  off the context, frees it and throws, or through a REPR's own `MVM_exception_throw_adhoc`, which the
  unwinder handles. Both paths end with the reader removed, the gen2 count of each entry put back, the
  cleared parameterization lookup entry restored and the context's mutex released. The mutex is released
  after the removal (`serialization.c:3289-3307`).
- **No double free.**
  - `free_reader` (1519-1533) clears this thread's entries that hold the reader.
  - The unwinder frees only a reader that is still its context's (3300).
  - The nested runloop saves and restores the entry list (`interp.c:7113-7125`), so an exception caught
    inside it does not unwind the entries below.
  - The reader's own block is freed at a safe point (OB143) and its owned blocks at once, as the comment
    argues for `sc_working`.
- **Nothing is installed by a refused row.**
  - The struct readers (`nativecall.c:692-966`) and P6opaque's (`P6opaque.c:1278-1577`) read twice: the
    first pass allocates nothing and makes every throwing call, and the second allocates.
  - Their table checks free the blocks before they throw, and `st->REPR_data` is set last.
  - A repossessed STable is read into a second STable that is rooted and in gen2 (2904-2913). Only a whole
    row is exchanged (3043-3066, 2786-2856), and a throw leaves the held data in place.
  - OB121's pass runs before the first repossession (3884-3886).
  - What does stay after a refusal is registered: OB170 (earlier repossession rows), OB78 (I2) and OB81.
- **Zig.** None of the Zig REPRs' readers keeps the reader or calls a demand.

**Exceptions with sleep and global destruction (READ).**
- OB56 and OB181: only the throw that wins the compare-and-swap of `origin` walks the chain, and it walks
  from the frame it set (`exceptions.c:818-847`, `401-412`). The ad-hoc path walks the exception it has just
  made (1065).
- K21: the barrier comes after a won swap (839-841).
- OB13: the interpreter and the lego JIT both call `MVM_thread_sleep` (`threads.c:257-269`; `interp.c:3542-3546`;
  `jit/graph.c:384`, `3570-3576`). The expression JIT has no sleep template. Every other blocked region in
  `src/` unblocks in C.
- Global destruction does not involve the reader entries.
- The one gap found is I1, which is the ad-hoc path's own store, not these changes.

**Generated files (READ; a script compared ops.c with the oplist).**
- The one oplist change (`d35bbc898`, 57 `sp_` ops from int16 to uint16) is in `ops.c` in the same commit,
  and all 57 descriptors match. There are 73 uint16 operands on each side, and `MVM_op_counts` is 974.
- `ops.h`, `oplabels.h` and `lib/MAST/Ops.nqp` rightly do not change: the `.s` ops are not in MAST.
- `core_templates.h` is generated at build time.
- The readers of 16-bit literals (expr, graph, codegen, dump, `emit.dasc`'s `lit_ui16`) handle uint16.

**Build files and docs (READ).**
- No `.c` or `.h` file was added.
- Each of the eight new Zig test files is imported by `repr_test.zig` in the commit that adds it.
- OB15b (`14690dead`) and OB27 (`d47a6874e`) are correct.
- `docs/zig-build.md` covers `-Dasan`, `-Dasan-runtime`, OB27 and the valgrind recipe.

**Commit hygiene (READ).**
- All 138 commits are by ab5tract <ab5tract@raku.org> as author and committer, each with one
  Co-Authored-By and one Claude-Session trailer.
- Nothing under `.superpowers/` and no `tools/lib/MAST/Ops.rakumod` was ever committed.
- The 28 traces commits change the gitlink only, and every target exists in traces.
- Every commit id cited in a message is an ancestor of the tip.
- Seventeen messages read against their diffs are accurate.
- No added line uses a symbol that its commit does not have. No Zig twin precedes its C.

**Zig twins (READ).** OB44, the repossession exchange (the Zig REPRs use the same C structs), OB183 and
OB189 (the shared `lowerToDirectRead`) are mirrored. D9, OB25 and OB182 have no Zig twin, and the Zig
VMArray never asks for 0 bytes.

**Evidence that holds (READ, on the raw files).**
- OB56: 40 of 40.
- Full cleanup: 1,020 of 1,020, with no core dumps.
- OB151: 48 reads.
- The OB25 shim rows.
- The OB63 big rows under AddressSanitizer.
- The spectest lists, byte-identical (and equal to `pb1-zz.list`).
- D9's +19.8 and +16.0 instructions a box.

## Not checked

- Whether each commit compiles and passes alone. Nothing was built.
- `ops.c` was not regenerated with `update_ops.raku`, which writes into the tree.
- The texts inside `src/zig` against their C twins, beyond a grep.
- The B3 table of `egm/p6opaque-port/concepts_brief.md`.
- The register's summary table (lines 37-213), whose last column the register does not keep current.
- Whether every sub-item of OB55, OB59 and OB103 is closed in the code.
- The 1,138 changed start rows of the evidence's section 3.2.
- The valgrind outputs still being written.
- P6opaque's `deserialize` and the native-call REPRs' object readers line by line.
- The JIT's expression templates beyond the sleep and the literal kinds.
- I1 was not probed under AddressSanitizer or on a gc-debug build. A stale nursery pointer is not freed
  memory, so AddressSanitizer would not name it.
- Rakudo was not probed.
