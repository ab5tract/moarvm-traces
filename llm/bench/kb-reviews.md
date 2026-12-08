# The other known bugs: the reviews, preserved

Each task's review by an Opus reviewer, as it was handed to the controller (shortened where it lists what
was sound; the findings are whole), and what was done with each finding.

## Task 1 (OB44), reviewed 2026-12-07

Reviewed: MoarVM `8ca3f7528..7e465eaca`, traces `60c9ac7..4ff9cf9`. The reviewer changed no tracked file,
made no build and committed nothing.

**Verdict.** Nothing Critical, nothing Important. "The fix is correct in the C and in the Zig, and the two
do the same thing on every path I traced. The evidence I reran matches the record byte for byte."

### Findings (all Minor) and their disposition

| # | Finding | How known | Disposition |
|---|---|---|---|
| M1 | `kb-ob44.md` 9.4 and 10 said "files written with the fix, read without it: not run"; `diff.sh`'s serialization cross-read runs that direction (`diff-base-c4.log` 113-120, `diff-base-zz.log`), and section 6 counts those pairs as identical | ran and read | corrected in 9.4 and 10; what stays not run is a precompiled `.moarvm` file in that direction |
| M2 | Section 2 said a stub whose stub-time read throws is left "the same STable in the same state" as before. Before, the throw came from the end of `deserialize_stable` with HOW, WHAT, WHO and the rest read; now from inside `stub_stable`, with REPR, context and size only, and a P6opaque class being stubbed around it is left half-made too. Neutral in effect (a broken load either way, mutex held, `working` raised) | read | sentence rewritten |
| M3 | The "tests alone" unit run was on `8ca3f7528` with the two test files uncommitted, not on the tree of `4cc604094`; the reviewer could not confirm the files equalled the committed ones (the eight failing names match) and did not rebuild at `4cc604094` | read | row of 4.1 reworded; not rerun |
| M4 | In the repossession window the fix trades "usually right by luck" for "always wrong" in one case: a class stubbed inside the window with an inline attribute of a repossessed narrow P6int or P6num type is now sized from the 64-bit default every time. Disclosed by the record (8, 11.1, OB47). Reach: a crafted file only; no file nqp or Rakudo writes is known to have the shape | read | left as recorded; it is closed where the window is, in the repossession task (OB38, OB40, OB47) |
| M5a | OB48's "a count of -1 writes past the block": the allocator returns a small block for a request of 0, so the write may land in its slack; right in substance | read | a note added to OB48's section |
| M5b | `6model.h`'s comment on `type_has_been_used` names `deserialize_repr_data` as the P6int/P6num setter and does not say the byte is now set at stub time | read | comment extended (a comment-only commit; the `kb1-*` builds were made before it) |

### Sound, by the reviewer's own check

Read: the reader's position at stub time for the versions the reader accepts (23, 24); a fresh stub, a
repossessed STable, a parametric-intern match, a second stub of a filled slot (the old code leaked a block
there, the new reuses it), a throw at stub time and at deserialize time, STable destruction; the C against
the Zig path by path; that the stub-time read allocates nothing; that composed and used are now set at stub
time (a compose on a stub used to dereference NULL and is now refused only if it would change the type);
that OB47 and OB48 are real as described.

Ran again (load 0.1 to 0.5): `run.sh` and `run-repossess.sh` on `pb2-c4` and `kb1-zz`, rows identical to
the recorded ones (72 against 48 bytes; exit 139 against 0); the two differential programs on the same two
builds, exactly the 7 listed lines differ, `hold-new-cases.py` 0 lines not as listed.

Recomputed: the reproduction's row counts (162: 108/54 base, 162/0 head; Rakudo 36: 18/18, 36/0), the
census sums (26 and 13), two instruction ratios and one spread, the unit counts (303/323 with 8 failing,
311/323; three more tests), the commit order (traces `a9c33b0` 18:43:41 before the C fix 18:45:08).

### Not checked by the reviewer

A rebuild at `4cc604094`; reruns of the `c3` pair, `run-rakudo.sh`, the suites, the builds of nqp and
Rakudo under the fixed library, the instruction runs and the census (raw files read); the `.text` deltas;
more than one thread; AddressSanitizer or valgrind; the P6num unit test file line by line.

