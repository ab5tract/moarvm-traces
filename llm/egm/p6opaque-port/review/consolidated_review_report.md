# Consolidated Goldfish review: P6opaque port design, 2026-12-11

Target: `traces/llm/specs/2026-12-11-zig-p6opaque-repr-design.md` (484 lines; FeatureRange 1-370,
DetailedRange 371-484). Mode: consolidated, all rubrics (the author's choice). GoldfishContext (the author's
list): docs/zig-build.md, build/sources.list, traces/llm/bench/cfix-open-bugs.md, src/6model/reprs/P6opaque.c
and .h, src/zig/6model/reprs/, tools/bench/repr/README.md. Every reviewer on Opus; none failed.

| Stage | Reviewers | Report |
|---|---|---|
| 5 Initial Zoom Out | zoom-out, inventive-catalyst | `zoom_out_report.md` |
| 6 Comprehension | comprehension (target alone) | `comprehension_report.md` |
| 7 Critic | design, structural, style | `critic_report.md` |
| 8 Intermediate Zoom Out | zoom-out (audit of 5-7) | `intermediate_zoom_out_report.md` |
| 9 Implementation Readiness | implementation-readiness, codebase-details, style | `implementation_readiness_report.md` |

The spec was not edited between stages. Stage 8's audit is used below to settle conflicting proposals; where
the controller checked a claim itself, it says so.

Verdict: the design's direction survives every stage (C fixes first, layouts frozen, hook last, per-slot
table only as a fallback, a bounded hunt). It is not ready to plan from: one blocker raised by five
reviewers, two items that need the author's ruling, and a set of missing tooling decisions.

## 🔴 Blockers

