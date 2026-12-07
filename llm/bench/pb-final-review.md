# Ported-bugs interlude: the final review of the whole branch

One report by an Opus reviewer at Task 6 of the plan `llm/plans/2026-12-06-ported-bugs-interlude.md`, on
2026-12-07, verbatim but for two things: the session's scratch directory is written `<scratchpad>` and the
home directory `<home>`. It read MoarVM `ba905bb5a..fa97e6689` (branch `zig-ported-bugs`) and traces
`646ba9b..3865ec9` against the spec and its amendments. Its two probe programs and their outputs are kept
in `pb-final-review-raw/` (`probe.nqp`; `primspec.nqp` is also `ob-repro/OB46-objprimspec-fold/`).

The reviews of Tasks 1 to 4 are not kept verbatim: their verdicts and findings are in `pb-ledger.md`, R5,
R8, R10 and R12. Task 5 had no review of its own; this one checked it first.

**Verdict:** ready for the owner; no Critical, no Important, nine Minor.

**What the controller did with the nine** (`pb-ledger.md`, R14):

| # | finding | disposition |
|---|---|---|
| 1 | the specialiser folds `objprimspec` of a type that can still be composed (older than the branch) | registered: `cfix-open-bugs.md` OB46, run on five builds; for the next campaign |
| 2 | P6int and P6num say "already composed" of a type that was only used | left: the text is the spec's; put to the owner; noted for PR 4 in `pb-upstream-candidates.md` |
| 3 | "the other 27 kinds within 0.01 %" leaves `startup` out | corrected: `pb-evidence.md` section 0, the plan's Outcome A8 |
| 4 | "3037 exports in each build" (the gc-debug builds have 3039) | corrected: the plan's Outcome A4 |
| 5 | commit ids from before the rebase in a new note | corrected: `va-kind-differences.md` |
| 6 | PR 4 needs both commits of PR 1 | corrected: `pb-upstream-candidates.md` |
| 7 | short variable names in new and touched code | renamed: MoarVM `ed7e354f4`; shown to change no generated code and no output (`pb-evidence.md` section 15) |
| 8 | one set of new-case rows is younger than its fix | written down: `pb-evidence.md` section 15 |
| 9 | the stop rule's argument for the array's mark on its element type | written down: `pb-evidence.md` section 15, `pb-vmarray.md` 7.2 |

No fix wave followed: the plan gives one for Critical and Important findings.

---

