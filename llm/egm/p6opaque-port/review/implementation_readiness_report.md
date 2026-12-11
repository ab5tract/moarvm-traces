# Stage 9: Implementation Readiness Test (single pass, uninterrupted), 2026-12-11

Target: `traces/llm/specs/2026-12-11-zig-p6opaque-repr-design.md`, DetailedRange 371-484, with the
GoldfishContext. Reviewers (Opus): egm-implementation-readiness and egm-codebase-details (standard
implementation-readiness-standard), egm-style. All completed.

# Part 1: egm-implementation-readiness (Opus; standard implementation-readiness-standard)

Read: persona, standard, the whole target; sources.list, root.zig, P6opaque.{h,c}, repr_test.zig,
p6opaque_test.zig, repr_ops_test.zig, p6int_vtable_c.tsv, diff.sh, spesh-census.py, layout_probe.c,
build/zig/{options,moar,zigimpl}.zig, build.zig, docs/zig-build.md, the register, pb-base-raw/build.sh, the
existing unit.sh scripts, src/zig/moar.zig. Verdict: FAIL. Blocker 1, Major 11, Nit 6.

**IR-B1 (Blocker).** The default cannot be held back: no `-Dzig-reprs` value means `.all` (options.zig
88-91, 103-110; sources.list 233); the Perl `--zig` build reads every line (Configure.pl 1138-1168). Item 15
makes Zig P6opaque the default in Task 4 with the `spesh` slot NULL. No mechanism, no flip task. Decide the
mechanism and its file and a flip step in Task 7 or 8, or drop line 170.

**Major**
- IR-M1. diff.sh cannot run the required settings: settings fixed at `spesh nospesh` (238); "spesh" always
  `MVM_SPESH_BLOCKING=1` (324-328); no non-blocking or JIT setting; caller `MVM_*` variables removed (298,
  330); `--programs` only `vmarray|p6|all` (228-233). Undecided: program names; the serial/census/
  same-setting entries and arms; whether `all` includes p6opaque; how to add JIT and non-blocking settings;
  how Task 4 runs spesh-off only. With the head's `spesh` slot NULL, the `--programs=p6` census
  (spesh-census.py 39-41, 51-55 record getattr and `sp_p6o*`) differs from the control: exit 1 certain.
- IR-M2. The census change is unspecified: the script prints lines, not counts (15-41), keeps only the
  program's routines (118-122); "per hook arm" needs a way to tell arms apart; "a Rakudo startup" has no
  program file; is the P6 set's format to stay byte-stable?
- IR-M3. The vtable test is not named and intended differences have no mechanism: exact
  `expectEqualStrings` (repr_ops_test.zig 389-425, p6int_test.zig 196-197); the C table records `spesh own`
  (p6int_vtable_c.tsv:56); Task 4's `spesh null` is an intended difference with no place to record it.
- IR-M4. Item 21 names the wrong build files: compile-time switches reach the Zig object through
  `zig_options` (zigimpl.zig 67-76) and the repr-test root through build.zig 127-133, 165. Open: the
  option's name; skipping the dump test when off; who exports `MVM_dump_p6opaque` (P6opaque.c:2975); the
  export-set rule under `-Ddebug-helpers`. (moar.zig `defines` 91-110 is right for translate-c.)
- IR-M5. The calloc helper does not exist; name, signature and file (src/zig/moar.zig, not in the list).
- IR-M6. The unit runner is not named: three unit.sh scripts exist (kb-final-fixes-raw, kb-task7-raw,
  pb-evidence-raw/task7), each hard-coding `default VMArray false`; no po unit.sh in the list.
- IR-M7. Test cases unspecified: the dump test's assertion; which NULL-table entries; which layout cases;
  the crafted rows and exact messages for OB79, OB80, X5, OB116, X4; the Zig test comparing the layout probes
  (pattern layout_probe.c 51-58, p6int_test.zig 210-223) and the field list; the dump test never runs (no
  unit run on the `-Ddebug-helpers` build).
- IR-M8. The interlude cannot be bounded: X2, X3, X6-X10 described nowhere (grep of the spec and register);
  X11 sites not listed; line 8's brief "in this directory" does not exist in specs/; item 1 defers each fix
  "as its record says". List each candidate with site and file, or end Task 1 with an author-approved plan
  amendment.