## OB15c (the AddressSanitizer build, `-Dasan`), reviewed 2026-12-08

Reviewer: Opus. Reviewed: MoarVM `69e71d642` (the option), `e0e51325f` (docs); traces `6559e1e`, `d006dbb`;
the prefixes `kba-c4`, `kba-zz` against `kb1-c4`, `kb1-zz`. The reviewer ran no build (the fix of Task 2 was
being written in the same checkout) and edited nothing.

Verdict: nothing Critical, nothing Important. "The build change is correct and close to as small as it can
be. Every claim in the record that I could rerun came out the same."

### Findings (all Minor) and their disposition

| # | Finding | Reviewer's evidence | Disposition |
|---|---|---|---|
| 1 | C's `memcmp` is not intercepted: zig's `bcmp` is a local symbol in libmoar, no `memcmp` symbol exists, 45 call sites of the instrumented C use it | run (`nm`) | added to `kb-asan.md` section 4; the same sentence goes into `docs/zig-build.md` with the next MoarVM commit of this item (held until Task 2's builds are done, so that their recorded commit is one) |
| 2 | the list of MoarVM's own blocks names only the nursery and generation 2; the call-stack regions and the specialiser's region allocator are equally unwatched | read | added to `kb-asan.md` section 4; docs as for 1 |
| 3 | OB56's entry says the leaving thread clears `caller`; it does so only when `need_caller` is 0. And `callstack.c` 200, a second store of NULL to `extra`, is not said to be ruled out | read | the register's OB56 entry corrected, with the reviewer's new runs (below) |
| 4 | `-Dasan` overrides an explicit `-Dstrip=true` without a word, as `-Dhash-stats` does | read | left: the docs say "forces"; the same as the existing option |
| 5 | `ldrpath_relocatable` does not get the runtime's directory | read | a line in the docs, as for 1 (`--relocatable` is not supported by the port) |
| 6 | the docs do not warn that `t/02-rakudo/26-channel-closed-promise-race.t` fails under the instrument (OB56) | read | a line in the docs, as for 1 |
| 7 | an absolute `-Dasan-runtime` path that does not exist fails only at link; `-Dasan-runtime=/` panics in `dirname(...).?` | read | to be fixed in `options.zig` with the docs commit: the path must name an existing file |

### Sound, by the reviewer's own check

Read: the flags reach every C compile of libmoar, `main.c`, the five bundled libraries and the test and
bench shims, and not the host tools or dyncall's assembly; the backend config of `kba-zz`; the runtime's
discovery and override; the four refusals; every new branch is gated on the option, and the raw evidence
supports "nothing changes without it" (`cmp` of the 15 compile commands exits 0, equal sha256). No ASan or
valgrind hook exists in the C that the option should have switched on (`src/memdebug.h` only, unused).

Ran again (load under 1): `readelf -d` and `ldd` on both prefixes (the runtime first, the prefix's own
`libmoar.so` resolved, the clang directory last in RUNPATH); the whole of `KB2-repossession/run.sh` on
`kba-c4` and `kba-zz`, all 140 exit columns and every `SUMMARY:` line as recorded (60 of exit 66, 80 of
0), and on `kb1-c4` and `kb1-zz`, exits as recorded; OB23 and OB22 on all four prefixes, as recorded;
`valgrind /bin/true`, which stops as the record says.

OB56: the race test 4 of 4 failing on `kba-zz` and on `kba-c4`, 3 of 3 passing on `kb1-c4` and `kb1-zz`.
New: the ordinary libraries' `MVM_frame_extra` loads `f->extra` once, the instrumented one twice
(disassembly), so the ordinary builds cannot take this fault; pinned to one CPU the test passes 4 of 4 on
`kba-zz`. "The reading holds as the best explanation and I found no better one."

### Not checked by the reviewer

Anything that needs a build: the byte identity of the default build, the refusals, the unit-test runs
(raw files read). The suites, the leak trial (OB57) and the gcc-runtime trial were not rerun. No
ThreadSanitizer or upstream build for OB56.

## Task 2 (the repossession of an STable), the fix, reviewed 2026-12-08

Reviewer: Opus. Reviewed: MoarVM `44e05a5fb` (P1), `1bb6296c7` (P2), `bfdd27f90` (P3), `3bd9ddd23` (P4),
`fabde2b55` (Zig comments); the reproductions `ob-repro/KB2-repossession` (traces `4ada7da`, `54c2e22`); the
builds `kb1-*`, `kba-*` (before) and `kb2-*` (after). The reviewer ran no build and edited nothing.

Verdict: nothing Critical; one Important; seven Minor. "P1 and P4 are correct as far as I can tell from
reading. P2 meets the ruling for all ten REPRs. P3 falls short of the ruling's wording in one reachable
case, which I reproduced."

### Findings and their disposition

| # | Finding | Reviewer's evidence | Disposition |
|---|---|---|---|
| I1 (Important) | P3's `MVM_repr_get_by_name` throws its own exception for a REPR name the VM does not know (and for a NULL name): the row is refused with "Lookup by name of unknown REPR", not through `fail_deserialize`, and the reader stays set (an OB53 path). Reach: a damaged file, or one from a VM with a REPR this one lacks | run: a copy of `KBReprB.moarvm` with the row's REPR-name index changed 68 to 69 on `kb2-c4` | fix wave (Fable, 2026-12-08), `8a5bb530d`: the name is compared with the name the STable's REPR is registered under, without a lookup that throws; three new rows, test first. An index outside the string heap keeps the heap's own message, which goes through `fail_deserialize` |
| M1 | the refusal's comment and P2's commit message say the STable "keeps what it held"; only the four read-aside things are kept, the rest of the row is written in place by then | read | fix wave, `b8b74a539`: the comment (and a second one with the same overstatement). The commit message stays; noted in `kb-upstream-candidates.md` |
| M2 | in a Debug build P6opaque's `assert(cur_offset <= st->size + ...)` in `deserialize_repr_data` fires before P2's refusal for a row with more or larger attributes (the second STable's `size` is the held type's). The old code had the same assert | read | not in the wave: this assert is row 11 of the P6opaque table, Task 3 replaces it with a check; noted there |
| M3 | no plain or AddressSanitizer run tells P4 apart: the over-read is inside the collector's heap; P4 is shown by the instrumented note only, and its write bound is not exercised by P4 alone | run (`body` on `kba-zz`: exit 0) | stands as a recorded test gap; a unit test on hand-made types is considered with Task 3's `change_type` check, which touches the same function |
| M4 | the exchange stores the type check cache's array and then its length; a reader that loads the length and then the array can pair the old, longer length with the new, shorter array. Storing in an order that depends on the lengths leaves only "short length, longer array", which is memory-safe | read | fix wave, twice. The implementer showed the finding's claim wrong: a reader that loads the length before both stores and the array after both pairs the old length with the new array under any order of two stores. The order was committed (`8141d6314`) with the true residual stated; then, by the controller's decision (ledger K5), `0e8defeaf`: a cache that gets shorter is given an array of the old length with a NULL tail, the array is stored first, so every torn pair stays inside an array. Re-reviewed (below) |
| M5 | for upstream, P1 needs rework: it uses `type_has_been_used` and `MVM_6model_note_type_used`, which upstream does not have, and its `P6int.c`/`P6num.c` hunks describe port-only text. P2 depends on P1; P3 and P4 stand alone | read | noted in `kb-upstream-candidates.md` |
| M6 | P2's doc comment sits far from `repossessed_layout_differs` | read | fix wave, `b8b74a539` |
| M7 | the record's header says the scratch builds were removed (they are on disk); its 8.4 says "a clean tree" where the submodule pointer was modified | read | the record corrected |

### Sound, by the reviewer's own check

Read, P1: nothing of the four is freed early, and a fresh STable's path is unchanged; the second STable is
allocated in generation 2, rooted from its allocation to the exchange, and popped on a throw; it is a valid
STable at every point a collection can see it (all ten `gc_mark_repr_data` take a NULL; C and Zig VMArray
store early a whole default); one owner per block after the exchange; both write barriers are hit, which
also covers the REPRs' own unbarriered stores (OB55, OB59) for a repossessed STable; no REPR keeps a
pointer to the second STable (ten C REPRs and the Zig P6int, P6num, VMArray). P2: the compared fields cover
size and how bytes are read for all ten REPRs; the name-map comparison of the structs does not depend on
order; the comparison is safe on malformed data. P4: the arithmetic is right for every caller. The two
message texts match the ruling exactly. Names are explicit snake_case. The Zig comments are accurate.

Ran again: the whole of `run.sh`, both settings, on `kb2-c4`, `kb2-zz`, `kb2-az` (148 of 148 rows identical
to `out-fix-after*/`, 0 AddressSanitizer reports), on `kb1-c4`, `kb1-zz` (exit statuses and messages as
`out-fix-before/`) and on `kba-zz` (as `out-fix-before-asan/`, 22 of 74 rows reported a setting).

Recounted from the raw files: the census on the fixed code (102,581 rows taken, 0 refused; P6opaque
82,603, NativeRef 17,124, VMArray 2,854; 87,059 body copies, none past either end); the unit tests (311 of
323, 12 skipped, three selections); the start cost.

### Not checked by the reviewer

The differential against the base, the suites on `kb2-*`, the AddressSanitizer suites and Task 1's
reproductions (the controller's runs); `window-gc` and the P4 note (they need the hook builds); each commit
compiled alone; the two-thread behaviour of M4 and a Debug run of M2 (read only).

## Task 2, the fix wave, re-reviewed 2026-12-08

Reviewer: Opus. Reviewed: MoarVM `8a5bb530d` (I1), `8141d6314` and `0e8defeaf` (M4), `b8b74a539` (M1, M6).
No build, no edit. Verdict: nothing Critical, nothing Important. "The wave answers I1, M1, M4 and M6.
Padding is the right answer to M4." Five Minor, on wording and tests; no code defect.

| # | Finding | Evidence | Disposition |
|---|---|---|---|
| m1 | "a wrong answer, once" understates the case where the reader is the specialiser: `optimize_istype` folds the cache's answer into a constant, so a wrong answer read in the window stays in that candidate. `settypecache` has the same race | read | the record's 12.2 extended; the code comment with a comment-only commit after the `kb3-*` builds |
| m2 | the comment names only the compiler as what reorders the plain stores and loads; a weakly ordered CPU does too | read | as m1 |
| m3 | the I1 rows show the message only; that the reader is detached from its context through `fail_deserialize` is read, not shown by a row | run (the rows on `kb2-c4`) | a test gap; a row that uses the refused context afterwards is written with OB53 (the second part of Task 2), which is about the reader's state after a throw |
| m4 | "before the STable is touched" is true of the refused row's STable; STables of earlier rows of the same file have been moved by then (as upstream) | read | the record's section 5 reworded |
| m5 | decoding a damaged string inside the heap can still throw outside `fail_deserialize` (`compunit.c` 237-266); the record files it under OB53 and the commit message does not claim it | read | stands under OB53 |

Read: every listed bad row is refused through `fail_deserialize` before the row's STable is touched;
`MVM_string_equal` cannot throw there; `repr_names[ID]` is set for every REPR an STable can have (the 47
core REPRs, the Zig ones included, and those registered later) and names map one to one to REPRs; the
reallocation runs before the first store and nothing after it can throw or collect; each block has one
owner and is freed once, also when the load is refused; every reader of the cache in C, Zig, the JIT's
code, the specialiser, the collector, the heap snapshot, the serializer and nqp's dispatchers (table in
the reviewer's report, the same readers as the record's 12.2); a `type` that is a C NULL cannot reach the
lookup with a consistent pair; the block's real size is relied on nowhere.

Ran again: the whole of `run.sh` on `kb3-c4` and `kb3-zz` (the final code, `d38ddd6d8`), both settings:
156 of 156 runs on each identical to the recorded `out-review-after/` and `out-review2-after/`; the I1
rows on `kb2-c4` reproduce `out-review-before/`.

Not checked: an AddressSanitizer run of the padded block (the evidence run's); two threads; a damaged
UTF-8 string; a Debug build.
