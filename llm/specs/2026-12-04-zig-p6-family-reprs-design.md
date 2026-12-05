# The native box REPRs in Zig: P6int, P6num and P6str through the existing mechanism: design

Stage D of the staging the user chose on 2026-12-04 (`traces/llm/egm/p6int-mvmcode-port/concepts_brief.md`,
"take the reviewers' staging"). Follows the VMArray campaign (`2026-11-16-zig-vmarray-repr-design.md`), whose
vtable builder this campaign reuses. Port branch: `zig-hash-engine` at 7ded61e9a (rebased onto upstream
fcbdd7ab7 on 2026-12-02; stages A to C merged). Author: the controller session. Status: **approved by the
user 2026-12-04**, with the five decisions of section 12; the first draft covered P6int alone and the user
widened it to the family ("Put the whole family in").

## 1. Intent

Three REPRs hold MoarVM's native values in a box:

| REPR | File | Lines | Boot type |
|---|---|---|---|
| P6int | `src/6model/reprs/P6int.c` | 355 | `BOOTInt`, every sized `int` and `uint` |
| P6num | `src/6model/reprs/P6num.c` | 248 | `BOOTNum`, `num32`, `num64` |
| P6str | `src/6model/reprs/P6str.c` | 164 | `BOOTStr` |

P6opaque and CStruct also store these values inside their own bodies and call these REPRs' functions on
them. The three files are near copies of one another.

The first REPR in Zig had to show a mechanism. This campaign has to show what the mechanism costs to use
again, on one REPR and then on a batch:

- **The builder is reused unchanged.** `repr.Ops` (`src/zig/6model/repr.zig`) already produced P6int's table
  shape in a test (`va-mechanism-check.md`). Any change `repr.zig` turns out to need is a finding.
- **Shapes VMArray did not have.** These are the first REPRs in Zig with their own box functions, and the
  first whose functions run on a body that lies inside another object. P6str adds a body field that is a
  reference: a mark function and write barriers.
- **A price.** The VMArray port took nine tasks, and 44 REPRs remain. P6int is ported first and alone;
  P6num and P6str follow as one batch. The campaign records what each cost.

It also carries a debt: the rebase of 2026-12-02 left the spectest, the collector oracle and the benchmarks
unrun. Task 1 runs them before any new REPR code exists.

A measured win is not required. The numbers must not get worse.

## 2. Goals, non-goals, anti-goals

Goals

1. The rebased port's skipped gates run and recorded at the branch base (section 8.1). A regression there
   stops the campaign for a report.
2. P6int, P6num and P6str implemented in Zig behind the same C symbols and the same struct layouts, each
   selectable at build time against its C file on its own (section 5.1).
3. Each table built by `repr.Ops` from a declaration, as VMArray's is; the exported functions exported under
   the headers' names and signatures.
4. The per-width code written once (section 5.3), and what the three files have in common written once
   (section 5.4), in place of the copies.
5. The REPR data of P6int and P6num allocated and freed through one declared `std.mem.Allocator` each,
   backed by `moar.mvm_allocator`.
6. Behaviour identical to the C, shown by section 7, including on a safety-checked build; wall time and
   memory not worse, by section 8.
7. A cost record (section 5.6).

Non-goals

- Any other REPR. MVMCode is Stage E and has its own open decisions.
- Encapsulating the bodies from their C readers (section 4 lists them). They keep reading them.
- A reusable REPR kit (a manifest-driven differential runner, a generic lockstep test). The VMArray spec
  ruled a general framework out; this campaign's cost record is what would justify reversing that.
- Relaxing the rule that the Zig REPRs need the Zig collector.
- The Perl build (`Configure.pl`), which was never built with the Zig sections (OB15b).
- Any change to error messages, to the serialization format, to which C functions exist or their signatures.
- OB13 and OB27. A crash with OB13's signature met during the runs is classified and recorded, not chased.

Anti-goals (a failure even if everything passes)