```text
Final whole-branch review: ported-bugs interlude (zig-ported-bugs ba905bb5a..fa97e6689; traces 646ba9b..3865ec9)
Reviewer run 2026-12-07. Read-only. No kept build was rebuilt or removed; no pbr-* prefix was made. Scratch
files are in <scratchpad>/pbr-final/.
git status at the end: only `.superpowers/` and `tools/lib/MAST/Ops.rakumod` untracked, as found.

VERDICT: Ready for the owner. I found no Critical and no Important defect. The code does what the spec and
its amendments ask, in C and in Zig alike. Every headline number I recomputed or re-ran holds. Nine Minor
findings follow: one real gap that predates the branch (code the specialiser compiled for a type before its
first compose), one misleading message, and wording or precision slips in the records. They can be fixed in
the records, or left with the owner's say, without another code wave.

FINDINGS

1. Minor, RUN. Code the specialiser compiles can fix a type's storage spec before the type's first
   compose, and that compose is still accepted. The code is then stale. src/spesh/optimize.c:560-567
   (`optimize_objprimspec`) folds `objprimspec` of a type known from its guard into a constant. It does
   not set `type_has_been_used`, and nothing else in that path does. Program
   scratchpad/pbr-final/primspec.nqp: a new P6int type, 200,000 calls of a sub that does
   `nqp::objprimspec($late_type)`, then a compose with `unsigned => 1`. With MVM_SPESH_BLOCKING=1:
     pb1-zz spesh:   "compose ok" / "after compose, specialised ask: 1; direct: 10"
     pb1-c3 spesh:   the same
     pb0-zz spesh:   the same (the start build)
     nospesh:        "specialised ask: 10; direct: 10"
   The gap is older than the branch and is not in the register. It only gives a wrong introspection
   value; memory is not misread. It is the same class as OB39: a consumer of a type's spec that does not
   mark the type. Note that 58f1ce770's message and the spec's area D both say "the code specialized for
   it" is protected, but only fast allocations are. Suggest an OB entry, or a line in OB39, for the next
   campaign. (src/spesh/args.c:85 and :107 also read a parameter type's spec at specialisation time. I did
   not probe them.)

2. Minor, RUN. The P6int and P6num refusal says "already composed" for a type that was never composed.
   P6int.c and P6num.c compose, and int.zig/num.zig `already_composed_format`, use one text for both
   cases: a recompose, and a first compose of a type that has only been used. On pb1-zz/pb1-c3/pb1-c4 my
   probe (scratchpad/pbr-final/probe.nqp) shows both:
   - a fresh P6int, used as an array's element type, then composed to 8 bits:
     "DIED MVMP6int: Type <anon> is already composed with another width or signedness"
   - the same after `nqp::box_i` and a compose to 32 bits.
   The array has a separate text for its case ("already has instances and cannot be composed ..."). The
   spec defined the P6 text, so the code is not wrong. For upstream PR 4 the wording is worth a second
   look. All three builds print identical output, so C and Zig agree.
   Note 2026-12-07 (Task 7, after this review): answered by the owner's amendment of the spec; a type that was never composed and is in use now has its own text in P6int and P6num, and the array's was aligned with it (`pb-evidence.md` section 16).

3. Minor, READ (from the raw file). One instruction-count summary is too broad.
   - Where: pb-evidence.md §0, and plan Outcome A8.
   - What they say: "the other 27 kinds within 0.01 %".
   - What the raw file shows: the 27 include `startup`, which is +0.068 % without the specialiser
     (116,301,050 -> 116,379,997) and -0.036 % with it (instructions/instructions.tsv).
   - §11's body ("ratios 0.99992 to 1.00010") is right only for the 26 kinds without `startup`.
   Fix: correct the wording.

4. Minor, READ. Plan Outcome A4 says "3037 exports in each build". The stress builds pb1-cs and pb1-zs have
   3039 (the two gc-debug symbols). pb-evidence.md §1 says this correctly; the Outcome row does not.

5. Minor, READ. The new 2026-12-07 note in va-kind-differences.md (row 22c bullet, "area K (`ce6393516` /
   `75e171c31`, the note above)") cites commit ids from before the 2026-12-02 rebase. Neither is an
   ancestor of the branch (`git merge-base --is-ancestor`: NOT ancestor). By
   traces/llm/hash-map-2026-12-02-rebase.tsv they are now 6f175b834 / bda26f0b3. The same note uses
   post-rebase ids for #2079 and #2081, and pb-upstream-candidates.md uses 6f175b834, so the records
   disagree.

6. Minor, RUN. pb-upstream-candidates.md, PR 4, "Depends on" names only part of the dependency. It says PR 4
   "does not apply without `06da51ea0`". It also needs `d9d291a3b`. I applied the commits' src/6model and
   src/spesh diffs to origin/main in a temporary index:
   - with 06da51ea0 and 43a7c6fa0 only: 58f1ce770 does not apply ("patch failed:
     src/6model/reprs/P6num.c:125");
   - with all of PR 1: it applies.
   PR 1 holds both commits, so the stated PR order stands. Also checked: PR 3 applies before or after
   PR 1+4; the whole stack (PR 2, 3, 1, 4, then #2081's 6745ffde3 and 607f68f2d, then PR 5) applies.
   This was textual only; nothing was built against upstream.

7. Minor, READ. Some new test-program code uses short names, against the owner's explicit-names rule:
   `$ty`, `$r`, `$b`, `$kn`, `$a` in the new cases of tools/bench/repr/vmarray-diff.nqp (b04774f94, around
   lines 1180-1290). They match the file's older style. The C and Zig names in the diff are explicit
   (`new_bits`, `new_is_unsigned`, `bits_object`, `read_bits`, `attribute_storage_bytes`; `tc`/`st` are
   MoarVM's convention). One touched Zig function keeps an older short name: `t` in
   vmarray/serial.zig `deserializeReprData`.

8. Minor, READ. Review Focus 6 is met with one disclosed exception.
   - The exception: the E-new-lines.tsv rows `opaque.subbyte.inherited.*` were added in traces 301eb33
     (02:23), after the area E fix 3431d45ce (01:23). The commit says they were written from
     generate-new-E.py's model before any build ran them. They are new-case rows, not the changed-line
     lists A-H.
   - The rest holds: A.tsv to G.tsv last changed in 7ed5a92 (Task 1), before every fix, and H.tsv was
     only emptied (474e09d).

9. Minor, READ. The "no refusal" stop rule is supported for the array's element-type mark (de0fa8faa), but
   no record gives the reason.
   - The weak claim: pb-vmarray.md 7.2 concludes from a grep that "no caller ... composes a native type
     after an array type was laid out from it". A grep cannot see a refusal that was caught. (Rakudo's
     doc-declarator test catches "Unsupported int size", and the refusal search finds 0 files for it.)
   - Why it holds anyway: Task 1's instrumented survey has no flag for "used as an element type". Its
     flag 8 ("spec asked") is a superset, because an array's compose and deserializer ask the element
     type's spec. The survey found only two composes after flag 8, both to the type's current result.
   - pb-evidence.md §8 acknowledges caught refusals and leans on the survey, but does not make this
     argument. One sentence in the record would close it.

THE NINE POINTS

1. Review Focus 1-6 across the whole diff.
   - RF1, one side only: none. Every P6int, P6num, P6str and VMArray C change has a Zig twin with the same
     message texts and the same order of reads, checks and stores. My probe prints the same output on
     pb1-c3, pb1-c4 and pb1-zz.
   - RF2, a throwing compose leaves the type as it was:
     - P6int/P6num compose read into 64-bit locals and store only after every read and check.
     - The deserializers read and check before MVM_malloc.
     - VMArray tests both refusals before any store.
     - Probe: a string `unsigned`, bits 2**40+8 and longdouble each leave the spec unchanged.
   - RF3: see point 4 below.
   - RF4: see point 3 below.
   - RF5:
     - Only P6int has widths below a byte; P6str, P6num and CStruct-inline specs are whole bytes, so only
       1-, 2- and 4-bit attributes change size.
     - All three layout sites use attribute_storage_bytes.
     - PB-E-object-sizes on my re-run: 14 of 24 checks show the bug at the start, all 24 pass at the tip.
   - RF6: see finding 8.
2. C against Zig.
   - Checked one by one:
     - compose, deserializeReprData, the spesh notes (P6num notes before boxIntoNewObject, as the C does
       before the fastcreate; P6int after the comment);
     - VMArray compose/deserialize/spesh in the same order;
     - P6str describeRefs;
     - the width formats (PRId64);
     - `<anon>`;
     - init of `composed` in newReprData and the deserializer.
   - C changes with no Zig twin, all correct: 6model.h (the Zig calls the same static inline through
     translate-c), src/spesh/args.c (shared), P6opaque.c (shared, C in every build).
   - Zig-only commits: test infrastructure (1b05cf264) and comment updates.
   - Layout: asserts pin MVMSTable 168 bytes with the byte at offset 162, and the P6int REPR data at 18
     bytes and P6num at 16; layout_probe.c gives the C side. The tail fits in padding on 32-bit as well.
3. The guard's coverage.
   - Searched src for `MVM_gc_allocate_object`, `->allocate(` and the emission of
     `sp_fastcreate`/`sp_fastbox`. Every creation path of the three REPRs goes through the slot, through a
     REPR spesh rewrite or args.c (marked), or through serialization.c's direct BOOT* allocations (types
     in use from VM start).
   - Paths that do not apply: deopt materialisation and PEA are P6opaque-only; JIT `create`/`slice` call
     the slot; VMArray, P6int and P6num have no `change_type`, so rebless creates no instance.
   - New gap: only finding 1 (a specialiser fold that is not an allocation). Other spec consumers are in
     OB39 already.
   - Cross-thread stores of the byte:
     - spesh thread: OB37 window 2;
     - any allocating thread: window 1;
     - lazy deserialization on any thread: it marks the deserialized type and its element or attribute
       types. Those types come from files and are already used, so this opens no window OB37 lacks.
   - No other case found.
4. Refusals that fire where they should not.
   - Rakudo NativeHOW and nqp NQPNativeHOW compose once, behind a guard. The other `composetype` callers
     (REPRComposeProtocol, Raku/ast/base.rakumod, Primitives, Internals) make fresh types.
   - The refusal search could not have seen a caught refusal (finding 9). The survey's flags 1, 2, 4, 16,
     32 and 64, and flag 8 for the element-type mark, cover it. Equal verdict lists cover the rest.
   - I found no legitimate caller that is refused.
   - By design, these are now refused: a P6int used as an element type or attribute type, or boxed,
     then composed to another width. Shown by my probe.
5. Task 5's evidence.
   - Recomputed from kept files:
     - compare.py on .superpowers/pb/task5/diff-c4 and diff-c3: "findings: 0", exit 0, output identical
       to pb-evidence-raw/compare-diff-c{4,3}.txt (p6int 256 changed, p6num 77, p6-serial 29,
       p6-serial-read 14, 376 in all);
     - both new-cases-check.py: exit 0;
     - spectest lists: `cmp` identical, 1,365 lines, 1 notok (S03-sequence/misc.t); against the base list
       only that line differs;
     - suites lists-cmp: five times exit 0;
     - unit.tsv: 308/320 four times;
     - cleanup runs.tsv: 60, 60, 300, 299, 300, 300;
     - .text growth: 656 / 928 / 816 bytes;
     - instructions.tsv: box_i/box_u/box_n medians give +4.007/+4.000/+2.010 per iteration without the
       specialiser and +3.137/+3.133/+1.064 with it.
   - Re-run (one heavy job at a time; load under 2.0):
     - `tools/bench/repr/diff.sh --programs=all --runs=1 --base=.superpowers/pb/pb1-c3
       --head=.superpowers/pb/pb1-zz`: "diff.sh: identical (...)", exit 0 after 150 s;
     - its 22 head output files are byte-identical to task5/diff-c3's;
     - compare.py on my output: "findings: 0";
     - `ob-repro/PB-run.sh <scratch>/repro pb0-zz pb1-c4 pb1-zz`: exit 0, every verdict as in §4 (for
       example PB-A "BUG in 20 of 24" at the start and "fixed (24 checks)" at the tip; PB-G-fast-emission
       spesh "BUG in 3 of 3" then "fixed");
     - `zig build test --summary all -Dzig-reprs=VMArray`: exit 0, "107/107 steps succeeded; 308/320
       tests passed (12 skipped)", repr-test 130/130.
   - Every headline number is supported, apart from the two wordings in findings 3 and 4.
6. The three claims that rested on reading.
   (a) misc.t: settled, RUN and READ.
       - Rakudo's Seq.rotate (src/core.c/Seq.rakumod 125-140) takes `self.iterator` and then returns
         `self` for a rotation of 0, so the Seq is consumed twice.
       - `./rakudo-m -e 'say "foo".comb.rotate(0).join'` prints "The iterator of this Seq is already in
         use/consumed..." with both pb0-zz's and pb1-zz's library.
       - It is a Rakudo bug, independent of the branch. Whether a newer upstream Rakudo fixes it cannot
         be checked offline: no local ref names issue 6972.
   (b) The crash at run 93: the classification is sound, READ.
       - The faulting thread is at an address in no module, called from MVM_interp_run. The main thread
         is in __munmap under MVM_jit_code_destroy, inside MVM_gc_global_destruction. That is code the
         thread was running being unmapped under it: OB13's mechanism.
       - The crashing frame matches the register's signature. The main-thread frame differs from the
         entry's first description, and the register's 2026-12-07 note records that.
       - The branch's changes are not on this path. The byte stores in allocate and spesh change no JIT
         code generation and nothing in global destruction.
       - One crash against none at these counts proves nothing either way.
   (c) Instruction counts: settled, RUN.
       - The disassembly (`cmpb $0x0,0xa2(%rsi)`; 0xa2 = 162, the asserted offset) is +1 instruction per
         call against the start's single `jmp`.
       - P6int.c:258 and P6num.c:197 rewrite only 64-bit boxes.
       - p6-box-bench.nqp makes four integer boxes (8, 16, 32, 64 bits) per iteration, and two num boxes.
       - That gives about +4 per iteration without the specialiser and about +3 / +1 with it, as
         measured. The excess (0.137, 0.064) is arithmetic attribution only, as the record says.
7. The records.
   - Every register entry OB11, OB13, OB28, OB30 and OB36-OB45 ends fixed with commit, kept by ruling
     with date, or open for the next campaign. So do C1-C9, D1-D15 and the three array rows.
   - Every cited commit exists. Each "fixed" claim matches the code and a passing reproduction.
   - docs/zig-build.md matches the code: the setter list equals 6model.h's comment and grep finds no
     other setter; the order of the two refusals is confirmed by my probe (8d); BOOTInt/BOOTNum/BOOTStr
     are marked by the compose of the boot arrays (bootstrap.c 465-480).
   - Outcome table: every row supported, except the wordings in findings 3 and 4.
   - Stale ids: finding 5.
8. Upstream candidates.
   - Ten C commits, self-contained per root cause. 06da51ea0 joins areas A and C, which the spec allows.
   - Zig-port-only content is named and marked to drop: the layout asserts in 43a7c6fa0, the tsv in
     344b517a2, shared.zig in 2b8dab957.
   - The dependency order is right. The precision gap is finding 6.
   - Each file is byte-identical to origin/main at the start: confirmed (`git diff --stat origin/main
     ba905bb5a` over the eight files is empty).
   - The commit messages cite the port's records, as the list itself says.
9. Scope.
   - Files outside the REPRs are exactly the three the amendment names (6model.h, args.c, P6opaque.c).
   - The other changes are the arms for a width of 0, which area A asks to remove; tests; differential
     programs; docs.
   - No unrelated behaviour change found. The one visible side effect is that P6str and inlined CStruct
     types are marked as used too, which nothing reads.
   - Names: finding 7.

WHAT I DID NOT CHECK
- No spectest, Rakudo `make test`, nqp suite, full-cleanup runs or instruction-count runs of my own; I read
  their raw files only.
- Only one diff.sh pair (pb1-c3 against pb1-zz, one run a side, both settings). The pb1-c4 pair was not
  re-run.
- Only one unit-test selection; not the safe build.
- No build of the C commits against upstream's tree; the apply checks were textual.
- The thread windows of OB37 were not run.
- src/spesh/args.c:85/107's use of a parameter type's spec was not probed (finding 1).
- The per-task records pb-p6.md and pb-layout.md were not re-audited line by line beyond what the
  whole-branch questions needed. The PB-E sizes and the precompiled round trip of area E rest on the
  re-run reproductions and the kept outputs.
- I did not look for a newer upstream Rakudo commit that fixes issue 6972 (no network).
```

---

## Report 2: the review of Task 7 (the texts of the refused composes), 2026-12-07

One report by an Opus reviewer, verbatim but for the two replacements named at the top. It read MoarVM
`35c5f57a5..a0ed99d8e` and traces `112cc69..39d699e` against the spec's "Amendment after the hand-back".
Its census script is kept as `pb-final-review-raw/task7-census-run.sh`.

**Verdict:** ready to merge; no Critical, no Important, four Minor.

**What the controller did with the four** (`pb-ledger.md`, R18):

| # | finding | disposition |
|---|---|---|
| 1 | the evidence says the census's three missing lines were not looked into, the plan says the difference was explained | the review's explanation written into `pb-evidence.md` 16.6 |
| 2 | two places of `pb-vmarray.md` and OB11's entry give the array's old text as current | `pb-vmarray.md`: notes added at both places; OB11's entry has its dated note eight lines above the sentence, left |
| 3 | `compare-tips.py` keeps one line per case and reads run 1 only | left: no output prints a case twice (the review checked), and `diff.sh` holds the runs of a side equal |
| 4 | the unit rows for a type read from a blob cover `<anon>` only | left: the named case is covered by the differential and PB-D-recompose 7a/7b |

```text
Review of Task 7 of the ported-bugs interlude (texts of the refused composes)
MoarVM 35c5f57a5..a0ed99d8e, traces 112cc69..39d699e. Reviewed 2026-12-07.

VERDICT: ready to merge. No Critical or Important findings. The code changes only which text is
thrown. C and Zig choose the text on the same byte. The lists match every changed line, and the census
difference is harmless (explained below). There are four Minor record findings, which can be fixed
before or after the merge.

======================================================================
THE CENSUS QUESTION (point 1), settled
======================================================================

Answer: harmless. The three lost lines are the inlined body of ONE call to the program's helper
`attribute()` (p6int-diff.nqp:497). The specialiser no longer inlines it into the mainline. That body
makes a BOOTHash (sp_fastcreate liti16(32)) and boxes a str into a BOOTStr (sp_fastcreate "box_s into
a BOOTStr" + sp_bind_s_nowb). No P6int or P6num type is allocated there. No test case lost a fast
allocation it relies on, and no REPR spesh hook emits anything different.

What I ran (RUN), scratch .../pbr-task7/census/run.sh:
- I used diff.sh's environment: scrubbed env, LD_LIBRARY_PATH to the prefix, MVM_SPESH_BLOCKING=1,
  MVM_SPESH_LOG, and spesh-census.py.
- pb2-zz, new program: census 1813 lines, cmp == task7/diff-c4/head-p6int-spesh-1.census.
- pb2-zz, old program (35c5f57a5's file; `git diff --quiet 2b8dab957 35c5f57a5 -- p6int-diff.nqp`
  shows it equal to 2b8dab957's): 1816 lines, cmp == task5/diff-c4/head-p6int-spesh-1.census.
- pb1-zz, new program: 1813 lines, cmp == Task 7's census. Its output prints "Type instantiated is
  already composed" 7 times, so the old library really was loaded.
- So the cross-run is sound and reproduces. census-check.sh has no libmoar probe, unlike diff.sh.
  That gap is covered: nqp-m has a RUNPATH, not an RPATH (readelf), so LD_LIBRARY_PATH wins, and the
  output texts confirm which library ran.

Why exactly those three lines (RUN, on the kept spesh logs of the two pb2-zz runs):
- I took the "After" graph of the one '<mainline>' specialisation in each log.
  * Old: 63 inlines, 4164 bytes from inlined frames.
  * New: 62 inlines, 4066 bytes. The 98 bytes are one attribute() body.
- I matched sp_fastcreate and sp_bind_s_nowb by source line (difflib mapping of old lines to new).
  The only differences are at line 498: old has 9 bind_s_nowb, 10 hash fastcreates and 9 box_s; new
  has one fewer of each.
- The lost call is `attribute('$!tail', str)` of the Subbyte class (p6int-diff.nqp:663).
  * Old graph: `sp_getspeshslot ... '&attribute'`, then "Inline Start (62)" (the last inline):
    sp_fastcreate sslot(138) = STable (BOOTHash), then sp_fastcreate sslot(139) = STable (BOOTStr)
    with the box_s comment.
  * New graph: the same call stays an sp_runbytecode_o.
- Likely cause: the inliner's size limits (src/spesh/inline.c:92-99).
  * The 128-inline limit is not reached (63).
  * The new mainline has 3 more locals before inlining (highest register 273 against 270), because
    the new cases are mainline code. That puts it past the 512-local limit one inline earlier.
  * I did not pin which limit refused: the log does not print the reason for an inline it never
    attempted. That one inline is lost is certain; which limit is the likely reading only.
- The shift of the census_subbyte_* inline ids by six fits too: the new cases compile more code
  objects ahead of those loops.
- Between C and Zig the census is identical (my own diff.sh rerun below: "spesh census identical,
  p6int 1813").

======================================================================
FINDINGS
======================================================================

1. Minor, RUN. Section 16.6 leaves the three census lines unexplained, and the plan overstates it.
   - pb-evidence.md 16.6 says "Why exactly those three was not looked into further".
   - The plan's Task 7 paragraph (plans/2026-12-06-ported-bugs-interlude.md, the last lines) says "One
     thing outside the lists was looked at and explained".
   - The cause is now known (see above). Suggest adding it to 16.6: one attribute() call (line 663) is
     no longer inlined in the mainline; its body is a BOOTHash and a BOOTStr box; no P6 allocation.
     Then the plan's wording is true.

2. Minor, READ. Records still give the array's old text as current, with no note nearby.
   - pb-vmarray.md:163 says "At the tip each refusal prints `MVMArray: Type <the type's name> already
     has instances ...`", and the table row at :326 gives the same text.
   - The dated note at pb-vmarray.md:98 says "everything else in this record stands", which reads as
     confirming line 163.
   - cfix-open-bugs.md:711-712 (the OB11 entry of the register) gives the old text as what `compose`
     refuses with, with no 2026-12-07 note. pb-upstream-candidates.md, pb-mechanism.md,
     va-kind-differences.md, pb-layout.md, pb-p6.md and pb-final-review.md all carry notes.
   - Not a problem: the spec's own older lines (:265, :121, :155) are overridden by its amendment in
     the same document, and the egm brief and older cfix records are historical.

3. Minor, READ+RUN. compare-tips.py can fail, but it reads each output as a dict keyed by case.
   - lines_of() (pb-expected/compare-tips.py:43-51) keys every line by its case, so a case printed
     twice would collapse into one entry and a duplicated or dropped duplicate would go unseen. It
     reads run 1 of the head side only.
   - RUN: no output of either tip has a duplicate case key (uniq -d over every head-*-1.out and
     *read*.out of task5/diff-c4 and task7/diff-c4: empty), so nothing is hidden now.
   - Mutation test on a copy of task7's outputs, exit 1 with 4 findings. It reported OTHER (a listed
     line changed to another text), UNCHANGED (a listed row back to its old text), UNNAMED (an added
     line) and REMOVED (a deleted p6str line). A separate edit to an unlisted line gave UNLISTED.

4. Minor, READ. The unit-test row for a type read from a blob is only `<anon>`.
   - The deserialize tests (p6int_test.zig:1636/1638, p6num_test.zig:1078ff) assert the old text for
     `<anon>` only.
   - A named type read from a blob is covered only by the differential (`int/num.recomposed.after.read`,
     names `recomposed`, `recomposed_num`) and by PB-D-recompose 7a/7b.
   - Every other combination the brief lists has unit rows on both sides, `<anon>` and named.
   - Acceptable as is; noted for completeness.

Not a finding, for the controller: traces/llm/bench/pb-ledger.md has no Task 7 entry yet (its last
entry is the final review).

======================================================================
POINTS 1-7
======================================================================

1. Census: settled above. The cross-run is sound and reproduced (3 runs, 3 byte-identical cmp). The
   three lines are one attribute() inline (BOOTHash + BOOTStr), dropped by the specialiser's inline
   limits in the grown mainline. No P6 fast allocation is lost and no case stopped testing what it
   claims.

2. Code (READ): no finding.
   - C (P6int.c:195-206, P6num.c:140-150): an if/else on `repr_data->composed` inside the unchanged
     refusing branch. Zig (int.zig:378-383, num.zig:294-297): a format chosen on `composed != 0`
     inside the unchanged `isSettled` branch. Same condition on both sides; nothing else moved.
   - VMArray.c:1547 and serial.zig:360 change one string each. #2081's text (serial.zig:358) is
     untouched. The doc comments are true.
   - The `composed` byte, path by path:
     * Set only by an accepted compose with the key: after every throw (P6int.c:211, P6num.c:154,
       int.zig:388, num.zig:301).
     * Set by deserialize_repr_data (P6int.c:247, P6num.c:186, int.zig:462, num.zig:367).
     * Cleared only by initialize.
     * A compose without the key does nothing; a refused compose throws before storing.
     * Repossession re-runs deserialize_repr_data (serialization.c:2533-2541, 2665), so the byte
       is 1 again.
     * A type read and then composed stays 1.
   - A never-composed type read from a blob prints "already composed". That matches the amendment's
     words: "has been composed with its key (in this process, or read from a precompiled file, which
     counts as composed)".

3. Lists before the fix: rows right; no change is missing.
   - I diffed task5/diff-c4 (pb1-zz, confirmed by its libmoar.log) against task7/diff-c4 (pb2-zz)
     myself, every head output and both settings. The changed lines are exactly the 16 D2 lines and
     the 17 G2 lines (diff-nqp 16 with spesh, 15 without; `i8.late.emitted` is spesh-only). The added
     lines are the 6 new cases plus .blob/.strings and `done: 59`. Nothing was removed.
   - Counted myself: 55 P6 refusal lines per setting at the old tip, 39 unchanged, matching the
     generator's header.
   - I checked the classification against the program for the cases that could be doubtful:
     * elemtype.int.second: the "composed" is the array type; the element type was never composed.
     * opaque.retyped.*: $retyped_type is int_type(64, 0), composed.
     * opaque.slot.type.unused and late.elemtype: the types are made by context, not read from the
       blob.
   - compare-tips.py: see finding 3 (it can fail).

4. Tests first: yes.
   - Both REPRs, both sides, cover: used then composed to another width, new text, `<anon>` and named
     (P6int rows 13-16, P6num 9-12); composed then composed again, old text, `<anon>` and named;
     composed and used, in either order, old text, `<anon>` and named (new rows); the Zig table's
     allocate slot, new text; the array's anon and named rows, new text, plus #2081's row with its
     text.
   - The blob case is `<anon>` only (finding 4).
   - The continue-past-failure loops: each row's error is caught and counted, then
     `try expectEqual(0, failed_row_count)` fails the test, so no failing row is lost. The
     evidence's failing-rows files show the rows listed by number.
   - RUN: `zig build test -Dzig-reprs=VMArray` at a0ed99d8e: exit 0, 107/107 steps, 308/320 passed
     (12 skipped), repr-test 130/130.

5. Evidence (RUN): what I re-ran agrees with the evidence.
   - `diff.sh --programs=all --runs=1 --base=pb2-c4 --head=pb2-zz`: exit 0, "identical". Line counts
     as in 16.5; cross-read identical; spesh census identical (p6int 1813).
   - PB-run.sh on pb2-zz and pb2-c3: every program "fixed", both settings (PB-D-recompose 22,
     PB-D-fast-emission 3, PB-G-vmarray-compose 9, PB-G-fast-emission 3, the rest as in 16.8).
   - PB-run.sh on pb0-zz: PB-D-recompose BUG 16/22; PB-D-fast-emission BUG 3/3 with spesh and fixed
     without; PB-G-fast-emission BUG 3/3 with spesh and 1/3 without; PB-G-vmarray-compose BUG 5/9.
   - The reworded checks still show the original bug on pb0-zz: "composed; the box reads
     unbox_i=-17", "composed; prim=10 bits=64 unsigned=1", the fast-emission checks "composed;
     prim=1 bits=8". The compose is accepted, not merely printed with another text. 7a still fails
     for the original reason ("composed; prim=1 bits=8").
   - Recomputed from raw files: unit.tsv and the failing-rows files for the three runs,
     apply-check.txt, census-difference.txt, result.txt.

6. Records (READ): section 16, the plan paragraph, docs/zig-build.md (both places, with a dated
   "until 2026-12-07" note), pb-upstream-candidates.md, pb-p6.md, pb-layout.md, pb-mechanism.md,
   va-kind-differences.md and pb-final-review.md say what the code does.
   - PR 4 gains cb2293623 and PR 5 gains ef863ae07. Folding them is worded as a suggestion ("could
     as well be folded").
   - Exceptions: findings 1 and 2.

7. Scope and names (READ): no finding.
   - Nothing beyond the amendment: the added differential cases and `--on-top` are test and checker
     material.
   - New and touched names are explicit snake_case: refusal_format, already_in_use_format,
     in_use_refusal_of_*, failed_row_count, refusal_text, failure, $unnamed_type, compose_outcome,
     $outcome, int_in_use_refusal. Zig functions are camelCase as the file already has them. The
     Python and shell scripts have no short names.

======================================================================
NOT CHECKED
======================================================================
- The pb2-c3 diff.sh pair (I ran only the pb2-c4 pair) and the other two zig build test selections.
- The nqp suite and Rakudo's make test, the builds under pb2-zz, and the refusal-text search: not
  re-run.
- The spectest, cleanup runs, stress and safe builds, instruction counts: not run (as instructed).
- Which inliner limit dropped the inline: I give the likely one above, not a proven one.
- That unit-1 (run on the working tree at 506960d3c) had exactly the content of commits
  97f2bdb75/f9ea970d2: not checkable from the raw files.
- apply-check.sh: I read its output only and did not re-run it.

Housekeeping: everything I made is in the scratchpad (pbr-task7/: census/, diff-c4-r1/, repro/,
ct/, test-vmarray.log). The spesh logs are deleted. No prefix was built or removed. Both MoarVM and
traces `git status` are as found. src/gen/config.* did not exist before or after the zig test run.
```
