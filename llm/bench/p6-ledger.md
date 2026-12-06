# P6 family in Zig: ledger

Spec: traces/llm/specs/2026-12-04-zig-p6-family-reprs-design.md
Plan: traces/llm/plans/2026-12-04-zig-p6-family-reprs.md
Branch: zig-p6-family from zig-hash-engine 41a4d2b3d (traces af8d260)
Models: implementers fable, reviewers opus (user 2026-12-04)
Attribution lines for every commit:
  Co-Authored-By: Claude Fable 5.2 <noreply@anthropic.com>
  Claude-Session: https://claude.ai/code/session_01MRQLCkL6xpEr9svYdNj8Cs

## Tasks

| Task | State | Commits | Notes |
|---|---|---|---|
| 1 Branch, base gates, selection switch | implemented 2026-12-04 (fable); opus review: approve with minor findings (no critical, no important); fixes ride as Task 2 Step 0 | f41000a00 (code), traces cc5da9e, pointer b653676cd | base gates pass: oracle 8/8; crc plain 0.996/0.994, bad 0.992/1.001; spectest 1.003/0.997; exports 3,037; zig_options.zig_reprs is a list of names; runner = .superpowers/p6/runner, /tmp/claude-1000/tune-zig-prefix is a symlink to it (one ln -s after a reboot); spectest runs under MemoryMax=24G |
| 2 The C REPRs' records | implemented 2026-12-05 (fable); opus review: CHANGES REQUIRED (I1-I5, M1-M5; Step 0 correct); fix round done 2026-12-05 (6ec4ceccb code+pointer; traces 849f5b9, f28f879): all ten findings closed, four P6str mutations caught at 16 MiB and 512 KiB nursery, control p6 exit 0 (2529/528/195/956, serial 106), vmarray exit 0, unit tests 254/266 (12 skipped); OB30-OB34 new (shared C); opus re-review: approve with minor findings (N1-N6); COMPLETE | Step 0: 5d2d09091, traces c98fa40, pointer 633ba821f; Task 2: traces c9dd056, e4f2839d6 (code + pointer) | diff.sh --programs=p6 control vs itself exit 0 (2521/524/185/933 lines, serial 100); four throw sites reached; p6-differences C1-C9 + D1-D12; three tsv dumps pinned by repr-test (77); OB28, OB29 new; Step 8 stop fired: per-kind spread without spesh 1.7-7.2 % pinned to CPU 1 (R5); p6-c-base rebuilt at 5d2d09091 |
| 3 P6int in Zig | implemented 2026-12-05 (fable); opus review: approve with minor findings (no behavioural difference from the C found; minors 1-4 ride as Task 4 Step 0); COMPLETE | Step 0: 867f791a2, traces 9a9e912; Task 3: 91c0858e4 (code), traces c31445c, pointer 8eaa7e6eb | P6int.zig 113 + p6/int.zig 540 + p6/shared.zig 354 = 1,007 lines against 396 of C; tests 15 (910 lines); boots; exports 3,037 = control; nqp suite 150 files 13,746 PASS; unit tests 269/281 (12 skipped) in default, VMArray, false, and the same safe; diff.sh p6 exit 0 (2541/528/195/956, serial 106; census 1519/178/133/490), vmarray exit 0; one safe trap in the test-only probe (OB35, ALIGNOF on a null pointer), OB36 new; scratch prefixes p6-k-base, p6-j-base left |
| 4 P6num and P6str in Zig | implemented 2026-12-05 (fable); no stop condition met; opus review: approve with minor findings (no critical, no important; no input found on which the Zig differs from the C; minors 1-5 ride as Task 5 Step 0); COMPLETE | Step 0: 172aefdd6 (code), traces af55e70, pointer e7b45fd24; Task 4: 9f4ea3b2c (code), traces f1aa550, pointer 65b902292 | P6num.zig 64 + p6/num.zig 435; P6str.zig 40 + p6/str.zig 227; shared.zig 448 (boxIntoNewObject, valueAt, reprDataOf, exportSymbols added); tests p6num 14, p6str 13, p6_support.zig new; unit tests 297/309 (12 skipped) in eight configurations (three safe), repr-test 119; exports 3,037 in five prefixes; nqp suite 150 files 13,746 PASS both; diff.sh all vs p6-n-base exit 0 (census 1519/178/133/490), p6 exit 0 for VMArray,P6num / VMArray,P6str / safe default; Zig mutants (copyTo, deserialize without barrier) both exit 1; planted unit runs 4 of 4 fail; record p6-num-str.md; p6-c-base rebuilt at 9f4ea3b2c, p6-n-base new, p6-i-base at 172aefdd6; p6-j/k removed |
| 5 Evidence, gate, cost, docs | implemented 2026-12-05 (fable); STOPPED AT STEP 9: the boxing benchmark's per-kind bar misses for four kinds (run and re-run); every other gate passes; Step 9 hunt done (R16, R17); opus review of the records and the hunt: records approve with minors, hunt supported with qualifications (R19); many-layouts experiment and record corrections done (R21, R22); COMPLETE, with the benchmark gate at MISS awaiting the user's ruling | Step 0: 6af1bf7e1, traces 2cf59f2, pointer c97cb525e; comments eed2b308b; Task 5: traces aa3943e, b61b1d002 (docs + pointer); hunt: traces 41a600e, pointer 8f9d8db3d; experiment: traces a6be016 (method), 9cfda39 | all seven prefixes at eed2b308b; roast 8a08413a1; diff all exit 0; oracle 8/8; exports 3,037/3,039 equal; unit 297/309; safe build no panic; whole-system 45 .moarvm identical; nqp 150/13,746; make test 600 files only OB15a; spectest wall 0.978 RSS 0.996, 0 failures (1365 files, 138712 tests); crc plain 1.004/1.001, bad 1.007/1.005 (head above in 12 of 14 rounds, ~0.5 %); cleanup plain 60/60 both, stress control 299/300 (OB13) head 300/300; bench no-spesh MISS: attr_n32_bind 1.050/1.047, attr_n64_bind 1.024/1.045, attr_s_bind 1.100/1.106, attr_s_read 1.074/1.097 (14 of 14 rounds), attr_i8_bind 0.958/0.961 the other way; instruction counts 0.99988-1.00292 (none above 2 %); group sums: attribute binds 1.023, P6str 1.054 outside; cost: 1,906 REPR + 2,882 tests + 4,049 tools + 439 build lines; p6-i-base kept; scratch removed (362 MB) |
| 6 Final review and hand-back | 2026-12-05 (controller): whole-branch review READY TO HAND BACK, minors (R20); comprehension check, no wrong answer, DF1-DF12 (R18); fix wave by the Task 5 agent (R21); scoped opus re-review: approve with minors, one important on the layouts record's bound, all corrected by the controller (R22); ledger and reviews preserved in traces; handed back, not merged, not pushed | fix wave: 913927693 (repr.zig comments), 7253358e0 (comments, tests), 6b2324fce (docs), pointer 1c4088193; after the re-review: b4ba68e09 (comments), 90dbf8897 (docs), then the traces pointer | unit tests 297/309 (12 skipped) default and VMArray after the fix wave; 93/93 steps exit 0 after the re-review's comment corrections; no library build after eed2b308b is a build of record; layouts experiment four kinds together 0.995 / 0.990, t interval 0.952-1.038 / 0.947-1.034 |