**A1. The default selection cannot stay at four REPRs until the gate.** Line 170 says it does; the build
applies every `[zig-reprs]` line by default (`build/sources.list:233`, `build/zig/options.zig:86-110`), and
the Perl `--zig` build reads every line (Configure.pl 1138-1168). From the commit that adds the line (Task 4),
every default zig build and every Perl `--zig` build uses Zig P6opaque with a NULL `spesh` slot, before any
gate. Stage 8 rejects a "not in the default" parser marker (the machinery Alternative A was rejected for)
and a branch-local option, and recommends: accept that the branch's default includes P6opaque from Task 4
(nothing is pushed or merged before the author's word), name the control and head as explicit
`-Dzig-reprs` lists, delete line 170. This is one of the two finalisation additions, so it is **the
author's ruling** (Q1 below).

## 🟡 Majors

**A2. The OB116/X4 fix as written does not fit the code (ruling 4 needs restating).** Checked by the
controller (P6opaque.c 2342-2372; P6bigint.c 140-151). The `box_u` arm emits `sp_fastbox_bi`, which takes a
uint64 register: there is no negative value to throw on; the bug is that the emitted op treats the value as
signed, so a value above 2^63 would be boxed as a negative big integer. The `unbox_u`/`decont_u` arm folds a
known value to `const_i64` at specialisation time (it cannot throw there; it would have to decline) or emits
`sp_p6oget_bi`. And P6bigint's own `get_uint` throws only for big negatives: a negative small integer is
returned as is, so an arm that throws on every negative value would make specialised and unspecialised code
differ. The spec's wording ("throw on a negative value with P6bigint `get_uint`'s text") was the
controller's, not the author's; the author ruled "keep the arms, made unsigned". The shape per arm, and
whether P6bigint's small-negative path is a sibling bug, are **the author's ruling** (Q3).

**A3. `-Ddebug-helpers` is broader than the dump needs, and its wiring is wrong.** The option as written
defines `DEBUG_HELPERS` for three unrelated C files the zig build never compiled. Stage 8: narrow it to
compiling `dump.zig`, in its own commit. Wiring the plan misses: `zig_options` in build/zig/zigimpl.zig 67-76,
the repr-test options in build.zig 127-133 and 165, the import gate in root.zig, who exports
`MVM_dump_p6opaque`, the export-set rule under the option, a unit run on that build. A Perl `--debug --zig`
build would lose the dump silently (Configure.pl 568, 869-874); a pass-through is a one-token addition. The
option is the second finalisation addition: **the author's ruling** (Q2). The dump's own C leak (three
unfreed `MVM_string_utf8_maybe_encode_C_string` results, P6opaque.c 2903-2905) is registered and not
ported; its process-global `dump_p6opaque_seen` is accepted as a debugger-only design.

**A4. The gate's control contradicts the same-commit rule.** "Control = the interlude's last commit ...,
head = the same commit with P6opaque added" cannot hold the port's code. Control = the port head with
`-Dzig-reprs=VMArray,P6int,P6num,P6str`; head = the same commit with P6opaque in the list; the interlude's
last commit is the recorded C reference (docs/zig-build.md 805-806).

**A5. The differential driver cannot run the settings the plan asks for.** `diff.sh` has two fixed settings
(`spesh` = blocking, `nospesh`), strips the caller's `MVM_*` variables, and accepts only
`--programs=vmarray|p6|all`. Non-blocking spesh and JIT off are unreachable; Task 4's "specialiser off only"
has no mode, and with the head's slot NULL the P6 set's census check fails by design. The plan must name the
new settings, a nospesh-only mode (or the checks expected to fail at Task 4), the p6opaque program names and
their serial/census/same-output membership, whether `all` includes them, how error programs print, and how
racing atomics print deterministically.

**A6. The census.** `spesh-census.py` keeps only the program's routines (a Rakudo startup yields nothing),
prints lines not counts, misses `const_i64`/`const_n64`/`const_s` from the hook's fold arms, and can tell arms
apart only by comments the attribute arms do not write. Stage 8: drop the Rakudo-startup census; "census
equal" over the `--programs` sets; the plan names the tool change. Since comments enter the census, the Zig
hook reproduces the C's comment text byte for byte.

**A7. Use the existing twin-test pattern** (Stage 8 N1, superseding the Stage 5 dumper and the Task 4
checkpoints). P6int's tests run each case through the Zig table and the linked table in one process
(p6int_test.zig 4-11, 1152; docs/zig-build.md 1328-1334). In the control selection the Zig compose, reader,
attribute and box functions can be compared with the C on the same hand-made types, REPR data field by
field, before Zig P6opaque boots. Throwing paths go through `childRun`. Task 4's exit gains "the twin tests
pass in the control selection"; item 20 reads "both tables". The "kept available" paragraph and Alternative
D's main con are rewritten.

**A8. OB13 is fixed** (register 258, `c0c9064c5`, 0 in 10,000), but the spec counts it as noise against the
control's rate. An OB13-signature crash on the head is a gate failure. OB61 stays the only known open crash.

**A9. The gate never builds with Perl,** which takes Zig P6opaque from the line's commit. Add one
`Configure.pl --zig` build, install and nqp `make test` to the gate; replace "the Perl build is unchanged"
and "OB15b's limits stand" (OB15b is fixed) with the actual limit (Configure.pl 1139-1141).

**A10. The layout step.** The C copies differ: `deserialize_stable_size` lays a non-inlined flattened STable
out as a pointer; the reader's passes always use `spec->align`/`bits`; the second pass skips the align-0
check. Compose flattens only inlined specs, so a non-inlined flattened row comes only from a crafted file.
Register that divergence in Task 1 and refuse the row in the reader's first pass next to X5; share only the
identical step (align, advance by `attribute_storage_bytes`) in `layout.zig`; keep each site's checks and
messages at the site. X5's check needs the first pass to keep each slot's flattened STable (it reads and
drops it today), freed on unwind.

**A11. M10's fallout is wider than listed.** `sp_sub_I` and `sp_mul_I` read the bigint body like `sp_add_I`
and `sp_bool_I`; optimize.c emits all four; the x64 JIT emits the same raw reads (emit.dasc 2499-2582,
graph.c 1871-1874). If M10 reproduces after OB81, the fix shape (a real-data hop in interp.c and the JIT, or
optimize.c declining the rewrite) is a choice for the author then.

**A12. The interlude needs a candidate table, and the plan an amendment point.** X2, X3, X6-X10 and the X11
sites are described nowhere in the spec or the register; line 8's brief path is wrong (the brief is at
`traces/llm/egm/p6opaque-port/concepts_brief.md`). Add one line per candidate (site, suspected defect, why
the port depends on it) and state that Task 1 ends with a plan amendment, approved by the author, that fixes
the interlude's file list.

