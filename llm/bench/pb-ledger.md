# Ported-bugs interlude: ledger

Spec: traces/llm/specs/2026-12-06-ported-bugs-interlude-design.md (approved by the user 2026-12-06)
Plan: traces/llm/plans/2026-12-06-ported-bugs-interlude.md
Brief with the user's rulings: traces/llm/egm/p6opaque-port/concepts_brief.md (last section)
Branch: zig-ported-bugs from zig-hash-engine ba905bb5a (traces 646ba9b)
Models: implementers fable, reviewers opus (user 2026-12-06: models stay as in the P6 family)
Attribution lines for every commit:
  Co-Authored-By: Claude Fable 5.2 <noreply@anthropic.com>
  Claude-Session: https://claude.ai/code/session_01MRQLCkL6xpEr9svYdNj8Cs

## Tasks

| Task | State | Commits | Notes |
|---|---|---|---|
| 1 Branch, controls, base readings, surveys, reproductions | complete 2026-12-06 (review: no Critical) | traces 7ed5a92, pointer 1ab876daa | stop condition met: three allocation cases the flag does not cover (U1 stub STable, U2 lazy objects in a file, U3 attribute slots of a never-composed type); implementer says the spec is wrong on row 31b (already fixed) and on area H's facts |
| 2 P6int and P6num (areas A, B, C, D) | complete 2026-12-07 (review: no Critical, one Important in the register) | 0756b9f51..bd8308995, traces de5f9fd | |
| 3 P6str describe_refs, P6opaque sub-byte layout (F, E) | complete 2026-12-07 (review: nothing introduced; I1 older, registered) | f26e04482..46c3c9ebd, traces 81ac2fa | |
| 4 VMArray (G: OB11; OB39 VMArray row) | complete 2026-12-07 (review: no Critical, no Important) | 33d67f380..e8c2ee59d, traces 4453455 | |
| 5 Evidence at the tip, records, docs | complete 2026-12-07 (reviewed in the final review: every recomputed number holds) | 2b8dab957, 2cdb8d1f5, fa97e6689, traces 3865ec9 | builds pb1-* at 2b8dab957 |
| 6 Final review and hand-back | complete 2026-12-07 (review: no Critical, no Important, nine Minor) | ed7e354f4 and the pointer after it; traces: the corrections, this ledger and the review | handed back to the owner; not merged, not pushed |
| 7 Reword of the refusals for a type in use: P6int, P6num (R15) and VMArray (R16) | complete 2026-12-07 (review: no Critical, no Important, four Minor); merged and pushed | 506960d3c..a0ed99d8e and the pointer after it, traces 2da5426..39d699e and the review's commit | builds pb2-c4, pb2-c3, pb2-zz at e866e80ad |

## Rulings

R1 (2026-12-06, USER, verbatim): "no detected bug should ever by ported to Zig intentionally."; scope "keep
   it scoped to P6 family + VMArray. these bugs never should have been ported, it was a misunderstanding.
   finishing the other known bugs will be the immediate next campaign."; rulings per kept difference in the
   brief's last section (accepted lists "yes"; D5 bug, C2 keep, D3 bug, D2 keep, D9 and D12 bug but later;
   OB28 one byte "yes"; the three VMArray candidates "all bugs").
