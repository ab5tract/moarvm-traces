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