- Opaque comptime (the rule of section 6 of the VMArray spec applies unchanged).
- A line-by-line translation that carries the switch arms and the copied functions over.
- Shared code that changes what one of the three does in order to make them alike.
- A second definition of the layouts. The bodies, the object structs and the REPR data structs stay defined
  once, in the three C headers.

## 3. Constraints

- Zig 0.17.1; `zig build install --prefix <P>` (LTO, `-Doptimize=fast`, x86-64-v3); no API the 0.17 release
  notes deprecate.
- No git worktrees. A new branch `zig-p6-family` off `zig-hash-engine`. Records in the `traces/` submodule
  (`traces/llm/bench/`, prefix `p6-`), committed there before the MoarVM pointer commit. Nothing is pushed
  and nothing is merged until the user says.
- Machine: 32 GB, no swap. Builds and anything that can grow run under
  `systemd-run --user --scope -q -p MemoryMax=10G`; kill by PID only; check the load before a long run.
- The campaign's build prefixes go under `.superpowers/p6/` in the checkout (a reboot empties `/tmp`).
  Prefix names within one comparison have equal length.
- Measurement as in campaigns 4 to 8: interleaved rounds with rotated side order, medians of at least five
  runs per round, spread as the min and max of round medians, 1-minute load under 2.0 before every run,
  nothing judged from one run. Spectest: `TEST_JOBS=24`, `make -o spectest_update spectest`, roast at
  the latest upstream commit, fetched before a comparison and recorded (the user, 2026-12-04: "always use the
  latest roast"; this line named the pin fb1d87214 before), `.precomp` removed before each run.
- Code: explicit variable names in snake_case, in new and touched code.
- No `MVM_malloc`, `MVM_realloc` or `MVM_free` call under `src/zig/6model/reprs/`. No C file of the library
  changes unless a task names it; none is expected to.
- A defect found in the C is kept, recorded as an entry in `cfix-open-bugs.md` and reported to the user.

## 4. The starting point (for the builder)

Reused as it is: `src/zig/6model/repr.zig`; `src/zig/moar.zig` (`c`, `mvm_allocator`, `root`, `assignRef`,
`worklistAdd`, `nullDeref`); the `repr-test` root; `src/zig/test/layout_probe.c`;
`tools/bench/repr/diff.sh` and its four VMArray programs; `tools/bench/gc/` (`oracle.sh`, `ab.sh`,
`cleanup.sh`, `profile.sh`).

What the three are today:

| | P6int | P6num | P6str |
|---|---|---|---|
| Body | a union of eight integer members | a union of `n64` and `n32` | one `MVMString *` |
| REPR data | `bits`, `is_unsigned` (both int16), a storage spec | `bits` (int16), a storage spec | none |
| Exported functions | `_initialize`, `_set_int`, `_get_int`, `_is_unsigned` | `_initialize` | `_initialize`, `_set_str`, `_get_str` |
| Box functions | `set_int`, `get_int`, `set_uint`, `get_uint` | `set_num`, `get_num` | `set_str`, `get_str` |
| Storage outside the GC heap | the REPR data | the REPR data | none |
| `gc_mark` | none | none | the one string |
| Serialization of REPR data | `bits`, `is_unsigned` | `bits` | none |
| Spesh, box | 64 bits only: `sp_fastbox_i[_ic]`, `sp_fastbox_u[_ic]` | 64 bits only: `sp_fastcreate` then `sp_bind_n` | always: `sp_fastcreate` then `sp_bind_s_nowb` |
| Spesh, unbox and decont | 64, 32, 16, 8 bits: `sp_get_i64` to `sp_get_u8` | 64 bits or 0: `sp_get_n` | always: `sp_get_s` |

All three use `MVM_gc_allocate_object` itself as the allocate slot (`serialization.c` relies on that), have
no `gc_free` and no `describe_refs`, and bake `offsetof(<object>, body.value)` and `st->size` into the
specialised instructions.

Who reads them from outside, and keeps doing so:

| Reader | What it uses |
|---|---|
| `P6opaque.c:2346`, `nativecall.c:873-876` | fields of `MVMP6intREPRData` and `MVMP6numREPRData`, directly |
| `P6opaque.c` (1706-1910, 1997-2215, 2447-2461), `CStruct.c` (1000, 1039) | the storage specs and the box functions, on values stored inside their own bodies |
| `serialization.c:1934, 1944` | `MVMP6int_set_int`, `MVMP6str_set_str` |
| `nativecall.c` (135-144, 724-777, 831, 880) | the REPR ids, the storage specs, `MVMP6int_is_unsigned` |
| `debugserver.c:2755-2756` | `MVMP6strBody`, directly |
| `core_templates.expr:1657-1671`, `emit.dasc:1757-1759`, `optimize.c:257-259`, `interp.c:2554-2566` | the REPR ids (`isint`, `isnum`, `isstr`) |
| `bootstrap.c:649-651` | the three boot types are created at boot, so all three are on the boot path of every program |
| `src/zig/6model/reprs/vmarray/serial.zig:192` | the element type's `get_storage_spec`, which is one of these for native arrays |
| `repr_ops_test.zig:334, 460, 464` | compares Zig tables with `c.MVMP6int_initialize`; with P6int in Zig that compares Zig with Zig |

## 5. The design

### 5.1 The build switch (the user's decision: lists)

`-Dzig-reprs` takes a value instead of a boolean:

- `true` (the default): every line of `[zig-reprs]`;
- `false`: none;
- a comma-separated list of REPR names (`-Dzig-reprs=VMArray,P6int`), a name being the Zig file's base
  name. A name that matches no line is a build error.

`build/sources.list` gains one line per REPR as it is ported. The exported symbol set is the same for every
value of the switch. A non-empty selection still needs `-Dzig-gc=true`. The switch is introduced before any
new Zig REPR exists; at that commit `-Dzig-reprs=VMArray` and the default give the same library.

The controls:

| Comparison | Control | Head |
|---|---|---|
| P6int alone (Task 3) | `-Dzig-reprs=VMArray` | `-Dzig-reprs=VMArray,P6int` |
| The family, evidence and gate (Task 5) | `-Dzig-reprs=VMArray` | the default (all four) |
| A miss in the family's gate | the same control | one build per REPR (`VMArray,P6num` and so on), to find which |

So a difference between head and control is the family's and not the array's.

### 5.2 Files

- `src/zig/6model/reprs/P6int.zig`, `P6num.zig`, `P6str.zig`: each the declaration, the allocator where
  there is one, the table and the exports, as `VMArray.zig` is.
- `src/zig/6model/reprs/p6/`: the code, free of exports so that `repr-test` can link it beside libmoar. One
  file for what is shared (5.4) and one per REPR, or fewer if a reader is better served; the builder's call.
- `src/zig/6model/test/`: unit tests, and a recorded dump of each C table (`p6int_vtable_c.tsv` and so on).
- `tools/bench/repr/`: the programs of sections 7 and 8.

### 5.3 One body per operation, over the width

P6int repeats one four-armed switch on `repr_data->bits` in `copy_to`, `set_int`, `get_int`, `set_uint` and
`get_uint`, and writes its spesh rewrites twice, once signed and once unsigned. P6num repeats a two-armed
switch in `copy_to`, `set_num` and `get_num`.

- A comptime table states each REPR's stored widths once. P6int: 64, 32, 16 and 8 bits, each with its signed
  and its unsigned union member; every other value of `bits` (1, 2 and 4 are legal) is stored as 8 bits,
  because the C's `default:` arm does that. P6num: 32 bits as `n32`; every other value as `n64`.
- Each operation is one function generic over the width (and for P6int the signedness), reached through one
  generated switch on the runtime `bits`.
- P6int's spesh hook has one body for its two box rewrites and one for its four unbox rewrites.
- What the C does per width and per REPR is kept, accidents included. The builder lists them in a record
  (`p6-differences.md`) before writing the generic bodies. Candidates read in the C, none of them run:
  - P6int's `compose` narrows the 64-bit `bits` value into an int16 before it checks it and stores it before
    the check, so a failed compose leaves the type changed. P6num's does the same;
  - P6int's `compose` resets `bits` to 64 when the `integer` key is present without `bits`; P6num's leaves
    `bits` alone in the same case;
  - P6int's `is_unsigned` is narrowed to int16 in the REPR data and to uint8 in the storage spec, so a value
    such as 256 gives an unsigned boxed primitive with `is_unsigned` 0 in the spec;
  - P6num's `deserialize_repr_data` accepts the integer widths (1 to 64) and its message says "Unsupported
    int size", though `compose` accepts only 32 and 64;
  - the long double code (-3) composes to 128 bits and throws on x86-64;
  - `get_storage_spec` of P6int and P6num returns a static default when the REPR data is NULL or `bits` is 0;
  - `serialize` of P6int and P6num calls the getter with a NULL root;
  - P6num's unbox rewrite also fires for `bits` 0; P6int's does not;
  - P6str has a reference in its body and no `describe_refs`.

### 5.4 What the three share

Shared code is written once where the C text is the same up to a type or a constant, and nowhere else:

- `type_object_for`: allocate the STable, root it, allocate the type object, optionally allocate REPR data,
  assign `WHAT`, set the size. P6str has no REPR data.
- the unbox rewrite into a direct read (`sp_get_*` with the body offset), used by all three;
- the box rewrite of P6num and P6str (`sp_fastcreate` then a bind); P6int's is a different instruction and
  stays its own;
- `deserialize_stable_size`, and the REPR data's allocate and free for P6int and P6num.

A shared function is generic over the REPR's own types at comptime. It adds no runtime parameter and no
indirection that the C does not have. Where two of the three differ in the C (5.3 lists cases), each keeps
its own code.

### 5.5 The allocator, the mark and the layouts

- `P6int.zig` and `P6num.zig` each declare one allocator, `moar.mvm_allocator`. The REPR data is allocated
  and freed only through it; unit tests run those paths under `std.testing.allocator`. P6str allocates
  nothing.
- The builder confirms by search that no code outside the REPRs allocates or frees a `MVMP6intREPRData` or a
  `MVMP6numREPRData`, and records the result. If one does, the VMArray rule for adopted buffers applies.
- P6str's mark adds its one slot to the worklist as the C does. Its `copy_to`, `set_str` and `deserialize`
  keep the write barrier. `describe_refs` stays null.
- Comptime asserts pin the sizes of the eight structs and the offset of each `body.value` against
  translate-c's, and `layout_probe.c` gains the C compiler's values for the same.

### 5.6 The price

Before acceptance the builder writes `p6-cost.md`: for P6int alone and for the batch of two, the tasks,
subagent runs, review rounds, lines of Zig, of tests and of tools, and elapsed time, beside the same figures
for VMArray; and how many lines the three share.

## 6. Documentation

The comptime rule of the VMArray spec, section 6, applies: every comptime construct says what it generates.
`docs/zig-build.md` gains the switch's three forms and the family in its REPR section. The comments in
`vmarray_elements_test.zig`, `vmarray_serial_test.zig` and `kinds.zig` that call `-Dzig-reprs=false` "the C
control" are reworded. The final review includes the comprehension check.

## 7. Evidence of identical behaviour

Each item compares a head with the control of 5.1 at the same commit.

1. **Unit tests** (`repr-test`), per REPR:
   - the built table against the recorded C dump;
   - every box function at the boundary values of each width, on an object **and on a bare body inside a
     larger buffer**, with the bytes around it checked untouched. P6int: every legal `bits` value (1, 2, 4,
     8, 16, 32, 64), signed and unsigned. P6num: 32 and 64, with NaN, negative zero, the infinities and a
     value num32 rounds. P6str: a string, the null string, and a string in the nursery set on an object in
     the old generation followed by a collection;
   - `copy_to`, `get_storage_spec` including the default cases, the REPR data paths under the testing
     allocator; for P6str the mark, through a collection that moves the string.
   - Paths that throw are covered by item 2, as for the array.
2. **Differential programs**, one per REPR (`p6int-diff.nqp`, `p6num-diff.nqp`, `p6str-diff.nqp`), and a Raku
   half for what nqp cannot reach. Output byte-identical between control and head, with spesh and without,
   after the control repeats itself. They cover:
   - composing every legal width and every C type code, and the compose errors with their messages;
   - the box, unbox and decont operations of each REPR at boundary values, in loops long enough to be
     specialised and compiled;
   - the int cache types; `isint`, `isnum`, `isstr`; `clone`; the primitive spec operations;
   - attributes of every width and kind in a P6opaque class, read and bound;
   - CStruct members, in the Raku half.
   NativeCall arguments and return values rest on Rakudo's `t/04-nativecall`, which is part of item 6.
3. **Serialization:** types of every width and boxed values of each REPR serialized by each build give
   identical bytes, and each build reads the other's. As a whole-system check, nqp is built with each moar
   and the `.moarvm` files compared, which counts only if the control repeats byte for byte.
4. **The array differential:** `diff.sh` on the four VMArray programs, control against head, exit 0. Native
   arrays take their element spec from these REPRs.
5. **The collector's oracle:** `oracle.sh` group a, byte-identical. P6str's mark feeds the collector.
6. **Suites:** MoarVM's unit tests, nqp's suite, Rakudo's suite and the spectest: the same names and
   verdicts on both builds. OB15a's two tests are the one known failure.
7. **The safety-checked build** (`-Doptimize=safe -Dstrip=false`) of the head (the user's decision: an
   evidence item, not a second performance profile): the unit tests, nqp's suite and items 2 and 4 against
   the default-build control, with no panic and identical output. A panic is sorted by the rule of stage B
   (port bug: fix; valid C behaviour the type is too strict for: loosen the type; undefined behaviour in
   the C: mirror and record).
8. **Cleanup:** `cleanup.sh` plain on both, all runs clean; `--stress` on both with the same number of runs,
   every failure classified from its core. A failure with OB13's signature is OB13.

Items 1, 2 and the boot of nqp are run for P6int alone at Task 3 and for the batch at Task 4. Everything is
run for the family at Task 5.

## 8. Performance and memory

### 8.1 The base, before any new REPR code (Task 1)

The rebase left these unrun. They are run at the branch base, comparing the port's default build with a
build of the same commit that has the C collector and the C REPRs (`-Dzig-gc=false`):

- the spectest, both builds: the same failures, and wall and peak RSS;
- `oracle.sh` group a;
- `crc-getter` through `ab.sh`.

There is no earlier number to compare with (the pre-rebase figures contain upstream's changes as well), so
the reading is the same-commit ratio. For reference only, the collector campaign accepted 1.003 wall and
1.000 RSS for the Zig collector against the C one. New failures, or a ratio outside the control's spread and
above 1 percent, stop the campaign for a report.

### 8.2 The gate for the family

- Bar: not slower, not more memory.
- **Spectest A/B**, control against head, is the primary gate: wall and peak RSS within the control's spread
  or 1 percent, zero new failures.
- **`crc-getter`** at volume 100 000, `--runs=5`, plain and `--bad-packages`, `ab.sh --rounds=7`: within the
  control's spread.
- **A boxing benchmark** (the user's decision: a gate), new, `tools/bench/repr/p6-box-bench.nqp`: box and
  unbox of integers (signed and unsigned), nums and strings, and reads and binds of native attributes of
  each kind. The specialiser replaces these REPRs' functions with direct memory reads, so they are on the
  hot path only without it, and `ab.sh` runs with it. The benchmark therefore runs with
  `MVM_SPESH_DISABLE=1` and, for the record, with the specialiser on. Bar for the setting without the
  specialiser, per kind: head over control within the control's own spread or 2 percent, whichever is
  larger. The control's spread is measured before any Zig REPR of the family exists.
- **Shape:** the box functions are reached through function pointers, and `MVMP6int_set_int` and
  `MVMP6str_set_str` directly from `serialization.c`. The builder compares the size and the call shape of
  the box functions in the two libraries before changing code for speed, as campaign 7 did.
- A reading outside a bar stops the campaign for a report; the builder may take one re-run first and reports
  both.

## 9. Task ladder

1. **Setup and base.** Branch; prefixes; the gates of 8.1; the three-form switch with no new Zig REPR yet.
2. **The control's records**, for all three: the differential programs, shown repeatable on the C REPRs;
   serialization bytes; the table dumps; the benchmark and its spread; `p6-differences.md`; the allocation
   search of 5.5.
3. **P6int in Zig**, with the shared code it needs, the unit tests and the layout probes; its line in
   `sources.list`; items 1 and 2 of section 7 for it.
4. **P6num and P6str in Zig**, as one batch; the same.
5. **Evidence and gate** for the family (sections 7 and 8.2), the cost record, the documentation.
6. **Final whole-branch review** with the comprehension check; fix wave; the branch handed back for the
   merge decision.

Process as before: subagent-driven, one implementer and one reviewer per task, a ledger at
`.superpowers/sdd/2026-12-04-zig-p6-family/progress.md`, a final whole-branch review. Models (the user's
instruction, 2026-12-04): Fable implementers, Opus reviewers.

## 10. Risks

- **The boot path.** The three boot types are created during bootstrap. A fault in `type_object_for` or
  `compose` stops every program, so the first build of Tasks 3 and 4 is tested by booting before anything
  else. Debug gives the best trace and now links (OB26), with two thread tests excepted (OB27).
- **Bodies inside other objects.** The box functions get a `data` pointer that may point into a P6opaque or
  CStruct body, at any alignment the C allows there. A Zig pointer cast that asserts alignment would panic
  in a safe build and be undefined in the default one. The functions take the alignment the C takes.
- **Null where the C allows it.** P6str's value may be the null string, `root` is NULL in the serializers'
  getter calls, and the meta-object is NULL at boot (stage B's panic). Parameters are optional wherever the
  C passes NULL.
- **Shared code that smooths a difference.** Section 5.3 lists places where two of the three differ. The
  record of differences is written from the C before the shared code exists, and the differential programs
  hold each REPR to its own C.
- **Two controls.** VMArray's tests build P6int and P6num element types, so a fault here can show as an
  array failure. Item 4 of section 7 and the per-REPR switch are what separate them.
- **LTO across the language boundary.** In the C build `MVMP6int_set_int` and its caller are in one
  language; if the head calls where the control inlines, the benchmark shows it and the fix is in the shape
  of the call.
- **The benchmark's noise.** A 2 percent bar on a micro-benchmark needs the control's spread first. If the
  spread is wider than 2 percent the bar is the spread, and that is recorded.
- **Machine time.** Tasks 1 and 5 each need several spectest runs and benchmarks on a quiet machine. Nothing
  else is built while they run.

## 11. Left to the builder

Names; the split of `p6/`; how the width tables are represented; how the C tables are captured for the
dumps; which boundary values; the Raku half's extent; whether the three differential programs share a
helper file.

## 12. Decisions that are the user's (2026-12-04)

1. Models: "Fable implementer / opus reviewers".
2. The switch: "Use lists in the build switch".
3. The boxing benchmark as a gate, with the bar of 8.2: "Approved".
4. The safety-checked build as an evidence item for this campaign: "Accepted".
5. Scope: "Put the whole family in". P6num and P6str are ported, not checked on paper.

## 13. Decisions that are mine (each can be overruled)

- P6int first and alone, then P6num and P6str as one batch, so that the cost of a batch is measured.
- One gate for the family, with per-REPR builds only to locate a miss.
- The control keeps the Zig array.
- The rebase's skipped gates are Task 1 and can stop the campaign; their comparator is the same commit with
  the C collector and C REPRs.
- Shared code only where the C text is the same up to a type or a constant.
- The Perl build, the collector coupling and the REPR kit stay out.
- NativeCall coverage rests on Rakudo's suite, not on the differential programs.
- Branch `zig-p6-family`, record prefix `p6-`, prefixes under `.superpowers/p6/`, the branch handed back
  instead of merged.

## 14. Errata (what was built differently, recorded at Task 5, 2026-12-05)

Each item: what this document says, what was built, and why. None changes the goals of section 2.

1. **Files (5.2).** The spec puts each REPR's declaration and table in its top file, "as `VMArray.zig` is".
   Built: the top files (`P6int.zig`, `P6num.zig`, `P6str.zig`) hold the allocator, the address of the table,
   `*_initialize` and the exports; the declaration and the table are in `p6/int.zig` and `p6/num.zig` as one
   generic over the allocator's source (`Repr(Source)`), and in `p6/str.zig` as plain constants (P6str
   allocates nothing). Why: a declaration beside the exports cannot be linked into the unit-test root, and
   the first version of P6int's test declared the REPR a second time; with the generic the tests build the
   shipped declaration over `std.testing.allocator` (the ledger's R13; `p6-num-str.md` section 2).
2. **What the three share (5.4).** The spec lists four things: `type_object_for`, the unbox rewrite, the box
   rewrite of P6num and P6str, and `deserialize_stable_size` with the REPR data's allocate and free. Built:
   `p6/shared.zig` has those and ten more pieces under the same rule (C text that is the same up to a type or
   a constant): the storage-spec getter, the one switch on the width (`byWidth`), the C-type-code lookup, the
   width list and its test, the box serializer and deserializer, the unaligned value access (`valueAt`), the
   REPR data cast, the value's offset, the pointer aliases and the export loop (`exportSymbols`). Why: each
   would otherwise be the same lines in two or three files, which the plan calls a defect. The reviews of
   Tasks 3 and 4 found no behaviour of a REPR changed by a shared piece (R14, R15; `p6-cost.md` section 3
   has the table of who uses what).
3. **The switch (5.1).** Beside "a name that matches no line is a build error", three more configure-time
   errors were built: an empty name in the list, two `[zig-reprs]` lines with one name in `build/sources.list`,
   and a selected REPR whose import line is missing from `src/zig/root.zig` (the line is compared whole, so a
   commented-out line fails). A name given twice in the list is accepted (R3; `docs/zig-build.md`, "The
   switch").
4. **The differential programs (7 item 2).** Built beyond the list: the spesh census (every instruction the
   specialiser was given for the programs' frames, compared between the sides; it is what holds the three
   spesh hooks to the C's rewrites), `p6-serial.nqp` as its own program with a cross-read, cases for the
   write barriers and the mark through collections, and native calls with unsigned arguments in the Raku half
   (the spec rests NativeCall on Rakudo's `t/04-nativecall` alone). Why: the review of Task 2 found the
   programs could not tell a wrong rewrite or a missing barrier from a right one (R9); four mutants of the C
   P6str then showed that they can.
5. **The candidates of 5.3** were read, not run, when this document was written. All nine were run and
   confirmed (`p6-differences.md` section 1, C1 to C9), three with a qualification: C6's NULL REPR data and
   C9's effect are read only, and C7's NULL root has no visible effect in a run. Fifteen more differences
   were found (D1 to D15).
6. **The layouts (5.5).** As written, with one addition: the probes of `layout_probe.c` measure alignment
   with `offsetof`, not with `moar.h`'s `ALIGNOF`, which is arithmetic on a null pointer unless
   `HAVE_ALIGNOF` is defined, and nothing defines it (OB35; a safe test build trapped in the probe at Task 3).
7. **The boxing benchmark (8.2).** The bar is as written. The control's own spread per kind turned out to be
   1.7 to 7.2 percent without the specialiser (`p6-bench-control.md`), so by "whichever is larger" the bar
   per kind is that spread and is weak. Added as evidence, not as stop rules (R5): the sums of kinds beside
   the control's spread of the sums, and per kind the user-space instruction count of head against control,
   which repeats to a few hundredths of a percent (`p6-bench.md`).
8. **The measurement (3).** The spectest's roast was fb1d87214 when the base gates first ran and
   8a08413a1 (the latest upstream) for their re-run and for Task 5; section 3 already says "the latest
   upstream commit".
