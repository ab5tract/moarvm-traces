# Stage 7: Critic Review (single pass, uninterrupted), 2026-12-11

Target: `traces/llm/specs/2026-12-11-zig-p6opaque-repr-design.md`, FeatureRange 1-370, with the
GoldfishContext. Reviewers (Opus): egm-design and egm-structural (standard feature-spec-standard), egm-style.
All completed.

# Part 1: egm-design

Read: persona, standard, lines 1-370; P6opaque.c and .h; build/sources.list; docs/zig-build.md (zig-reprs
sections); Configure.pl (sources-list parser, flags); the register (OB15b, OB67, OB79-81, OB116,
OB194-196); tools/bench/repr/README.md; the Zig REPR tests and allocator. Verdict: not ready. Blocker 1,
Major 10, Nit 7.

Checked correct: 2,980 lines; hook 1966-2629; DEBUG_HELPERS 2846-2980; six exports at P6opaque.h 137-144;
four `*_NO_MULTIDIM` pos_funcs slots (2669-2672); serialization.c 2704-2732 and 2725; a NULL `spesh` slot is
tolerated (optimize.c 966, 2734, 2785); `moar.freeAtSafepoint` and `moar.mvm_allocator` exist (moar.zig
331, 374); `childRun` exists (p6int_test.zig 615-623).

**D-B1 (Blocker). "The default selection becomes all five only after the gate" has no mechanism and
contradicts both builds** (167-170, Goal 3). The zig default applies every line (sources.list 233,
zig-build.md 754-755); the Perl build reads `[zig-reprs]` with `[zig]` with no per-REPR control
(Configure.pl 1139-1141, 1156). From the line's commit every default zig build and every Perl `--zig` build
takes Zig P6opaque, with no specialisation until the hook task, before any gate; "The Perl build is
unchanged" (169) is false. Fix: add the line only in the gate-passing commit (earlier work by selection
list), or a "not in the default" line marker in both parsers and the docs.

**D-M1.** Perl `--debug --zig` builds lose `MVM_dump_p6opaque`: Configure.pl 568 adds `-DDEBUG_HELPERS`; 871
passes only `-Dconfig-h -Dzstd -Doptimize -Djit` to the Zig build. Pass `-Ddebug-helpers` under `--debug`.

**D-M2.** The gate's control contradicts the same-commit rule (4.1 226-227 vs 23, 136-137, zig-build.md
805-806): the interlude's last commit has no P6opaque.zig; port commits change shared files (root.zig,
layout_probe.c, the option). Control = the port head built without P6opaque in the list; the interlude
commit is the C behavioural reference; name both roles.

**D-M3.** No Risks & Mitigations section. Unaddressed: upstream drift once the hook is ported; crafted
precompiled files as a security input (X5, OB79/80); the interim no-hook state (D-B1); spesh nondeterminism
against an "equal census" gate (D-M6); the riskiest code ported last.

**D-M4.** Identifiers undefined (X items, ruling letters, KB2/KB3, "synthesis alternative G", "OB15b's
limits"); line 8's "`concepts_brief.md` in this directory" is a broken reference (the spec is in
traces/llm/specs/; the brief in traces/llm/egm/p6opaque-port/).

**D-M5.** "One layout-step function (replacing the five copies)" is a behaviour-changing refactor: the copies
differ. `deserialize_stable_size` (1156-1171) branches on `ss->inlineable` and lays a non-inlineable
flattened STable out as a pointer; the reader's first (1306-1314) and second (1555-1573) passes always use
`spec->align`/`spec->bits`; the second pass skips the align-0 check (1567); compose (897-898, 1093-1112) uses
its own variables. A non-inlineable flattened row gets different offsets; today the size comparison at 1332
throws. Register the inlineable divergence for the interlude (fix in C first) or keep each caller's variant;
add a differential row.