- IR-M9. Differential programs vs section 2: "one program per category / per error message" vs three files;
  diff.sh fails on stderr or non-zero exit (345-352) and on run-to-run difference: how error programs catch
  and print; how racing atomics print deterministically; whether spesh-on/off output must match.
- IR-M10. Verification steps without a command: the export-set comparison; the collector oracle (only
  p6-oracle-driver.sh exists); KB2/KB3 and KB2 `layout` rows (no program path; ob-repro has no KB* files,
  though p6opaque_test.zig:13-15 cites KB3-p6opaque); full-cleanup and stress (command, nursery); cost
  programs, `perf stat`, layout randomisation; which nqp and Rakudo each side uses (diff.sh defaults to
  /tmp/claude-1000/tune-zig-prefix/bin/nqp-m, 150; build.sh does not build nqp/Rakudo, 34).
- IR-M11. The fallback is not ready: either specify it, or say triggering it returns to the author for a
  plan amendment before any code.

**Nit**
- IR-N1. Item 5's globs over hand-written sources; they miss the root files P6int.zig, P6num.zig, P6str.zig,
  VMArray.zig.
- IR-N2. Item 6's bare file names: src/zig/6model/test/.
- IR-N3. The build command wraps `systemd-run` twice (build.sh already does, 34).
- IR-N4. 3.7 gives no panic messages for the unwrap sites.
- IR-N5. 3.4's "table in the record" has no named file and no task producing it from the C.
- IR-N6. X5's check needs the first pass to keep each slot's flattened STable (it reads and drops it,
  1307-1314); storing and freeing on unwind is unstated.

Checked correct: six declarations at P6opaque.h 137-144; p6opaque_test.zig 1-5; docs 1207, 1318; the
`[zig-reprs]` grammar and the root.zig import rule (zigimpl.zig 105-151, root.zig 49-52); register entries
for OB67, OB79-OB81, OB116; the prefix root.

# Part 2: egm-codebase-details (Opus; standard implementation-readiness-standard)

Verdict: FAIL. Blocker 1, Major 10, Nit 5.

- **CD-B1 (Blocker).** Same as IR-B1: the default applies every line (sources.list:232-233; options.zig
  86-91, 103); the Configure.pl/Makefile build too (Makefile.in:461); the unit runs' "default" then means
  "with P6opaque".
- CD-M1. diff.sh has two settings (238, 324-328) and strips `MVM_*` (298, 330): non-blocking spesh and JIT off
  unreachable; item 11 leaves the settings, names, file naming and the same-output rule undecided.
- CD-M2. No spesh-off-only mode; with the head's slot NULL the p6 census check (229-231, 576-600) exits 1 by
  design at Task 4. State the mode or the expected failures.
- CD-M3. M10's fallout lists two ops: `sp_sub_I` and `sp_mul_I` read the bigint body the same way
  (interp.c 6621-6681); optimize.c emits all four (1903-1911, 1945-1950); the x64 JIT emits the same raw reads
  (emit.dasc 2499-2582; graph.c 1871-1874), not in the file list. The fix shape (a real-data hop in interp.c
  and the JIT, or optimize.c declining) is not chosen.
- **CD-M4.** The OB116/X4 fix as ruled does not fit the code: the `box_u` arm (2342-2369) emits
  `sp_fastbox_bi`, which takes a uint64 register, so there is no negative value to throw on; the bug is the
  signed reading in the emitted op (an unsigned box op, or declining the rewrite, touching oplist, interp.c and
  the JIT). The `unbox_u`/`decont_u` arm (2510-2557) folds to `const_i64` at specialisation time (cannot throw;
  must decline) or emits `sp_p6oget_bi` (needs a new op or a guard). P6bigint's `get_uint` throws only for
  big (mp_int) negatives; a negative small int is returned as is (P6bigint.c 140-151). An arm that throws on
  every negative value would differ with and without the specialiser. Fix the shape per arm; say whether
  P6bigint's smallint path is a sibling bug.
- CD-M5. The census tool: program-routine filter (118-122) gives nothing for a Rakudo startup; lines, not
  counts; INTERESTING (51-55) misses `const_i64`, `const_n64`, `const_s` from the hook's fold arms (2490,
  2546, 2575, 2604); arms tell apart only by comments, which the attribute arms (2028-2306) do not write
  (only the helper at 1972/1979). Inferred: the Zig hook must reproduce every comment byte for byte
  (`%ld`/`%f`, "P6Opaque" at 2625).