R2 (2026-12-06, USER, on the spec's five decisions, verbatim): "1. use the proposed flag 2. throw 3.
   approved. 4. approved. 5. approved". Controller's reading: the answers rule the five decisions and the
   spec is approved with them; stated to the user with the plan, who then said "1. yes; 2. yes" to
   "Dispatch task 1?" and "Commit the spec and plan to traces, and push?".
R3 (2026-12-06, controller): spec and plan committed to traces 646ba9b and pushed (fork main d9a16f3 ->
   646ba9b); pointer commit ba905bb5a on zig-hash-engine, local, not pushed (the user's yes was for traces).
   Task 1 dispatched.
R4 (2026-12-06, controller): Task 1 handed back. Base diff.sh exit 0 both ways; composes in the run 19,829,
   none a second compose with the key, none after an instance. Not ruled yet: U3, the file-read rule, area H
   and row 31b against the spec, OB11's message and order, area D's absent `unsigned`, the deserializer's
   `unsigned`. Opus review dispatched before anything goes to the user.
R5 (2026-12-06, controller): Task 1 review (opus) in: no Critical. Confirmed: no allocation path missed
   (one row classed wrongly: nativecall.c 289-348 are CStruct etc., not P6 boxes); U1-U3 real; compose
   survey sound; all four "spec is wrong" statements true (31b fixed already; non-VMArray source refused
   since #2079, VMArray.c 1216-1218; every cross-class pair throws but str->obj, VMArray.c 1227-1233;
   get_storage_spec's NULL-REPR-data arm reachable, its bits==0 half dead after area A). Important:
   (1) unit tests pin allocate == MVM_gc_allocate_object (repr_ops_test.zig 391-399, 503; p6int_test 198;
   p6num_test 222), survey said no code compares it: Task 2's file list gains repr_ops_test.zig; (2) an
   unconditional byte store on every slot allocation dirties a shared cache line: test before store;
   (3) the refusal is not airtight when a compose races an allocation or a spesh emission. Minor: VMArray
   REPR data not zeroed and published before its fields are set (new byte initialised first, C and Zig);
   generate.py's unlisted assumption (H's fromhash lines); PB-A 6f/6g verdicts rest on decision 3 applied to
   the deserializer. To the user: flag's home and U3, the file rule, area H, the race.
R6 (2026-12-06, USER, on Task 1's five questions, verbatim): "1/ put the flag in MVMSTable as mentioned;
   2. yes; 3. drop the area; 4. sounds great; 5. record in the bug register as a known limit". Spec and
   plan amended (traces commit after 7ed5a92). Controller's smaller decisions (OB11 message and order,
   absent `unsigned` keeps, deserializer normalises `unsigned`, test before store, slot-identity tests
   changed on purpose) were stated with the questions and not overruled. Task 1 complete. Task 2 dispatched.
R7 (2026-12-07, controller): Task 2 handed back at bd8308995 (traces de5f9fd): areas A, B, C, D in C and Zig;
   flag `type_has_been_used` at MVMSTable offset 162 (168 bytes kept); `composed` in the REPR data; no refusal
   in the nqp or Rakudo build or the suites; diff.sh p6 exit 0; changes against the start equal lists A and D
   plus `done: 35 -> 54` (count of cases, from the 19 added). Register: OB37 (race, known limit, per R6),
   OB38 (repossession dangling REPR data on a throwing deserialize), OB39 (CStruct/CUnion/CPPStruct members,
   VMArray/MultiDimArray element types do not mark a type used). Opus review dispatched.
R8 (2026-12-07, controller): Task 2 review (opus): no Critical; C and Zig agree line for line; throwing
   compose leaves the type untouched; refusal fires as specified; removed arms argued soundly; checkers
   rerun (compare.py 1 finding = done: 35 -> 54, new-cases 0 problems); unit tests 302/314 on two selections.
   Important I-1: OB39 incomplete (CArray missing, the memory-damage case; CStruct/CUnion/CPPStruct widen =
   writes past the member; VMArray/MultiDimArray: nothing in-process, wrong values after a round trip).
   Minor: OB38's window wider than written; M-2 repossession can change the width of a used type from a
   crafted or pre-fix file (unregistered); pb-p6.md 4.1 misdates the area D tests; P6opaque's
   deserialize_repr_data note has no test. Decided: Task 2 complete. Register corrections and M-2's entry
   in Task 3 Step 0. OB39: VMArray's element type is marked in Task 4 (its files are in scope); CArray,
   CStruct, CUnion, CPPStruct, MultiDimArray stay registered for the next campaign (the user's scoping,
   R1), put to the user as theirs to widen. OB38 and M-2 (serialization.c) next campaign. Task 3 dispatched.
R9 (2026-12-07, controller): Task 3 handed back at 46c3c9ebd (traces 81ac2fa): F (describe_refs, C 344b517a2,
   Zig 099c3fc96; uncached name lookup, ~4 % on a 200,000-box snapshot), E (no-change bacb2bd5e, fix
   3431d45ce: (bits + 7) / 8); format unchanged, old file read by the new build gives each attribute its own
   value; no narrow attribute in the builds, suites or startup (instrumented run); compare.py: lists A, D, E
   plus done: 35 -> 58; unit 304/316 three selections; suites equal to base. Register: OB38/OB39 corrected
   (a first compose can only narrow: memory damage needs OB40 or an OB37 window), OB40 repossession, OB41
   CStruct/CPPStruct/CUnion/nativecall bits / 8, OB42 dead describe_refs in MVMSpeshCandidate, OB43 wrong
   slot in the duplicate-delegate message. Reported undecided: classes laid out from stub STables at 64 bits.
   Opus review dispatched.
R10 (2026-12-07, controller): Task 3 review (opus): nothing Critical or Important introduced by the task;
   layout recomputed by hand for every row, readers table confirmed, format unchanged, checkers rerun, area
   F C and Zig agree. Important I1, older than the task, RUN to a segfault on pb0-c4: a class loaded from a
   file whose attribute types are stubs of the same file is laid out at 64 bits per attribute; a mixin
   composed in the process uses the real widths; change_type (P6opaque.c 1393-1442) checks only MRO keys and
   allocate_replaced_body (1322-1344) memcpys old_size into new_size. Applies to every P6int under 64 bits
   and P6num 32. Reach in Rakudo not run (CORE: int8 and class Hyper with `has int8` in one unit). Minor:
   no test of a sub-byte attribute in a parent class or after deserialization; pb-layout.md 2.3 (MVMCompUnit
   caches are locals) and 3.4 (change_type "none"); OB37 should name the race on `composed` too. Decided:
   Task 3 complete; I1 registered (Task 4 Step 0, with the reviewer's programs preserved and the Rakudo reach
   tried) for the next campaign: P6opaque is not in this interlude's scope and the fix (layout independent
   of stubs, or change_type checking offsets) is not an area. Reported to the user. Task 4 dispatched.
R11 (2026-12-07, controller): Task 4 handed back at e8c2ee59d (traces 4453455): array's used byte (74d00ce0b /
   012df1b62), OB11 refusal (d437a4618 / ad11f6d74), element mark (de0fa8faa / 784eddebf, conditional: only
   when the array took its kind from the type); diff.sh all exit 0; 0 findings against the start; unit
   308/320 three selections; suites and builds on both builds equal to base, no refusal text. OB44
   registered and RUN: 20 of 72 nqp cases and 8 of 20 Rakudo cases exit 139 on start and tip alike; a user
   Raku module with a native type and a class of it in one file segfaults on `does`; the setting's Hyper
   does not. OB45 (repossession changes an array type's element kind). Controller accepts the conditional
   mark pending the review's item 4, and PB-H's restated expectations (area H dropped, R6). Opus review
   dispatched.
R12 (2026-12-07, controller): Task 4 review (opus): no Critical, no Important. C and Zig agree; refusal
   exact; every in-process allocation path covered; conditional element mark correct (only P6int and P6num
   have a compose-dependent spec and are always marked; unconditional would only add refusals for an array
   type used as another's element type before its own first compose); args.c correct; checkers rerun, 0
   findings; OB44 rerun on pb0-c4 (crash and control). Minor: the refusal's unit test stopped at row 0
   before the fix, so its refusal rows never ran failing (the differential's before list and PB-G stand for
   it); OB37's note overstates window 2 for the array; PB-G-fast-emission check 2 depends on timing; the
   builds' logs under task4 are empty, so "no refusal text" cannot be rechecked; comments in 6model.h and
   p6/shared.zig do not name the array's uses. Task 4 complete. Task 5 dispatched with these as Step 0.
R13 (2026-12-07, controller): Task 5 handed back at fa97e6689 (traces 3865ec9): Step 0 comments 2b8dab957
   (all six pb1-* builds at it), docs 2cdb8d1f5. No gate misses reported: diff.sh all exit 0 both pairs;
   start against tip 376 listed lines, 376 changed, 0 findings; reproductions fixed on three tip builds;
   OB44 rows equal to the start's; unit 308/320 four times; exports 3037 unchanged; nqp suite and Rakudo
   make test verdict lists equal to base; refusal texts in 0 of 12 logs. Roast moved to 9d4a9873c (one new
   test in S03-sequence/misc.t): both sides rerun, lists byte-identical, both FAIL that one file (the
   port's Rakudo checkout 96e42c25eb predates the fix the test checks; cause by reading). Full cleanup:
   plain 60/60 a side; stress control 300/300, head 299/300 (blocked.nqp run 93, OB13's signature by the
   two traces; second round 300/300 both; totals 1/600 against 0/600). Instruction counts: box_i/box_u/box_n
   +0.26 to +0.36 % (one instruction per allocate call: cmpb+jne where a jmp was), others flat. Upstream
   candidates: five proposed PRs, list only. Controller checked: trees clean, pb0-* and pb1-* in place.
   Whole-branch review (opus) dispatched: ba905bb5a..fa97e6689, traces 646ba9b..3865ec9.
R14 (2026-12-07, controller): Final whole-branch review (opus) of ba905bb5a..fa97e6689 and traces
   646ba9b..3865ec9: ready for the owner; no Critical, no Important; nine Minor. Recomputed from the kept
   files: compare.py 0 findings and 376 changed lines, new-cases checkers exit 0, spectest lists
   byte-identical, suites, unit counts, cleanup counts, instruction deltas. Re-run: diff.sh all, pb1-c3
   against pb1-zz, exit 0 and its head files equal to Task 5's; PB-run.sh on pb0-zz, pb1-c4, pb1-zz as
   recorded; zig build test -Dzig-reprs=VMArray 308/320. The three claims of Task 5 that rested on reading:
   misc.t fails the same with pb0-zz's library (Rakudo's Seq.rotate(0); independent of the branch); the
   crash of run 93 matches OB13's mechanism and nothing of the branch is on that path (by reading); the
   instruction rise is the cmpb+jne in allocate. No fix wave is owed (plan: Critical and Important only).
   Controller's dispositions of the nine:
   1 (the specialiser folds objprimspec of a type that can still be composed; older than the branch; a
     wrong introspection value only): registered as OB46 with the reviewer's program run on five builds
     (ob-repro/OB46-objprimspec-fold), for the next campaign.
   2 (P6int and P6num say "already composed" of a type that was only used): left; the text is the spec's,
     ruled with it; put to the owner in the hand-back and noted for PR 4 in pb-upstream-candidates.md.
   3, 4 (Outcome rows A8 and A4, evidence section 0): corrected.
   5 (pre-rebase commit ids in the new note of va-kind-differences.md): corrected.
   6 (PR 4 needs both commits of PR 1): corrected in pb-upstream-candidates.md.
   7 (short names, against the owner's standing rule): renamed in MoarVM ed7e354f4 (area G's new cases of
     vmarray-diff.nqp; `t` in the Zig array's deserializeReprData). Shown to change nothing: a default build
     at ed7e354f4 has the same 615,746 instructions as pb1-zz with instruction-pointer-relative
     displacements blanked; diff.sh vmarray pb1-c4 against it exit 0, outputs byte-equal to Task 5's.
   8 (one set of new-case rows younger than its fix), 9 (the argument for the stop rule on the element
     mark): written into pb-evidence.md section 15 and pb-vmarray.md 7.2.
   Not checked by the review, and not by anyone since Task 5's own runs: the spectest, the suites, the
   cleanup runs and the instruction counts were recomputed from raw files, not re-run; the pb1-c4 pair of
   diff.sh and the safe-build unit tests were not re-run; nothing was built against upstream.
   Open with the owner (defaults in force): OB44 and the unmarked REPRs of OB39 stay for the next campaign;
   merge of zig-ported-bugs into zig-hash-engine and any push wait for the owner's word.
R15 (2026-12-07, USER, verbatim, on the hand-back's four decisions): "1. merge it; 2. push it; 3. reword the
   exception (or if possible, add a separate exception for the never composed case); 4. we will leave them
   for now, there is still a huge backlog of MoarVM tickets and I don't want to flood them". Done at once:
   zig-ported-bugs fast-forwarded into zig-hash-engine (both 35c5f57a5) and both pushed to the fork
   (d5d1e811f..35c5f57a5; zig-ported-bugs new there); traces main pushed (646ba9b..112cc69). 4: no upstream
   PR is opened; pb-upstream-candidates.md stays a list. 3: a separate text is possible; controller's
   wording (spec, "Amendment after the hand-back"): composed keeps "is already composed with another ...";
   never composed and in use gets "is already in use and cannot be composed with another width or
   signedness" (P6int) / "... another width" (P6num). Task 7 (the reword) dispatched to a fable implementer
   on zig-ported-bugs; scratch builds pb2-c4, pb2-c3, pb2-zz; opus review after; then merge and push again.
R16 (2026-12-07, USER, verbatim, on the controller's note that the array's texts were left as they are):
   "align the array's texts too". Controller's reading: the array's refusal for a type in use, "already has
   instances and cannot be composed with another element kind", becomes "is already in use and cannot be
   composed with another element kind"; "is already composed with another element kind" stays (already
   parallel; it is the text of the open upstream PR #2081). Sent to Task 7's implementer as an extension of
   the same task: own list (G2.tsv), own C commit (PR 5's candidate), own Zig commit, the spec amendment
   paragraph written by the implementer.
R17 (2026-12-07, controller): Task 7 handed back at a0ed99d8e (traces 39d699e): lists first (D2.tsv 22 rows,
   G2.tsv 17 rows; traces 2da5426), tests first (97f2bdb75, f9ea970d2: 303/320 with 5 failing in every
   selection before the fix, 308/320 at the tip), C cb2293623 (P6int, P6num) and ef863ae07 (VMArray), Zig
   0d5e680cc and c0110e231, docs e866e80ad (pb2-* built there). Reported: diff.sh all exit 0 both pairs;
   campaign's tip against new tip 39 rows, 0 findings; start against new tip 0 findings; reproductions
   fixed on pb2-*; exports 3037 equal; nqp suite and Rakudo make test lists equal to base; none of eight
   texts in six logs. Judgement call left to the controller: p6int's spesh census differs between pb1-zz
   and pb2-zz (1,816 to 1,813 lines: order, inline ids, three mainline lines gone); a cross-run (old
   library with the new program, new library with the old program) puts it on the program's two new cases,
   not the library; the three missing lines are not explained. Controller checked the trees (clean) and
   the C commit's diff (an if/else on repr_data->composed inside the refusing branch). Scoped opus review
   dispatched with the census as its first question.
R18 (2026-12-07, controller): Task 7 review (opus): ready to merge; no Critical, no Important; four Minor.
   The census question, by a run: the three lines gone from p6int's census are the inlined body of one
   call of the program's helper attribute() (the Subbyte class's '$!tail', str), which was the mainline's
   last inline and now stays a call; it makes a BOOTHash and a BOOTStr, no P6int or P6num, so no case
   stopped testing a fast allocation; the cross-run reproduces (old library with the new program gives the
   new census, new library with the old program the old). Likely cause the inliner's limit on locals; not
   proven. Code: only the text selection, on the same byte in C and Zig; #2081's text untouched; composed
   is set only by an accepted compose with the key and by deserialize_repr_data. Lists: the reviewer's own
   diff of pb1-zz's against pb2-zz's outputs gives exactly D2's 16 and G2's 17 changed lines. Re-run:
   diff.sh all pb2-c4 against pb2-zz exit 0; PB-run.sh on pb2-zz, pb2-c3 fixed, on pb0-zz the bug for the
   original reason; zig build test -Dzig-reprs=VMArray 308/320. Dispositions: 1 (16.6's explanation)
   written in; 2 (old array text without a note) notes added in pb-vmarray.md, OB11's entry has its note
   already; 3 (compare-tips.py keeps one line per case) and 4 (blob rows cover <anon> only) left, as the
   review's own reading has them covered. Not re-run by the review: the pb2-c3 pair, the other two unit
   selections, the suites. Then, by R15's 1 and 2: zig-ported-bugs fast-forwarded into zig-hash-engine
   and both pushed with traces (see the hand-back for the commits).