**D-M6.** The census covers "a Rakudo startup", but `spesh-census.py` keys by the program file's routines
(README 83-84, 99-102); a whole-startup log is not obviously repeatable. Name the tool change or drop startup
from "census equal".

**D-M7.** The dump port meets C defects: 2903-2905 calls `MVM_string_utf8_maybe_encode_C_string` three
times without freeing (a leak per MVMCode attribute dumped); `dump_p6opaque_seen` (2849) is one
process-global vector (not thread-safe). Not in the interlude list. `-Ddebug-helpers` also turns on
bytecodedump.c:532, spesh/dump.c:981, strings/utf8.c:683 blocks never compiled by the zig build; add a
compile check.

**D-M8.** Rejection rationales missing or restating the choice: I (334), E (305-306), J (341); A (270-271);
the brief is not linked.

**D-M9.** The fallback per-slot table is underspecified and needs the machinery Alternative A was rejected
for: how statics become external (macro, objcopy, wrapper TU), how clashes with the Zig exports are avoided,
how the diagnostic build relates to the gate's builds. State the mechanism and its cost now.

**D-M10.** No plan for upstream changes to P6opaque.c after the port: each becomes a hand port with no
same-commit C control (the cost Alternative B names). State a policy (for example keep P6opaque.c compiled
as a control, or a re-port procedure).

**Nits.** D-N1 line 85 "(section to come)". D-N2 Alternative J calls OB194-OB196 open; OB194 is fixed
(register 395). D-N3 "OB15b's limits stand" (169): OB15b is fixed (register 261). D-N4 Open Questions "none"
vs the two reported additions. D-N5 run the interim differential with the specialiser on too (the NULL slot
is safe, optimize.c 966; it exercises the C layout readers). D-N6 the base branch name. D-N7 "the meaning
Perl's `--debug` gives it" (84): say "defines DEBUG_HELPERS only".

# Part 2: egm-structural (Opus; standard feature-spec-standard)

Read: persona, standard, lines 1-370; heading map from a grep of the whole file; build/sources.list
229-242; register rows for OB67, OB79, OB116. Verdict: does not pass as written; Blocker 0, Major 3, Nit 8.
Skeleton sound (no skipped levels; Problem, Goals, Non-Goals, Architecture, Alternatives present).