**A13. Unnamed pieces the implementer would otherwise invent.** The calloc helper (none exists; a zeroing
helper in src/zig/moar.zig next to `freeAtSafepoint`, not `ReprDataStore`, whose create is uninitialised and
whose free clears `st->REPR_data`); the unit driver (a `po` unit.sh with the selections spelled out as
`-Dzig-reprs` values); the vtable test and where intended rows (Task 4's `spesh null`) are recorded; the
tests that consume the tsv and the layout probes (the p6int pattern); the test cases and exact messages for
each fix; commands for the export comparison, the collector oracle (`tools/bench/gc/oracle.sh`), the KB rows,
full cleanup and stress, the cost runs and layout randomisation; which nqp and Rakudo each side uses; an
exact file list (no globs over hand-written files; no "merged if under about 80 lines").

**A14. Pass conditions.** Full cleanup and stress, the collector oracle, ASan/LSan on the control, valgrind
on the safe head, and Task 8's "review clean" have no stated outcome; "the hunt and the fallback only if
needed" has no trigger; "not explained at once" has no test.

**A15. Rejection rationales and ruling labels.** Ruling letters collide with the Alternatives' letters
(ruling 1 "C" under Alternative A reads as Alternative C); "synthesis alternative G" collides with
Alternative G; Alternative I has no technical reason (and its stated con is contradicted by the register:
the reason to fix OB67 is the standing rule); E, F, H, J restate the choice. Name chosen options in words,
link the brief, give each rejection a trade-off. "Rule 6" at line 401 is ruling 3-5.

**A16. Fallback (4.3).** Stage 7 asked for its mechanism now; Stage 8 rejects that as YAGNI. Resolution:
shrink 4.3 to "if the hunt does not place the cause, the per-slot table is designed then and taken to the
author before any code"; the group list moves to the brief.

**A17. A Risks section** (feature-spec standard): gather what is already in the spec (crafted precompiled
files: X5, OB79/OB80, A10's row; the spesh-off window; OB61; OB195/OB196, OB194 being fixed; the hunt's build
limits; upstream changes handled by the same-commit control and the mirror rule), with no new tasks.

## 🟢 Nits

Stale "(section to come)" at line 85 (four reviewers); Goal 6 narrowed to "no difference on 4.1's checks";
"unit test or probe" vs "unit row"; "ruling 8" is the controller's mechanical decision and should be named so;
the [sic] on the author's quotation; one cross-reference form; "census equal to the C baseline";
`repr_test.zig:3-5` also says P6opaque is C; reuse named (`shared.exportSymbols`, `moar.OpInfoHead`,
vmarray/spesh.zig, `type_has_been_used`); the doubled `systemd-run`; item 6's paths; the interim differential
also with spesh on; the diagram; bullet markers; the remaining style items of Stages 7 and 9.

**Dropped as spurious:** the base-branch nit (Z7, D-N6, T9): `zig-hash-engine` and `zig-known-bugs` both
hold `0db6c385c`.

## Questions for the author

- **Q1 (A1).** Accept that the branch's default includes P6opaque from Task 4, with explicit control and head
  lists, and delete "only after the gate"? Or hold the line back until the gate-passing commit?
- **Q2 (A3).** `-Ddebug-helpers` compiles only the Zig dump, or also turns on `DEBUG_HELPERS` for the three
  C files? And should Perl `--debug` pass it through?
- **Q3 (A2).** The OB116/X4 arms: `box_u` treats its uint64 value as unsigned (a new unsigned box op, or the
  arm declines the rewrite); `unbox_u` declines on a known negative and reads unsigned otherwise; and is
  P6bigint's small-negative `get_uint` a sibling bug for the interlude?

## Traceability

| Item | Raw findings |
|---|---|
| A1 | S5-F2 (catalyst), Z1, Z8, D-B1, T3, S5, C9, N-B1 (Stage 8), IR-B1, CD-B1, IS17 |
| A2 | CD-M4 (checked by the controller) |
| A3 | Z4, D-M1, D-M7, D-N7, B8, IR-M4, CD-M7 |
| A4 | D-M2, S2, B2, IS16 |
| A5 | IR-M1, CD-M1, CD-M2, CD-M6, IR-M9 |
| A6 | D-M6, B10, IR-M2, CD-M5, IS10 |
| A7 | S5-F1 (catalyst), Z6, N1 (Stage 8) |
| A8 | N2 (Stage 8) |
| A9 | N3 (Stage 8), D-N3, C8 |
| A10 | Z5, D-M5, B3, IR-N6 |
| A11 | CD-M3 |
| A12 | Z3, C3, C4, C5, C6, D-M4, S4, B4, IR-M8, CD-N1 |
| A13 | Z2, S9, B9, IR-M3, IR-M5, IR-M6, IR-M7, IR-M10, CD-M8, CD-M9, CD-M10, CD-N3, CD-N4, CD-N5, IR-N1, IR-N2, IR-N5 |
| A14 | S6, IS2, IS3, IS4, S10 |
| A15 | C1, C7, T2, T5, D-M8, S24, S27, N5 (Stage 8), IS1 |
| A16 | D-M9, B6, IR-M11 |
| A17 | T1, D-M3, B5, D-M10, B7 |
| Nits | C10, D-N1, S1, T4, S3, C11, C15, C17, T11, IS9, CD-N2, IR-N3, D-N5, B11, T7, T8, T10, S7-S28, IS5-IS19, C2, C12-C16, C18, D-N2, D-N4 |
| Dropped | Z7, D-N6, T9 |
