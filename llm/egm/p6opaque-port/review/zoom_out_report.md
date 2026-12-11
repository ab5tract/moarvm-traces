# Stage 5: Initial Zoom Out Review, 2026-12-11

Target: `traces/llm/specs/2026-12-11-zig-p6opaque-repr-design.md` (whole file). GoldfishContext:
docs/zig-build.md, build/sources.list, traces/llm/bench/cfix-open-bugs.md, src/6model/reprs/P6opaque.{c,h},
src/zig/6model/reprs/, tools/bench/repr/README.md. Reviewers (Opus): egm-zoom-out (standard
zoom-out-standard), egm-inventive-catalyst (Mode REVIEW). Both completed.

# Part 1: egm-zoom-out

Read: persona, standard, the whole target; build/sources.list 225-245; P6opaque.h 100-144; docs/zig-build.md
1318-1362 and 1207; src/zig/moar.zig 320-382; p6/shared.zig 235-274; p6opaque_test.zig 1-20; grep hits in
P6opaque.c, the register, tools/bench/repr/README.md, Configure.pl. Not read in full: P6opaque.c, VMArray.zig,
vmarray/.

Verdict: passes the context check, focused on the root problem, mostly lean; the per-slot table deferral and
the bounded hunt are the right YAGNI calls. Blocker 0, Major 3, Nit 5.

**Z1 (Major). The default selection "after the gate" has no mechanism.** 3.1 (line 170), item 15 (433-434),
Task 4 (387). The default `-Dzig-reprs=true` applies every line (sources.list:233, checked), so the line
added in Task 4 puts Zig P6opaque in the default long before Task 7. Holding it back needs new machinery in
both parsers, or holding the line back breaks the gate's head ("the same commit with P6opaque added").
Simplest: control and head as explicit lists (as 4.1 does), accept the default includes P6opaque from Task 4,
drop or reword line 170; docs/zig-build.md:1359-1361 already describes this (checked).

**Z2 (Major). The calloc helper does not exist, and the P6 family has an allocation component.** Non-Goals
94, 3.5 (203-206). `moar.freeAtSafepoint` (moar.zig:331) and `moar.mvm_allocator` (346-382) exist (checked);
no calloc helper under src/zig (grep, checked). `p6/shared.zig:247-274` has `ReprDataStore(Source, Data)`
with create/destroy/gcFreeReprData, and shared.zig:244-246 states "allocated and freed through these and only
through them". The spec should say whether P6opaque's REPR data goes through `ReprDataStore` (with a zeroing
create) or a new local calloc. `ReprDataStore.gcFreeReprData` clears `st->REPR_data` (shared.zig:261-262),
which P6opaque must not (spec 201), so reuse covers create/destroy only. A calloc helper belongs in moar.zig
next to `freeAtSafepoint`.

**Z3 (Major). The interlude is defined by labels the spec never explains.** The Problem (49-54), Goal 1
(63-74), 1.1 (120-135), Alternatives F-K. X1-X11, M10, "ruling 2/5/6/7/9/10", KB2/KB3 rows, OB15b,
"synthesis alternative G" (368), "rule 6" against "ruling 6" (401 vs 404). Only X1 (400) and M10 (53) get a
hint. X1-X11 have no register entries yet. A table, one line per X item and M10 (site, suspected defect, why
the port depends on it), would make the spec stand alone and let a reviewer judge each item.