**Major**
- T1. No "Risks & Mitigations" section (the standard's "Risks & Limits"). Risk content is scattered: OB13
  classified not chased (104-105, 235); hunt and fallback (240-250); the spesh-off window (193-195); the
  crafted-file route X5 (51, 129-130), a security exposure not labelled as one; OB194-OB196 staying open
  (339-340, inside Alternative J's Cons). Add an H2 gathering: crafted precompiled files (X5, OB79/OB80),
  regressions the hunt does not place, OB13 noise, OB194-OB196, the spesh-off window, LTO and disk limits on
  the hunt's builds (302-303).
- T2. Rejection rationales cite the author without a link, and Alternative I has no technical rationale
  (260-363). Every Reason opens "Rejected by author (ruling N ...)" with no link to the ruling's record (line
  8's bare file name only). I (334) gives no trade-off; F (313), H (327-328), J (341) restate the chosen
  option instead of saying why the alternative loses. Link the brief per ruling and give each Reason a
  one-clause technical reason.
- T3. The "default selection" sentence (170) contradicts the build grammar (sources.list:233 "true (the
  default) every line"); no mechanism; it is one of the two reported-not-approved additions and is not
  marked as such.

**Nit**
- T4. Line 85 "(section to come)": section 4.1.
- T5. Ruling letters collide with Alternative letters; "G" used twice (270, 288, 297, 305, 368). Use
  "ruling 1, option 3" or "brief option C".
- T6. Ruling 8 never cited though line 9 says ten rulings.
- T7. "Not taken, kept available" (365-369) breaks the Pros/Cons/Reason template; give it the three fields
  ("Deferred") or move it below the lettered list.
- T8. Bullet markers: `*   ` in metadata and Alternatives, `- ` elsewhere.
- T9. Base branch named `zig-hash-engine`; the workspace shows `0db6c385c` at `zig-known-bugs`.
- T10. The diagram's column headers do not line up with the wrapped flow (252-258).
- T11. Line 26 typo in a quotation: add [sic].

Fact checks that passed (checked): P6opaque.c is 2,980 lines; P6opaque.h 137-144 has six prototypes;
`DEBUG_HELPERS` is used in exactly P6opaque.c, bytecodedump.c, spesh/dump.c, strings/utf8.c; the
`[zig-reprs]` grammar matches 3.1 apart from T3; OB67 and OB116 rows match the spec.

# Part 3: egm-style (Opus; no style standard supplied; persona audit vectors)

Read: persona, lines 1-370; checked docs/zig-build.md `-Dzig-reprs` forms, P6opaque.h 137-144 (six
declarations), src/zig/6model/test/*.tsv, src/zig/test/layout_probe.c.

**Major**
- S1. Line 85 "(section to come)": the gate is section 4.1. Replace.
- S2. Lines 226-227: "head = the same commit with P6opaque added" cannot hold port code; with 136-137 it
  reads two ways (control = interlude commit and head = port's last commit, or both the port's last commit
  with different selections). State both commits and both selections.
- S3. Goal 6 "Behaviour identical to the fixed C" (85) overstates the gate (byte-identical named outputs,
  OB13 crashes counted against a rate, cost recorded). Narrow to "no difference on the gate's checks (4.1)".
- S4. Undefined labels (49-53, 69-74, 121, 136, 169, 302, 368): X1-X11, M10, KB2/KB3, m1, P9, OB15b, ruling
  letters, "the 10 GB cap", "synthesis alternative G". One-line description per X/M item; gloss the ruling
  letters once near line 8.
- S5. Status (4-5): "reported to the author" does not say approved or pending; "the finalisation" undefined.
- S6. Line 240 "not explained at once" has no test; name it (not on the expected-difference list, or not
  explained by the first build or probe).

**Nit**
- S7. Line 148 "as for VMArray and P6int": four tsv files exist; "as for the four merged REPRs".
- S8. Repetition: "NULL exactly where the C has NULL" and "inline readers stay C" twice each (96-98 vs
  197-201; 98 vs 209). Keep the Technical Plan copies.
- S9. Line 95 vs 204 "two named helpers": only one is named.
- S10. Line 106 "investigated and reported" vs 90, 238 "recorded, no bar". Say once whether a slowdown
  triggers investigation.
- S11. Lines 111-112: the mirror-rule sentence is not an open question.
- S12. Line 143 "as in the last two campaigns": drop.
- S13. Lines 143-144: does the comparison pair apply only when a fix also changes Zig code?
- S14. Line 36 "nearly every object ... uses": unmeasured and awkward.
- S15. Line 39 "large, path-dependent": quantify or name the paths.
- S16. Line 50 "reach eight walkers, three outside it": "affect eight walkers of the name map, three of them
  outside P6opaque.c".
- S17. Line 74 "after it": "after OB81's fix".
- S18. Lines 70-71 "the exceptions": add "(section 1.1)".
- S19. Lines 205-206 "by construction": give the reason.
- S20. Lines 245-250: one sentence of semicolons, a verbless clause, an unparseable last clause; split into a
  list.
- S21. Line 240 "(ruling: three hypotheses)" vs "hunt bound 'A'": one form.
- S22. Line 264 "the riskiest code": state the basis.
- S23. Line 327 "bugs pending a reproduction": garbled.
- S24. Line 334 Alternative I: no reason given.
- S25. Line 352 "or the least code": dangling.
- S26. Line 353 "drifts silently": states a likely outcome as fact.
- S27. Line 368 "synthesis alternative G" clashes with Alternative G.
- S28. Lines 252-258: the diagram lacks the hunt's stop-and-report and wraps one flow over two lines.
