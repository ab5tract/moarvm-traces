# Stage 6: Comprehension Test, 2026-12-11

Target: `traces/llm/specs/2026-12-11-zig-p6opaque-repr-design.md`; FeatureRange 1-370, DetailedRange 371-484.
Reviewer: egm-comprehension (Opus), no document standard, no GoldfishContext (the target alone). Completed.

## FeatureRange (lines 1-370)

**What this proposes**
The campaign rewrites MoarVM's P6opaque representation in Zig. That covers the whole C file, including the
roughly 660-line specialiser hook and the `DEBUG_HELPERS` dump. P6opaque lays out ordinary objects as
attribute slots, some holding pointers and some holding native values stored inline. The Zig version keeps the
same exported C symbols and the same struct layouts, and a build option (`-Dzig-reprs=...,P6opaque`) picks it
instead of the C file.

Before any port code, a C "interlude" fixes the known and candidate bugs (OB79/80, OB116, X1-X11, OB67, OB81,
M10), one commit per root cause, each with a test that fails first. The fixed C then becomes the "control". A
C baseline is recorded next: a vtable dump, a P6opaque differential program set, a specialiser census and
layout probes. The port follows in three steps: everything except the hook, a first boot with the specialiser
slot NULL, then the hook. One gate compares the whole port with the control. If the gate fails, a hunt of at
most three hypotheses follows, and only after that is a per-slot C/Zig fallback table built.

**How the existing system works, per this document**
MoarVM already lets four REPRs be built in Zig or C: VMArray, P6int, P6num and P6str. A `[zig-reprs]` line in
`build/sources.list` maps a Zig file to the C file it replaces and drops that C file whole. A separate Perl
build applies every line and cannot select per REPR. P6opaque.c has a large REPR-data block plus a name map,
and C outside the file reads them directly (spesh, deopt, the debug server, serialization, containers, the
dispatcher, the interpreter's `sp_p6o*` ops). A mixin can replace an object's body at run time, and the old
body is freed at a safepoint. Serialization has a "repossession exchange" that can move REPR data between
STables. The specialiser hook rewrites attribute, box and delegate ops into fixed-offset `sp_p6o*` ops.

## DetailedRange (lines 371-484)

**What this proposes**
Work happens on a branch `zig-p6opaque` off `0db6c385c`, through an eight-task ladder: interlude records,
interlude fixes plus the new control, C baseline, port without the hook, the hook, the dump with
`-Ddebug-helpers`, the whole gate (with hunt and fallback if needed), then docs and review. The section lists
every file to create or change by phase. In C: P6opaque.c, containers.c, serialization.c, and
interp.c/optimize.c only if M10 reproduces. In Zig: mirror edits to the existing Zig REPRs, the new
P6opaque.zig root and its sub-files, test files, build options and docs. It also lists the bench tooling and
the trace records.

**How the existing system works, per this document**
Builds run through `traces/llm/bench/pb-base-raw/build.sh` under a 10 GB systemd memory scope, with named
install prefixes. Unit tests run through `unit.sh` in three selections. The differential driver
`tools/bench/repr/diff.sh` compares program output byte for byte between builds. A spesh census script counts
the specialised ops each build emits. Today `p6opaque_test.zig` and `docs/zig-build.md` both say P6opaque is C
in every build.

## Findings

No Blockers (both ranges could be paraphrased). Major 8, Nit 10.

- **C1 (Major).** Ruling letters (ruling 1 "C", ruling 2 "B", hunt bound "A", ...) point at option lists in
  the concepts brief and collide with this document's Alternatives A-M (lines 111, 270, 288, 297, 305, 313,
  320, 327, 334, 341, 347, 355, 368). Line 270 under Alternative A reads as if Alternative C was chosen; line
  368 "synthesis alternative G" collides with Alternative G. Fix: name each chosen option in words.
- **C2 (Major).** REPR, STable and compose are never defined (lines 16, 129, 205, 67-69, 99).
- **C3 (Major).** X1-X3 and X6-X10 are never described (only X1 at 401); X11 has no count or location (lines
  51-52, 70-72, 120-125, 384, 400-401).
- **C4 (Major).** Register IDs cited without meaning: OB52, OB78, OB193, m1, P9 (45); OB61, OB13 (104); OB15b
  (169); OB194-OB196 (339). "OB13's signature" (104, 235, 477) is a counting rule whose signature is never
  stated.
- **C5 (Major).** Evidence artefacts undefined: "KB2/KB3 rows", "the KB rows", "KB2 `layout` rows", "the
  collector oracle" (86, 136, 140, 158, 231).
- **C6 (Major).** "Walker", "the reader" (resolved only at 128), "the repossession exchange", "a row", "a stub
  that already has objects" are not explained (50, 67, 73, 134, 311, 339).
- **C7 (Major).** Line 401 says "Why: rule 6" for the P6opaque.c fixes; ruling 6 is OB67/OB81 (334); the fixes
  fall under rulings 3, 4 and 5. "Rule" versus "ruling" also collides with the standing rule (26).
- **C8 (Major).** "The Perl build" and "both parsers" assume a second build system; "OB15b's limits" are not
  stated (83, 169, 220, 267).
- **C9 (Nit).** The current default selection is never stated; line 468's "P6opaque only" selection appears
  nowhere else (144, 170, 468).
- **C10 (Nit).** Goal 6 "the whole-port gate (section to come)" (85): it is Technical Plan 4.1.
- **C11 (Nit).** Goal 1 allows "a unit test or probe" (64); 1.1 and the Verification Plan require a unit row
  (126, 469).
- **C12 (Nit).** "NULL table" is ambiguous (200, 437, 444).
- **C13 (Nit).** Reasons unstated: ASan/LSan only on the control (88, 236); equal-length prefix names (467).
- **C14 (Nit).** Unlinked tools: `dumpOps`, "the length-ignoring raw calls VMArray uses",
  `moar.freeAtSafepoint`, `unit.sh` (no path), "layout randomisation, eight layouts a side" (148, 203-204,
  468, 480).
- **C15 (Nit).** Ruling 8 never appears though line 9 says "ten rulings".
- **C16 (Nit).** "10 GB cap" (302) explained only at 464.
- **C17 (Nit).** Typo, line 26: "should ever by ported" (the author's quoted words; keep as a quotation).
- **C18 (Nit).** Forward references to the concepts brief: "the refresh", "the 2026-12-06 review's count",
  bare "ruling N" (8, 50, 101, 212).
