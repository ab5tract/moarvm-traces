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
