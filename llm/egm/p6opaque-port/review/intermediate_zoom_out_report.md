# Stage 8: Intermediate Zoom Out Review (consolidated mode), 2026-12-11

Target: the whole spec, not edited since Stage 5. Reviewer: egm-zoom-out (Opus), standard zoom-out-standard,
auditing zoom_out_report.md, comprehension_report.md and critic_report.md. Read beyond them (checked):
build/sources.list 220-245; Configure.pl 568, 871, 1134-1172; P6opaque.c 1140-1179, 1290-1339, 1545-1579,
2840-2980; greps of `inlineable`, `DEBUG_HELPERS`, `MVM_dump_p6opaque`; p6/shared.zig 238-277;
vmarray/storage.zig 280-299; moar.zig 325-382; p6int_test.zig 1-20, 1140-1159; repr_test.zig; docs/zig-build.md
805-808, 1318-1362; tools/bench/repr/README.md; register rows OB13, OB15b, OB61, OB67, OB80, OB116,
OB194-196; the two branch refs.

Verdict: objective and context sufficient; the core design sound and lean. Most earlier additions are
wording; a few add machinery the design does not need. Blocker 1, Major 5, Nit 8.

## A. Missed by every earlier stage

- **N1 (Major, checked). The twin-test pattern already gives an in-process C/Zig comparison.**
  p6int_test.zig:4-11, 1152 run each case through `test_table` (the Zig table from the export-free
  directory) and the linked library's table; docs/zig-build.md:1328-1334 makes it the rule for the next
  REPR. In the control selection (C P6opaque linked) the Zig compose, reader, attribute and box functions can
  run on the same hand-made types and their REPR data be compared field by field before Zig P6opaque boots.
  It covers the catalyst's dumper (Stage 5 F1), Z6's checkpoints, the "kept available" differential and much
  of the fallback; it removes Alternative D's main con. Limit: only non-throwing paths in-process (throwing
  ones by `childRun`, p6int_test.zig:20). Fix: Task 4 tests in the P6int pattern, run in the control
  selection, in Task 4's exit; drop the separate dumper; item 20 "both tables".
- **N2 (Major, checked). OB13 is fixed** (register 258: `c0c9064c5`, 0 in 10,000), but the spec treats it as
  noise counted against the control's rate (104-105, 235, 477). Remove it; an OB13-signature crash is a gate
  failure. Keep OB61 (open, register 309).
- **N3 (Major, checked). The gate never runs the Perl build,** which takes Zig P6opaque from the line's
  commit (Configure.pl 1139-1141, 1156); OB15b was exactly that gap. Add one `Configure.pl --zig` build,
  install and nqp `make test` to 4.1; replace "the Perl build is unchanged".
- **N4 (Nit, checked). The base-branch nit is spurious:** both refs hold `0db6c385c`. Drop Z7, D-N6, T9.
- **N5 (Nit).** Alternative I's con is contradicted by the register (OB67: "Rakudo's mixin of a `Scalar` has
  no container spec", 108); the reason to fix OB67 is the standing rule. Answers D-M8, T2, S24.

## B. Earlier proposals: needed, scope creep, or conflicting

- **B1 (Blocker).** Default "only after the gate" (170): take Z1/F2(b) (accept the default includes
  P6opaque from Task 4; control and head as explicit lists; delete 170). Reject the "not in the default"
  parser marker (the machinery Alternative A was rejected for) and a branch-local option. Return the
  sentence to the author as an open question (Z8, D-N4, S5).
- **B2 (Major).** Control and head (D-M2, S2), wording only: control = port head with
  `-Dzig-reprs=VMArray,P6int,P6num,P6str`, head = same commit, default (docs 805-806); the interlude's last
  commit is the recorded C reference.
- **B3 (Major).** Layout step (D-M5 vs Z5): the copies differ (1160-1171, 1309-1313, 1567-1568). Compose
  flattens only INLINED specs (847, 1054), so a non-inlined flattened row comes only from a crafted file.
  Register the divergence in Task 1; the reader's first pass refuses it next to X5; share only the identical
  step (align, advance by `attribute_storage_bytes`); keep checks and messages at the call site. Reject Z5's
  parameterised function. Reword "replacing the five copies".
- **B4 (Major).** Definitions: needed: one line per X1-X11 and M10; chosen options in words; the brief's
  path (traces/llm/egm/p6opaque-port/concepts_brief.md); "OB15b's limits" (OB15b is fixed; cite
  Configure.pl:1139-1141). Not needed: a glossary of REPR, STable, compose; pointers, not prose, for KB2/KB3,
  the oracle, OB IDs.
- **B5 (Nit).** Risks section: optional; gather what exists (crafted files: X5, OB79/80, B3's row; the
  spesh-off window; OB61; OB195/196; the hunt's build limits), no new tasks; OB13 out.
- **B6 (Nit).** Fallback (D-M9): conflicts with YAGNI; shrink 4.3 to "designed then and taken to the
  author"; move the group list to the brief.
- **B7 (Nit).** Upstream changes (D-M10): already answered by the same-commit control and the mirror rule;
  one sentence.
- **B8 (Major).** The dump and `-Ddebug-helpers` (Z4, D-M1, D-M7, D-N7) conflict as written.
  `MVM_dump_p6opaque` has no prototype or caller (gdb only); the other three `DEBUG_HELPERS` blocks were never
  compiled by the zig build. Narrow: `-Ddebug-helpers` compiles `dump.zig` only, own commit; the other C
  files' define left out of this campaign; Perl `--debug` pass-through a Nit, the author's call. The dump's
  leak (2903-2905): register, do not port. The process-global `dump_p6opaque_seen` (2849): accepted
  debugger-only design. Return the option to the author with B1.
- **B9 (Nit).** Calloc helper (Z2, S9): a zeroing helper in moar.zig next to `freeAtSafepoint`;
  `ReprDataStore` is the wrong reuse (uninitialised create, 249-253; clears `st->REPR_data`, 275). Name both
  helpers in Non-Goals.
- **B10 (Nit).** Drop the Rakudo-startup census (D-M6); "census equal" over the `--programs` sets only.
- **B11 (Nit).** Interim differential also with the specialiser on (D-N5).
- **Wording (Nit), take as is:** C10/D-N1/S1/T4, C7, S3, S6, C11, S10, T7, T8, T10, S20, C17 ([sic]).

## C. Not re-opened

Ruling 4 (OB116/X4 arms kept and fixed, plus the X5 check). Inferred, not checked: X5's check reads the
P6int/P6num/P6str REPR data of a flattened STable in the reader's first pass; say what happens when that
STable is a stub without REPR data (`deserialize_stable_size` already calls `get_storage_spec` there, 1159).

## Summary

Needed: B1, B2, B3, B4, N1, N2, N3, B9, B10, the leak half of B8. Reject: the parser marker, a branch-local
option, Z5's parameterised function, a fully specified fallback, a separate dumper, the broad
`-Ddebug-helpers`, a glossary, a standalone upstream policy. Spurious: Z7, D-N6, T9.