- CD-M6. `--programs=p6opaque` underspecified: three files vs "one per category" and "one per error message";
  census, same-setting and cross-read (`--read=`/`.roundtrip:`, 498-516) membership; whether `all` grows; racing
  atomics' repeatability; how Raku types are precompiled by one build and loaded by the other.
- CD-M7. `-Ddebug-helpers` wiring misses zigimpl.zig 68-76 (`zig_options`), build.zig 127-133, 165 (repr-test
  options), root.zig's import gate; Perl `--debug --zig` loses `MVM_dump_p6opaque` silently (Configure.pl 568,
  869-874).
- CD-M8. Globs over hand-written files (item 5); "files under about 80 lines merged" leaves which files exist
  to the implementer.
- CD-M9. No unit driver outside traces (kb-final-fixes-raw/unit.sh 25-29 hard-codes `default VMArray
  false`); "P6opaque only" (Zig P6opaque over C P6int/num/str) not stated as intended (legal per
  sources.list:236).
- CD-M10. No calloc helper under src/zig outside the GC's `c.MVM_calloc` (gc/collect.zig:214, gc/gen2.zig:131);
  home and signature not given.
- CD-N1. Probe directory naming rule (for example `P6O-X1`).
- CD-N2. repr_test.zig:3-5 also says P6opaque is C in every selection.
- CD-N3. No test row named for the tsv or the layout probes (pattern p6int_test.zig 193-197, 210-229);
  comptime asserts cannot compare against the runtime probe (p6/int.zig 69-90).
- CD-N4. Reuse not named: `shared.exportSymbols` (p6/shared.zig:551; import or move?); `moar.OpInfoHead`
  (moar.zig 117-129); vmarray/spesh.zig; `MVMSTable.type_has_been_used` for OB81's test (layout_probe.c:62).
- CD-N5. The collector oracle is tools/bench/gc/oracle.sh (docs 606); no tool does layout randomisation or the
  export-set comparison.

Verified correct: the `[zig-reprs]` grammar and root.zig import; `dumpOps` (repr.zig:364); item 6's test
files; build.sh; diff.sh's equal-length prefixes (180-182); the six exports and `MVMP6opaque_initialize`
(2632); `mk_storage_spec`'s double `CAN_BOX_INT` (715-724); `deserialize_repr_data` (1288); the dump (2975,
2846) and the other DEBUG_HELPERS users; OB67's sites; `exchange_with_read_aside_stable` (serialization.c:2863);
the NULL-name tolerance (2725); docs 1207, 1318; register rows OB67, OB79-OB81, OB116.

# Part 3: egm-style (Opus), DetailedRange 371-484

Checked: docs/zig-build.md:1207 and the "Adding the next REPR" section (1318) exist as cited;
p6opaque_test.zig 1-5 say P6opaque is C in every selection. Verdict: ready once the four Majors are fixed.

**Major**
- IS1. Line 401 "rule 6" vs "ruling 6" elsewhere (403, 405, 408; 270, 279, 334, 347).
- IS2. Line 391 Task 8 "review clean" has no observable result (e.g. "po-final-review.md records no open
  findings").
- IS3. Line 390 "only if needed" has no trigger (e.g. "only if a gate item in 4.1 fails").
- IS4. Lines 476-478: full-cleanup/stress "OB13's signature counted", the collector oracle, ASan/LSan on the
  control, valgrind on the safe head have no pass condition.

**Nit**
- IS5 (384) "the exceptions for the author": say what is excepted.
- IS6 (450) the docs addition has no stated content.
- IS7 (375) "(this draft, finalised)": "(this document, once approved)".
- IS8 (377-378) "until the author says": "approves".
- IS9 cross-references to the Technical Plan in five forms (369, 385, 410, 423, 440, 479).
- IS10 (388, 474) "census equal" to what: "to the C baseline (Task 3)".
- IS11 (420, 436) "by `dumpOps`" / "by `repr.Ops`": "generated by" / "built with".
- IS12 (412) "One row per fix that fails before it": "the row fails on the fix's parent commit".
- IS13 (440) "about 80 lines ... a neighbour": a firm number or "the implementer's judgement, recorded".
- IS14 (405-406) "no other route": "no other way to reproduce M10".
- IS15 (408) "follow the replaced body": say what changes.
- IS16 (465) "at one commit": "both built from the same commit".
- IS17 (468) "the default": spell out each selection's `-Dzig-reprs` value.
- IS18 (437) line past the wrap width.
- IS19 (459) "built differently": "from this spec".