**Z4 (Nit).** `-Ddebug-helpers` is build-wide (Perl's `--debug`, Configure.pl:568, checked); it is only
"reported", not approved. Make it its own commit with its own check, separate from the Zig dump.

**Z5 (Nit).** The one layout-step function must carry each call site's error text and checks as parameters:
compose (P6opaque.c:857), the stable-size reader (1162, 1311) and the order of checks (1151-1183) differ
(checked). Byte-identical output and "one program per error message" depend on it. The reviewer counted four
sites (about 827, 1034, 1151, 1294), not five (inferred).

**Z6 (Nit).** Name checkpoints inside Task 4: export-free functions can be unit-tested against the linked
library before boot (docs/zig-build.md:1328-1334, checked), for example layout and serial against a C
REPR-data dump.

**Z7 (Nit).** The base names `zig-hash-engine` at `0db6c385c`; the workspace is on `zig-known-bugs` at that
commit. Name the commit alone or both branches.

**Z8 (Nit).** Open Questions says "None open" while Status says two additions were reported, not approved.
List them as open until the author rules.

Sound (no finding, checked): the deferred per-slot table; the three-hypothesis hunt and the optional
in-process differential; no allocator inside the port; layouts via translate-c with comptime asserts and
`layout_probe.c` (docs 1350-1358); exports through `shared.exportSymbols` (shared.zig:551; P6int.zig:68);
fixing the C first, one commit per root cause; root-component edits (containers.c, serialization.c).

# Part 2: egm-inventive-catalyst

Target: traces/llm/specs/2026-12-11-zig-p6opaque-repr-design.md. Reviewer: egm-inventive-catalyst (Opus).

Read: the persona; the whole target; build/sources.list 225-245; P6opaque.h 1-144; P6opaque.c 1188-1387 and
2846-2980; the header and compose usage of src/zig/6model/test/p6opaque_test.zig; the OB67/OB79/OB80/OB116
rows of the register. Skimmed: docs/zig-build.md, the merged Zig REPR sources, tools/bench/repr/README.md.

Not false compromises (checked): compose and the reader disagreeing on NULL-versus-allocated (the writer's
present/absent flags, P6opaque.c:1208-1215, 1223-1240); the deferred per-slot table, the three-hypothesis
hunt and the NULL spesh slot until the hook task (spec 193-195, 240-250); MVM_malloc-backed bodies and the
mirror rule (spec 142-144, 203-206).

## Finding 1 (Major, advisory): the REPR-data differential need not be in-process

- Scope: "Not taken, kept available" (spec 365-369); Technical Plan 3.4 (197-201); the Task 4 exit (387).
- The spec drops the field-by-field comparison because nothing compiles C and Zig P6opaque into one binary
  (checked). The comparison need not run in one process: the three structs are a frozen public layout
  (P6opaque.h:23-99, checked) and byte-identical by construction, so a dumper reading `st->REPR_data`
  through the header gives the same output whichever implementation filled it. The harness already
  composes hand-made classes on a booted VM and runs on whatever table the selection links
  (p6opaque_test.zig:1-11, 109, checked).
- The serialization check does not cover the derived fields: `serialize_repr_data` writes num_attributes,
  flattened_stables, mi, auto_viv_values, the box slots, unbox_slots, the name map and the delegate slots
  (P6opaque.c:1198-1259, checked), not attribute_offsets, gc_obj_mark_offsets, initialize_slots,
  gc_mark_slots, gc_cleanup_slots or storage_spec.
- Resolution: a selection-independent REPR-data dumper in the Zig unit-test support, walking every field
  (sentinel and -1 lists, unbox_slots 0xFFFF, NULL versus allocated); its output recorded on the control in
  Task 3 for hand-composed types and the same types after a serialize/deserialize round trip; "dump equal to
  the control's" in Task 4's exit and the static checks. The NULL table of 3.4 becomes a compared artefact.
- Liabilities: a third reader of the layout (comptime asserts limit the risk); a pointer-free output format
  (debug names or indices); one more recorded file; it does not localise consumer faults.

## Finding 2 (Nit): "the default selection after the gate" has no mechanism

- Scope: Technical Plan 3.1 (spec 169-170); the Verification Plan's "the default" (468).
- Under the grammar the default is "every line" (build/sources.list:233, checked); adding the line in Task 4
  puts P6opaque in the default at once. "unit.sh in ... the default" is ambiguous (four REPRs or five).
- Resolution: (a) add the line only at the gate-pass commit, selecting by name before via a branch-local
  option; or (b) accept the default changes in Task 4, drop the sentence, and name the control selection.
- Liabilities: (a) a temporary build difference; (b) intermediate commits default to an ungated REPR
  (harmless while nothing is pushed; say so in commit messages).