## Rulings

R1 (2026-12-04, controller): the spectest base is not clean. `S02-types/WHICH.t` (test 7, then dies "No such
   symbol 'AST'") and `S32-num/int.t` (test 108) fail on both builds in all six base runs, byte-identical
   alone; cause: roast fb1d87214 predates Rakudo 428aace216 in the rebased rakudo. The roast pin stays (it is
   the comparison base). Known failures for this campaign: those two files, and OB15a in Rakudo's own suite.
   "New failure" = a failure outside that list, or one that shows on one side only. Task 5 uses this wording.
R2 (2026-12-04, controller): docs/zig-build.md still describes the boolean switch; it is Task 5's file, as planned.
R3 (2026-12-04, controller): Task 1 review, minor findings, all to be fixed in Task 2 Step 0 (own commit):
   (1) zigimpl.checkRootImports matches a substring, its doc says whole line: match a trimmed whole line, add a
   test (a commented-out line must fail); (2) sources.validateZig: two [zig-reprs] lines with one base name is an
   error, with a test; (3) a test that a duplicate name in the list selects one entry; (4) the three p6 drivers
   refuse BASE == HEAD unless told (the control's self-comparison in Task 2 Step 8 needs it) and the crc driver
   and master.sh exit non-zero when a stage fails; (5) p6-prefixes.md line ~150: say "equal size and .text
   size" for b-zz-base, drop the inference. Accepted as they are: duplicate names in the list, untrimmed names,
   section order, MemoryMax=24G for the spectest.
R4 (2026-12-04, the user: "always use the latest roast"): R1's "the roast pin stays" is withdrawn. Roast moved
   from fb1d87214 to 8a08413a1 (origin/master, 2026-12-01, 9 commits) on 2026-12-04. Run alone on the runner
   (port at 41a4d2b3d) at the new roast, WHICH.t (1649 tests) and int.t (165 tests) both pass. Known failures
   are again OB15a only, until a run at the new roast says otherwise. TO DO when Task 2 is done and the machine
   is free (not before: it would disturb Task 2's benchmark): re-run the base spectest gate (six runs, b-cc-base
   against b-zz-base) at 8a08413a1 and add it to p6-base.md; change the plan's two mentions of fb1d87214
   (Global Constraints "Measurement", Task 1 Step 2) to "the latest roast, recorded"; Task 5 fetches roast
   again before its spectest runs. No traces edit now: Task 2's implementer is committing there.
R5 (2026-12-05, controller; reported to the user): the boxing benchmark. The user's approved bar stands as worded:
   per kind, without the specialiser, head/control outside the larger of the control's spread and 2 percent, after
   one re-run, stops the campaign. The control's spread (pinned to one CPU, 7 rounds x 5 runs) is 1.7-7.2 percent
   per kind, so the per-kind wall bar is weak. Added as evidence, not as new stop rules: (i) the seven group sums
   (control spread at most 2.59 percent without the specialiser); (ii) user-space instruction counts per kind,
   head against control, one process per kind under perf stat (repeat to 0.02 percent on the control); a kind
   whose instruction count rises by more than 2 percent is explained in p6-cost.md or fixed. With the specialiser:
   reported, no bar (as the spec has it).
R6 (2026-12-05, controller): committing Task 2 after its Step 8 stop fired is accepted; the stop concerned the bar
   of Task 5, not the content of Task 2.
R7 (2026-12-05, controller): OB28 (P6opaque gives a 1/2/4-bit integer attribute no room; P6int writes one byte):
   the port keeps P6int's one-byte store for widths 1, 2, 4. P6opaque is C and not in scope. OB29 (spesh box/unbox
   pair elimination ignores the box type's width, optimize.c 2545-2594) is C, recorded, not in scope.
R8 (2026-12-05, controller): p6-prefixes.md's runner sentence (old line 209) reworded by the controller;
   p6-spectest-driver.sh: the roast pin became "same commit over the six runs" (R4), OUTDIR must be absolute.
   Uncommitted in traces until the base spectest re-run is recorded.
R9 (2026-12-05, controller): Task 2 review findings, all accepted, fix round: I1 spesh census of both sides
   becomes part of diff.sh --programs=p6; I2 int-cache identity folded into the specialised loops; I3 two P6str
   barrier cases (bindattr into an old object; force_gc between deserialize and read) and D10 reworded; I4 compose
   without the key after a failed nonzero compose; I5 diff.sh refuses base == head without the opt-in; M1 num
   failed2/failed4; M2 allocate slot pinned; M3 a native call with unsigned arguments if it repeats; M4 three
   entries added to p6-differences.md; M5 spesh vs nospesh compared within a side. Added by the controller: a
   mutation check for P6str (barrier removed in set_str, copy_to, deserialize; gc_mark removed), each built to a
   scratch prefix and shown to fail diff.sh, C file restored after each. The fix agent also records the base
   spectest re-run at roast 8a08413a1 (single writer in traces). Roast edits committed: traces cfa899e, pointer
   1d999d304.
R10 (2026-12-05): base spectest re-run at roast 8a08413a1 (R4): six runs all exit 0, Files=1365, Tests=138712,
   PASS; wall ratio 0.972 (runs got slower in run order on both sides: system time 1584 -> 2029 s, cause not
   investigated), RSS 0.997. Known failures: OB15a only. Scratch run directories of the fix round are still under
   .superpowers/p6/ (fix-diff-*, mut-*, planted*): remove at Task 5's cleanup.
R11 (2026-12-05, controller): Task 2 re-review minors ride as Task 3 Step 0 (own commit): N1 a unit test that
   calls MVMP6int_is_unsigned (signed, unsigned, an unsigned value above 255) on the C build first; N2 README
   census example lines; N3 an own type registered as a throwaway HLL's int_box so a nonzero int-cache slot
   occurs, or the case renamed; N4 diff.sh removes the spesh log on a failed run unless asked to keep it, and
   --compare-only checks for an empty census; N5 same-side refusal also by sha256 of the two libmoar.so. N6
   (--nqp default is the /tmp symlink) stays: one ln -s after a reboot. For Task 3: the census requires the
   hooks' comment text and the order of MVM_spesh_add_spesh_slot calls to be the C's.
R12 (2026-12-05, controller): OB35 (moar.h ALIGNOF is null-pointer arithmetic unless HAVE_ALIGNOF, which nothing
   defines): the port's build does not define it in this campaign (it would change how every C file is compiled);
   recorded for upstream; reported to the user. OB36 (deserialize_repr_data allocates before a read that can
   throw): the Zig keeps the C's order; recorded. The two MVMOpInfo head mirrors: decided after Task 3's review.
R13 (2026-12-05, controller): Task 3 review minors, Task 4 Step 0 (own commit): (1) the REPR declaration and
   table move into p6/int.zig as one generic over the allocator source, so the test uses the shipped declaration
   (no second copy; P6num and P6str are written that way from the start); (2) p6-int.md section 9 and OB35:
   defining HAVE_ALIGNOF would NOT give the same values on 32-bit x86 (__alignof__(int64_t) is 8, the padding
   form and Zig's @alignOf are 4), 36 uses not 39; so R12 stands and an upstream fix should use _Alignof or
   offsetof; (3) a unit test of deserialize_repr_data's narrowing (D14) with a hand-made blob, against the
   library's function; (4) one home for the MVMOpInfo head mirror (opcode, name) and opcodeOf/opNameOf, used by
   vmarray/spesh.zig and p6/shared.zig; the VMArray differential is re-run.
R14 (2026-12-05, controller): Task 4 hand-back, four items put for a ruling. (a) shared.zig gained exportSymbols,
   valueAt, reprDataOf and P6int's two files call them: accepted if the review finds P6int's behaviour and
   exports unchanged (the alternative is three copies). (b) gcMark's aligned cast (the one alignment assertion
   in a safe build): put to the reviewer (are both callers' addresses aligned; REPR or moar.worklistAdd).
   (c) P6num deserialize_repr_data without the C's `if (repr_data->bits)`: put to the reviewer; restore the
   C's form unless no reachable input can differ and the comment says why. (d) the control build of 5d2d09091
   is gone from disk; the continuity run (p6-k-base against the rebuilt p6-c-base, exit 0) is accepted.
R15 (2026-12-05, controller): Task 4 review (approve with minors). R14 closed: (a) accepted (exportSymbols is the
   replaced loop token for token; exports 3,037 identical; P6int differential and census identical in the
   reviewer's run); (b) no ruling needed: moar.worklistAdd already casts with @alignCast, no unaligned slot can
   reach gcMark (callers collect.c, collect.zig 632, heapsnapshot.c 477, P6opaque.c); (c) the omitted
   `if (repr_data->bits)` is equivalent on every input (bits 0 is refused before it); kept as is with its
   comment. Task 5 Step 0 (own commit): (1) shared.zig 113-116 stale usage example; (2) record sections 9, 10
   and str.zig "Pointers": caller list (add collect.zig, heapsnapshot.c), drop "the one place"; (3) D4, D5, D6
   named in num.zig; (4) OB35: `_Alignof(long long)` on i386 before GCC 8 (GCC bug 52023, to be looked up or
   marked unverified), offsetof is the form that holds everywhere; (5) p6num compose test pins the spec by
   hand. Reviewer's own runs: unit tests default and safe VMArray,P6str 297/309; diff.sh p6 exit 0; own census
   mutant (unbox without `or bits == 0`) caught, exit 1; gcc/clang -m32 and zig x86 alignment values.
R16 (2026-12-05, controller): the benchmark miss. Not accepted and not waved through by the controller: the bar
   is the user's, so accepting a miss is the user's decision. Step 9's hunt is ruled in, diagnostic only (no
   committed code change, no REPR change): (1) mechanism on the two builds of record: fast against slow
   processes of ONE build compared by unmultiplexed counters and perf record; THP / nursery placement
   hypothesis (AnonHugePages, dTLB misses, PR_SET_THP_DISABLE on both sides); (2) what layout alone does: one
   or two controls with the C REPRs and a shifted layout (working-tree padding, never committed), benchmarked
   against p6-c-base; (3) which REPR: per-REPR heads at the tip (VMArray,P6int / P6num / P6str). Record
   p6-bench-hunt.md, traces + pointer commit allowed. Reported to the user 2026-12-05. Task 6's review waits
   for the hunt (the benchmark needs a quiet machine). crc-getter's 0.5 % (inside the gate) and the one extra
   instruction in MVMP6str_set_str: looked at in the hunt only if it falls out of it. Spectest system time:
   not chased (does not rise in run order this time; 2316-2419 s on both sides).
R17 (2026-12-05, controller): the hunt's result (traces 41a600e, pointer 8f9d8db3d; record p6-bench-hunt.md).
   Stage 2 decided it: the control's own C code placed at the head's addresses (p6-q-base) misses the bar on
   the same four kinds (9 kinds in all); the control shifted by 0x1d80 (p6-p-base) misses on 4; the head with
   0x30 bytes of padding in two places (p6-r-base) misses on none and is below the bar on 11. Mechanism not
   isolated beyond front-end branch prediction counters (bp_l1_btb_correct); THP ruled out. Stage 3 not run.
   No fix made; nothing durable to fix found in the port's build. The verdict in the Outcome stays MISS until
   the user rules (accept, change the bar's method, or other). Task 6 proceeds meanwhile: Opus review of Task 5
   and the hunt, Opus whole-branch review, Opus comprehension check. Side observation for later: libmoar's
   memcmp is a byte loop from Zig's runtime (both builds alike).
R18 (2026-12-05, controller): comprehension check (opus, eight files only) compared with the code's output by the
   controller. Correct: the slot lists of all three tables (own/default/null 16/34/8, 14/36/8, 12/36/10, same
   names as the pinned p6*_vtable_c.tsv dumps), the exports (4, 1, 3), the shared-piece users, the width
   dispatch, C1-C9 and D1-D14 from the comments. No wrong answer. Documentation findings for the fix wave:
   DF1 repr.zig 227-248 declError doc lists "unknown REPR function" before "not a struct"; the code checks the
   struct first (pre-existing, VMArray campaign); DF2 "exports the table" (int.zig 434, num.zig 384, str.zig
   203): the table is not a symbol, initialize returns its address; DF3 int.zig 460 / num.zig 410 list of
   undeclared slots imprecise (gc_free_repr_data is declared; say which are null and which default); DF4 "the
   one runtime dispatch on bits" (shared.zig 213, int.zig 18) overstated (directReadOpFor, the spesh
   conditions); DF5 str.zig 30-33 "three pass an object's body" (two per build; line numbers into other files);
   DF6 shared.zig table row valueOffset incomplete; DF7 shared.zig 1-2 garbled parenthetical; DF8 repr.zig
   17-20 incomplete (a value of the optional field type is accepted); DF9 no comment says 1/2/4-bit values are
   stored unmasked in a byte; DF10 no comment says a plain `for` in a comptime block is evaluated at compile
   time (repr.zig 113, shared.zig 444); DF11 D15 is named only in the "D1 to D15" ranges; DF12 the BOOL and
   ATOMIC rows: say what they are on x86-64 Linux. Not findings: D7 cited twice (the entry holds both points).
   repr.zig: comment-only corrections (DF1, DF8, DF10) are allowed in the fix wave as their own commit; the
   cost record then says "no code change; doc comments corrected".
R19 (2026-12-05, controller): opus review of Task 5's records and of the hunt. Records: approve with minor
   findings; every gate number recomputed from raw matches; the MISS is computed correctly. Hunt: supported
   with qualifications. Accepted, all to be corrected in the record: I1 "not the three REPRs" is an inference
   (two layouts of the head's code, three of the control's; a REPR effect below about 5 percent per kind is
   neither shown nor excluded); I2 the descriptions of p6-q-base and p6-r-base are wrong for libuv (control
   +0x40 in q, +0xe0 in r, head +0xd0) and silent on data sections: say "the C code from MVM_intcache_get on"
   and "layout (code and data)"; I3 Stage 3 was conditional in the controller's dispatch message ("only if
   Stage 2 does not explain the four kinds"), R16 above lists it without the condition: the message is what
   the agent was given, the record cites it; I4 the placement reading covers only the setting without the
   specialiser (with it the four kinds read 1.07-1.17 and nothing was run on the diagnostic builds). Minors
   accepted (counter unit counts five; oracle 24 pairs recorded, 16 logs kept; 1,906 includes 4 lines in
   vmarray files, the family is 1,902; the bar's control is another binary than Task 5's control; hunt 4.2,
   3.4, 4.4, 4.5 wordings; docs error table: empty list with -Dzig-gc=false gives ZigReprsNeedsZigGc; evidence
   section 4: spectest under 24G). RULED IN, the reviewer's experiment: 6 to 8 random-pad layouts each of the
   control's and the head's code, single-kind processes (the four kinds and a few others), without and with
   the specialiser, to bound the REPR effect averaged over layouts. Runs after the whole-branch review (quiet
   machine), by the Task 5 agent, before the user is asked to rule on the gate.
R20 (2026-12-05, controller): opus whole-branch review: READY TO HAND BACK, no critical, no important; C1-C9 and
   D1-D15 all kept (table in the review); build switch behaves as documented in every form tried; own runs:
   unit tests 297/309, diff.sh p6 exit 0, exports 3,037 identical and PROTECTED. Minors for the fix wave: (1)
   docs error table row for the missing root line: show the message as printed; (2) docs "not analysed at all"
   -> "not compiled (only parsed)"; (3) OneBuffer/GrowBuffer exist twice (p6_support.zig, vmarray_serial_test):
   one test-support file; (4) test comments say "Review Focus N": name the property; (5) P6num's two messages
   inline, P6int's in a constant: make alike. Disclosed by the reviewer: it restored a planted change with
   `git checkout -- src/zig/root.zig` (against the brief's rule; tree verified clean by the controller).
   Advice for MVMCode recorded in the review (generic pieces out of p6/shared.zig; a shared Source type;
   gc_mark + describe_refs + gc_free + unmanaged_size not exercised by this family).
R21 (2026-12-05, controller): the many-layouts experiment (R19) and the fix wave (R18-R20) are back, same
   agent. Verified by the controller: MoarVM tip 1c4088193 (913927693 repr.zig comments, 7253358e0 comments
   and tests, 6b2324fce docs, 1c4088193 pointer), traces a6be016 (method, 19:14:33, before the first build
   at 19:14:41) and 9cfda39; trees clean; no C or header change; 913927693 has no non-comment line; outside
   tests 7253358e0 changes only `pub` on Width.directReadOp and two named message constants in num.zig; the
   builds of record and the other prefixes are on disk, the 16 layout prefixes and two scratch builds gone.
   Experiment (p6-bench-layouts.md): 8 padded layouts a side, seed 20261205, 2,880 processes, none failed,
   nothing cut. Head/control over layouts, kind's own timer, 95 % percentile bootstrap over layouts: without
   the specialiser attr_n32_bind 1.011 (0.970-1.056), attr_n64_bind 1.002 (0.961-1.046), attr_s_bind 0.982
   (0.936-1.027), attr_s_read 0.984 (0.947-1.022), four together 0.995 (0.958-1.031); with it 0.988, 0.983,
   1.011, 0.977, together 0.990 (0.953-1.026). No interval excludes 1 on the slow side in either setting;
   box_s 0.976 and box_i 0.977 without the specialiser exclude 1 on the fast side (reported as a reading:
   narrow bootstrap, 18 intervals, the Zig object moves as a block). Bound on a REPR cost over layouts:
   about 3 % for the four together, 2 to 6 % per kind. The unpadded control of record is a fast build of the
   control's code (with the specialiser faster than all eight of its layouts on the four kinds). Departures
   accepted: the method text was wrong about libuv (frame descriptions move it; one place in all 16 builds,
   equal on both sides, not sampled); the head's first build call did not start (script bug, nothing built);
   comments edited in the working tree during the timed runs (no build or test ran then). Section hashes
   against p6-n-base cannot be identical (the version string names the commit); shown instead: edited tree
   against unedited tree at one commit has byte-identical .text, and the difference to p6-n-base is the
   version string moving in the string table. RULING: the experiment does not change the Outcome row; the
   benchmark gate stays MISS until the user rules. Scoped opus re-review of the fix wave and of the
   experiment record dispatched (plan Task 6 Step 3).
R22 (2026-12-05, controller): scoped opus re-review of the fix wave, the many-layouts record and the hunt
   record's corrections. Part 1 (code, docs): approve with minors; confirmed 913927693 comment-only, the
   two constants the C's bytes, DF1-DF12 correct against the code, no P6 test depends on the writer's
   starting size; own runs zig fmt clean, unit tests 297/309. Part 2 (layouts record): approve with minors
   and ONE IMPORTANT: the bound stated in section 4 is the percentile bootstrap's, which the method itself
   calls too narrow. Method-before-data confirmed (a6be016 at 19:14:33, first build started 19:14:41, the
   four fixed scripts unchanged); plan.py reprints plan.tsv; every number of sections 3 and 4 reproduced
   with the reviewer's own script; nothing in order, pinning or build favours a side. Part 3 (hunt
   corrections): approve with minors. ALL ACCEPTED and corrected by the controller (comment lines and
   record text only, so no further review): layouts record gets section 5, post hoc and labelled so
   (posthoc.py by the controller, reproducing the reviewer's figures: t interval on log layout values, four
   kinds together 0.952-1.038 without the specialiser and 0.947-1.034 with it, per kind slower by up to
   6.1, 5.3, 3.8, 2.8 and 4.5, 4.1, 6.7, 2.6 percent; exact permutation p 0.019 and 0.027 for box_s and
   box_i without the specialiser, 0.31 and 0.40 after Holm, every other kind 0.32 or more); the box kinds'
   third bullet corrected (the REPR functions are in the Zig object only on the head); captions say the
   spread columns mix layout and run noise; the uneven sampling of the Zig object's place within a 64-byte
   line recorded as a design limit (the reviewer's figures, not recomputed); hunt record: the inference
   taken out of the "established" line, build counts as they are (two of the head's code, three of the
   control's), "bounded since", the string kinds' 16 bytes marked a reading. Code comments b4ba68e09 (the
   writer's growth rule; window offsets aligned and unaligned; three "Review Focus N" left in
   vmarray_elements_test.zig; byWidth's list; one rewrap), docs 90dbf8897 (`error: ` before the message;
   errors found in the file alone stop every build, run with two scratch files). Not done, by choice: the
   general over-long lines (the files have many; no rule in the plan). The experiment's reference in the
   records corrected from R18 to R19. BOUND TO QUOTE to the user: about 4 percent for the four kinds
   together, 3 to 7 percent for a single kind. The benchmark gate stays MISS; the ruling is the user's:
   accept the miss as a property of the two builds of record, change how the bar is taken (across layouts)
   for the next campaign, or ask for more.
R23 (2026-12-06, USER): put to the user with the Outcome table, the cost record and the bound: (1) the
   benchmark gate, (2) merge zig-p6-family into zig-hash-engine, (3) push the MoarVM branch and traces.
   The user's answer, verbatim: "1. accept the miss; 2. merge; 3. push". So: the boxing benchmark's miss
   on the builds of record is ACCEPTED (the Outcome row reads "MISS, accepted by the user 2026-12-06");
   zig-p6-family is fast-forwarded into zig-hash-engine; zig-hash-engine, zig-p6-family and traces main
   are pushed to the fork (plain pushes, HTTPS). Not ruled by the user, the controller's recommendation
   only: to take a per-kind benchmark bar across layouts or on instruction counts in the next campaign;
   it goes into that campaign's spec as a proposal. CAMPAIGN CLOSED.
