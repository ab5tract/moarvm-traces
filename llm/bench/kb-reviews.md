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

## Task 3, the proposal before the owner's rulings, reviewed 2026-12-08

Reviewer: Opus. Reviewed: `kb-p6opaque-proposal.md` (traces `284b7c6`), against `P6opaque.c` and the rest of
`src/` at MoarVM `6f6152cfe`, nqp `0a9a097f8`, Rakudo `96e42c25eb`. A reading review: no build, no edit under
`src/`. Four probe programs were written to `/tmp` (not kept) and run for seconds on `kb3-c4`, `kb3-zz` and
`kb3-a4` (the last with `kba-zz`'s `nqp-m`, as `run.sh` does). The code was read before the proposal's
argument for each point.

Verdict: nothing Critical; three Important; ten Minor. The two strikes hold (row 9 with a condition on what
the comment says). P3, P4, P7, P8 and P9 hold with conditions; P2, P5 and P6 hold. Two of the Important
findings are defects of `change_type` that the proposal neither lists nor fixes and that belong in P8; the
third is a change P9 proposes that would leak in the P6int and P6num readers, C and Zig alike.

### Findings

| # | Finding | Evidence | What I would do |
|---|---|---|---|
| I1 (Important) | `change_type` never runs `initialize` for the flattened slots the new type adds. `allocate_replaced_body` gives a `calloc`'d body; a P6bigint slot of all zeroes has a flag that is not `MVM_BIGINT_32_FLAG`, so it reads as a big integer whose `mp_int *` is NULL. An object created of the same mixin type reads 0. P6bigint is the one inlineable REPR with an `initialize` (C; none of the Zig REPRs has one) | run: a hand-made mixin type whose added class has one attribute of a `P6bigint` type, `nqp::rebless`, then `getattr_i`: exit 139 on `kb3-c4` and `kb3-zz`; on `kb3-a4` "SEGV on unknown address 0x000000000000 ... mp_count_bits ... get_int P6bigint.c:117 ... get_attribute P6opaque.c:299". Reach from Raku (a role whose attribute has `Int.^attributes[0].type`) not established: my two attempts did not build the role | in P8: after the copy, call the new type's `initialize` for every slot of `initialize_slots` that lies outside the bytes copied from the old body (the classes the new type adds). A row of `rebless/` with an added `P6bigint` attribute as its test |
| I2 (Important) | `change_type` dereferences the new type's REPR data without asking whether it is composed (`new_repr_data->name_to_index_mapping`, 1425): a rebless to a mixin type that was never composed is a NULL dereference | run: `nqp::newmixintype`, no `composetype`, `nqp::rebless`: exit 139 on `kb3-c4` and `kb3-zz`; `kb3-a4`: "SEGV on unknown address 0x000000000040 ... in change_type P6opaque.c". The same reach as the layout check ruled in (`Metamodel::Primitives.create_type(:mixin)` without `compose_type`) | in P8, before the walk: refuse with a "must compose %s before" text of the file's kind; one more row in `rebless/` and M-number in section 4 |
| I3 (Important) | P9 has `deserialize_stable` call "the REPR's `deserialize_stable_size`" on the second STable of a repossessed row. For P6int and P6num that function also *reads the REPR data* when the STable has none (`P6int.c` 274-278, `P6num.c` 214-218; `p6/int.zig` 491-494, `p6/num.zig` 396-399), and the second STable has none: the row's REPR data would be read into it there and again by `deserialize_repr_data` a moment later, and the first block leaks. Separately, `exchange_with_read_aside_stable` exchanges the REPR data and does not touch `size` (serialization.c 2734-2758), so P9's "the STable takes the row's size with the row's REPR data" when the held type has no REPR data needs a line in the exchange that P9's "Where" does not list | read | restrict the new call to what P9 needs (P6opaque), or let the P6opaque reader compare its layout with the size it computes from the same row itself; say in "Where" that the exchange gives the held STable the row's size in the first-layout case |
| m1 | OB63 is wider than listed: the expression JIT's `sp_fastcreate` template passes the size operand to `MVM_gc_allocate_nursery` as a signed 16-bit constant (`core_templates.expr` 2931-2938, `expr.c` 234-236), so a specialised `create` of an object above 32,767 bytes would ask for a negative size; the lego JIT's `emit_fastcreate` reads it unsigned (`emit.dasc` 417) | read; a probe of a 4,200-attribute class created 200,000 times ran right on `kb3-c4` with the JIT on and off, but the spesh log shows no `sp_fastcreate` of that type, so it says nothing | name the template in OB63 and in question 3: option (a) must cover the size operand too; option (b) covers it |
| m2 | A smaller limit P7 leaves out: the name map's classes. `serialize_repr_data` counts them in `MVMuint16` (1102, 1154-1157): a type with 65,536 or more classes in its protocol makes that loop wrap and never end; the reader cuts the count to 16 bits (1235); `compose` checks nothing (`mro_count` is 64-bit). Classes without attributes count, so neither of P7's limits catches it. Hand-made protocols only | read | a third limit in P7: at most 65,535 classes, refused by `compose` and by the reader |
| m3 | The reader narrows before it could check: the count to `MVMuint16` (1183), each unbox pair's REPR id and slot (1217-1218), the name map's slots (1250), the delegate slots (1259-1260) and the box slots into `MVMint16` (1206-1212). A damaged 65,536 + k reads as k and passes any check made after the cast; a pair (65,536, 0) becomes (0,0) and is skipped as padding | read | P3 and P4 say that every number is compared as the 64-bit value read, before it is stored into a narrower field |
| m4 | `compose` takes a flattened attribute as a delegate when its type boxes no primitive: the test at 996 and 1019 is `unboxed_type == MVM_STORAGE_SPEC_BP_NONE`, which a flattened NativeCall also has. P3's reader rule ("a delegate slot is the slot of an attribute that is not flattened") would refuse a file that this `compose` writes, against P3's "every slot a sound file holds is taken" | run: a hand-made class whose one attribute is of a NativeCall type with `positional_delegate`: composes, then `nqp::elems` exits 139 on `kb3-c4` and `kb3-zz` | make `compose` refuse it with the existing "Positional/Associative delegate attribute must be a reference type", testing `inlined`; then P3's claim holds |
| m5 | Two statements about a collection are not quite right. (a) 2.9's last bullet: the reader's stores are harmless "because the second generation does not move"; it does not move, but it is swept. The auto-vivification values nqp's `@` and `%` attributes have are read inline (`REFVAR_VM_ARR_VAR`, `REFVAR_VM_HASH_STR_VAR`, serialization.c 1946-1975) into new objects that only the uninstalled block holds; a later read of the row that demands an object of an SC another thread is reading blocks on that SC's mutex (`MVM_sc_get_object` 216-222, `MVM_reentrantmutex_lock` marks the thread blocked, ReentrantMutex.c 145-149), and a full collection there frees them. P4's filling pass still demands such objects (`sc_working`), so it narrows the window and does not close it. (b) If `compose`'s window could collect, its unrooted C locals (`info`, `class_info`, `attr_list`, `type_obj`, `attr_info`, `name_obj`, `type`) would be stale as well, so P4's first alternative would not "close row 9's window too" | read; needs two threads; not run | (a) correct 2.9's bullet; if the owner wants it closed, root the auto-vivification values until the install. (b) the comment P6.2 proposes at the first store names the locals together with the REPR data |
| m6 | An exception thrown with `MVM_exception_throw_adhoc` from inside a REPR reader leaves `tc->allocate_in_gen2` raised (`MVM_serialization_demand_stable` sets it at 3236, only `fail_deserialize` lowers one level, 1514), with `sr->working` raised and the SC's mutex held: after a caught load failure the thread allocates in the second generation. P6opaque's existing refusals do this, and so would M1 to M4, M10 and P5's throw from `value_desc_cont_post_deserialize` (2963). Shared C, not P6opaque's own | read | not for Task 3; register it beside OB68 (or under OB53) |
| m7 | P6 changes a meaningful answer: for a flattened `str` attribute the eight bytes read are exactly the string pointer, so today's "not initialized" (NULL) is right, and P6 would answer 1 | read (`inited` rows cover `int`, `num` and 8-bit attributes only) | question 2 says so, with the choice of keeping the pointer test for P6str |
| m8 | Messages: the format specifiers match their arguments (16-bit fields promote to `int` for `%d`; `num_attrs` and `st->size` are `MVMuint32` for `%u`). Beside them: `is_attribute_initialized`'s existing "must compose %s before using bind_attribute_boxed" (482) names another function; M5 and M6 start lowercase after "While composing %s:" where the neighbours start with a capital; M5 says 65535 where every size is a multiple of 8 (65,528); the missing-name text ends "when trying to get the offset of" (as "get atomic reference to" does) | read | fix 482 with P5's texts; capitalise M5 and M6; the rest the owner's taste (question 6) |
| m9 | P10's comment says why no barrier is needed; it should also say that the copy *moves* what a flattened attribute owns (P6bigint's `mp_int`, NativeCall's strings and arrays; their `copy_to` deep-copies, P6bigint.c 76-90, NativeCall.c 21-60), which is why the old block is freed with `MVM_free` and no `gc_cleanup`, and that this needs the new body not to be shorter (a cut copy leaks what lies past the end; P8 makes that unreachable through `change_type`) | read | two more sentences in P10's comment |
| m10 | P4's cost: the checking pass reads every inline auto-vivification value once more, which allocates a list or hash per `@`/`%` attribute of an nqp class (garbage in the second generation until a full collection) | read | P4's cost run (section 7, run 3) counts it; or the checking pass skips inline references by kind without building them |

### Per point of the brief

1. Row 12 strike: holds. The barrier records the holder (`wb.c` 10-19); a young collection marks each remembered
   object through its REPR (`roots.c` 330-371, Zig `roots.zig` 482-517 the same), and P6opaque's `gc_mark`
   follows `replaced`; the copy stores no pointer the object did not hold, nothing between the `memcpy` and the
   switch allocates, and `MVM_CF_REF_FROM_GEN2` is a mark on the referenced object (C `collect.c` 254, Zig
   `collect.zig` 477) that the copy does not touch. A flattened `copy_to` is not needed: the `memcpy` is a move
   (m9). Row 9 strike: holds with a condition. Between 827 and 1063 `compose` calls `MVM_repr_at_pos_o`,
   `MVM_repr_at_key_o`, `exists_key`, `elems`, `MVM_repr_get_str`, `get_storage_spec`,
   `MVM_6model_note_type_used` (a flag), `MVM_ASSIGN_REF` and `mk_storage_spec`. With VMArray and MVMHash (what
   nqp, Rakudo, and also `Metamodel::Primitives.compose_type`, which converts every list and hash with
   `nqp::list` and `nqp::hash`, pass) none allocates or blocks; a string or P6str-boxed name does not allocate;
   a name of another kind throws (no collection). The Zig REPRs' `get_storage_spec` return a static or the REPR
   data's spec. Only a hand-made `nqp::composetype` with a REPR whose `at_pos`/`at_key` allocates (CArray of
   structures; an `nqp::ctx()`, whose `at_key` may vivify a lexical) opens it, and then the locals too (m5 b).
2. P3: holds with conditions (m3, m4). `compose` sets a pair only for a flattened box target under
   `REPR(type)->ID` (957-962), and a deserialized flattened STable is the same object as the attribute type's,
   so the ids agree; REPR id 0 is MVMString, `MVM_STORAGE_SPEC_REFERENCE` (MVMString.c 81-88): never flattened.
   The writer's padding count cannot go negative (a padding pair appears only when there is room). Dynamic REPR
   ids remain open, as the proposal says.
3. P4: holds with conditions (m5, m10). The read functions keep no state but the offset; nested demands save
   and restore the position (`stub_stable` 2195-2240); a second read finds every reference stubbed; a demand
   that threw in the checking pass throws there; `reader->current_object` is NULL while an STable is read (set
   only around an object, 2995-3002), so the inline lists are not pushed to `owned_objects` twice; P6int and
   P6num flattened types carry their REPR data from the stub (their `deserialize_stable_size`), so the spec
   does not change between the passes. Not deterministic: an inline reference builds a new object on each read
   (harmless garbage), and a read can still block (m5). For `compose`, the REPR functions of VMArray, MVMHash and
   P6opaque delegates are idempotent; a protocol's `MVMContext` is not (vivification), hand-made only.
4. P7: holds with conditions (m1, m2). 65,528 and 32,768 are the right numbers: `MVMCollectable.size` is 16 bits
   (6model.h 215); `initialize_slots`, `gc_mark_slots`, `gc_cleanup_slots` are `MVMint16` ended by -1; the box
   and delegate slots `MVMint16`; `num_attributes` and `gc_obj_mark_offsets_count` `MVMuint16` (32,768 fits);
   `MVM_p6opaque_get_bigint_offset` returns `sizeof(MVMObject)` + offset in 16 bits, under the size; PEA and
   deopt use 32-bit counts and `MVMuint16` offsets. The smaller hidden limit is the number of classes (m2).
5. P8: holds with conditions (I1, I2). The flattened STables compared by identity are the same objects in a
   deserialized base type and a mixin type composed in this process: both come from the attribute type's
   STable, an SC's STable is one object per process, and Task 2's exchange keeps the STable's identity.
   Rakudo's sites (`Raku/Metamodel/Mixins.nqp` 46-60, `Raku/ast/type.rakumod` 1188, `Raku/Grammar.nqp` 1467 and
   1508, `Array/Jagged.rakumod` 44) and nqp's `NQPClassHOW` mixin rebless to a type the same HOW composed from
   the shared classes' own attribute objects; a sibling mixin or a shorter type is refused today by the
   existing class-key walk, so P8 adds no refusal for them. A type cannot be composed twice ("already
   composed", 751). Not verified by run against roast: run 1's census has no spectest stage, so run 5 (the
   spectest on the fixed build) is the one that would show a refused legitimate rebless. The cost estimate is
   sound: the compares touch the two REPR data blocks, against a `calloc` and a copy.
6. P9: holds with a condition (I3). For a new STable both sizes are recomputed from the row by today's
   functions (the file stores neither), so files written before Task 1 read equal; zero attributes and the
   final alignment agree (both start at `sizeof(MVMP6opaque)` resp. the body and align to a pointer); a
   flattened type's spec is final from its stub (point 3) and the reader's work list is a stack (3011-3028), so
   a class is never sized before and laid out after its flattened type's REPR data. A flattened type that is not
   inlineable gives two different sizes and is refused by the equality, which is the right outcome.
7. P5, P6, P2: hold. `MVM_p6opaque_attr_offset`'s only callers are `containers.c` 202-205, at
   `setcontspec` and in `post_deserialize`, which runs after the REPR data and the exchange (2963); no spesh or
   JIT caller. `attrinited` is not lowered by spesh; the JIT calls the REPR's own function (graph.c 968-996), so
   P6 reaches it. `slice` reaches `oslice` from the interpreter (interp.c 5205-5213) and from the JIT through
   `MVM_repr_pos_slice` (reprconv.c 73-80) alike.
8. Messages: see m8; nothing a reader could not act on, except that M9's "attribute %s" should say which
   type's attribute it names when the names differ (the `exchanged` case).
9. Not listed by the proposal: I1, I2, m4, m6. Zig: no proposed change breaks the Zig REPRs beside P6opaque
   but I3, which leaks in the Zig P6int and P6num readers as in the C ones.

### The seven questions, in the light of this

1. As put.
2. Add `str` (m7): today's answer for a P6str attribute is right; the choice is "1 for every flattened
   attribute" or "1, but the pointer test for `str`".
3. Option (a) includes the `sp_fastcreate` template's size operand (m1).
4. Add the limit of 65,535 classes (m2).
5. Add that every number is compared before it is narrowed (m3), and that `compose` refuses a flattened
   delegate (m4), without which P3 refuses files `compose` writes.
6. Add the texts for I2 and the correction of 482 (m8).
7. As put.
New: whether I1 and I2 go into P8 (they are in the ruled-in function and have the same reach). Among the
choices "decided by me": P9's call of `deserialize_stable_size` on the second STable (I3).

### Not checked by the reviewer

No build, so nothing proposed was tried. I1 from Raku; the `sp_fastcreate` template by a run (m1); m5 and m6
by a run (two threads; a load failure followed by a look at `allocate_in_gen2`); the census and run 5 (P8
against roast); a Debug build; every REPR's `at_pos`, `at_key` and `elems` (VMArray, MVMHash, P6opaque,
MVMContext, CArray read); `debugserver.c`; the Zig REPRs other than P6int and P6num line by line; the
reproductions' outputs beyond the files named.

## Task 2, the second part, reviewed 2026-12-08

Reviewer: Opus. Reviewed: MoarVM `76fdc99f5` (OB53), `9d4b3f891` (OB68), `39ab3df93` (the reader whole for
the collector), `17447ad80` (OB54), `6fb94279d` (unit tests), on top of `6f6152cfe`; the record
`kb-repossession-part2.md`; the rows of `ob-repro/KB2-repossession/run-part2.sh` and their outputs. Sources
read with `git show 6fb94279d:<path>`. The reviewer ran no build and changed nothing under `src/`; one probe
on the `kb3-c4`, `kb4-c4` and `kb4-a4` prefixes, kept in `ob-repro/KB2-repossession/review-part2/`.

Verdict: **accept.** Nothing Critical, nothing Important; eight Minor, on wording, tests and one path that
the set-aside in `MVM_interp_run_nested` does not cover (a path that was broken before and is not made worse).
The diff was read before the record; the record's account of the code matches what the code does.

### Findings (all Minor)

| # | Finding | How known | What I would do |
|---|---|---|---|
| m1 | The record's Q2 (section 9) says that after another function's throw "repossessions that were not reached are made at the demand of their slot". True only in part, and only for objects: `MVM_serialization_demand_object` installs the original object (the install half of `install_object_repos`), but the body clear, `change_type` and work-list add are left to the repossession loop, which never runs again, so the slot holds the original object with its **old** contents. `MVM_serialization_demand_stable` has no repossession window at all: an STable repossession not reached leaves its slot empty, and a later demand stubs and reads a **fresh** STable, so the type in use is never updated and the context holds a second STable for it. Not a crash; before the diff the slot got an unread stub | read (`serialization.c` 3243-3260, 3313-3375 at `6fb94279d`) | correct the sentence in the record; it is one more reason for the Q2 recommendation (remove the reader on every throw) |
| m2 | The unwinder stores `working` and the read position as absolute values. For a demand that is under the context's mutex. For the entry of `MVM_serialization_deserialize`, which holds no mutex, a demand of the same context on another thread (the handle is in the registry from `createsc` on, so another unit's `wval` can reach it while the load runs) can have its increment overwritten; its later decrement then wraps `working`. A facet of the reader's existing lack of a lock during a load, not a new race in kind | read | a sentence in the unwinder's comment ("the load's own entry holds no mutex; a concurrent demand during a load is not supported, as before"); no code |
| m3 | The set-aside in `MVM_interp_run_nested` does not cover a throw from `initial_invoke` before `MVM_setjmp` (`interp.c` 185-194): `tc->interp_jump` is still the outer runloop's, the jump abandons `MVM_interp_run_nested`, and `serialization_reader_entries` stays NULL, so entries below the nested runloop would never be unwound. Reachable in kind: dispatching the callback's frame resolves static lexicals through `MVM_sc_get_object` (`frame.c` 183-189), and that can throw. The same path already skips every other restore of `MVM_interp_run_nested` (`interp_jump`, `nested_interpreter`, the runloop pointers); no reader entry is below a nested runloop today | read | a line in the record's "unsure" next to "The save and restore in `MVM_interp_run_nested` runs on no path today"; no code in this part |
| m4 | The three unit tests copy `enter_reader` (static in the C) by hand: a change of the real function (a field added, a save moved) is not caught. Nothing tests `enter_reader`/`leave_reader` themselves, the call from `MVM_exception_throw_adhoc_free_va`, the lookup-entry restore on a program, or `MVM_serialization_demand_code`'s entry. The tests cannot run on the old code (the function and the field do not exist), so "fail first" rests on the mutation run of 8.4, whose log was not kept | read | acceptable for this part; if the owner wants it, a `MVM_serialization_enter_reader_for_test`-style export is not worth it — better a `run-part2.sh` row for the lookup entry (a parameterized STable whose intern read throws) |
| m5 | Section 3 of the record lists "the mutex left held by `fail_deserialize` inside a demand" as not shown by a run. The reviewer's probe shows it: `run-part2.sh`'s `demand` case with the first byte of the P6int row damaged (the HOW reference) instead of its REPR data, so the read fails in the reader inside a lazy demand: before (`kb3-c4`) `locks held 1`, after (`kb4-c4`, `kb4-a4`) `locks held 0`; both then end in N1's segmentation fault at the next lookup of that context (`in enter_reader`, AddressSanitizer on `kb4-a4`) | ran (`review-part2/run-probe.sh`, `out.txt`) | add the case to `run-part2.sh` (it also gives N1 a fourth row); the record's sentence updated |
| m6 | `deserialize_stable`'s pre-existing comment "Call post deserialize handlerse." now stands between the `}` of the read-aside block and the `else if`, and the blank line before it is gone: it reads as if it named both branches. Typo kept | read (`serialization.c` 2996-3001) | move the comment inside the `else if` or reword it ("Any other STable: the post deserialize handler, in place"); comment-only |
| m7 | `76fdc99f5`, `9d4b3f891`, `39ab3df93` were checked with `gcc -fsyntax-only` only. For an upstream pull request each commit should build. The reviewer saw nothing that would stop one: each carries its own declarations (`types.h`, `serialization.h`, `threadcontext.h` in the first) | read | build each of the three once before the upstream branch is cut |
| m8 | `MVM_serialization_demand_code` makes its record before its race check, where the other two demands make it after theirs. Harmless (`MVM_sc_get_code` calls it only for a null slot or a working reader, so the lost-race path is rare) and needed, since the check reads through `sr`; but the three now differ in shape | read | none, or a one-line comment |

### Per point of the brief

1. **Every way out of a reader entry: sound.** `longjmp` appears once in `src/` (`exceptions.c` 1024), none in
   `src/zig` (the Zig REPRs throw through `MVM_exception_throw_adhoc`). `MVM_exception_throwobj`,
   `_throwpayload`, `_throwcat`, `_die`, `_resume` do not jump: they set up the handler and return to their
   caller, so C code below them runs on and its entries leave normally; the reader calls none of them. An
   unhandled exception, `MVM_panic`, `MVM_oops` and a throw on the specialiser's or event loop's thread end
   the process (`exit`/`abort`); a thread cannot end inside C code otherwise. Lexotic returns and
   continuations are bytecode-level and the reader runs no bytecode; the debugserver has no jump of its own.
   Every return path of the four entries calls `leave_reader` (checked one by one), so no record can be left
   linked to a dead frame: the one failure mode found is entries *lost* (m3), not stale. A stale list would
   make the next throw write through dead stack data and unlock a mutex the thread may not hold (which itself
   throws); none can arise today. The list is per thread (`MVMThreadContext`, zeroed at creation).
2. **Where the jump lands: sound,** with m3. The list is cleared for the nested runloop and put back on its
   only exit; an exception thrown inside the nested runloop jumps to that runloop's buffer, below every
   record in the (cleared) list, whether its handler is inside or outside the nested runloop (outside: the
   callstack unwind stops at the nested-runloop record, the runloop returns normally and the list is put
   back). `MVM_interp_run_nested` is the only other writer of `interp_jump`. JIT code runs on the C stack of
   `MVM_interp_run`, above its `setjmp`. The specialiser never demands (no `MVM_sc_get_*` in `src/spesh`);
   specialiser and event-loop throws exit the process, which leaves the mutex held, irrelevant as the process
   ends. NativeCall callbacks: the nested runloop, above.
3. **What is restored: right.** Restoring `allocate_in_gen2` to the outermost abandoned entry's value is right
   for nesting (innermost first, the last store wins) and for raises inside the reader that a throw skipped
   (`read_param_intern`, the read-aside allocation); no code raises the count for longer than one scope, so
   nothing legitimate is undone. A raise by a caller *outside* every entry stays raised, as before (N2).
   `working` and the read position: before the diff a lookup after a foreign throw went to the demand (working
   stuck) and got the slot's stub or a new unread stub; after it the slot's half-read object is returned the
   same way and new demands read fully, and work-list leftovers (including repossessed objects whose bodies
   were cleared) are now read at the next work loop. I found no path where a reader that reads on crashes
   where before it stubbed; m1 is what is stale. The read-position restore also removes the pointer into
   `read_param_intern`'s dead frame. The mutex: one record per lock, taken after the lock and unlinked just
   before the unlock, so a throw before the lock or after the release has no record; the unlock is by the
   owner and reads the mutex through the context body at unwind time (the object may have moved). Lookup
   entry: it holds an index, not row data; putting it back is right whatever was read.
4. **The collector: sound.** After a refusal the reader is off the context before it is freed, so neither
   `SCRef` gc_mark nor gc_free sees it; no double free of the work lists (gc_free frees them only for a
   reader still on the context; `fail_deserialize` runs once). After another throw: `dependent_scs` is zeroed
   from its allocation, `contexts` is allocated right after the header is read (`check_and_dissect_input`
   has no throw but `fail_deserialize`'s after it sets the counts), `current_object` is cleared, the read-aside
   STable of the first part is temp-rooted (popped by `MVM_gc_root_temp_pop_all`) and a valid STable at every
   point. The freed work lists are freed with the reader, so nulling them is not needed.
5. **OB54: sound.** No reader keeps a pointer to container data across a safepoint: the fetch and store
   functions load `STABLE(cont)->container_data` per call; spesh's `value_desc_cont_spesh` copies the offset
   into the specialised code (equal before and after, the layout check having passed); the JIT
   devirtualizes only `native_ref`, which has no data. The old data is freed with the second STable at a full
   collection, when every thread is stopped. `value_desc_cont_post_deserialize` reads `st->container_data`
   and, through `MVM_p6opaque_attr_offset`, `st->WHAT->st->REPR_data` only; `try_get_slot` compares the
   row's class handles with the mapping's, both real types, so the temporary type object's identity never
   matters. `code_pair` and `native_ref` have no handler. The type object is allocated by
   `MVM_gc_allocate_type_object` (generation 2, as every `deserialize_stable` runs inside an entry that raised
   the count), reachable only through the second STable's `WHAT`, and dies with it. Row without a spec: the
   held spec stays, as in place. N8 (another kind): the exchange narrows the window to two plain stores where
   the old code ran the type with a zeroed block of the new kind for the whole read.
6. **The tests.** The 12 rows are as the record says: `out-part2-before*/` and `out-part2-after*/` summaries
   tallied by case, exit status and output, one output per row across builds and settings, the before/after
   differences exactly those of 8.1. The 78 rows: `out-part2-rows78*/` equal `out-final*/` after normalising
   the prefix names (468 and 312 lines, no difference). Not executed by any test: the unwinder on a thread
   with a nested runloop; the lookup-entry restore on a program; `demand_code`'s entry; a foreign throw (not
   `fail_deserialize`) after the container spec was read aside (the `cont` row's throw is "Invalid
   dependencies table index", a refusal); OB54 with a second thread; N8. The unit tests: m4.
7. **Upstream quality: good,** with m6 and m7. Each commit is one concern; messages and comments are true to
   the code (I checked the oops claim of N4 against `allocation.h` 31-35 and the "only longjmp" claim). Names
   are explicit. Hot path: the fast paths of `demand_object` and `demand_stable` (slot filled) are untouched;
   a demand that reaches the reader fills a stack record of ten fields; `throw_adhoc` makes one call that
   tests a NULL.
8. **N1 to N9: all real as described,** none made worse. N1: moved one function down (my probe adds a fourth
   way in, m5). N2, N3: read and confirmed (the writer's 13 own throws all lower the count first). N4: real,
   removed. N5: real, closed. N6: `is_static` is written through an unchecked cast (`serialization.c` 3646).
   N7: real (and a refusal of the old reader would also clear the new one from the context). N8: narrowed
   (point 5). N9: real, unchanged. **Q1:** the recommendation (an exception, raised after the mutex is taken
   and the slot is seen empty, with the mutex released, before `enter_reader`) is sound; a null would move the
   crash into code that does not expect one. **Q2:** sound and, with m1, stronger than the record says; doing
   it before Q1 would trade stubs for crashes, as the record says. Neither question is a reason not to accept
   this diff: both crashes exist before it in the same place.

### Not checked by the reviewer

Builds of the first three commits alone; the unit tests run or the mutation run of 8.4 repeated (no build was
allowed); the evidence job's runs on `kb4-*` (suites, Rakudo, spectest, differential, valgrind); `run-part2.sh`
itself on `kb4-*` (only the recorded outputs were compared, and the probe run); a Raku program; two threads in
OB54's window or in m2; a Debug build; the Zig-side builds of the repr-test root; anything of P6opaque beyond
`try_get_slot` and `MVM_p6opaque_attr_offset`.

## Task 3, the fix, reviewed 2026-12-08

Reviewer: Opus. Reviewed: MoarVM `777ad9baa..aa0787fd8` (fourteen commits; `P6opaque.c`, `p6opaque_test.zig`,
`repr_test.zig`), read with `git show` from the commits, never from the working tree. Against: the proposal's
sections 2 to 5.1, this file's review of the proposal (I1 to I3, m1 to m10), register rows OB22, OB43, OB55, OB62,
OB64 to OB66, OB69 to OB71, OB79, OB80. The diff was read and judged before the record `kb-p6opaque.md`. No build
(none of the fixed code exists as a prefix). One probe was written and run on `kb4-c4` (the code before the fix)
only, for seconds per case; on the fixed code it is **to run**.

Verdict: **accept.** Nothing Critical, nothing Important; eight Minor findings, none of which is a reason to hold
the commits. P9 is not in (the record says so; not under review).

### Findings (all Minor)

| # | Where | What | How I know | What I would do |
|---|---|---|---|---|
| m1 | `compose`, first pass (`P6opaque.c` 816-820 at `aa0787fd8`) | The name check refuses only a null or VMNull name object. A name that is a P6str box of a null string (its `get_str` returns NULL without a throw) or a type object of the MVMString REPR (not null, and no `get_str` is made for it) is stored; the type composes, and every lookup of an attribute of that class throws, also for the class's sound names. This is OB80's state, reached from `compose` and not only from a damaged file; for the type object `serialize_repr_data` throws too (MVMHash refuses the key). Hand-made protocol only | **run** on `kb4-c4`: `review-fix/rebless-replaced-body.nqp`, cases `null-name` and `type-object-name`: "composed", then "lookup of $!after: equal requires a concrete string, but got null" (resp. "but got a type object"), exit 0. **read**: the fix does not change this path (its first pass calls `get_str` only for a non-MVMString name, which returns NULL) | refuse in the first pass a name whose string is null or not concrete (the existing "missing attribute name" text fits); add "also from `nqp::composetype`" to OB80's reach. The owner's call whether in this task |
| m2 | `1f3ab385f`: message, and the comment at the head of `compose`'s first pass | "makes every call ... that the second pass makes, in the same order" and "The messages and their order are unchanged" are not literally true: per class the first pass reads entries 1 and 2 before 0 and makes calls the second does not (parent list, the delegate `exists_key`s). For a protocol with faults in two classes the first reported differs from the code before (P4 of the proposal says so itself). No effect on what is allocated | read | reword: "every call the second pass makes, and the checks; the first fault met may be another than before when a protocol has two" |
| m3 | `1f3ab385f`: message ("Not changed: a protocol that another thread changes between the passes is filled from what the second pass reads") | Understated: if the second pass sees more attributes than the first counted, it writes past `attribute_offsets`, `flattened_stables`, `auto_viv_values` and the slot lists (sized by `total_attrs`), and `st->size` escapes P7's limit. The exposure is the code's before the fix too (its first pass counted as well); it needs a second thread changing a compose protocol | read | say so in the message, or cap the second pass (an `MVM_oops` when `cur_slot` reaches `total_attrs`: the pass may not throw, but it may abort) |
| m4 | `compose` (first pass 870, second 1049) | An inlined type's alignment of 0 divides by zero in `align_to`; both readers refuse it now (the reader since before, `deserialize_stable_size` since `972308381`), `compose` does not. No REPR reports an inlined spec with alignment 0 (P6int's `mk_storage_spec` gives 1 to 8; P6num, P6str, P6bigint, NativeCall are static), so unreachable | read | the same refusal in `compose`'s first pass ("While composing %s: ..."), for the three places to agree; or leave it, noted |
| m5 | `deserialize_repr_data`, second pass (1341-1356) | The temporary roots cover the auto-vivification values. Any other reference of the row that is written inline is an object only the block holds as well: a class key that is an untracked `BOOTArray` (a hand-made `nqp::composetype` can use one; the writer writes it `REFVAR_VM_ARR_VAR`) would be freed by a full collection while a later read of the row blocks (m5 of the proposal's review). Contrived; the class key is useless for lookups anyway | read | root the class keys the same way, or say in the comment that only the values are rooted and why that suffices for files of nqp and Rakudo |
| m6 | `51a0e1e26`, `972308381`, `cb06d49bf` | Three changes ride in commits of another concern: `gc_free_repr_data` calling `free_repr_data` (in the reader's two-pass commit; the record's reason, "the reader's refusals after the second pass need the function", does not hold: `free_repr_data` was defined above and used by the reader before), `deserialize_stable_size`'s alignment-0 refusal (in the limits commit), `mi` stored as 0 or 1 (in the slot-number commit). Each is correct and each is said in its message | read | for upstream, the `gc_free_repr_data` cleanup as a commit of its own; the other two may stay |
| m7 | tests | Paths of the diff that no unit test and no row of `run.sh` executes: `change_type`'s `initialize` on a body that was already replaced, after a rebless that kept the size, and for a shared slot past what the object holds (`offset >= held_body_size`); `deserialize_stable_size`'s alignment-0 refusal; the rooting across a collection; the reader's `version < 24` branch (not new). The P5 unit test's fails-before evidence covers its first failing row only (the loop stops there); the other two rows' "before" is `run.sh`'s exit 139 | read; the record's section 8 says the same of the evidence | run the probe (below) for the first; the others are reading-only or unreachable |
| m8 | M4's text for a class's number of names (record Q1) | True for the case (the class's number of attributes is out of range), but the same words name the type's count, so a reader of the message cannot tell which; the owner's Q1 is open | read | the owner's answer to Q1; "of a class" if approved |

### Per point of the brief

1. **Texts: hold.** Every approved text is printed where 5.1 and section 4 say, word for word for every value an
   `int` holds: OB43 and OB66 (now `%PRId64` with `MVMint64` locals), M1 (as M3's form with "unbox", identical
   to M1), M2, M3 (seven kinds, two "is/is not a flattened attribute" forms with `%d` of an `MVMint16`, promoted),
   M4, M4b, M5, M6, M6b (the limits printed with `%d` of `int` macros: the same characters as the approved
   literals), M7, M8, M9 in both forms (`%u` of the `MVMuint32` `num_attrs`; `(int)attr_index` for `%d`; the
   C strings freed by `MVM_exception_throw_adhoc_free`), M11, M12, M13, the missing name's "get the offset of".
   Every `%PRId64`/`%PRIu64` has an `MVMint64`/`MVMuint64` argument; correct on 64-bit Linux. True for the case:
   `%PRId64` for the slot numbers (a damaged 65,537 prints as 65,537, which is the point of m3); M3's form for the
   unbox range (true, and M1 exactly); M2 for a negative REPR id ("holds no attribute of REPR id -1": true, no
   attribute has one; a pair with a negative id and a slot out of range gets M1 first, also true); M4 for a
   class's count: true, unspecific (m8).
2. **P4: holds.** Reader: the first pass makes every read and `get_storage_spec` the second makes, on the same
   bytes, from the same `cur_read_offset` variable (nested demands restore the reader's pointers and values,
   `serialization.c` 2204-2252, 2313-2376); `current_object` is NULL for an STable row, so inline values are
   not pushed to `owned_objects`; the reads run with `allocate_in_gen2` raised (the assert at 1917), so nothing
   moves; references found in the first pass are found in the second; inline values are built twice (garbage,
   as the message says). Every number the second pass narrows was range-checked as read. The second pass's own
   refusals come after the last read and the pop of the roots and free the block; a throw that should not happen
   in the second pass would leave the block (and its roots are dropped at the catch by
   `MVM_gc_root_temp_pop_all`). Nothing of P6opaque's can leak on a throw except the later classes' `names` and
   `slots` behind a NULL class key (OB79, as the record says). `compose`: the second pass makes no call that the
   first did not make on the same objects and has no throw left; with VMArray, MVMHash and string or P6str
   names nothing allocates, so the unrooted locals cannot go stale; the comment for struck row 9 states the real
   condition and names the locals (review m5 b). Not sound for a protocol whose REPR allocates or changes between
   the passes, which the comment and m3 say. No TOCTOU within one thread for nqp's and Rakudo's inputs.
3. **P3 and OB71: hold.** Every type `compose` makes passes the reader: box slots are flattened, delegates now
   are not (OB71's refusal in `compose`), unbox pairs are entered only for a flattened box target under its
   REPR's id, counts and sizes within P7's limits on both sides (32,768 attributes fit the `MVMuint16` count;
   65,535 classes fit the writer's `MVMuint16` loop exactly: it stops at the sentinel 65,535). Files written
   before: the census (2,851,813 rows: "other 0", "slot number outside 0", "held size not the computed size 0")
   shows none refused; a round-tripped file's leading (0,0) is skipped (unit test "read into what compose made"
   writes the read data back byte-identical). Every number is compared before it is narrowed (m3 of the proposal
   review: count, pairs, box and delegate slots, names' slots, classes, per-class counts; `mi` normalised).
   `unbox_slots` left NULL: its only readers are `get_boxed_ref` (678) and `MVM_p6opaque_get_bigint_offset`
   (2689), both NULL-safe; nothing in `src/spesh`, `src/jit`, `P6opaque.h` or the Zig REPRs reads it
   (`git grep unbox_slots`).
4. **P7: holds.** All three sizes are computed in `MVMuint64` from 16-bit `bits` (at most 8,192 bytes an
   attribute) and 16-bit `align`; the final alignment comes before the comparison in `compose`, the reader and
   `deserialize_stable_size`; no intermediate is narrower. 65,528 accepted and 65,536 refused (unit tests for
   `compose` and both reader functions), 32,768 accepted and 32,769 refused, 65,535 and 65,536 classes in
   `compose`; the reader's 65,535 is not tested accepted (a row that large), read only. An alignment that is not
   a power of two is handled by `align_to` (modulo); 0 is refused by both readers and not by `compose` (m4). The
   `MVMint16` counters `cur_initialize_slot` etc. of the reader cannot overflow: every REPR with `initialize`,
   `gc_mark` or `gc_cleanup` takes at least 8 bytes, so at most 8,187 of them fit. `deserialize_stable_size` agrees with
   `deserialize_repr_data` on the count and the size limit; they still differ on a flattened type that is not
   inlineable (row 11, P9, not in).
5. **P8, OB69, OB70: hold.** The comparison (count; per attribute slot, name, offset, flattened STable) refuses
   all six reproduced cases (unit test, `rebless` rows) and, for types composed from the same attribute objects
   by the same walk, can only refuse what the class-key walk already refused: slots and offsets of a shared
   class depend only on the shared classes before it, which the walk pairs. I went through the roast-only
   shapes: mixins into boxed types (`42 but R`: Int's `$!value` is the same P6bigint STable), `but` with a value
   and enums (an added class), punned and parametric roles (attribute objects instantiated once, at the class's
   compose), `does` on a type object (no rebless), `Metamodel::Primitives.rebless` (roast's `S12-meta/primitives.t`
   reblesses between two empty protocols: no class to compare), grammar braids (`Grammar.nqp` 1467, 1508: a
   mismatch there is refused by the key walk already), subclassing a mixin type and mixing twice (prefix
   classes, same attributes): none would be refused by P8 that is not refused today. Not shown against roast
   by run (the census has no spectest stage). Box, delegate slots and auto-viv values are not compared and need
   not be: a delegate is a reference slot in both types, a box slot a flattened one whose STable is compared.
   Every throw of `change_type` comes before `allocate_replaced_body`; after it nothing throws (P6bigint's
   `initialize` sets a flag), so a refusal leaves the object as it was. OB69: the slots initialized are the new
   type's `initialize_slots` that are added (slot at or past the old count: the shared slots are equal by P8)
   or lie past what the object holds, and within the new body; copied slots are not initialized again; the
   offsets are in body coordinates on the right block (`MVM_p6opaque_real_data` after the replace) also when the
   body was replaced before; rounding padding is covered by the slot test, not the offset. The function is the
   flattened STable's REPR's `initialize`, which `initialize_slots` lists only where it is non-NULL (none of the
   Zig REPRs has one). Nothing allocates while the object has its new body and its old STable (the same contract
   as `initialize` at creation); `initialize` stores no pointer, so no barrier. OB70: refused before anything
   is touched (unit test, `mixin: not-composed`).
6. **P5, P6, P2 and callers: hold.** `MVM_p6opaque_attr_offset`'s callers are `containers.c` 202-205 only (at
   `setcontspec` and `post_deserialize`), no spesh or JIT caller; `_and_arg_type`'s one caller
   (`disp/program.c` 1068) already refuses a non-P6opaque or non-concrete object, so its new checks change
   nothing there. `attrinited`: interp and the JIT both call the REPR function (`MVM_repr_attribute_inited`),
   spesh does not lower it; the census saw no call on a flattened attribute. `slice`: the interpreter and the
   JIT's `MVM_repr_pos_slice` call `oslice`; nqp and Rakudo do not slice a delegating object.
7. **Unit tests: sound, with gaps (m7).** The whole-file run against `777ad9baa`'s C (`unit-before/`) fails
   each of the sixteen tests of a fix for its own reason: OB43 "-1 and 1"; OB66 "1 and 1"; OB71 composed with
   a NativeCall delegate; P2 the delegate's slice run on the P6opaque ("Unhandled slot type"); P5 "offset 0"
   for a missing name; P6 "$!int, fresh: expected 1, found 0"; P4 288 KiB and 192 KiB left; P7 "8188
   attributes, size 65536" and the count -1 misread; P3 "0=0 8=1 13=2" and no refusal; P8 "type changed";
   OB70 and OB69 SEGV. The two that pass before are the control and the read-bound test, as said. The tests
   use their own flattened types and REPR ids by constant, so the three selections run the same assertions
   with C or Zig P6int/P6num/P6str flattened (the record: 154 pass in each; not run by me).
8. **Upstream quality: holds, with m2, m3, m6.** Read for use before definition across commits: `free_repr_data`
   is above `gc_free_repr_data` from `51a0e1e26` on; `read_slot_number` comes with its first use in
   `cb06d49bf`; the limits' macros with `972308381`; nothing is used before the commit that defines it. Not
   built per commit. Every hash in the fourteen messages exists: the only one is `3bd9ddd23` (`git cat-file -t`:
   commit, an ancestor of `777ad9baa`, "P6opaque: a replaced body copies what the old body holds");
   `2251765453946888` in `cb918374b` is a byte count. `aa0787fd8` changes only comments in C (checked line by
   line) plus its test. Names explicit; no file outside the three. The deviations: `mi` as 0 or 1 (right;
   harmless for every file), `deserialize_stable_size`'s alignment-0 refusal (right: it divided by it), and
   `gc_free_repr_data` through `free_repr_data` (right: same body); placement per m6.
9. **OB79 and OB80: both hold** (read). OB79: `MVM_serialization_read_ref` answers NULL for `REFVAR_NULL`; the
   writer writes one only for a NULL class key, which `compose` never stores (VMArray's `at_pos` gives VMNull),
   so a damaged or crafted file; the five walkers stop at the first NULL, and the reader's own refusals free
   through the same walk. OB80: confirmed, and reachable from `compose` (m1). Nothing else in `P6opaque.c` at
   `aa0787fd8` that I would add as a defect beyond m1 (fold into OB80 or a row of its own) and m4 (unreachable).

### Probe, to run

`traces/llm/bench/ob-repro/KB3-p6opaque/review-fix/rebless-replaced-body.nqp`, five cases by `KB3R`; how to run
is in its head (`KB3R=<case> LD_LIBRARY_PATH=<prefix>/lib /tmp/claude-1000/tune-zig-prefix/bin/nqp-m <file>`).
On `kb4-c4` (run): `twice-bigint`, `bigint-twice`, `same-size-bigint` exit 139 (OB69 before its fix);
`null-name`, `type-object-name` as in m1. Expected on a prefix of `aa0787fd8`: `twice-bigint` "a=value of a |
$!big: 0 | $!big after a bind of 2**40+1: 1099511627777"; `bigint-twice` "$!big1 after the first rebless: 0",
"$!big1 after the second rebless: 1099511627776", "$!big: 0", the bound value; `same-size-bigint` "b=7 c=9 |
$!big: 0"; the two name cases as on `kb4-c4`. Any other output is a finding against OB69's fix.

### Not checked by the reviewer

Any build of the fixed code, per commit or at the tip; the unit tests and `run.sh` on it (the record's outputs
were read, not reproduced); the probe on the fixed code; the suites, the spectest (P8 against roast is reasoned,
not run), valgrind, the cost of the two passes and of P8; a second thread in any window (m3, m5); Raku programs;
the Zig sources beyond a search for comments that mirror the changed behaviour (none found); P9's patch;
`debugserver.c`'s and PEA's readers of the REPR data beyond seeing that they read no field whose meaning changed;
stale objects (an object smaller or larger than its type) in `change_type` beyond what the code before already
did.

## Task 4, the proposal before the owner's rulings, reviewed 2026-12-09

Reviewer: Opus. Reviewed: `kb-nativecall-proposal.md` (traces `2bb6db7`, unchanged at `0686263`), against
`src/6model/reprs/{CStruct,CPPStruct,CUnion,CArray,CPointer,CStr,MultiDimArray,NativeRef,NativeCall,P6int,P6num}.c`,
`src/core/nativecall{,_dyncall,_libffi}.c`, `serialization.c` and `src/jit/graph.c` at MoarVM `240095695` (read with
`git show`), nqp `0a9a097f8`, Rakudo `96e42c25eb` (`lib/NativeCall*.rakumod`, `src/Raku/Metamodel/`). A reading
review: no build, no edit under `src/`. The kb5 prefixes are libmoar `dyncall` builds (`dcNewCallVM` exported), so
the runs say nothing about the libffi file. Probes are kept in `ob-repro/KB4-nativecall/review/` with `probe.sh`
(each file says how to run it); every one is plain Raku with no `nqp::` op, run for seconds on `kb5-zz` and
`kb5-c4` and, where named, on `kb5-az` with `kba-zz`'s `rakudo-m`. `run.sh` with `KB4_ONLY=subbyte` was rerun on
`kb5-c4` (the guard of 2.5 reproduces). The census instrumentation was applied to copies of the two files: it
applies cleanly (its asserts hold); it was not compiled. The code was read before the proposal's argument for
each point.

Verdict: two Critical, six Important, eight Minor. The strike of OB41's member half holds only in the words "a
member of 1, 2 or 4 bits": a member can still get no room, or less than none, through an inlined array's width
(I3). P1 holds with conditions, but its "Raku reach: none" does not hold (I1), so it adds a refusal real code can
meet. P2 holds with a condition, P3 and P5 hold with conditions, P4 does not hold as written (I6), P6 holds for
MultiDimArray and not for the rebuilt native-call body (I4), P7 does not hold (C2). Both Critical findings are in
CStruct's `bind_attribute`, the function P7 touches: its inlined arms other than the CStruct one write a pointer
into the member's room (C1, on every construction of a struct with a small `HAS` array), and its CStruct arm,
fixed as P7 proposes, still leaves the bound value reading and writing over the member's room at its own layout
(C2).

### Findings

| # | Finding | Evidence | What I would do |
|---|---|---|---|
| C1 (Critical) | CStruct's `bind_attribute` has an inlined arm for a CStruct member only (640-645). An inlined CArray member (627-632) re-points the bound array object's storage at the member's room, leaves the object "managed" with its own counts, and then the general store at 672 writes the room's own address, 8 bytes, into the room; an inlined CUnion or CPPStruct member (653, 659) gets the value's C pointer, 8 bytes, written into its room and the value's bytes are not copied; a type object takes 676 and writes 8 bytes of NULL. A room narrower than a pointer is overflowed. Rakudo's construction of a struct binds its `HAS` array members through this arm, so `class Small is repr('CStruct') { HAS int8 @.a[4] is CArray }; Small.new` writes past the struct every time. CPPStruct's and CUnion's own `bind_attribute` (641/645, 579/583) have no inlined arm at all. Neither OB84 nor P7 names any of this (P7: "the matching CPPStruct/CUnion arms if present") | run: `inline-small-array-new.raku` on `kb5-az`: heap-buffer-overflow, WRITE of size 8 in `set_ptr_at_offset` from `bind_attribute` CStruct.c:672, "0 bytes after 4-byte region" (the struct, `calloc`'d), at `Small.new`. `inline-union-bind.raku` on `kb5-az`: the same WRITE of size 8 at 672, "0 bytes after 1-byte region", binding a one-byte CUnion to `HAS OneByte $.u`. `has-array-construct.raku` on `kb5-zz` and `kb5-c4`: after `W.new` the first 8 bytes of a 16-byte `HAS int8 @.a[16]` hold the struct's own address (C reads that as a[0..7]) while Raku reads 0,0,0,0, and a byte written through another view of the struct reads back 0 through `$w.a`. `inline-carray-bind.raku` on `kb5-zz`: an array of 10,20,30,40 bound to `HAS int32 @.arr[4]` then reads the room's address and 0,0,0 (its elements are not copied). Read, not run: the re-pointed array is still managed, so its `gc_free` `free()`s an interior pointer and its `expand` `realloc()`s one (CArray.c 159, 228) | a new register entry (or OB84 widened to "every inlined arm of the three structs' `bind_attribute`"); P7 to cover every inlined kind in all three REPRs, by one rule (C2); a test that constructs a struct with `HAS int8 @.a[4]` under AddressSanitizer and one that reads back through `$s.a` what C wrote |
| C2 (Critical) | P7 (and Q5's recommendation "copy the member's size — it is memory-safe") does not close OB84. After the `memcpy` the arm sets `((MVMCStruct *)value)->body.cstruct` to the member's room (643): the bound value object then reads and writes over the room at the value's own type's layout, so a wider value writes past the member whatever size the copy took; and an object bound into a second struct is re-pointed there while the first struct's `child_objs` still returns it, so the first struct's member aliases the second's. Copying `min(value size, member size)` changes neither; a narrower or unrelated CStruct type is accepted too (the check is the REPR id), and `get_attribute` then answers an object of that type for the member | run: `inline-bind-alias.raku` on `kb5-zz`: (1) an `Inner` bound into `$first` then into `$second`; `$first.inner.a = 42` gives `$second.inner.a` 42 as well; (2) a `Bigger is Inner` of 24 bytes bound to the 8-byte `HAS Inner $.inner` of a 24-byte struct: the bind's copy is in bounds and clobbers t1, t2 (7, 8 become 2, 3); after restoring them, `$wide.b = 1234; $wide.c = 5678` sets t1 = 1234, t2 = 5678, i.e. the writes through the value land in the next members; with a struct only 8 bytes long the same writes leave the block | put Q5 again (see below): copy semantics (copy the member's bytes from a value of the member's exact type, never re-point the value; the member's wrapper is made from the room as `get_attribute` makes it) against today's aliasing; refuse a value that is not of the member's type. The same rule for the CArray, CPPStruct and CUnion arms (C1) |
| I1 (Important) | OB39 is reachable from plain Raku, against 2.1's "Raku reach: none" and P1's "No nqp or Rakudo path composes a member/element type after the enclosing type". A native type stubbed with `{...}` exists with P6int's default 64-bit spec until its full declaration composes it (`NativeHOW.compose`, `src/Raku/Metamodel/NativeHOW.nqp` 34-54, composes only then); a struct declared in between lays its member out at 64 bits. With P1 the full declaration is then refused at compile time ("MVMP6int: Type byte8 is already in use ..."): a new refusal real code can meet (rare), which the census cannot see (I5) | run: `stub-native-member.raku` on `kb5-zz` and `kb5-c4`: `my native byte8 is repr('P6int') is Int {...}`, a CStruct `{ has byte8 $.m; has int8 $.after }`, then `my native byte8 is nativesize(8) { }`: `nativesizeof` 16 (C gives 2), 300 stored reads back 44 | correct 2.1, P1's Callers and section 6 (OB39 reach: Raku, by a stubbed native type); tell the owner the refusal P1 brings (question below); a test of the stub order with P1's text |
| I2 (Important) | `MVM_nativecall_sizeof` (867-868, and the CPPStruct and CUnion lines) and `MVM_nativecall_make_cstruct` (285-291, and `make_cunion`, `make_cppstruct`) read a struct type's REPR data without testing it: a struct type that is not composed is a NULL dereference. A stubbed CStruct and a BEGIN block reach it from Raku. CStruct's compose reads an inlined `CArray[Elem]`'s element struct's REPR data unchecked too (243-244; read) | run: `stub-struct-sizeof.raku` on `kb5-zz`, `kb5-c4`: exit 139 for `nativesizeof(S)` and for `nativecast(S, ...)` at BEGIN between `class S is repr('CStruct') is Any {...}` and its definition; on `kb5-az`: "SEGV on unknown address 0x000000000000 ... in MVM_nativecall_sizeof" and "SEGV ... 0x00000000000c ... in MVM_nativecall_make_cstruct ... nativecall_cast" | a register entry; refuse with the existing "must compose ... before" kind of text (CStruct's "CStruct: must compose before using get_attribute"); in P3's file, so in Task 4 |
| I3 (Important) | An inlined array member's width is computed in an `MVMint32` (`bits`, CStruct.c 170) as `elem_size * 8 * dim_one` or `struct_size * 8 * dim_one` (244-253; CPPStruct.c 233-244 alike) from a dimension taken unchecked: a negative dimension gives the member negative room and lays the members after it before it; 2**29 one-byte elements wrap to 0 bits. Both pass the "multiple of 8 bits" guard, so "no member reaches `bits / 8 == 0` room" (2.5) is not true of members in general | run: `inline-array-negative.raku` (`HAS int64 @.a[-4]` between two `int64`): `nativesizeof` 0, and on `kb5-az` a heap-buffer-overflow WRITE of size 8 at CStruct.c:672 at `.new`, "7 bytes after 1-byte region"; with `@.a[-1]` on `kb5-zz` the two members share their bytes (1, 2 stored read 2, 2). `inline-array-overflow.raku` (`HAS int8 @.a[536870912]`): `nativesizeof` 8 (C: 536870920), and the member after it reads garbage after writes to the array | strike OB41's member half in the words "a member of 1, 2 or 4 bits gets no room" only; register the inlined-array width as its own entry; fix: refuse a dimension below 0 (or 0, the owner's call) and compute the width in 64 bits with a limit (the struct's size is an `MVMint32`), with a text in the file's style |
| I4 (Important) | Q4's recommendation (free and rebuild a built native-call body, "changes no behaviour and is the safe default") is neither. (a) `MVM_nativecall_dispatch` copies `body->arg_types` and `arg_info` into locals and uses them through the whole call, including while the thread is blocked in the C function (dyncall 902-931, then 938-1330); no lock is taken on the body; a rebuild that frees them while another thread calls is a use-after-free that today's leak hides. (b) The JIT bakes `body->entry_point`, `ret_type` and the argument kinds into the code of a specialised `sp_runnativecall_*` (graph.c 3915-3980), so after a rebuild specialised code keeps the old function and marshalling. (c) Today a rebuild keeps the old `entry_point` (`if (!body->entry_point)`, nativecall.c 605); P6's "reset entry_point" makes the interpreter call the new symbol: a behaviour change. Also not in P6's list: `ffi_arg_types` (libffi builds), and the library handle `MVM_nativecall_setup` opens again | read; Rakudo builds a body once (`!setup` under `$setup-lock`, returns if `$!call` is set, `lib/NativeCall.rakumod` 337-341); the only rebuild known is nqp's `t/nativecall/01-basic.t` 86-89, which rebuilds `$printf` with another argument type (utf8str to cpointer) and relies on the new types | recommend a refusal of a second build of a body that was built (entry point and library handle set; a first build that threw stays retryable), with the nqp test corrected first to build `$ptrprint`; or match-or-refuse (a rebuild with the same inputs is a no-op that frees what it made), which still needs the test fixed |
| I5 (Important) | The census does not count what section 7 says it answers. It has four events: `SIZEOF` of P6int/P6num, `BUILD` first/rebuild, CStruct `COMPOSE` first/recompose and CStruct `READ`. Nothing counts OB39 (no event at any layout-taking site, none in P6int/P6num compose, so "how many first composes a mark would then refuse" cannot be answered: P1's one claim that needs a count), no recompose of CArray, MultiDimArray, NativeRef, CPPStruct or CUnion (CArray is the Raku-reachable one), no `nativecast`, no variadic unsigned argument (OB34), no `set_dimensions` CAS failure or MultiDimArray `copy_to` (OB57), no `dimensions` object (row 8), no reader but CStruct's. Its own header says the other REPRs and OB34 "are left to reading" | read (`kb-nativecall-raw/census-instrumentation.py`); applied to copies of the files at `240095695`: both asserts hold; not compiled | before the census is run: an event at each P1 site (member type, its `composed` flag) and in P6int/P6num `compose` when a type so laid out is composed to another width (the would-be refusal); recompose events in the five other composes; events for `nativecall_cast` of a sub-byte type, the unsigned unmarshal of a narrow unsigned box, `set_dimensions`'s CAS failure and `copy_to`; or narrow section 7 to what is counted |
| I6 (Important) | P4 as written does not make the readers sound. (a) "Compare every count" leaves the indices and offsets the row also holds: `struct_offsets[i]` against `struct_size`, the child-object slot in `attribute_locations` against `num_child_objs`, `initialize_slots[i]` against `num_attributes` (`initialize` indexes `flattened_stables` with it), the kind bits, a NULL flattened STable for an in-struct member; CArray's `elem_size`/`elem_kind` are named but not what they are checked against. (b) The counts are stored into `MVMint32` fields straight from the 64-bit read (CStruct.h 46-54; CArray.h 41, 48): they must be compared as read, before the store (the P6opaque reader's rule, P6opaque.c 1283-1287). (c) "Allocate and fill so that a throw frees what was allocated" cannot be done in C around a nested read that throws; the P6opaque model is two passes (the first allocates nothing and makes every read that can throw, the second fills) and P4 should say that. (d) The NativeCall REPR's `deserialize` (NativeCall.c 110-129: `num_args` into `MVMint16`, unchecked, sizes two arrays; `arg_info` stored without a barrier) is the same defect and is in neither P4 nor the register. (e) 2.9's MultiDimArray is not as described: its reader reads no slot type (it recomputes it from the element type's spec, 457-459, which can throw after the `MVM_malloc`) and already stores `elem_type` with `MVM_ASSIGN_REF` (455); P4(c) should not list it | read | rewrite P4 on the P6opaque model: two passes; every number compared as the 64-bit value read; bounds for offsets (offset plus the member's width within `struct_size`), slots and indices; the NativeCall reader added. Sound files that must stay readable: `num_attributes` 0 with `num_classes` 0 (a compose with an empty MRO, CStruct.c 126-128), an offset equal to `struct_size` (an inlined array of dimension 0 last), `initialize_slots` count 0. Reuse P6opaque's texts with the REPR's name ("Serialization error: CStruct's number of attributes out of range (%"PRId64").", "... slot out of range ..."), not the new "%s REPR data of type %s has an out-of-range count" |
| m1 | P5 changes two things P5 says it does not. `MVM_repr_get_uint` of a *signed* P6int box zero-extends (P6int.c 77-85 ignores `is_unsigned`), so an `int8` box of -1 passed to an `unsigned long` parameter goes from 2**64-1 (C's conversion) to 255; and P6bigint's `get_uint` throws for a negative big integer (P6bigint.c 140-147) where `get_int` wrapped. Both need an object argument at a declared unsigned parameter, which Rakudo does not pass (its dispatcher deconts `Int`-typed arguments to native registers, NativeCall.rakumod 411-418); nqp's `nativecall` op and the variadic path do. The variadic path is the one where the defect shows (`determine_type_from_arg` picks ULONG only for an unsigned box); the fixed-arity paths share the functions; the JIT bails on object integer arguments (graph.c 3937-3960), so it does not share it. Only `ulong`/`ulonglong` are wrong today (the narrow three truncate the same bits) | read | change `MVM_nativecall_unmarshal_ulong` and `_ulonglong` only, reading with `get_uint` when the value's storage spec is unsigned and `get_int` otherwise |
| m2 | P1's marks on an inlined struct member's type (CStruct.c 258-311) change nothing: the struct REPRs' `compose` never reads `type_has_been_used`; P2's guard is what fixes such a type. And a struct compose that throws after marking leaves its member types marked, so a later compose of those types to another width is refused though nothing laid out survives | read | drop the struct-member marks or say they are for the record only; mark after the last check of `compute_allocation_strategy`, or accept the over-refusal in words |
| m3 | P6's alternative for `set_dimensions` ("or test `slots.any` before allocating") still leaks in the race the CAS is there for; only the free on a failed CAS closes it. That free is safe: the block was never published. `copy_to`'s free is safe too (the clone is not yet visible to another thread) | read (MultiDimArray.c 691-707, 244-256) | keep the free on CAS failure; the early test only as an addition |
| m4 | P2's "identical" is not defined. `serialization.c`'s `repossessed_layout_differs` already defines a layout for each of these REPRs (CArray: kind, size, element type by identity; MultiDimArray: dimensions, slot type, element size; NativeRef: primitive type, kind, signedness; 2662-2683) | read | define P2's "the same layout" as that function's comparison, and call it |
| m5 | Sub-byte types elsewhere, for point 4: CArray refuses them at compose; MultiDimArray composes them with `elem_size` 0 and every access throws in the `default` arms (MultiDimArray.c 93-103, 366, 425, 574, 667); the struct REPRs refuse them; the JIT, callbacks and `MVM_nativecall_refresh` do not switch on a P6int width; `nativecall_cast` has the 8-byte default in both the P6opaque arm (680-699) and the P6int arm (724-757), and `MVM_nativecall_global` (cglobal) and `Pointer.deref` go through it. So P3 covers OB83 if both arms change. But "one byte" for `nativesizeof` makes the one native-call operation that gives a sub-byte type a size while every storage REPR of the layer refuses or cannot use it | read | put the `nativesizeof` answer into Q3 with the cast (see below) |
| m6 | `MVM_nativecall_dispatch` makes a `dcNewCallVM(8192)` (dyncall 912) and, for a variadic call, an `arg_types` block (925), and frees them only on the normal return (1330-1342): any throw after them (an argument of the wrong REPR, "Incompatible high level Raku object", a rw mismatch) leaks both; `MVM_nativecall_invoke` (489) the same for its call VM | read; not run | a register entry (OB57's kind); not Task 4's unless the owner says so |
| m7 | CArray's `at_pos` and `bind_pos` test a managed array's index only from above (CArray.c 265-290, 367-376): a negative index reads and writes before the block | run: `carray-negative-index.raku` on `kb5-zz`: `CArray[int64].new(1,2,3)[-2]` gives 32368 (no element); `kb5-az` reported nothing in the one run, so memory unsafety is by reading | a register entry |
| m8 | The OB84 reproduction is not kept: no program with `Bigger` is under `ob-repro/KB4-nativecall/` and the ASan output 2.10 quotes is not in `kb-nativecall-raw/repro-raku-asan/` (four programs, none of them the bind) | read | keep the program and its output with the others (`inline-bind-alias.raku` here can stand in for the alias half) |

### Per point of the brief

1. **OB41's member half: holds with a condition (I3).** For a member of 1, 2 or 4 bits the refusal is on every
   compose path: a flattened int/uint/num member's `bits` comes from its type's spec and meets the guard in all
   three (CStruct.c 334, CPPStruct.c 325, CUnion.c 256), `bool` and unsigned types included (BP_UINT64 takes the
   same arm); P6int composes only 1, 2, 4, 8, 16, 32, 64 and P6num 32, 64, so 12 or 24 cannot occur; an inlined
   CArray's `elem_size` is whole bytes because CArray refuses other widths (CArray.c 33-41, 44-52), an inlined
   struct's `struct_size` is whole bytes. A member type composed after the struct (OB39, or I1's stub) can only
   narrow, so the member has more room than it reads, never less. A repossession cannot change a P6int's width
   (`repossessed_layout_differs`, P6int row). The readers recompute nothing: offsets and the size come from the
   row, so a crafted file can carry any room, and that is P4's to bound (I6). MultiDimArray composes a sub-byte
   element type with `elem_size` 0 and refuses every access; CArray refuses it. But a member can still get no
   room, or negative room, through an inlined array's width (I3), so strike only the sub-byte wording.
2. **P1: holds with conditions (I1, I5, m2).** The sites in 2.1 are complete for the five REPRs and NativeRef,
   with MultiDimArray's reader (which recomputes its slot kind from the element spec) among the readers.
   `nativecall.c` takes no width from a storage spec when it records a native sub: `MVM_nativecall_build` and the
   callback tables take type *names* (`MVM_nativecall_get_arg_type`), which Rakudo's `type_code_for` chooses by
   type name (`$type_map`); `get_refresh_flag` reads a CArray's `elem_kind`, which P2 protects;
   `nativecall_cast`, `MVM_nativecall_sizeof` and `determine_type_from_arg` read the spec at each call and store
   nothing. What the refusal stops that works today: the stub-then-define order (I1); nothing else found. In
   Rakudo `NativeHOW` composes once and only in the type's declaration (`is_composed` guard), `CArray[T]` is a
   mixin composed once per element type with `T` already composed (`Types.rakumod` 409-422), shaped native
   arrays' MultiDimArray types are made and composed once per key (`Rakudo/Internals.rakumod` 518-526), and a
   precompiled type is read, not composed (its P6int marks itself in its own reader). Not checked: the ecosystem.
3. **P2: holds with a condition (m4).** `st->REPR_data` is non-NULL exactly when a compose succeeded or a reader
   or a repossession installed it, for all six: CStruct, CPPStruct and CUnion store it after
   `compute_allocation_strategy`, whose every throw frees its own block first; NativeRef and MultiDimArray store
   it last (a MultiDimArray whose `spec_to_repr_data` throws leaks its block, Minor, not listed); CArray's failed
   *first* compose leaves NULL (OB85 is only the second). No nqp or Rakudo path composes twice: Rakudo's
   `REPRComposeProtocol` (`$!composed_repr`), `NativeHOW` (`is_composed`), `NativeRefHOW` (`$!repr_composed`);
   `augment` recomposes the HOW, not the REPR; a mixin is a new type (and the struct REPRs have no
   `change_type`, so a mixin into a struct object fails before any compose); a precompiled type keeps its HOW's
   flag. Only `Metamodel::Primitives.compose_type` and `nqp::composetype` reach a second compose. Not checked:
   the ecosystem.
4. **P3: holds with conditions (m5).** The `/ 8` and 8-byte defaults that matter are the two arms of
   `nativecall_cast` and `MVM_nativecall_sizeof`; nothing else in the listed files switches on a P6int width with
   an 8-byte default where a sub-byte type can arrive (m5). The JIT's native call passes native registers whole
   and bails on object arguments. "One byte" is right for the cast's read and for Pointer arithmetic over it;
   whether `nativesizeof` should answer at all is the owner's (Q3).
5. **P4: does not hold as written (I6).** Sound files: CStruct's writer always writes `num_attributes` entries,
   `num_classes` entries and `num_slots` entries ending at -1, so count checks refuse none if 0 is allowed;
   offset bounds must allow an offset equal to `struct_size`. Narrowing: all three struct counts and CArray's two
   fields are narrowed before any comparison could be made; NativeCall's `num_args` too. On a throw nothing is
   installed on the STable (every reader stores `st->REPR_data` last; a repossessed STable is read aside and
   keeps its own); what leaks is the reader's malloc'd blocks, and, from a nested read, objects already stored in
   them (gen2, garbage). Barriers: the STable is the right owner (`gc_mark_repr_data` is reached through it);
   deserialization allocates in the second generation, so OB59's case needs an object from elsewhere, as the
   proposal says. The text: reuse P6opaque's (I6).
6. **P5: holds with a condition (m1).** P6int, P6bigint, P6opaque (by its unbox slots) and CPointer implement
   `get_uint`; a REPR without one throws through the default. In Rakudo only the variadic path brings a narrow
   unsigned box as an object; `t/04-nativecall/02-simple-args.t` passes positive values to `uint8`/`uint16`/
   `uint32` as native registers, which P5 does not touch.
7. **P6: holds for `set_dimensions` and `copy_to` (m3), does not hold for the rebuild (I4). P7: does not hold
   (C1, C2).** Copying the member's size is right for the memory the copy writes and wrong for everything the
   re-pointed value does afterwards; for a narrower value (a superclass instance) the copy leaves the member's
   tail stale and the member answers an object of the narrower type. C would copy the value's bytes into the
   member and keep the value a separate object; that is what the alias breaks.
8. **The five questions: see below.** Missing: the inlined-member semantics (C1, C2), the stub refusal (I1), the
   inlined-array width (I3), the uncomposed-struct crash (I2).
9. **Anything else:** C1, I2, I3, m6, m7 above; in passing, CPPStruct.c 230 sets `MVM_CSTRUCT_ATTR_INLINED`
   where its neighbours use `MVM_CPPSTRUCT_ATTR_INLINED` (the same value, 8; harmless). The census: I5.

### The questions for the owner, in the light of this

- **Q1 (OB41).** Strike only "a member of 1, 2 or 4 bits gets no room": the guard forecloses it on every compose
  path. Register the inlined array's width (negative or wrapping dimension, I3) as its own entry, with the
  question: refuse a negative dimension, and a zero one too?
- **Q2 (second compose).** As proposed, with "the same layout" defined by `repossessed_layout_differs` (m4); and
  say that the change is observable only through `Metamodel::Primitives.compose_type` and `nqp::composetype`.
- **Q3 (sub-byte).** One question for `nativesizeof` and `nativecast` together: answer one byte and read one byte
  (Pointer arithmetic works; the layer then sizes a type that every storage REPR of it refuses), or refuse both
  (the struct REPRs' and CArray's existing stance; `Pointer[nibble]` stops working rather than being wrong).
- **Q4 (rebuilt body).** Put with I4's facts: free-and-rebuild is a use-after-free under a concurrent call and
  leaves specialised code on the old function; recommend refusing a second build of a built body (or
  match-or-refuse), with nqp's `01-basic.t` corrected first. Not "no behaviour change".
- **Q5 (inlined bind).** Replace by: should binding a value to an inlined member copy its bytes into the member
  (C semantics; the value is not re-pointed; a value not of the member's type refused), for all four inlined
  kinds in all three REPRs, given that today's alias is what makes OB84 and C1 memory-unsafe? Copy-the-member's-
  size is not memory-safe (C2).
- **New: P1's refusal from Raku.** A native type stubbed with `{...}`, used in a struct or CArray, then defined,
  will be refused at compile time with P6int's "already in use" text. Accept (a refusal instead of a silently
  wrong layout), or refuse earlier, at the struct's compose, for a member type that is not composed?
- **New: the uncomposed struct (I2).** Refuse `nativesizeof`/`nativecast` of a struct type that is not composed,
  in Task 4?

### Not checked by the reviewer

The libffi file by run (the prefixes are dyncall builds); `MVM_nativecall_refresh` and callbacks beyond the width
question; the census by compile or run; any suite or roast run; the ecosystem's use of `compose_type` and of
stub-then-define native types; a second thread in any window (I4 is by reading); the OB48 counts of
`num_classes`/`num_slots` by run; OB59 by run; the Zig sources (the native-call REPRs are shared C); how Rakudo's
construction picks the array object it binds to an `HAS` array member (C1 shows what the VM then does with it,
not where Rakudo makes it); the free of the interior pointer of C1 by run.

## Task 4, the revised proposal, re-reviewed 2026-12-09

Reviewer: Opus. Reviewed: `kb-nativecall-proposal.md` as revised (traces `4ebdb49`, unchanged at `c18b024`),
against MoarVM `240095695` (read with `git show`: CStruct, CPPStruct, CUnion, CArray, NativeCall, P6opaque,
VMArray, `nativecall.c`, `nativecall_dyncall.c`, `serialization.c`, `jit/graph.c`, `jit/x64/emit.dasc`), nqp
`t/nativecall/01-basic.t`, Rakudo `96e42c25eb` (`lib/NativeCall.rakumod`, `lib/NativeCall/Types.rakumod`,
`src/Raku/ast/simple-declaration.rakumod`, `src/Raku/Metamodel/{BUILDPLAN,REPRComposeProtocol}.nqp`,
`src/core.c/Mu.rakumod`; this checkout has only the RakuAST front end), the register rows named in the brief,
and the census of `c18b024` (`kb-nativecall-raw/census/summary.txt`). No build, no edit under `src/`. The code
was read and today's behaviour run before the proposal's argument for each point. New probes are in
`ob-repro/KB4-nativecall/review/`, all named `rr-*.raku`, plain Raku, each saying how it is run (`probe.sh`);
they ran for seconds on `kb5-zz`, `kb5-c4`, and where named on `kb5-a4` or `kb5-az` with `kba-zz`'s `rakudo-m`
(`ASAN_OPTIONS=detect_leaks=0`). One ran on the census build `kbt-census` (`rr-census-bind-type.raku`, with
its own log). Rakudo's `06-struct.t`, `12-sizeof.t`, `13-union.t`, `23-incomplete-types.t`, `25-embedded.t` and
`28-inline-array-shape.t` were run on `kb5-zz` from a copy in `/tmp` (the C libraries compiled there): all
pass today; `25-embedded.t`'s C function prints "Have 2a67fdb0", a pointer, as the proposal says.

Verdict: one Critical, four Important, eight Minor. Every finding of the first review is taken, none only
mentioned; two of them (I5, I6) are taken for what they named but leave a gap of the same kind elsewhere
(I4, I3 below). P7, the centre, is right in its rule for the bytes and needs no change to Rakudo; it does not
yet hold for the lifetime of what lives behind a view (C1: the refresh after every native call drops the only
owner of memory a struct points at, today, from plain Raku, and P7 rule 5 and OB101 call that harmless), for
inlined arrays of pointers (I2), or for indexes past the member (I1). Not ready for the owner until P7 takes
C1 and puts I1 and I2 as choices; the other points are ready with the changes below.

### Findings

| # | Finding | Evidence | What I would do |
|---|---|---|---|
| C1 (Critical) | OB101 is a use-after-free, not "a cost, not a fault", and P7 rule 5 ("`MVM_nativecall_refresh` may drop a cached view after a call, and the next get makes another") rests on it. `MVM_nativecall_refresh` (nativecall.c 950-1001, CPPStruct 1002-1053) takes `cptr` as the *address of the member's slot* (965, 1017) and compares it with the pointer the child holds, so for a pointer member it never dereferences the slot and drops every cached child; for an inlined struct-kind member it compares with `OBJECT_BODY(child)` (975-981, 1027-1033), never equal, and drops the view. The cached child is the only owner of what was bound: a managed CArray bound to an ordinary pointer member (the shape of `06-struct.t`'s `MyStruct`, an array bound in `TWEAK`, the struct then passed to C) is collected after the call and frees the storage the struct still points at; the next `$s.arr` wraps freed memory. The same through a view: an array bound to a pointer member of a view of an inlined struct is owned by the view alone, which the refresh drops. Today this is every pointer member and the CStruct-in-CStruct view; under P7 every inlined struct-kind member is a view, so P7 widens it. Refresh runs after every native call on every argument (nativecall_dyncall.c 800, 875; libffi 786, 858) | run: `rr-refresh-pointer-member.raku` (20,000 `WithArray.new`, each with `has CArray[int32] $.arr` bound in `TWEAK`, then NativeCall's `refresh`, then other arrays made): on `kb5-zz` and `kb5-c4` 20000 of 20000 read garbage or the later arrays' 99,98,97,96; with `RR_CASE=norefresh` 0 of 20000; on `kb5-a4` READ of size 4 in `at_pos` CArray.c:276 into a region that is not the array's. `rr-view-refresh-owner.raku` (the array bound through `$outer.inner`, a view of `HAS Inner`): 20000 of 20000 on both, 0 without the refresh, the same report on `kb5-a4`. The suites cannot see it: `06-struct.t` reads `$obj.arr` before `TakeAStruct` and binds a type object after; the census records the binds (`BIND owner=CStruct kind=CArray inlined=0 ...`), not what is read after a call | correct OB101 in the register (a use-after-free from plain Raku on every native call that takes a struct with a pointer member bound in Raku); put the refresh into P7 and Task 4: for a pointer member compare `*(void **)cptr` with the child's pointer; for an inlined member keep the view (its memory is the room; compare the room's address with `->cstruct`/`->cunion`/`->cppstruct`, not the object body) and refresh it recursively; the CUnion arm the function lacks; P7 rule 5 rewritten ("the refresh keeps a view and every child whose pointer C did not replace"); a test with the two probes' shape |
| I1 (Important) | Under P7 an inlined array of a struct made by Raku is a view with no length, and indexes past the member are written unchecked: into the next member, and past the struct's block. Today such a write at index 4 or more aborts (C1 of the first review); P7 turns the abort into silent corruption, while P7's "testable" says the programs "run clean under AddressSanitizer or die with a refusal". The declared dimension is not available to a view: the REPR data keeps only offsets (`dim_one` is a local of the compose, CStruct.c 243-253), and the room is not the dimension (`HAS int8 @.a[3]` before an `int32` has 4 bytes). Nothing forbids storing it: the row gains one number per inlined array and the format version moves (serialization.c 13-14, `CURRENT_VERSION` 24, `MIN_VERSION` 23) | run: `rr-inline-array-view-bounds.raku` (a struct from C memory through `nativecast`, which is what P7 makes every Raku-made one): `nativesizeof` 8 for `a[3]` then `b`; `a[3]` writes the padding; `a[4] = 1` makes `b` 1; `.elems` dies; `a[16]` on `kb5-a4`: heap-buffer-overflow WRITE of size 1 in `MVMP6int_set_int`, "0 bytes after 16-byte region" | a question for the owner (Q1g below): the view gets a length, the dimension stored in the REPR data (a format change; `.elems` and iteration then answer the dimension, `at_pos`/`bind_pos` of a view refuse past it with VMArray's "Index out of bounds" form), or the room's length (no format change; padding counted), or unchecked as proposed. Recommend the dimension |
| I2 (Important) | P7 rule 3 copies `min(room, elems * elem_size)` bytes and keeps nothing of the value. For an inlined array whose elements are pointers (Str, CArray, CPointer, which compose today with a pointer per element) the room then holds pointers the value owns while nothing keeps the value alive: a managed `CArray[Str]` frees its strings in `gc_cleanup` (CArray.c 156), a managed `CArray[CArray[T]]`'s elements free their storage. After the value is collected the struct, and the view (`at_pos` decodes `storage[i]`), read freed memory. P7 names only numeric arrays in its examples and does not say what happens here; Q1f covers struct elements only | run: `rr-inline-pointer-array.raku`: `HAS Str @.s[2] is CArray`, `HAS CArray[int32] @.x[2] is CArray`, `HAS Pointer @.p[2] is CArray` compose (`nativesizeof` 32 each). The use-after-free under the rule is by reading (there is no code) | P7: copy only numeric elements; for a pointer element kind either (i) refuse a bind of a value with counted elements (as Q1f(ii) does for structs; Rakudo's construction binds an empty array, which stays accepted), or (ii) keep the value in a second slot as the owner, which P7's "never stores the value" excludes. A question (Q1h below); recommend (i). A census event for such binds (I4) |
| I3 (Important) | P4 compares "every number of each row", but the numbers that index the REPR data's arrays at use are not in the row. CStruct, CPPStruct and CUnion keep the name map as a hash *object* per class (the row has a reference, CStruct.c 866-867), and `try_get_slot` (379-393) returns the boxed integer it finds there unchecked; `get_attribute`, `bind_attribute` and the spesh hook index `flattened_stables`, `attribute_locations` and `struct_offsets` with it. The hash is deserialized as an object, later and lazily, so the row's reader cannot see it. P6opaque's model does not cover it (its row holds the names and slots itself, P6opaque.c 1349-1357) | read | one comparison in `try_get_slot` against `num_attributes`, with P6opaque's "Serialization error: CStruct's ... slot out of range" form or a plain "CStruct: slot out of range" (the hash can be a hand-built one too); in Task 4 with P4 |
| I4 (Important) | The census cannot say that P7 changes nothing that works: it counts P7's refusals, not the Raku-visible changes that are not refusals, and its list of figures that must be zero misses two refusals it does record. Not counted: `.elems` and iteration of an `HAS` array of a struct made by Raku (P7 makes them die); writes through a bound value after the bind (the CStruct-in-CStruct alias P7 ends); indexes past the member (I1); a CPPStruct get of an inlined member that answers the type object today (P7: a view; `.defined` and `with` change); binds of a pointer-element array with counted elements (I2); reads of a pointer member after a call (C1). Recorded but not in section 7's zero list: binds of an array of unknown length (`size=managed=0`, Q1d's refusal) and a concrete `dimensions` object that is no positional (P8's new refusal for row 8) | read (`census-instrumentation.py` 46-90, 455-498; section 7); the census of `c18b024`: 3 binds to inlined members in the suites, all exact; run: `rr-census-bind-type.raku` on `kbt-census` gives `type=exact` for the construction's array and a `TWEAK` struct, so the type verdict is right | add events: CArray `elems`, `at_pos`, `bind_pos` on a managed array whose storage is a room (`kb4_census_is_room`), and on a view past the room; an access through a struct object that was bound into a room; CPPStruct GET of an inlined member answering a type object; BIND of an inlined array with its element kind and counted elements. Add the two recorded refusals to the zero list. And say in section 7 that zero in the nqp and Rakudo suites is weak evidence for P7: they declare `HAS` in six files |
| m1 | Texts of section 4. (a) "CStruct's %s slot out of range (slot %"PRId64", %"PRId64" attributes)" for the child-object slot prints the number of attributes where the bound is the running count of non-flattened members (`num_child_objs`), so the text misleads there. (b) "initialize slot %d is not a flattened attribute" is false for its case: a string member is accepted (P4's table) and is not flattened; the refusal is "has no STable". (c) No text for several refusals of P4's table: `num_child_objs`, `num_slots`, the inlined bit on a pointer or string kind, a flattened width other than 8/16/32/64 or not its STable's, kind 0 without an STable, an offset below the one before; NativeRef's `is_unsigned`. (d) P9's `CStruct: must compose %s before asking for its size` is at a site in nativecall.c that serves three REPRs: say it takes the type's REPR name. (e) "got %"PRId64"" for a count from `MVM_repr_elems` (`MVMuint64`): cast or `PRIu64`. The neighbours cited all exist with the words quoted (checked at 240095695) | read | fix the five; P6opaque's "is not a flattened attribute" form fits only (b)'s neighbour, not its case: "CStruct's initialize slot %d is an attribute without a storage type" |
| m2 | P4's NativeCall reader bounds `num_args` only. `convention`, `ret_type` and each `arg_types[i]` reach switches whose default throws, and one an abort: `MVM_oops` for a string argument type with unknown flags (nativecall_dyncall.c 1135) | read | bound them in the first pass to what `MVM_nativecall_get_calling_convention` and `MVM_nativecall_get_arg_type` produce |
| m3 | P6's "the body's names and arrays are freed" for a read body should name `ffi_arg_types`: the reader allocates it on libffi builds (NativeCall.c 130-135) and a build allocates another (nativecall.c 624) | read | name it in P6 and in its "Where" |
| m4 | P7 rule 3 leaves the tail of the room as it was when a shorter array is bound (`min(room, elems * elem_size)`): binding `CArray[int32].new(1, 2)` to a member of four after `a[3] = 7` keeps the 7. A choice with an alternative (zero the rest), not stated | read | say it in P7 and in Q1d |
| m5 | "Decided by me" items that real code can notice: CPPStruct's get of an inlined member stops answering the type object when the room's first 8 bytes are 0 (a `.defined` or `with` on it changes); CUnion's two arms (C now sees the pointer where it saw NULL). Neither is in a question; the first is in P7's "with it" only | read | name both in Q1a's "what changes" |
| m6 | OB99's note says whoever frees a struct's block "must make a view keep its outer alive". A view is itself a struct object (`MVM_nativecall_make_cstruct`), and a `gc_free` that frees `cstruct` would free the outer's interior from the view; that is the likely reason the `free` crashed ("XXX ... causes crashes"). The fix needs an "owns its memory" mark as well | read (CStruct.c 794-802; nativecall.c 282-295) | add to the note |
| m7 | Found in passing, not in the register: CArray's `copy_to` (CArray.c 128-145) copies a managed array's storage, which for an array of Str holds pointers the array owns, and leaves the clone's `child_objs` NULL: the two arrays free the same strings, and reading an element of the clone dereferences NULL | run: `rr-carray-clone-strings.raku`: on `kb5-zz` "mimalloc: corrupted local-free list (possibly due to a double free)" after 2000 clones; on `kb5-az` "attempting double-free" in `gc_cleanup` CArray.c:156; `RR_CASE=read`: exit 139 on `kb5-zz`, SEGV at address 0 in `at_pos` CArray.c:304 on `kb5-az` | a register entry; not Task 4's unless the owner says so |
| m8 | 2.11's "No test binds a struct-kind value to an inlined member and then reads it from C" is true, but `25-embedded.t` binds a CUnion in `TWEAK` and its C function reads the member (it prints a pointer today); P7 changes what it prints to "Have 11" and the test still passes only because it asks `lives-ok`. The proposal says this; it is the one test whose C side changes | run (above) | none; a note that the test could assert the printed value after the fix |

### Per point of the brief

1. **The sixteen findings: all taken.** C1 and C2: P7 is copy semantics for all twelve combinations, the value
   never re-pointed, the refused bind stores nothing (OB93), CUnion's arms (OB96); taken, with C1 and I2
   above as what the new rule still lacks. I1: 2.1, P1, Q5, and the P6opaque precedent run. I2: P9, widened to
   four sites by run. I3: P8, Q3, OB92 found on the way (checked: the JIT reads `lit_i16` signed, emit.dasc
   918; the interpreter unsigned). I4: P6's three states and Q4, with the read body found by run. I5: the
   census rewritten; it counts what the first review listed (I4 above is what P7 now needs). I6 (a) to (e):
   taken; I3 above is the part outside the row. m1 to m8: taken as section 0 says (checked each: P5 narrowed,
   no struct-kind marks and marks after the checks, the free on the failed CAS, P2's comparison, both cast
   arms, OB90 and OB91 reproduced, `inline-bind-wider.raku` and its WRITE of size 40 at CStruct.c:640 kept).
2. **P7: holds for the bytes and for Rakudo; does not hold for lifetime (C1, I2) and bounds (I1).**
   - *What Rakudo binds.* A `$`-sigil `HAS` member is bound by nothing at construction: `.new(inner => ...)`
     dies ("Cannot assign to an immutable value", op 0 assigns into the view); a default `= I.new(a => 5)` or
     `.= new(a => 5)` is silently not applied (op 400 asks `p6attrinited` of the view, which is concrete),
     today and under P7 alike; `is built(:bind)` binds the user's argument (op 1300) and is copied under P7;
     a `TWEAK`/`BUILD` bind is the user's. An `@`-sigil `HAS` member gets a container initializer
     (`simple-declaration.rakumod` 611-660, op 900 in `Mu.rakumod` 363-364) for a shape or `is CArray`, a
     fresh empty `CArray[T]`. Run (`rr-has-defaults.raku`, one case per process). A struct class inheriting
     another struct class constructs as its parent (size 24, the member bound in the parent's `TWEAK`).
   - *The refusals.* Rakudo's construction never binds a type object or another type: op 900's value is of
     the declared type itself, and `CArray[int32]` is one type object in a file, across files and across a
     precompiled module (`rr-carray-type-identity.raku`; the census build agrees, `rr-census-bind-type.raku`).
     Roles cannot be mixed into a struct value (no `copy_to`, no `change_type`); `Nil` is another REPR and is
     refused today. So rule 4 breaks no construction. Two layouts of one width (`CArray[long]` and
     `CArray[int64]`) are different types and refused: say so in Q1b.
   - *The tests.* `06-struct.t`: the `InlinedArrayInStruct.new` bind copies 0 bytes, `$iais.b[0..2]` write the
     room through the view, C reads them: passes. `12-sizeof.t`: sizes only. `13-union.t`: gets of inlined
     unions and structs after C wrote them, no bind: passes. `25-embedded.t`: m8. `28-inline-array-shape.t`:
     sizes, and `a[3]` of four through the view: passes. `23-incomplete-types.t`: the compose refusal,
     untouched. No test relies on CStruct-in-CStruct aliasing (none binds a struct to an inlined struct
     member). Roast: as the proposal says. So "Rakudo needs no change" holds.
   - *The view's lifetime.* A view needs its outer's block: it holds no reference to it. For a struct made by
     Raku the block is never freed (OB99), so the view cannot dangle; for a struct over C memory
     (`nativecast`, a return value, a struct element of a CArray, which holds pointers to structs, not structs)
     the view dangles exactly when the outer does, as today. Marking: the outer's `gc_mark` marks the cached
     view; the view marks its own children, and is the only owner of them, which is C1. `copy_to` of the
     three structs throws; a CArray view's clone shares the storage, unmanaged. A struct object cannot be
     serialized (no `serialize`); a type's row holds no view. `MVM_nativecall_refresh`: C1.
   - *Arrays.* I1: the declared dimension is not stored; the room overcounts by padding; storing it is a
     format change nothing forbids; a length is the better rule for memory safety.
   - *CUnion and CPPStruct.* The rule fits both (a CUnion's room is its `struct_size`, every member at 0);
     the refresh has no CUnion arm at all (nativecall.c 892-1054), so a CUnion argument's children are never
     refreshed. CUnion's two missing pointer arms are OB96, in P7.
3. **P4: holds with I3 and m2.** The list against the writer (CStruct.c 841-878): complete for the row;
   checked that the flattened width and the child slot share bits 4 and up, that a flattened member writes a
   null member type, a string member an STable, and that `initialize_slots` can name a string member. The
   bounds a sound file satisfies: as P4's table, with an offset equal to `struct_size` allowed. Objects:
   `deserialize_object` (serialization.c 3035-3065) points `cur_read_offset` at `objects_data_offset` set from
   the table row; a REPR reads through `*(reader->cur_read_offset)`, so saving and restoring it gives two
   passes as for REPR data. A reference read inside the first pass cannot start a nested object read on the
   same reader: `MVM_serialization_demand_object` only stubs and queues while the reader is working
   (the `working == 1` test, 3327), and a nested STable read (`deserialize_stable`) saves and restores the
   positions with their values (2822, 3029). `MVM_serialization_force_stable` in a struct reader:
   safe for the read position by the same save; for a struct that inlines itself or a cycle of two it is a
   no-op (it tests `st->WHAT`, which `deserialize_stable` sets before the REPR data, 2867), so the inlined
   type has no REPR data and P4 refuses the row ("inlines a type that is not composed"): the right answer for
   a crafted file, and a sound file has no cycle (a struct's compose needs its inlined member composed). A
   refusal inside the forced row leaves that row's index in the work list (the steal loop decrements after
   the call) and the outer STable with `WHAT` and no REPR data; P9 then refuses its use. The unwinder records
   of `76fdc99f5` restore the reader's positions for the entry; P4's throws are `MVM_exception_throw_adhoc`
   as P6opaque's, which the unwinder's comment says leave the reader with its context: as for P6opaque.
4. **The options.**
   - *P1/Q5:* the facts hold (the precedent run, the census: no `would-refuse` in the suites). (a) is right.
   - *P2/Q6:* the facts hold; the census found no second compose. Fine as "decided by me".
   - *P3/Q2:* the facts hold; add that the byte is not masked, so a 4-bit unsigned type read through a cast
     can hold 255. `MVM_nativecall_sizeof` has one caller (the op). (a) as the spec says is supported.
   - *P6/Q4:* the facts hold: Rakudo builds once per process under one lock (`$setup-lock`, `nqp::unbox_i`
     is "has a library handle", NativeCall.c 188-190), and over a read body (no entry point, no handle);
     `nativecast` to a signature makes a new routine each time (`NativeCall.rakumod` 520-527); a body's clone
     gets its own handle when its source had an entry point (NativeCall.c 20-38), so it is "built". nqp's
     `01-basic.t` retries a failed first build in `CATCH` (the "data and no handle" state P6 keeps). (a) is
     the one the facts support. m3.
   - *P8/Q3:* the limits are as stated: `sp_get_*`/`sp_bind_*` take `int16` (oplist), the spesh hook stores
     a 32-bit offset in `lit_i16` (CStruct.c 1015, 1053), the interpreter reads it unsigned, the JIT signed.
     Only CStruct has a spesh hook (CPPStruct and CUnion: NULL). Tell the owner the P6opaque precedent: in
     Task 3 the owner capped P6opaque at 65,528 bytes; structs differ because a C struct over 64 KiB is
     ordinary, so the recommendation stands.
   - *P9:* complete for the four sites and the twins.
5. **The texts:** m1. The neighbours cited exist and say what is quoted.
6. **The questions:** below. Raku-visible "decided by me": m5's two; P5 (a variadic `%lu` now prints 255;
   correct, keep decided); P8's `opaque` refusal (only through a hand-built hash; keep decided); the room's
   tail (m4, into Q1d).
7. **The census:** the events cover every figure section 7 names, and the census of `c18b024` gives zero for
   each in the nqp and Rakudo suites; but zero is not enough for P7 (I4), and the zero list misses two
   recorded refusals. Roast is not in it (five files name `is native` or a struct REPR).

### The questions of section 5, in the light of this

- **Q1a:** put, with C1 fixed in P7 (or the owner told that rule 5 drops the owners of what views point at),
  and m5's two changes in its "what changes".
- **Q1b:** put; add "`CArray[long]` and `CArray[int64]` are different types and refused" (I checked that
  `CArray[T]` is one type across files and precompiled modules, so Rakudo's own binds are of the exact type).
- **Q1c:** put as written.
- **Q1d:** reword: "An array bound to an inlined array: (i) refuse a value of unknown length, copy the counted
  elements, leave the rest of the room as it was; (ii) the same, zeroing the rest; (iii) copy the room's size
  from any value. Recommend (i) or (ii)."
- **Q1e, Q1f:** put as written.
- **Add Q1g (I1):** "The length of a view of an inlined array: (i) the declared dimension, stored in the REPR
  data (one number per inlined array; a serialization format change); `.elems` and iteration answer it and an
  index past it is refused; (ii) the room's length (no format change; padding counted); (iii) none, unchecked,
  `.elems` dies (today's behaviour for a struct from C). Recommend (i)."
- **Add Q1h (I2):** "An inlined array of pointers (Str, CArray, CPointer): (i) a bind accepts only an array
  with no counted element (what Rakudo's construction binds); (ii) the bound value is kept as the owner;
  (iii) refuse such declarations. Recommend (i)."
- **Q2, Q3, Q4, Q5, Q7:** put as written (Q3 with the P6opaque precedent named, Q4 with m3).
- **Q6:** drop as a question and keep it "decided by me": the facts leave one answer.
- **Add (C1):** not a choice but a fact the owner must have before Q1: "OB101 is a use-after-free today, on
  every native call that takes a struct with a pointer member bound in Raku; the fix is in the refresh, and
  P7 needs it."

### Not checked by the reviewer

The libffi file by run (the prefixes are dyncall builds); the JIT's native call path and whether it runs the
refresh (`graph.c` names no refresh); `MVM_nativecall_refresh` for a CArray of structs; callbacks; the
census by its own run (read its committed summary, ran one program on its build); any suite but the six
Rakudo files above, and roast; the ecosystem (how often `HAS` arrays of pointers, `.elems` on `HAS` arrays,
or writes through a bound struct after the bind occur); I2's use-after-free by run (there is no code of the
rule); the NativeCall reader's two passes by run; I3 by run (it needs a damaged name map); a second thread in
any window.

## Task 6, the proposal before the owner's rulings, reviewed 2026-12-09

Reviewer: Opus. Reviewed: `kb-small-proposal.md` (traces `22a8937`), with its programs (`ob-repro/KB6-small/`)
and outputs (`kb-small-raw/`), against `src/core/alloc.h`, `src/moar.h`, `src/core/{bytecode,frame}.c`,
`src/spesh/{inline,stats,arg_guard}.c`, `src/strings/shiftjis.c`, `src/6model/reprs/{MVMSpeshCandidate,
MVMStaticFrameSpesh,MVMStaticFrame,ReentrantMutex}.c`, `src/6model/{serialization,sc,parametric}.c`,
`src/gc/{allocation.h,allocation.c,roots.c}`, `src/profiler/heapsnapshot.c` and the Zig allocator users
(`moar.zig`, `vmarray/storage.zig`, `core/hash/`, `gc/`) at MoarVM `240095695` (read with `git show`), E2's commit
`3a656277e` (after the proposal's base), mimalloc `1ed67b515` and Zig std 0.17.1 (`/usr/lib/zig`). No build, no
edit under `src/`. Runs: `ob42/candidate-snapshot.nqp` once more on `kb5-zz` (the same: 0 SpeshCandidate, 1033
StaticFrameSpesh); two compile-only probes kept in `ob-repro/KB6-small/review/` (each file says how to run it and
what it gave). The code was read before the proposal's argument for each point.

Verdict: no Critical, six Important, ten Minor. Not ready for the owner as written: Q1's W2 is worded so that it
would turn an overflowing `calloc` into a one-byte block (I1); Q2's option B places the refusal where things are
already half-installed (I2), misses the STable half of OB121 (I3) and does not tell the owner that the refusal
depends on collection timing (I4); and two fixes the spec reserves for the owner's word are "decided by me" (I5).
With Q1 and Q2 reworded and one question added (below), it is ready. The facts of sections 1 and 2 hold where I
checked them, with the corrections below; the OB24 argument (every path to `deserialize_object` raises
`allocate_in_gen2`; the object read is in `root_objects`; a collection can run only while the thread is marked
blocked in `MVM_reentrantmutex_lock`) holds by my reading, and OB121 is real by reading.

### Findings

| # | Finding | Evidence | What I would do |
|---|---|---|---|
| I1 (Important) | P1 (W2) says `MVM_calloc(num, size)` "with `num * size == 0` asks for `calloc(1, 1)`". A product that wraps is 0 too: `calloc(2**33, 2**31)` returns NULL today and `MVM_calloc` panics; W2 as worded would return a one-byte block for a 2**64-byte request, a heap overflow at the caller's first write. mimalloc's `mi_calloc` checks the product the same way | run: `review/calloc-wrap.c` (glibc: "num * size = 0; calloc(num, size) = NULL"); read: alloc.h 14-25 | word P1 and Q1 as "`num == 0 \|\| size == 0`", never the product; add `MVM_calloc(SIZE_MAX, 2)` (panics) to P1's unit test |
| I2 (Important) | R1's placement (P4: `repossess`'s object branch "after the slot holds `orig_obj`" and `install_object_repos`, "before anything is freed or changed") cannot be had. When the slot holds `orig_obj`, `install_object_repos` has already pushed a backup and `orig_obj` onto the conflicts list, stored `orig_obj` in this unit's slot and set its context and index to this unit's (3145-3161). And the rows before it in the loop are already done: every STable row (taken over, `being_repossessed` set, 3557-3566) and every earlier object row, whose body `repossess` has freed with `gc_free` and zeroed (3511-3515). Under E2 (`3a656277e`) a refused load stays as it was ("What the reader had stubbed or begun to read stays in the context's slots as it was"), so a refusal there leaves objects the program holds emptied and owned by a context whose load failed | read: serialization.c 3130-3163, 3478-3566, 3727-3730; `git show 3a656277e` | put the check in a pass of its own in `MVM_serialization_deserialize`, after `collect_param_interns` and before the STable loop at 3727: for every repossession row, locate the original (`locate_sc`, `MVM_sc_get_object` / `MVM_sc_get_stable`) and refuse a young one. Nothing is changed before it, and the lazy demand's install (3279-3283) runs only inside the loops after it. Note in the register that the existing "already held an unexpected object" refusal (3504) has the earlier-rows half of this problem |
| I3 (Important) | OB121 and R1 cover objects only; a young STable is the same hole. `MVM_gc_allocate_stable` takes the nursery unless the flag is raised (allocation.c 58); `nqp::scsetobj` of a fresh type object also pushes its STable into the hand-made context (`MVM_sc_set_object_op`, sc.c 250-255). A unit that repossesses an STable of that context (3532-3566) queues it, and `deserialize_stable` holds `st` in a C local across `deserialize_how_lazy`, `read_obj_ref` and `MVM_serialization_read_ref` (2866-2868), which can block in a demand | read | widen OB121 (and the register row, already committed in `66cd62d`) to "a repossessed object or STable"; the pass of I2 checks both; a second text, beside the STable neighbours (below) |
| I4 (Important) | The refusal depends on collection timing, which Q2 does not say. An object is young until it has survived two nursery collections, so the same program (make the context, `nqp::scsetobj` a fresh object, load the unit) is refused or loads depending on how many collections ran between the two, which the program's allocations, the nursery size and `MVM_GC_DEBUG` decide. Q2's "no program loses anything it could rely on" is true; "one test" is deterministic only if it puts the fresh object in the slot right before the load and the load does not collect twice first | read (MoarVM promotes on the second survival); not run | state it as a fact in Q2; make B's test allocate the object immediately before the load and assert the refusal, and a second case that forces two collections first (`nqp::force_gc` twice) and loads; the owner may prefer a deterministic criterion (refuse a repossession from a context that no reader filled), which is a different option, not B |
| I5 (Important) | The spec (Non-goals, last item) says defects found on the way "are fixed here only when they lie in the lines a listed fix rewrites, or by the owner's word". OB120 (MVMStaticFrameSpesh.c, not OB42's lines) and OB122 (NFA.c, NativeCall.c) are "decided by me" (section 5, 6.3: "no question asked"). OB120 is needed for OB42 to change anything, so its answer is clear, but it is still the owner's | read: spec lines 44-47 | add a question (Q4 below) |
| I6 (Important) | Goal 2 of the spec asks each fix to be shown before and after on a C-REPR build and the default build. P1's only test that fails first is the gdb census on `kb5-d4` (Debug, C REPRs) after a rebuild of that configuration; the forced rows are tied to the base's instructions; the unit test does not fail first. So OB25 has no before/after on the default build | read: P1 Tests, section 7 | add a real reproduction: a pair of builds with `-Dmimalloc=false` (C REPRs and default) and an `LD_PRELOAD` shim whose `malloc(0)`/`calloc(n, 0)`/`calloc(0, n)` return NULL: before, both panic at start-up (`bytecode.c` 712); after, both run `ob25/*.nqp` and `.raku`. That also checks the census's claim that start-up panics, which is by reading today |
| m1 | Section 2.1's evidence for mimalloc is the padding branch: alloc.c 209 (`xsize == 0` becomes one word) is under `#if (MI_PADDING)`, which is on only for debug, secure, valgrind or ASan tracking builds (types.h 144-149). The conclusion holds for the release builds by run (the fast path's block was non-NULL at +149 in the forced rows) | read | cite the run, and the padding line only for Debug |
| m2 | W2's cost and a zero-cost variant are not in Q1. The four wrappers are inline at every call; `size ? size : 1` is one more test per allocation on every path (the spec's non-goal asks a hot-path fix to report instruction counts). For `malloc` and `calloc` the same contract costs nothing on the success path: on a NULL result, retry with one byte when the size is 0, else panic. Only `realloc` must change its argument, since `realloc(p, 0)` itself is what C23 leaves undefined | read | offer W2' (retry on NULL for malloc/calloc, `max(size, 1)` for realloc/recalloc) beside W2 in Q1 |
| m3 | Section 2.2: `_Alignof` equals the padding form "everywhere" holds on the compilers here and on 32-bit x86, and the `-Wnull-pointer-subtraction` statement "from memory" is right: Clang and zig cc warn under `-Wextra` at every padding use, GCC does not. The "since GCC 8 and Clang 8" statement stays from memory: an older GCC's `_Alignof(long long)` on i386 gave 8. P3's `_Static_assert`s in `layout_probe.c` run only where the unit tests run (x86-64), so they would not catch that | run: `review/alignof-forms.c` (GCC 16.2.1, Clang 23.1.5, zig cc 0.16.0; x86-64 all 8; i386 padding 4, `_Alignof` 4, `__alignof__` 8 for `long long` and `double`; Clang/zig cc warn three times) | record the run in 2.2; put the compile-time checks in a C file every build compiles, with named probe structs (`struct mvm_align_probe_int64 { char c; MVMint64 h; };` and `offsetof` on it: defined in every C standard, unlike a struct defined in `offsetof`'s argument), so an old compiler fails the build rather than changing layouts |
| m4 | Section 4 says "`fail_deserialize` puts its usual prefix in front of each": it puts none (it passes the format to `MVM_exception_throw_adhoc_free_va` as it is, 1506-1523 at the base, the same after E2) | read | drop the sentence |
| m5 | P2's change to snapshots is larger than Q3 says. SpeshCandidate has an `unmanaged_size` (its bytecode, handlers, spesh slots...), so every snapshot's unmanaged total grows by all candidates; objects reached only through candidates (spesh slots, inlined static frames) appear for the first time; the type `SpeshCandidate` appears in type summaries. The format does not change (new strings only) | read: MVMSpeshCandidate.c table (`unmanaged_size`), heapsnapshot.c 474-482 | say so in Q3 (not measured: how much larger a Rakudo snapshot gets) |
| m6 | The argument guard's references through `MVM_spesh_arg_guard_gc_describe` are index-kind (`MVM_profile_heap_add_collectable_rel_idx(..., i)`, arg_guard.c 632): a reader sees `[n]` from a StaticFrameSpesh to an STable, not a text; the proposal calls it "its existing texts: the node index" | read | either keep and say "by node index, without a text", or give them a text ("Spesh argument guard STable"); the function has no caller, so changing it costs nothing. One more choice for Q3 |
| m7 | The frame item misses one more reference than `spesh_cand`: `extra->exit_handler_result`, which `MVM_gc_root_add_frame_roots_to_worklist` marks (roots.c 423-427) and the frame item does not describe (it names only the dynamic lexical cache name). It lies in the lines P2's third item rewrites | read | add it with the frame item ("Exit handler result"), or record it |
| m8 | The OB24 strike text (6.1) says "every object deserialization allocates is old and stays marked through its context's `root_objects`". Objects the reader allocates that are not in `root_objects` (the arrays and hashes of `read_array_var` / `read_hash_str_var`, `read_aside_st`, the repossession backup) are kept by `MVMROOT` / temp roots (1822, 1850, 2858-2860, 3150), not by `root_objects` | read | "every object `deserialize_object` reads is old and in its context's `root_objects`; what the reader allocates beside them is rooted where it is held" |
| m9 | Q2's A keeps P4's debug assertion (`flags2 & MVM_CF_SECOND_GEN`) while OB121 stays open: OB121's program then aborts a Debug build, which is a crash reachable from nqp; under B the assertion is unreachable | read | say so in Q2's A |
| m10 | Paths: P2's test names `../PB-F-heap-snapshot-refs.py`; relative to `traces/llm/bench/` (the base the proposal declares) it is `ob-repro/PB-F-heap-snapshot-refs.py` | run (the stated path does not exist) | fix the path |

### Per point of the brief

1. **OB25.** The reproduction is sound as a simulation: the gdb script prints the three instructions it relies
   on (the size into `%r12` at +88, the two `test %r15,%r15`), both builds match, and the panic is the wrapper's
   (it prints the requested size, 0); the control `.chars` does not enter the function. The census is a lower
   bound, as it says. The site list matches the census files. W2 changes nothing a caller relies on: on mimalloc
   and glibc `malloc(0)`/`calloc` already give a block, so a NULL test on such a result (I read the ones on
   `static_env`/`static_env_flags`, MVMStaticFrame.c 148, 298, frame.c 61: all guard a loop over the count) sees
   the same; the only change is glibc's `realloc(p, 0)`, which I found used through computed sizes only
   (`inline.c` 997, 1007; `shiftjis.c` 322; no literal `MVM_realloc(..., 0)` in `src/`), each storing the result
   and freeing it later. No C caller treats `realloc(p, 0)` as a free. Zig: `std.mem.Allocator` 0.17.1 also
   short-circuits zero lengths (Allocator.zig 320, 345, 385, 437); VMArray's `storage.alloc` and `grow` never
   pass 0; the collector and the hash engine pass fixed sizes. W2 also removes a latent trap in `mvmRemap`
   (`MVM_realloc(p, 0)` freeing `p` and returning NULL, which `remap` reads as "failed, still valid"), unreached
   today because std never remaps to 0. Upstream's wrappers are the same file; CStruct, CPPStruct and CUnion
   already use the "at least one byte" form with plain `calloc` (CStruct.c 426), a precedent for W2. W1 is as
   described, except that its NULLs reach `memcpy(dest, NULL, 0)` (frame.c 199, MVMStaticFrame.c 90), undefined
   before C2y. Corrections: I1, m1, m2, I6.
2. **OB35.** By run: `_Alignof` gives the padding form's value for every type tried on x86-64 and i386 with
   GCC 16, Clang 23 and zig cc 0.16, and `__alignof__` gives 8 for `long long` and `double` on i386 where both
   give 4; so the trick gives the ABI alignment and `_Alignof` is its twin. The use count (39 in 13 REPR files,
   plus `moar.h` 121) checks. No C++ in the tree includes `moar.h`, so `_Alignof` under `__GNUC__` (which g++
   also defines) is not a problem today. The check: m3.
3. **OB42/OB120.** P2's candidate `describe_refs` matches `gc_mark` line for line (type tuple's `type` and
   `decont_type` for `i < cs->flag_count` when `type_tuple` is set; spesh slots; inlines' `sf`), and
   StaticFrameSpesh's matches its `gc_mark` (statistics, guard, candidates). NULLs are skipped by
   `MVM_profile_heap_add_collectable_rel_const_cstr`. The labels sit well beside the neighbours ("Spesh slot
   entry", "Spesh inlined static frame"; the statistics' "type tuple type" / "type tuple deconted type",
   stats.c 763, 765; the frame item's "Code reference", "Static frame"). The rerun on `kb5-zz` gives the same
   0 / 1033. What readers would notice: m5, m6, m7.
4. **OB24/OB121/OB122.** Every `deserialize_object` call is in `work_loop` (3103), whose four callers raise the
   counter (3319, 3385, 3427, 3683); the counter is a count (`allocate_in_gen2++`/`--`, allocation.h), so a nested
   demand's clear does not drop the outer one; the demand's install raises it (3279). The object is
   `root_objects[i]` of the rooted context. Another thread's collection can run: `MVM_reentrantmutex_lock` marks
   the thread blocked around `uv_mutex_lock` whenever the thread does not already hold the mutex, contended or
   not, and roots `rm` itself because it may move (ReentrantMutex.c 145-149). OB121 is real by reading:
   `resolve_dependencies` finds the context by handle only (2176), so a hand-made context with that handle is
   used, and `install_object_repos` takes whatever is in its slot. I did not verify that no nqp or Rakudo load
   repossesses a young object beyond the reading in the proposal. Option B: I2, I3, I4. The parameterization path
   (3299-3313) runs before the counter is raised, but it adds no object to be read and
   `MVM_6model_parametric_try_find_parameterization` does not allocate.
5. **Questions:** below. Raku-visible "decided by me": none left once Q3 carries m5-m7 and Q4 is added (P3's
   `_Alignof` and the `allocation.zig` comment are not visible and have one answer).

### The questions of section 5, in the light of this

- **Q1: reword.** "OB25: the wrappers and a zero size. W2: the four wrappers ask for at least one byte when a
  size or a count is 0 (`num == 0 || size == 0`, never the product, which can wrap); `realloc(p, 0)` asks for
  one byte. W2': the same contract at no cost on success: `malloc`/`calloc` retry with one byte only when the
  allocator returns NULL for a zero size; `realloc`/`recalloc` as W2. W1: the wrappers accept NULL for a zero
  size. C: fix the callers (open-ended: every frame without lexicals asks for 0 today). W2 and W2' change
  nothing on mimalloc and glibc but `realloc(p, 0)` on glibc (a block instead of a free and NULL, which every
  caller found stores and frees). Recommendation: W2' (or W2 if the owner prefers one form)."
- **Q2: reword.** "OB24 and OB121: a repossession target, object or STable, that is still young. A: strike OB24
  with the comment and an assertion, OB121 open (a Debug build then aborts on OB121's program). B: A, and a load
  whose repossession table names a young object or STable is refused before any repossession is made (a pass
  over the table before the STable loop), with R1 or R1s. The refusal depends on timing: a fresh object is young
  until it has survived two collections, so the same program loads or is refused by how much it allocated
  between making the object and loading the unit. C: root the object and re-derive the body pointers in every
  REPR's `deserialize` (C and four Zig), with OB122's barriers. Recommendation: B."
- **Q3: put,** with m5 (what grows in a snapshot), m6 (the guard's references: by index or with a text) and m7
  (the exit handler result with the frame item) added as facts or sub-choices.
- **Add Q4 (I5):** "Two defects found on the way, outside OB42's and OB24's lines: OB120 (StaticFrameSpesh
  describes no candidate and no guard; without it OB42's fix changes no snapshot) and OB122 (four plain stores in
  NFA.c and NativeCall.c readers; unreachable under Q2's B). Fix them in this task? Recommendation: OB120 yes;
  OB122 yes (one `MVM_ASSIGN_REF` each, a no-op for old values)."
- **Texts.** R1 as written reads well beside "Invalid object repossession slot %u encountered" and "Object
  repossession slot %u already held an unexpected object"; "which this unit cannot repossess" names a unit the
  neighbours do not, and "young" is collector jargon, which the neighbours (developer texts) can carry. Proposed:
  "Object repossession slot %u targets an object that is not in the old generation" and, for I3, beside "STable
  conflict detected during deserialization.": "STable repossession slot %u targets an STable that is not in the
  old generation". Section 4's "usual prefix" sentence goes (m4).

### Not checked by the reviewer

No build: P1, P2, P3, P4 were not tried. The census and the forced gdb rows were not rerun (their outputs read);
one OB42 row was rerun. OB121 and I3 not reproduced (no units compiled); I4's timing by reading only. GCC and
Clang before version 8 (m3) not available. No real C library with a NULL `malloc(0)`. Every caller of the
wrappers that tests a result for NULL (I read the ones named above, not all 501 computed-size lines). The Zig
`gc/allocation.zig` 96-98 claim. What heap snapshot tools (moarperf, Rakudo's heap analyzer) do with the new
type and references. The cost of W2/W2' in instructions.

## The E wave, reviewed 2026-12-09

Commits `542683e4d` (E1, OB72), `3a656277e` (E2), `1002953da` (E3), `ab8bcec29` (E4, OB82), read with
`git show` (the working tree's `src/` is another agent's). Rulings: `kb-repossession-part2.md` 9 Q1/Q2,
`kb-p6opaque.md` 6 Q1 and 10.8 Q3. Record: `kb-ewave.md`. Probes and outputs:
`ob-repro/KB2-repossession/review-ewave/`.

**Verdict: accept.** The code does what the four rulings say, with the texts word for word; no double free,
no mutex left held, no reader left after a throw that leaves it. One record claim is wrong (I1, OB78 is not
moot); the register rows of OB78 and OB81 are updated by this review. The Minor findings are follow-ups, none
blocks the merge.

### Findings

**Critical:** none.

**Important**

- **I1. `kb-ewave.md` 9 calls N9 (OB78) moot; it is not.** Where: `kb-ewave.md` 9, fourth bullet; the
  register's OB78 row said "moot if every throw removes the reader". What: `stub_object` stores the stub in
  the context's slot (`MVM_sc_set_object`, `serialization.c` 2306 at `ab8bcec29`) before the work loop reads
  its body; a throw in the REPR's `deserialize` of that body leaves the half-read object in the slot. After
  E2 the reader is gone, `sc_working` is false, and `MVM_sc_get_object` returns `roots[idx]` without a demand:
  the half-read object is in use, with no exception. What E2 makes moot is only "read on later": no reader
  reads on. How I know: read (the lines above); the STable side shows the opposite case only — my probe
  `half-read/` (the `demand` row's damaged unit, `box` called twice) gives on `kb5-c4` exit 139 at the
  second call and on `kbe-c4`/`kbe-zz` E1's "No object at index 3 ..." at the second call (the type object's
  slot was never filled: the STable demand threw inside `stub_object`), so E2 turned that crash into an
  exception; an object whose body throws was not built (no damage mode for an object body). What I would do:
  correct the record's bullet; the register row says it now (edited by this review).

**Minor**

- **m1. Other threads read a removed reader without the lock; E2 widens the window from `fail_deserialize` to
  every throw.** Where: `sc.c:sc_working` (199-202), called by the fast paths of `MVM_sc_get_object`,
  `_get_stable`, `_get_code` on any thread, and by the specialiser's thread through
  `MVM_sc_is_object_immediately_available` and `MVM_sc_try_get_object` (`spesh/facts.c` 124-132,
  `spesh/inline.c` 438). It loads `sc->body->sr` and then `sr->working` with no lock: a demand on another
  thread that throws frees the reader between the two loads (a use after free, a read of one word). Before
  E2 only the reader's own refusal freed it; since E2 any throw inside a lazy demand does. That is the
  ordinary multi-threaded case (lazy demands after a load, the specialiser always running), not the
  "demand during a load" the record calls unsupported. Reach: a throw inside a lazy demand (a damaged or
  mismatched precompiled file) while another thread or the specialiser looks at the same context; tiny
  window. How I know: read, not reproduced. What I would do: free the reader's struct with
  `MVM_free_at_safepoint` in `free_reader` (the blocks it owns can stay immediate: `sc_working` touches only
  the struct); that also closes m2.
- **m2. ABA in the unwinder for two entries of one reader.** Where: `MVM_serialization_unwind_reader_entries`,
  `sc_body->sr == entry->reader` for the outer entry after the inner one freed the reader. The record's
  argument ("the unwinder allocates nothing") holds for this thread; another thread's
  `MVM_serialization_deserialize` on the same context (it takes no mutex) could get the freed block as its new
  reader and store it, and the outer entry would then free that live reader. Reach: two loads of one context
  at once (OB76's misuse; not from Raku). How I know: read. What I would do: m1's deferred free, or clear
  `reader` in the outer entries that share it when one entry frees it.
- **m3. A failure in one context now kills the reader of another.** Where: the unwinder removes every entry's
  reader. E1's exception (or a version-skew text) from a lookup of a dead context Y inside a lazy demand of a
  healthy context X removes X's reader too, on whatever thread made the demand; X's unread slots then throw
  for good. That is what "every exception that leaves the reader removes it" says, so it is the ruling, but
  neither the ruling's text nor `kb-ewave.md` names the cascade. How I know: read. What I would do: one
  sentence in the record (and in the evidence job's expectations for Rakudo: a damaged dependency now makes
  its dependents' later lookups throw rather than read on).
- **m4. OB81 is not moot (agreeing with the implementer's note).** `stub_stable` stores the sized STable in its
  slot (2232) before its REPR data is read; after a throw the reader is removed and the slot keeps the STable
  without REPR data; a later unit's repossession gets it through `MVM_sc_get_stable` (slot filled, no demand)
  and reaches the exchange. Read only. Register row updated.
- **m5. The handle for a context without a description is the implementer's choice.** The ruling's `%s` is
  the description. The neighbour that meets a null description (`resolve_dependencies`, 2191-2197, "Missing
  or wrong version of dependency ... (from '%s')") prints `<unknown>`; no text in `serialization.c` or `sc.c`
  names a context by its handle. The handle is the more useful name (the `fresh` row shows
  `kbp2-a-context-that-was-never-read`); for the owner to confirm, as `kb-ewave.md` 10 already says.
- **m6. Candidate OB142 (not this wave's): `MVM_sc_disclaim` writes into the header of every object slot
  without testing for null.** Where: `sc.c` 397-409 (the loop; the write at 409 at `ab8bcec29`). A context with a hole among its
  objects (every context whose load failed has them) makes `nqp::scdisclaim` write through null. Reproduced:
  `review-ewave/disclaim-object-hole.nqp`, exit 139 on `kb5-c4`, `kbe-c4`, `kbe-zz`; `kbe-a4`:
  AddressSanitizer "SEGV on unknown address 0x000000000000 ... WRITE", `#0 MVM_sc_disclaim sc.c:409:37`.
  Nqp only (Rakudo has no `scdisclaim`). Not entered in the register (the caller's choice of number).
- **m7. E2's unit test cannot see a double free** in a build without AddressSanitizer (as `kb-ewave.md` 10
  says); the second test's stack reader would make an unconditional free fail loudly under mimalloc, which
  covers the likelier regression. The live-bytes equality held in the three selections and is sound as
  written: nothing between the two measurements allocates from mimalloc (the mutexes are made before, and the
  unwinder allocates nothing). No change asked.

### Per point of the brief

- **`free_reader` against the old `fail_deserialize`.** The same blocks in the same conditions: `data` when
  `data_needs_free && data`, `contexts` when set, `root.dependent_scs` when set, both work lists' `indexes`
  (free of NULL is fine), the reader. It matches `SCRef.c` `gc_free` (134-141) too, which no longer sees the
  reader (sr is NULL). Nothing else is owned by the reader: the only allocations stored into it are
  `dependent_scs` (2181), `contexts` (3736), the work lists (3082) and `data` (2016-2020); `contexts` holds
  frame pointers that are only marked, so freeing the array drops nothing else. `fail_deserialize` still
  clears `sr` before the free; its arguments are evaluated before the call, so no format argument points into
  the freed reader (checked at 2198 and 3065).
- **The unwinder's order.** Count, lookup entry, removal, unlock: the lookup array is the context's, not the
  reader's, so putting it back before the free is safe; the free before the unlock means a demand waiting on
  the mutex sees `sr == NULL` (E1). The mutex is released by the thread that took it (every entry with
  `holds_sc_mutex` was made by this thread under its own lock; reentrant counts balance). Nothing else holds
  the reader: `git grep` over `src/` at `ab8bcec29` finds the reader only in `serialization.c`, `SCRef.c`
  (mark, free, heap snapshot, all through `sc->body->sr`), `sc.c:sc_working` (m1) and the REPRs'
  `deserialize*` arguments (call-scoped); no `tc` field but the entry list. The removed record fields are read
  nowhere else (C or Zig; only the rewritten test filled them).
- **A second thread inside a demand of the same context.** Inside a *demand*: impossible, the mutex
  serializes them and the waiter gets E1 (my probe `disclaim-hole.nqp` shows a second thread taking the mutex
  after the first thread's E1 throw). Inside a demand during a *load* (no mutex): reachable only if another
  thread calls a lookup of a context that is being loaded. Rakudo serializes loads of one unit
  (`PrecompilationRepository` `!get-already-loaded`, one promise per unit) and loads dependencies first, so
  the plain module paths do not do it; a repossession that exposes the loading unit's code to a running thread
  (an `augment` of a type that another thread uses) could, by reading. Pre-existing, unchanged in reach by E2.
  The new exposure is m1, after the load.
- **E1.** The three texts are the ruling's word for word (one format with "object", "STable", "code object").
  The mutex is released before every throw (`locks held 0` in the unit test, and the `disclaim-hole` probe's
  second thread). The code demand's `root_codes` check: `MVM_sc_get_code` has already called
  `MVM_repr_elems`/`at_pos_o` on the same object outside the lock, so they do not throw under it; `root_codes`
  NULL after a completed disclaim is guarded. Before E1, `nqp::scdisclaim` with a code hole crashed in
  `enter_reader` from `MVM_serialization_demand_code` (`kb5-a4`, `review-ewave/kb5-a4-disclaim-hole-frames.txt`);
  after, it throws the code-object text. A disclaim that throws leaves the context half disclaimed
  (`num_objects` and `num_stables` 0, `root_codes` kept): acceptable for an nqp-only op.
- **Exceptions that leave the reader without removing it.** Verified: the only `longjmp` in `src/` is
  `exceptions.c` 1024, preceded by the unwinder (1021); `MVM_exception_throwobj`, `_throwcat`, `_throwpayload`,
  `_die` are called only from `interp.c` (1288-1334, 4943-4951) and the JIT, never from the reader's C. A throw
  with no handler panics (the process ends). So every exception that leaves an entry removes its reader. What
  the record lists as not removing (oops on the specialiser or event-loop thread, a nested runloop) is right.
- **E3.** The text is the ruling's; it replaces the class-count text only (1364); the type's two counts (1146,
  1294) keep theirs; the second pass re-reads the checked count. The `name-count` rows show it (below).
- **E4.** The text is the ruling's; placed in the first pass where the spec of a flattened type is read
  (846-848), before anything is allocated; the number is `cur_slot` as in the "Duplicate box_target" texts;
  the test expects attribute 2 (a parent's slot 0 before it), so it checks `cur_slot`, not `i`. No Zig P6opaque
  exists, nothing to mirror.
- **The tests.** E1: forked children, exact messages, `locks held 0`; failing first (SIGSEGV,
  `unit-dev/unit-e1-without.log`). E2: fails first (`unit-dev/unit-e2-without.log`: the nested-entries test
  fails); see m7. E3/E4: failing first (`unit-dev/unit-e3e4-without.log`: old text, SIGFPE). Not rerun by me
  (no builds).
- **The changed rows.** The exit statuses are what the rulings mean: the programs do not catch the lookups
  that now throw (exit 1), the `fresh` program catches (exit 0), and no row ends in a signal any more.

### Runs [ran]

- `run-part2.sh` on `kbe-c4` (`review-ewave/part2-c4/`) and on `kbe-a4` with the leak pass
  (`part2-a4/`): compared with `kb-ewave-raw/rows/kb2-part2*/` by `compare-rows.py`: 26 of 26 and 52 of 52
  the same; no sanitizer report. On `kb5-c4` (`part2-kb5-c4/`), compared with `kbe-c4`: 14 the same, 12
  changed, exactly the record's six cases in both settings (139 -> 1 for the three refusal rows, 0 -> 1 for
  the two E2 rows, 139 -> 0 for `fresh`).
- KB3 `run.sh` with `KB3_ONLY=throw` on `kbe-c4` and `kbe-a4` (leak pass): 14 of 14 the same as the
  record's; the two `name-count` cases carry the new text.
- Probes (`review-ewave/run-probes.sh`, `probes.tsv`; `half-read/run.sh`): see E1, m6 and I1.

### Not checked by the reviewer

No build and no unit test run (the record's logs read). The kb2 `run.sh` rows and the full KB3 set not
rerun (the record compares them; only the throw cases rerun). `kbe-zz` rows not rerun but for the probes.
m1 and m2 not reproduced (races). An object whose body throws (I1's object half) not built. Rakudo's suites
and the spectest (the evidence job's). The `augment` route in the threads point, by reading only.

## Task 5, the proposal before the owner's rulings, reviewed 2026-12-09

Reviewer: Opus. Reviewed: `kb-spesh-proposal.md` (traces `be1b2e6`), its programs and runners
(`ob-repro/KB5-spesh/`), its outputs (`kb-spesh-raw/`, with `ob56/`, `evidence-cost.sh`, `cost/`,
`census-instrumentation.py`), the register rows, and the spec's Task 5, against MoarVM `240095695` read with
`git show`: `src/core/{exceptions,callstack,frame,continuation,args,validation,interp}.c`,
`src/6model/reprs/{MVMContext,P6int,P6opaque,MVMCapture,VMArray}.c`, `src/6model/reprconv.c`,
`src/spesh/{optimize,pea,disp,inline,graph,codegen}.c`, `src/jit/{graph,expr}.c`, `src/jit/x64/emit.dasc`,
`src/jit/core_templates.expr`, `src/core/oplist`, `tools/update_ops.raku`, the two template compilers,
`src/zig/core/intcache.zig`, `src/zig/6model/reprs/p6/{int,num}.zig`, `build/sources.list`, and Rakudo's
`ThreadPoolScheduler.rakumod`. No build, no edit under `src/`. The code of each point was read before the
proposal's argument for it. Runs on `kb5-c4` and `kb5-zz` only (probes and output in
`ob-repro/KB5-spesh/review/`: `run-review.sh` for nqp under the six settings of `run.sh`, `run-raku-review.sh`
for Raku with and without the specialiser, `out-2026-12-09.txt`), plus two spesh logs read and thrown away.

Verdict: one Critical, five Important, ten Minor. Not ready for the owner as written. Q1 recommends an option
that leaves the race it fixes reachable from plain Raku and loses marks it should keep (C1). D9's facts miss
that JIT-compiled code does not share either, so Q2's premise and P3's site list are wrong (I1). P2 would
change a pair elimination that has no defect (I2). P1's lego JIT site does not exist (I3). A sibling of OB111
in the same file is reachable from plain Raku (I4). OB110 is decided by the author where the spec asks for the
owner's word (I5). It is ready once Q1, Q2, Q5 and Q6 are reworded, Q7 is added and P1, P2, P3 are corrected
(below). The facts that I checked otherwise hold: OB31, OB32, OB33, OB46, OB60, OB110 and OB111 by reading;
the OB63 site table (with m3); the OB56 store and read sites; `MVM_frame_extra`'s only cross-thread caller is
`run_handler`.

### Findings

| # | Finding | Evidence | What I would do |
|---|---|---|---|
| C1 (Critical) | Q1 (a) / P9 takes `header.owner` as "the thread that runs the frame". It is the thread that promoted the frame to the heap (`MVM_gc_allocate_frame`, allocation.c 102; the instrument assumes the same, "heap frames are allocated by the thread that runs them"). Continuations move heap frames to another thread: `continuationinvoke` appends the taken regions to the invoking thread's stack (callstack.c 470-500, "continuations move between threads in producer consumer style patterns"; continuation.c 130-165). Rakudo's non-blocking `await` in a pool thread does exactly that (ThreadPoolScheduler.rakumod 67, 174, 249). So under (a): (1) the thread now running the frames stops its own first walk at a frame promoted elsewhere and loses the marks (callers cut at exit, shorter backtraces); (2) a rethrow on the promoting thread walks frames that another thread is running and leaving, which is the race itself: `start { await ...; die }` with the die directly in the moved frame, rethrown by an `await` on the thread that promoted it. (b) has neither problem: the throw that sets `origin` runs on the thread executing the whole chain (`origin` is its `cur_frame`, throwobj 807-812), while every frame of the chain is still live; a later walk can add marks only to frames still live, which the first walk already marked. What (b) loses: the marks of a later same-thread rethrow when the first throw was handled by a GOTO handler in the origin frame itself (frames between `origin` and a GOTO handler have exited and lost their callers already) | run: `review/ob56-await-migrates.raku`, 175 to 188 of 200 start blocks resumed on another thread after `await`, both prefixes, both settings; read: as cited. The race under (a) itself is by reading, not run (no build) | recommend (b): `run_handler` walks only when the caller (throwobj when it sets `origin`, throw_adhoc) says this throw set the origin; reword Q1 (below); add the migrating row to E2 with the instrument (non-owner NULL stores are no longer 0 there) |
| I1 (Important) | D9: JIT-compiled `sp_fastbox_u_ic` does not use the int cache. The lego JIT's fastbox arm asks the cache only for `_i_ic` and `_bi_ic` (`use_cache`, emit.dasc 2440); there is no expression template for fastbox. The proposal's row (`d9-box-u-identity.nqp`) shares in 199,326 of 200,000 only because the calls are inlined into the mainline, whose JIT compilation fails ("JIT was not successful" in its spesh log), so the specialised code runs in the interpreter (interp.c 6392-6405, the cache). Today: interpreter and JIT code allocate; interpreted specialised code and `autobox_uint` share. So Q2 (i)'s "as ... the specialised code do" is half true, and P3 (reprconv.c only) leaves JIT code unshared: the row would still fail under `blocking` once the box runs in JIT code. A naive fix (add `_u_ic` to `use_cache`) is wrong: the range test there is signed (-1 to 14), so 2^64-1 would take the cached -1 | run: `review/d9-jit-fastbox-u-ic.nqp` (the proposal's two routines called from a JIT-compiled driver): `spesh`, `blocking`, `expr`, `nopea` 0 of 10,000; `nojit` 10,000; `nospesh` 0; box_i 10,000 everywhere; read: emit.dasc 2433-2453, interp.c 6392 | under (i): P3 also changes the lego JIT arm, with an unsigned test (`cmp TMP1, 14; ja`); under (ii): the interpreter's `sp_fastbox_u_ic` and `autobox_uint` (or the box rewrites of P6int.c 323, its Zig twin `p6/int.zig` 586-620, and P6opaque.c 2328). Add the driver row to E1 and a cost row for it to E3. Reword Q2 |
| I2 (Important) | OB29: the boolification arm has no defect, and P2 would change it. `try_eliminate_bool_unbool_pair` is entered only from `hllbool` (optimize.c 2661-2662); it pairs `hllbool` with `boolify_boxed_int`, and replacing that pair by the int it boxed gives the same truth. A `box_i` into a narrow type that is then boolified is never eliminated: `try_eliminate_box_unbox_pair` looks only for unbox/decont users. P2's "the bool/unbool path ... gets the same rule" would put a type test on the `hllbool` elimination, which is frequent in Rakudo, for no defect | run: `review/ob29-bool-path.nqp` (an int8 type with an unbox-int boolification, 256 boxed and boolified, hot, by `??` and by `istrue`): 0 in every setting on both prefixes; read: optimize.c 2573-2634, 2650-2662 | drop the bool path from 2.1, P2 and section 6's OB29 note |
| I3 (Important) | P1's site for the lego JIT does not exist. The ops of 2.7 are not primitives of emit.dasc (no case for them there). graph.c's `consume_reprop` turns them into call nodes: a direct REPR call where the facts say known type and concrete (graph.c 759-760, so no check is needed there), else `jg_append_call_c(op_to_func(op))` (1293-1484). `assign`'s idiom works because `assign` is a primitive (emit.dasc 2058). A check needs a mechanism the proposal does not name: a guard before the call node in graph.c (a call to a helper that throws `MVM_exception_throw_not_concrete`, or a new node kind), or JIT-only checking wrappers returned by `op_to_func`. Each costs differently. Also, reprconv already checks in many `MVM_repr_*` functions (`get_int`/`num`/`str`/`uint` 698-720, `get_attr_*` 770-800, `set_dimensions`, `dimensions`), and `at_pos_o` returns null: Q5 (ii) has a precedent | read: emit.dasc (grep), graph.c 661-760, 1293-1484, 2560-2575; reprconv.c | name the mechanism in P1 and Q5 (i); give (ii)'s precedent; restate the recommendation with the mechanism's cost (E3's `cost-repr-ops.nqp` measures it once chosen) |
| I4 (Important) | A sibling of OB111 the proposal did not find: `MVM_args_set_result_uint` (args.c 776-818, the interpreter's `return_u`, interp.c 558) boxes into an object context with `autobox_int` (807), and its VOID arm boxes the result for an exit handler with `MVM_repr_box_int` (793-794). From plain Raku, `sub f(--> uint) { ... }` taken into a scalar gives -1 interpreted and 18446744073709551615 once specialised: the interpreter and the specialiser disagree. It is not in the lines P8 rewrites (858) | run: `review/ob111-sibling-return-u.raku`: `spesh` "into a scalar: -1 ... after 200000 calls into a scalar: 18446744073709551615"; `nospesh` -1 throughout; native uint right; both prefixes | enter it (OB113 is the next number of this Step) and put it to the owner with OB111 (Q6 reworded); the fix is the same (`autobox_uint`; `MVM_repr_box_uint` in the VOID arm) |
| I5 (Important) | Section 5, "Decided by the author": "OB110 goes with OB63 ..., in Task 5". The spec (Non-goals, last item) fixes defects found on the way only in the lines a listed fix rewrites, or by the owner's word. pea.c is not in P11's lines (OB63's ruling names the JIT). OB111 is put (Q6) only as where, not whether | read: spec, Non-goals | add Q7 for OB110; word Q6 as whether and where |
| m1 | 2.8: "the walker allocating a block into another thread's frame after the owner cleared it (a leak ...)". It is not a leak: `MVM_frame_destroy` frees `extra` (frame.c 133-135), so the block goes with the frame. It leaks only if both threads store into a NULL `extra` (the owner's own `MVM_frame_extra`, for the dynamic lexical cache, against the walker) | read | "a store that races with the owner's (a block lost if both store)" |
| m2 | 2.8 and section 8 leave MVMContext.c 277 open. It is not a cross-thread walk. `snapshot_frame_callees` is reached only from `MVM_context_from_frame`, which is called with `tc->cur_frame` (interp.c 3151, emit.dasc 1026, core_templates.expr 1875), or by the debug server on a suspended thread (debugserver.c 2057-2090). The callers of `MVM_frame_extra` are MVMContext.c 276, args.c 660, exceptions.c 400 and frame.c's own (each on its own thread). `MVM_exception_backtrace`/`backtrace_strings` (538-660) do walk another thread's frames, but they only read (`caller`, `extra` fields through local copies; the blocks are freed at a safepoint). That is a read race with no NULL store | read | settle the point in 2.8; record the read-only race in the OB56 row as not fixed by P9 |
| m3 | OB63 / P11 details. (1) `val_offset = offset + 4` (emit.dasc 2497, 2577) is `MVMint16` too and must widen. (2) The `_ic` forms' last `int16` (the cache index) stays `int16`. (3) Generated files: only `src/core/ops.c` changes (operand flags). `oplabels.h` and `ops.h` do not. `lib/MAST/Ops.nqp` leaves `sp_` ops out (update_ops.raku 353), so nqp and Rakudo need nothing. `tools/lib/MAST/Ops.rakumod` is not tracked at `240095695` (an untracked copy from 3 Nov sits in the working tree), so "regenerated" should say "and not committed". The Perl and Zig template compilers map `int16` and `uint16` alike to `reg`, so the generated template header does not change. (4) The validator does not know a literal `uint16` (validation.c 226-245): a unit carrying these ops would now be refused, and nqp writes none. Spesh's graph.c 362-366 and codegen.c 294-298 handle both types. (5) Negative offsets: none is written. Every writer uses `offsetof`, `attribute_offsets`, struct offsets or the bigint offset. pea's `- sizeof(MVMObject)` applies only to P6opaque binds and reads, whose offsets are at least that. The spesh log prints `liti16` signed (cosmetic) | read: as cited | add (1) to P11's table and (3) to P11's text |
| m4 | P5's text "Can only use dispatcher-track-attr on a native attribute of 64 bits (attribute %s is %d bits)" reads as if only native attributes may be tracked, but object and `str` attributes are fine. Its neighbours' "Can only ... on a P6opaque / on a concrete object" state what is required of every target | read | "Cannot use dispatcher-track-attr on a native attribute narrower than 64 bits (attribute %s is %d bits)" |
| m5 | Q4 leaves out a fact: P6int's box rewrite already marks the type used at specialisation (P6int.c 300-302, `MVM_6model_note_type_used`, "the type counts as used from here on"). So (ii)'s "depends on when the specialiser ran" is already true of the box rewrite. P4 (i) can also fold when `st->type_has_been_used`, since a compose with another signedness is then refused (P6int.c 202-211) | read | add both to Q4 |
| m6 | Coordination with Task 3: P2 adds a function to P6opaque.c and P5 edits 2725-2737, while Task 3's commits land in that file (`1002953da`, `ab8bcec29` are on the branch after `240095695`). The proposal names the file but not the order | git log | say that Task 5's P6opaque.c commits come after Task 3's and are made at the line numbers of the tip then; note that P2's helper will need a twin in the P6opaque port |
| m7 | Sections 1 and 3: "None of the code these fixes touch has a Zig twin". Under Q2 (ii) the Zig P6int's box rewrite (`p6/int.zig` 586-620) may change. The int cache is Zig in both builds (`build/sources.list` 207, `intcache.zig` replaces `intcache.c`; under (i) P3 tests the value as unsigned before calling it, so no Zig change). P2 and P4 read P6int/P6num REPR data whose Zig layouts are asserted (`int.zig` 83-86, `num.zig` 82-84) | read | correct the column and the sentence |
| m8 | E3 has no row for a box that is specialised and JIT-compiled (the code I1 changes under (i)). `cost-box-u.nqp` measures only the generic `MVM_repr_box_uint` path; the spesh log shows its box stays `box_u` | read; one spesh log | add `review/d9-jit-fastbox-u-ic.nqp`'s driver as a cost row |
| m9 | Q3 and Q5 rest on the census (C1), which was neither compiled nor run. Its header also numbers OB31's fix "P3" (it is P5) | read | say in Q3 and Q5 that the ruling holds if C1 finds no narrow `TRACKATTR` and no `TYPEOBJ` from a C caller; fix the header |
| m10 | P9's test "owned by another thread is 0" is true by construction under (a), and under (b) it is not the property that matters | read | test under (b): no walk on a throw that did not set `origin` (an instrument count), the 26-channel file on `-d4` and ASan, and the migrating row of C1 with its backtrace length |

### Per point of the brief

1. **OB56.** Stores: `exit_heap_frame` (callstack.c 600-616) is the only store of NULL into `extra`, by the
   thread leaving the frame. That thread is not always `header.owner` (C1). Reader: `run_handler` 397-402 on
   every INVOKE handling. The walk exists so that frames of the origin chain keep `caller` when they exit
   (`need_caller`, callstack.c 609), so that a backtrace taken later (`MVM_exception_backtrace` walks `origin`
   up `caller`) is whole. A mark matters only while its frame is still live: `need_caller` is read and the block
   freed at exit. Under (a), a rethrow on another thread marks nothing in the other thread's chain (all of it
   is the other thread's), which is right when the first throw was INVOKE-handled. It also loses marks in a
   migrated chain, and keeps the race where the promoting thread rethrows (C1). Under (b), nothing that is
   still markable is lost but for the GOTO-in-origin case. Owner: not determinable cheaply and reliably from
   the frame. `header.owner` changes only at thread exit (gen2.c 198, 244), and continuations move frames.
   Other walks: m2.
2. **OB63.** Site table: complete for emit.dasc (every offset `lit_i16` read is listed; 417 is already
   unsigned; the others are spesh slots, hints and the `const_i64_16` value) and for the templates. graph.c has
   no offset reads. `sp_fastcreate`, `sp_fastbox_*` and the bigint ops are in. spesh/disp.c 363 and P6opaque.c
   2032-2044 write offsets, and writing is right once they are read unsigned. pea.c is OB110. The oplist
   change is safe for every op touched: the interpreter already reads `GET_UI16`, and every consumer handles
   `uint16`. The details are in m3.
3. **Per entry.** OB29: right for box/unbox; the bool arm is I2. The rule must read the box type's facts
   (the elimination runs before the REPR lowers the box, optimize.c 2214-2223, 2873). OB46: right; m5. OB31:
   right; the text is m4. OB32: right by reading (the setter, the two switches); the spesh translation sites
   were not read line by line. OB33: right, one mask. D9: I1. Who can observe: `.WHERE`, `=:=`,
   `nqp::eqaddr`; neither direction is what "specialised code" does today, since JIT code does not share. (i)
   matches `box_i` and `autobox_uint`; Rakudo relies on neither. OB23: I3; the Zig VMArray stops at its null
   check for a type object from any C caller, which stays so under Q5 (i). OB60: right; `realloc(NULL, 0)` and
   a 0 count leave the field as the code then expects (the `!local_types && num_locals` test). OB110: right;
   I5. OB111: right; I4. OB112: recorded, not fixed, which is right. Costs: every row of `evidence-cost.sh`
   matches its fix, and the runner's RUNPATH lets `LD_LIBRARY_PATH` choose the prefix. Missing: m8.
   P5/P6/P7 change no per-call path but recording, a new switch arm and a mask.
4. **Questions:** below. The census counts what Q3 rests on (`TRACKATTR` with the width). It also counts what
   Q5 (ii) would make throw, but without telling C callers from JIT-made calls (the same functions), and with
   `at_pos_o`/`at_key_o` in (which (ii) would not change). Read the keys with that in mind. P5's text is m4.
5. **Coordination:** m6.

### The questions of section 5, in the light of this

- **Q1: reword.** "OB56: which throw marks the origin chain. Today every throw handled by an INVOKE handler
  walks the exception's `origin` chain and writes each frame's `extra`; a rethrow on another thread races with
  the thread running those frames (Debug 10 of 10 runs, AddressSanitizer 8 of 10 crash on a shipped Rakudo
  test). (b) Only the throw that sets `origin` walks: it runs on the thread executing the chain while every
  frame is live; no cost; a later same-thread rethrow adds no mark, which loses something only when the first
  throw was handled by a GOTO handler in the origin frame itself. (a) The walk stops at the first frame whose
  `header.owner` is another thread: `header.owner` is the thread that moved the frame to the heap, not the one
  running it once a continuation moves (Rakudo's `await` in pool threads: 175 to 188 of 200 start blocks
  resumed elsewhere in one run), so the race stays when the promoting thread rethrows, and the running
  thread's own marks are lost. (c) Atomics in `MVM_frame_extra` and `exit_heap_frame`: a cost on every return
  from a heap frame, and a mark can still be lost. Recommended: (b)."
- **Q2: reword.** "D9: whether a small unsigned box is shared. Today the interpreter's `box_u` and
  JIT-compiled `sp_fastbox_u_ic` allocate every time, while specialised code run by the interpreter and
  `autobox_uint` hand out the cached object for 0 to 14. (i) Shared everywhere: `MVM_repr_box_uint` and the
  lego JIT's fastbox arm use the cache for 0 to 14, tested as unsigned. (ii) Shared nowhere: the interpreter's
  `sp_fastbox_u_ic` and `autobox_uint` stop using it (or the box rewrites of P6int, its Zig twin and P6opaque
  stop emitting `sp_fastbox_u_ic`). Observable only by identity (`.WHERE`, `=:=`, `nqp::eqaddr`); no test
  relies on either. Recommended: (i) (fewer allocations, the same object as `box_i` of the same value)."
- **Q3: as written,** with m9's condition. The text change is m4.
- **Q4: reword,** adding m5's two facts. The recommendation (i) stands.
- **Q5: reword.** "(i) In JIT code only: the lego JIT compiles these ops as calls built in graph.c, so (i)
  adds a check before each call where the facts do not say concrete (a guard node or a call to a checking
  helper, or JIT-only checking wrappers in `op_to_func`); the expression JIT's templates get
  `markcodestatic`'s guard. (ii) In the `MVM_repr_*` functions, as `MVM_repr_get_int`, `get_attr_*` and
  `set_dimensions` already do: one test per call from C, and a C caller that passes a type object starts
  throwing (census C1)." The recommendation is the author's to restate once the mechanism and its cost are
  known.
- **Q6: reword.** "OB111 and OB113: unsigned results boxed as signed, both found on the way.
  `MVM_args_set_dispatch_result_uint` (native calls: `--> ulong` of ULONG_MAX gives -1) and
  `MVM_args_set_result_uint` (`return_u`: a Raku `sub f(--> uint)` taken into a scalar gives -1 interpreted
  and 18446744073709551615 specialised; its exit-handler arm boxes with `MVM_repr_box_int`). (i) Both here,
  with P6. (ii) OB111 in Task 4, OB113 here. (iii) Recorded, not fixed now. Recommended: (i)."
- **Add Q7.** "OB110: partial escape analysis reads an attribute offset through `MVMint16` (pea.c 392-395,
  606-609, 643); found on the way, outside the lines of OB63's fix; a MoarVM oops in the spesh thread from
  nqp, not reached from Raku in two tries. Fix it here, with OB63 (P12)? Recommended: yes."

### Not checked by the reviewer

No build: no fix was tried; the race under Q1 (a) for a migrated chain, and the GOTO-in-origin loss under (b),
are by reading. The Debug crash's stack, the AddressSanitizer rows, the OB63 and OB110 rows and the census
were not rerun; the census was not compiled. The expression templates of the repr ops (1144-1580) were not read
line by line; the new opcode's sites for P6 (program.h, labels.h, the run loop, the dump, the mark, spesh/disp.c
576 and 1067) were not read. Whether the validator rejects `.s` ops in a compiled unit before reaching their
operands. Roast and the ecosystem for code that relies on unsigned box identity or on -1 from a `--> uint`
sub (Rakudo's `t/04-nativecall` has no 64-bit unsigned return test). The Raku probes on the AddressSanitizer
prefixes. The cost programs were not run.

## Task 4, the fix, reviewed 2026-12-09

Reviewer: Opus. Reviewed: MoarVM `bc1d28c06..6c60d4c6e` (21 commits; sources read at `6c60d4c6e` with `git show`:
`nativecall.c`, `nativecall_dyncall.c`, CStruct, CPPStruct, CUnion, CArray, MultiDimArray, NativeCall, NativeRef,
`serialization.c`, P6opaque's `deserialize`/`gc_free`) and nqp `aedc16465`, against the proposal (P1-P9, section
4, 5.1) and the record `kb-nativecall.md`. No build, no edit under `src/`. Runs [ran] on `kbn-c4`, `kbn-a4`
(through `kba-zz`'s runners), `kbe-zz` and `kbn-zz`; probes in `ob-repro/KB4-nativecall/review-fix/` (README there).

Verdict: **accept with fixes.** No Critical, one Important, six Minor. The refresh, the inlined-member rules,
P8's 64-bit layout, P2, P5, P6, P9 and the texts are as ruled; every `fix/` program passes on `kbn-c4`, and on
`kbn-a4` the `fix`, `rr-*` and refresh rows run with no AddressSanitizer report. The one Important finding is
OB151: the implementer's description of it is wrong, and what it really does is a load failure.

### Findings

| # | Where | What | How I know | What I would do |
|---|---|---|---|---|
| I1 (Important) | nativecall.c 822-846 (the tail), with serialization.c 2245-2248 / 2876-2880 (`stables_row_end`) | OB151 is not "zeros read as dimensions 0". The padding after the last STable row is zero bytes, and a zero first byte is the 9-byte form of `MVM_serialization_read_int` (`need == 0`, `assert_can_read(9)`). The padding is at most 7 bytes and `cur_read_end` is the objects table, so the read fails: "Read past end of serialization data buffer", through `fail_deserialize`, and the unit does not load. This happens to a file written without the tail (an unfixed writer) whose last STable row is a CStruct or CPPStruct with an inlined array, whenever the STables data is not a multiple of 8 bytes. It breaks the "files go both ways" that Q1g's condition was about. It is unlikely in compiled units: in every compiled unit seen, the last row is something else (my nqp and Raku probes, pads 0-8: Uninstantiable each time; the implementer's 11 last rows: Uninstantiable or P6opaque). It can be reached through `nqp::serialize` | [ran] `review-fix/ob151-sc.sh` (`sc-tail.nqp`, last STable a CStruct, `ob151-sc-output.txt`). Written by `kbe-zz`, read by `kbn-zz`: pads 0, 2, 3, 4, 6, 7 refused with "Read past end of serialization data buffer"; pads 1 and 5 (no padding) load with elems 3. Read by `kbe-zz`, every file loads. Written by `kbn-zz`, both readers load every pad (`kbn-zz` gives elems 3). [ran] `ob151.sh`, `ob151-raku.sh`: the last row is Uninstantiable for an nqp unit and for a Raku module, and all pads load | Count a dimension only when its encoded integer ends at or before `stables_row_end`. A first byte of 0x00 starts the 9-byte form, which no sound dimension uses (that form holds values above 2^59), so such a byte, or too few bytes, means no tail. Add the `sc-tail.nqp` pair as a test. Correct OB151's register text to "a load failure, not dimensions 0" |
| m1 | nativecall.c 659-765 (first pass) | The first pass allocates `row_has_stable` and `row_offsets` at attribute 0 (and `row_array_elem_sizes`), and frees them only before its own throws. A throwing read after that leaks them: a reference read, a forced STable or a read past the end. This misses P4's testable ("leave nothing under LeakSanitizer"). The nqp `rows` case `member-ref-throw` damages attribute 0, which is read before the arrays exist, so it does not show this | [ran] `review-fix/damage-second-ref.py` (the second attribute's member reference made kind 127), `use-struct.nqp` on `kbn-a4` with `detect_leaks=1`: "Serialization Error: Unimplemented case of read_ref", then 48 bytes in 2 allocations at nativecall.c 760 and 761 (`second-ref-kbn-a4.txt`) | Allocate the three arrays before the first read (their counts are bounded first), and free them in one place. Or keep them in the reader so that its cleanup frees them. Add this damage to the `rows` cases |
| m2 | nativecall.c 1037-1078, 1098-1144 (`nativecall_cast`) | P3 said that in both options "the `default` arm stops being anything else is 8 bytes: 64 is a case and the default is the existing Internal error". The commit adds cases 1, 2 and 4, but keeps `case 64: default:`, so any other width still reads 8 bytes | [read] | Split `default` off with the existing "Internal error: unhandled target type", as P3 says. No width other than these reaches it today |
| m3 | nativecall.c 714-722, 822-846, 889-895 | An inlined array whose CArray type has no REPR data when the row is read gets no element size. If another inlined array of the row has one, the tail is still read, one integer per sized array. A sound writer writes one integer per inlined array, so the integers are assigned to the wrong arrays. The record (section 6) says "no tail is read for that row", which the code does not do. Each value is still bounded by the room of the array it lands on, so this is a wrong length, not an overflow, and only for a row a sound compose cannot produce | [read] | Make the record true: if any inlined array of the row lacks an element size, read no tail. Or refuse such a row |
| m4 | CUnion.c 563-576, 692; nativecall.c 1428-1475 | Q7f's drop runs only in CUnion's `bind_attribute`. Two kinds of write change the union's bytes and leave the other members' cached children: a write through a cached view of an inlined struct member (`$u.inner.x = ...`), and rule 7's take-over inside a union. Those children still own what they wrap, so this is stale and not unsafe, and the next refresh corrects pointer members | [read] | Register it beside OB106 as a known gap. A fix needs a view to know its outer, which rule 8 excludes |
| m5 | nativecall.c 592-603, 925-1010 (P6) | `free_unbuilt_body` frees a read body's names and arrays. A thread in `MVM_nativecall_restore_library` → `MVM_nativecall_setup` on the same unbuilt body (nativecall.c 1796) would read them freed. Before the fix it leaked them instead. Rakudo is safe: `!setup` builds under `$setup-lock` before any call. Only nqp-level code that builds and calls without a lock can reach it. Built bodies are never rebuilt, so JIT-baked entries and concurrent calls of a built site are safe | [read] | A note in the register; no change for Task 4 |
| m6 | `fix/q1g/q1g.sh` | It runs Rakudo with `-I$rakudo_dir/lib`, so NativeCall is precompiled into the Rakudo checkout's `lib/.precomp` (present, dated today), and the writer and reader share that precompiled NativeCall. `run-raku.sh` copies NativeCall for this reason | [ran] `ls rakudo/lib/.precomp` | Copy NativeCall into the work directory as `run-raku.sh` does |

Also agreed with the record, not counted as findings: a throw from `MVM_repr_elems` (the `opaque` dimensions
object) leaves `MVM_gc_allocate_gen2_default` set and the REPR data allocated, like the older throws in
`compute_allocation_strategy`. An inlined struct member whose type is no struct REPR is refused with the
"not composed" text.

### Per point of the brief

- **5.1 rulings, texts.** Each ruling is implemented as ruled. Q1a copy; Q1b by STable; Q1c; Q1d (ii) plus the
  refusal of a longer value with the approved text; Q1e; Q1f (ii) (get refused, an empty bind accepted, nothing
  stored); Q1g (i-b); Q1h (i); Q1i (i); Q2 (a); Q3a; Q3b (i); Q4 (a); Q5 (a); Q7a, c, e, f, h. Every text
  checked against section 4 is word for word: P2's four, P4's struct, CArray, MultiDimArray, NativeRef and
  NativeCall texts, P6's two, P7's eight, P8's two, P9's three, Q7a and Q7h. Gaps from P3 (m2) and m3.
- **The refresh.** It is a loop over a malloc'd work list, with an `MVMPtrHashTable` of entered objects. The
  root is entered when the table is built, so a ring stops. Nothing is allocated from the GC heap, so no
  object moves while the raw pointers are held. Both throws free the work first. The arms are as in the
  rule 5 table: a pointer member compares `*(void **)slot_address`; a view compares the room's address; a
  concrete string is always dropped; a type object is kept while the slot is NULL. CUnion uses the shared
  arm through `native_struct_parts`. The kind constants 0, 2, 3 and 4, the inlined bit and the shift are equal
  in the three headers (checked). When C changed a pointer, only that member's child is dropped, and nothing is
  freed; a managed child is freed later by the collector, once the struct no longer points at it. A value bound
  at a pointer member is owned by `child_objs`, stored after the checks (OB93). [ran] `fix-refresh`,
  `rr-refresh-pointer-member`, `rr-view-refresh-owner`, `second-refresh-cycle`, `second-refresh-union`,
  `second-member-after-refresh` and `second-refresh-jit-carray`, on `kbn-a4`: exit 0, no report.
- **Inlined members.** The copy is bounded: an array copies `elems * elem_size`, capped at the room, after
  refusing a value with more elements than the dimension; a struct copies the member type's `struct_size`,
  which is the room, since the STable is the member's. The copies use `memmove`, so overlap is safe. The rest
  of the room is zeroed (Q1d (ii)). Every refusal comes before any store (OB93). The REPR check, then
  type object, then STable, then the array rules, all before any copy. A view owns no memory: it is
  unmanaged, `gc_free` does not free the room, and its `child_objs` is marked. A view keeps no reference to
  its outer (rule 8); it cannot dangle for a struct made by Raku, because that struct's block is never freed
  (OB99). Q1i's take-over copies pointer children, clears the ones the value lacks, and rebuilds inlined
  views over the new room, recursively; GC rooting checked (`MVMROOT3` around the allocation, the arrays are
  malloc'd). CPPStruct's get goes through the shared code. A view of a pointer array allocates its child table
  eagerly: up to about 2 GiB for the largest legal dimension (a note).
- **P8 and 64 bits.** `[536870912]` of int8 accepted with size 536870920 is consistent with Q3b (i). That
  struct is under 2147483647; P8's testable "dies at compose" predates the bound. Nothing narrows it below 32
  bits: offsets and `struct_size` are `MVMint32` (bounded at 2^31-1 before the cast); `MVM_nativecall_sizeof`
  answers `MVMint64` from that; the spesh hook leaves alone any offset above 32767; `inlined_array_bits`
  checks `dimension * bytes` against the room left in 64 bits; the view's `elems` (`MVMint32`) and
  `at_pos` (`index * elem_size` in 64 bits) hold it; copies are `MVMint64`/`size_t`. One edge: an element of
  0 bytes (an empty struct) skips the bound, and its dimension is narrowed by `(MVMint32)dim_one`. Only Q1f's
  refused access reaches such an array, and its file row would then be refused at load. Too small to list.
- **P4 readers.** Both passes are as ruled. Every number is checked as the 64-bit value before narrowing.
  Nothing is installed before the last check, but the temporary arrays leak on a throwing read (m1). The tail
  is bounded by the room computed from the row's own offsets. OB151: I1. The CArray, MultiDimArray and
  NativeRef readers read into locals and check before allocating; NativeRef's three zeros install nothing.
  NativeCall's reader runs two passes, with the bounds of 2.15. No twins of the damaged rows for those four
  exist (the implementer's gap; not written here either).
- **P6.** A built body is refused before anything else. A read body is freed with its count zeroed first,
  then built. Everything that can throw runs before the first allocation, `ffi_arg_types` included; libffi was
  not compiled here. A concurrent call or a JIT-baked entry cannot see a rebuilt body, since none is rebuilt.
  m5 for the read-body case.
- **OB150.** Cause not found. Narrowed [ran]: the three blocks come from an ordinary demand of the object
  (`MVM_sc_get_sc_object` from `interp.c` → `MVM_serialization_demand_object` → P6opaque `deserialize` →
  NativeCall `deserialize`, NativeCall.c 163/167/168), not from repossession. The run had no
  `--full-cleanup`, so LeakSanitizer's "direct leak" means that no live memory still pointed at the blocks at
  exit. Something overwrote or dropped the body while the process ran; they were not simply left unfreed at
  exit. The sub concerned is `kb4-abs`, called at `BEGIN`; it is the one row with names and an argument.
  Candidates I could not confirm: a `copy_to` or a build that writes a body already holding read data.
- **P2, P1, P3, P5, P9.**
  - P2: the three struct composes refuse a second compose before allocating. CArray, MultiDimArray and
    NativeRef build on the stack, compare with `MVM_serialization_layout_differs`, and install only after
    the last check.
  - P1: the marks come after the last check, in the composes and in the readers.
  - P3: m2.
  - P5: the getter follows the box's spec.
  - P9: the guards are in sizeof, the three `make_*`, `make_carray` and the three `initialize`.
  [ran] in the record's rows; not rerun here.
- **OB103.** The bound is on the 64-bit value, at the six sites and in the hint. The spesh hook uses the
  variant that does not throw. Text checked. No program exercises it: a name map cannot be reached from Raku
  or nqp without a damaged file, and I wrote none.
- **OB107/OB108.** CUnion's compose and CStruct's flattened STable store with `MVM_ASSIGN_REF`. OB108 throws
  with the approved words. Like any throw in the middle of `MVM_nativecall_dispatch`, it leaks the call VM
  (OB90, out of scope).
- **nqp `aedc16465`.** It changes the build, the msvcrt fallback and the call to `$ptrprint`, as ruled.
- **Tests that fail without the fix.** The record's before and after tables cover each item. I reran the
  after side only: `fix/*` on `kbn-c4` with spesh, every case exit 0 and no "not ok"; on `kbn-a4`, the `fix`,
  `rr` and refresh rows, no AddressSanitizer report.

### Not checked by the reviewer

- No libffi build.
- No unit test or damaged-row twin for CArray, MultiDimArray, NativeRef or NativeCall rows.
- No run of P4's other refusal texts, or of OB103.
- The suites, the spectest and the leaks rows were not rerun.
- No valgrind.
- `nospesh` was not run.
- The JIT paths of `sp_get_*` were not reread, beyond the operand bound.
- OB150's cause.
- Whether `MVM_string_utf8_c8_encode_C_string` can trigger a collection between `get_nc_body` and the build's
  stores. That would be a pre-existing stale-pointer pattern, not this task's.
- The CPPStruct and CUnion composes were read by diff against CStruct's, not line by line.

## Task 4, the fix wave, reviewed 2026-12-09

Reviewer: Opus. Reviewed: MoarVM `c1e98b539..eff2c4952` (six commits: `7baac6c47` OB151's tail, `fd7cd09f2`
the first pass, `af27d16a8` the cast's default, `0915c55d7` the unsized array, `3ed479aca` the tests,
`eff2c4952` E5), sources read at `eff2c4952` with `git show` (`nativecall.c`, `serialization.c`,
`nativecall_rows_test.zig`, `serialization_demand_test.zig`), against the review "Task 4, the fix,
reviewed 2026-12-09" (I1, m1-m6), the proposal (P3, P4, 5.1, section 4), E5 (`kb-ewave.md` 14) and the
record (`kb-nativecall.md` 9, `kb-nativecall-raw/fix-wave/`). No build, no edit under `src/`. Runs [ran] on
`kbm-c4`, `kbm-zz`, `kbm-a4` (through `kba-zz`'s runners), with `kbn-zz`, `kbn-a4` and `kbe-zz` beside them;
probes and outputs in `ob-repro/KB4-nativecall/review-wave/` (README there).

Verdict: **accept.** No Critical, no Important, two Minor, three notes. Every finding of the review is
answered: I1 correctly and with a test that fails before; m1, m2, m3 as the review proposed; m4 and m5
are in the register (OB152, OB153); m6 in `q1g.sh`. E5 is as ruled. The one changed row
(`variadic-throw`) is noise, shown below.

### Findings

| # | Where | What | How I know | What I would do |
|---|---|---|---|---|
| m1 (Minor) | nativecall.c 1110-1116 (P6opaque, num arm), 1176-1182 (P6num arm) | P3 says "the `default` arm of each `switch` stops being 'anything else is 8 bytes'". The wave changed the two integer switches of the P6opaque arm only; the two num switches still have `case 64: default:`. Unreachable today: P6num composes 32 and 64 only, and a P6opaque box's num spec is its boxed attribute's. The record says so (9.1, 9.5) | [read] | The owner's call: split the two `default`s off with the same text, or note in P3 that the num switches are left |
| m2 (Minor) | `nativecall_rows_test.zig` 430-472 | The m1 test measures what a throw leaves in units of 16 KiB. With 8,000 attributes that sees every per-attribute block, but not `name_to_index_mapping` (16 bytes per class) or `initialize_slots` (4 bytes per slot), so a missed free of either in `free_read_struct_repr_data` would pass. By reading both are freed. LeakSanitizer covers the dimension refusal after the second pass (my probe below, clean on `kbm-a4`); no LeakSanitizer run reaches the initialize-slot refusal (a one-number change of `KBStructA.moarvm` cannot) | [read]; [ran] `tail-byte-a4-leak.txt` | Optional: give that case 8,000 initialize slots, or one class per attribute, so that the two blocks show |
| n1 (note) | nativecall.c 615-621 (comment) | "the 9-byte form, which holds values above 2^59": the writer uses it for `abs_val > 0x07FFFFFFFFFFFFFF`, so 2^59 itself and values below -2^59 too. The code is right; the words are loose | [read] serialization.c 331-387 | A word, if the comment is touched again |
| n2 (note) | the OB151 unit test | It covers a first byte of 0x00 only. The other first bytes of the 9-byte form (0x01-0x0F) are covered by my probe, not by a test | [ran] `tail-byte.txt` | None needed |
| n3 (note) | `review-wave/tail-byte.txt`, tail `20` | A tail of 0 (here `20 00 00`, a 3-byte 0) is accepted as a dimension 0, and nqp's `elems` of the view then dies "Don't know how many elements a C array returned from a library". The same on `kbn-zz`: not this wave's | [ran] | None for this wave |

### Per point of the brief

- **I1, the tail rule.** `tail_integer_length` follows `MVM_serialization_read_int` exactly: top bit set is
  1 byte; otherwise `need = first >> 4` bytes follow, and `need == 0` is the 9-byte form. So "starts the
  9-byte form" is any first byte 0x00-0x0F, not only 0x00, and the code tests `buffer[offset] >> 4 == 0`,
  which is that set. The writer (`MVM_serialization_write_int`) emits a 1-8 byte form whose first byte is
  `(rest << 4) | nybble` with `rest` 1-7, or `0x80 | ...`, so a sound integer never starts with 0x00-0x0F
  unless it needs 9 bytes (`abs_val > 2^59 - 1`); a sound dimension is at most 2^31-1 (5 bytes). The REPR
  data is the last thing in a row (`serialize_stable`), and `stables_row_end` is the next row's data start
  or the end of the STables data, clamped to `cur_read_end`, so a sound tail always ends at or before it.
  A sound dimension is therefore never read as "no tail". The one sound tail that is dropped is m3's (a
  reader whose CArray type has no element size), as intended. Integers are counted in the first pass and
  the second reads exactly one per inlined array with an element size, the same set (the first pass
  counts `inlined && kind == CARRAY`; the second tests the same bits of the location). A partial tail (the
  first k integers fit, the next does not) is no tail at all.
  - What a damaged tail does now [ran] `tail-byte.sh` (kbm-zz's file, pad 1, room 3, tail byte 0x84 = 3,
    replaced): `82` and `1001` (1, in the 1- and 2-byte forms) give elems 1 on all readers; `85` (4) is
    refused "attribute 0 has an inlined array dimension out of range (4)" on all; `00`, `05`, `0f` (the
    9-byte form with 7 bytes left) are refused "Read past end of serialization data buffer" by `kbn-zz`
    and load with elems 3 (the room) on `kbm-c4` and `kbm-zz`. So a damaged 9-byte tail is now a quiet
    fallback to the room, never past it: the trade the record names in 9.5, and the one the review
    proposed.
  - The review's pair [ran] `ob151-sc-rows.txt`: `kbe-zz`'s files at pads 0, 2, 3, 4, 6, 7 are refused by
    `kbn-zz` and load with elems 3 on `kbm-c4` and `kbm-zz`; `kbm-zz`'s files load everywhere with elems 3.
    As in the record.
  - The unit tests (padding 0-7 with and without the tail; a 2-byte 200 cut by the row's end) fail
    before (`unit-dev/unit-before.log`: "Read past end" at padding 1; dimension 200) and are deterministic:
    hand-written rows, no file, no collector timing.
- **m1, the reader's order.** [read] The first pass now allocates nothing: only counts
  (`row_num_inlined_arrays`, `row_has_unsized_array`) and the tail measure; every throw in it is a bare
  `MVM_exception_throw_adhoc`. The second pass re-reads the same bytes (nothing in it can throw: the reads
  and refs were made by the first pass, `inlined_array_elem_size` does not throw). The two checks that need
  the tables (an initialize slot without an STable, a dimension outside its room) run after the last read
  and call `free_read_struct_repr_data` first, which frees all seven blocks the second pass allocated
  (`attribute_locations`, `struct_offsets`, `flattened_stables`, `member_types`, `name_to_index_mapping`,
  `initialize_slots`, the dimensions) and the REPR data. The `MVM_ASSIGN_REF`s of the second pass only
  run barriers on `st`; `st->REPR_data` stays NULL, so the freed block was never seen by the collector.
  The slot index is bounded in the first pass before `flattened_stables[slot]` is read. P1's marks are a
  loop after both checks, then the dimensions are installed (only when non-NULL, so CUnion's shorter REPR
  data is never written past), then `st->REPR_data`: nothing is marked or installed when a check throws.
  The refusal order is unchanged except the one the record names (a slot's range before another slot's
  STable). [ran] `rows-a4-leak/`: the 14 `rows` damages on `kbm-a4` with `detect_leaks=1`, both settings,
  no LeakSanitizer or AddressSanitizer report; `second-member-ref-throw` included. `tail-byte-a4-leak.txt`:
  the dimension refusal after the second pass (`85`) is leak-free on `kbm-a4`; `kbn-a4` leaks 16 bytes on
  each read-past-end form (the old first-pass arrays, m1 again).
- **m2, the cast.** The two integer switches of the P6opaque arm have `case 64: ... break;` and a
  `default` with the existing text "Internal error: unhandled target type", in the same place as the P6int
  arm's and the arm's own `else`. It throws before any allocation, inside `MVMROOT2` as the existing throws
  of this function do. The test makes a P6int type whose STable answers a 24-bit spec, signed and unsigned,
  and fails before (`unit-m2-before.log`: the 8 bytes were read and the box refused). The num switches: m1.
- **m3, the unsized array.** The first pass sets `row_has_unsized_array` for any inlined array whose type
  has no CArray REPR data (or is concrete, or NULL), and then no tail is read: every view takes its room.
  The record's section 6 bullet is now true. The test (an uncomposed and a composed array, tail 4, 2: no
  dimensions; both composed: 4 2) fails before (`unit-m3-before.log`: -1 4).
- **The new tests (`3ed479aca`).** Each child is a fork with hand-written bytes, so they are deterministic.
  P4's struct texts (27 rows plus CPPStruct, CUnion), CArray (7 + 2 sound), MultiDimArray, NativeRef,
  NativeCall body (9) and OB103 (three REPRs, three slots, hints 1, 2, -1) are checked word for word against
  the texts in the code; each also checks that the STable or site is left empty. OB103's fails with
  `4383f9474` reverted (the record; `unit-ob103-before.log`); the text rows came with the texts and have no
  before, as the record says. Only m2 above limits them.
- **E5.** `throw_empty_slot_without_reader` prints `<unknown>` when the description is NULL or not
  concrete, the same word as `resolve_dependencies` (serialization.c 2218). The waste list is then
  `{ NULL, NULL }`, so nothing is freed and nothing leaks. The unit test's three rows expect it and failed
  before (`unit-e5-before.log`: the handle). The KB2 `fresh` row changes only that word (the record).
- **m4, m5, m6.** m4 and m5 are OB152 and OB153 in the register (traces `428ec29`). `q1g.sh` copies
  NativeCall into its work directory and runs with `-I$work_dir/lib`; the run checks `lib/.precomp` before
  and after ("unchanged").
- **The changed row, `variadic-throw`.** Harmless. [ran] `variadic-repeat/`, the case three times on each
  prefix: LeakSanitizer's split of the 8,352-byte blocks (`nativecall_dyncall.c` 912, OB90's call VM) moves
  between direct and indirect, and even the total moves (41,800, 33,448 and 40 bytes), on `kbm-a4` and on
  `kbn-a4` alike. The wave did not touch `nativecall_dyncall.c` or the call path. It is the order of the
  collector and the stack at exit, not a code change.
- **Cheap rows.** [ran] `rows-c4/`: the 14 `rows` damages on `kbm-c4`, both settings: the sound row exit 0
  ("used: a=7"), each damage exit 1 with the record's text (the 11 new ones as in 9.2's table).

### Not checked by the reviewer

- No build: the unit tests were not run (the record's `fix-wave/unit/` and `unit-dev/` logs were read).
- The Raku rows (`run-fix.sh`), the suites, the KB2 `fresh` row and `q1g.sh` were not rerun; only
  `variadic-throw` of the Raku rows.
- `kbm-zz` was not run under the nqp `rows` (only `kbm-c4`, `kbm-a4`); it read the OB151 and tail files.
- No valgrind, no libffi.
- Whether the second pass's `MVM_serialization_read_ref`s can allocate (and so collect) while the REPR data
  holds references the collector does not see: the same as before the wave, not changed by it.
- The other readers (CArray, MultiDimArray, NativeRef, NativeCall) were not reread; their texts were checked
  only against the unit test.

## Task 6, the fix, reviewed 2026-12-09

Reviewer: Opus. Reviewed: MoarVM `3d570cf61` (OB25), `7f2ba3cc4` (OB35), `bf4c75589` (OB42 + OB120),
`56a479c10` (OB24 strike + OB121), `bcf8e4a22` (OB122), read with `git show` (sources at `bcf8e4a22`; the
working tree's `src/` is another agent's); traces `57fd1d0` (`kb-small.md`) and `c0882cb` (the KB2 `first`
amendment). Against the owner's rulings (`kb-small-proposal.md`, "The owner's answers (2026-12-09)") and the
proposal's review above (I1-I6, m1-m10). No build, no edit under `src/`. Probes and outputs:
`ob-repro/KB6-small/review-fix/` (`out/` holds every run named below).

**Verdict: accept.** Each commit does what its ruling says, the two refusal texts word for word, and the
review's findings are applied. No Critical, no Important; six Minor, none blocking. The KB2 amendment is the
right reading, and I found no path by which Rakudo's own module loading meets the refusal (by reading, and
by a probe of augment / BEGIN-time changes / run-time `require` on `kbs-zz`, `kbs-d4` and `kbm-zz`).

### Findings

**Critical:** none. **Important:** none.

**Minor**

- **m1. OB25's retry is inlined at every call site (cold path only).** `MVM_malloc`/`MVM_calloc` retry by
  calling themselves; the compiler inlines that call once more, so each site whose size is not a nonzero
  constant gets a second allocator call and a second panic call. Measured on the stripped libraries
  (objdump, Task 6 as a whole, `kbm-c4` against `kbs-c4`): calls to `MVM_panic_allocation_failed@plt` 1068
  to 1243, to `mi_malloc@plt` 6 to 15, `libmoar.so` 11 397 976 to 11 441 064 bytes. The success path is
  unchanged by reading (the new code sits under the existing `if (!ptr)`), and the wrappers stayed inline
  (the panic sites grew rather than collapsed). If code size matters, a `MVM_NO_INLINE` cold helper for the
  zero-size retry keeps every site as before. Optional.
- **m2. The refusal pass reads another context's slots without its mutex** (`kb-small.md` 6 says so for a
  slot filled concurrently). Two more consequences, both needing two threads mutating one context while a
  unit that repossesses from it loads (nqp only, the class of OB76): a concurrent `MVM_sc_set_object` that
  grows `root_objects` (`MVM_recalloc`) can leave the pass reading the freed array, as
  `MVM_sc_get_object`'s fast path can today; and a `nqp::scsetobj` of a young object between the pass and
  `repossess` (the STable loop can block in a demand, which opens that window) gets past the refusal, and a
  Debug build then aborts on the new assertion. Read only. No change asked; one sentence in the record.
- **m3. A dependency's slot can hold a young parameterization** (read). The lazy demand installs the
  parameterization `MVM_6model_parametric_try_find_parameterization` finds (`serialization.c` 3393-3407),
  which can be a type the program made at run time; a later unit that repossesses that slot would now be
  refused or not by timing. Not reachable from Rakudo as far as I could make it: Rakudo refuses to
  precompile a module that changes another module's parameterization at BEGIN ("Serialization error:
  parameterized type to intern not in current SC", `review-fix/rakudo-augment/lib/KB6P.rakumod`, the same on
  `kbm-zz`, `kbs-zz`, `kbs-d4`); and an STable row of such a type was refused before too ("STable conflict",
  the found STable not being the dependency's). Record only.
- **m4. "Exit handler result" is a snapshot text the owner did not see word for word.** It is harmless: the
  snapshot interns description strings, the format is unchanged, a reader shows the text as it is; it sits
  beside "Dynamic lexical cache name" in the same item, and the review's m7 proposed exactly this text, which
  the rulings' last line ("The review's findings ... are applied by the implementer") covers. Mention it to
  the owner as a fact; no change.
- **m5. `kb-small.md` 4 and 6 are out of date after `c0882cb`.** They say the KB2 program was not edited and
  leave the amendment to the owner or controller; `c0882cb` amended `first/use-first.nqp` (two
  `nqp::force_gc()`), and the KB2 `first` rows in `kb-small-raw/fix/kb2/` are the unamended program's. One
  line in the record.
- **m6. OB171 (the panic names 0 bytes for a wrapping product)** is entered; agreed it is misleading only
  and outside W2'.

### Per point of the brief

1. **W2' (`3d570cf61`).** Exactly the ruling: `MVM_malloc` retries `MVM_malloc(1)` only when the allocator
   gave NULL and `size == 0`; `MVM_calloc` retries `MVM_calloc(1, 1)` only on NULL with
   `num == 0 || size == 0` and never tests the product (I1: `MVM_calloc(2**63, 2)` still panics, the unit
   test checks it in a forked child, both sides); `MVM_realloc` and `MVM_recalloc` ask for
   `size ? size : 1` and panic on any NULL; `recalloc` still zeroes only `size > old_size`. Zig callers: the
   unit test calls each wrapper as the C compiler compiles it (new probes in `layout_probe.c`) and as
   translate-c translates it (`c.MVM_*`), with `doNotOptimizeAway` on the result (the record's LLVM note);
   the record's grep finds no Zig caller that discards a result. Cost: none on the success path of malloc
   and calloc (read), one select per realloc as ruled; code size m1. The shim rows rerun **[ran]**
   (`out/shim/`): `kbs-nb` panics at start-up in all four programs ("could not allocate 0 bytes", 1 NULL
   given), `kbs-nm` runs all four (1269 to 5788 NULLs absorbed).
2. **OB35 (`7f2ba3cc4`).** `ALIGNOF` is `_Alignof` under `__GNUC__` or C11; the HAVE_ALIGNOF and MSVC
   branches are unchanged, the null-pointer form stays for other compilers. The eleven checked types are
   exactly the eleven `src/` applies `ALIGNOF` to (`git grep` at `bcf8e4a22`: `void *` (23 with `void*`),
   `MVMObject *`, `MVMint64/32/16/8`, `MVMnum64/32`, `AO_t`, `MVMNativeCallBody`, `MVMP6bigintBody`).
   Values unchanged: each `_Static_assert` compares `_Alignof(t)` with the padding before `t` in a named
   struct (the old macro's value, without the undefined behaviour), so a build where they differ fails;
   `src/moar.c` is in `build/sources.list`, so every GCC/Clang/zig cc build compiles them (not MSVC, whose
   branch did not change). The unit test adds `@alignOf` against the same probes.
3. **Snapshots (`bf4c75589`).** Line by line against `gc_mark`: SpeshCandidate's `describe_refs` follows
   its `gc_mark` (type tuple `type` and `decont_type` for `i < cs->flag_count` when `type_tuple` is set;
   spesh slots; inlines' `sf`), now named in the REPR table (it was NULL, so the snapshot used `gc_mark`
   without texts); StaticFrameSpesh's follows its `gc_mark` (statistics; the guard through
   `MVM_spesh_arg_guard_gc_describe`, whose STABLE_CONC/STABLE_TYPE cases are `gc_mark`'s, by index as m6
   allowed; each candidate). The frame item now matches `MVM_gc_root_add_frame_roots_to_worklist` for
   `spesh_cand` and `extra->exit_handler_result` (roots.c 420, 427); NULLs are skipped by
   `MVM_profile_heap_add_collectable_rel_const_cstr`. Labels: the owner's three, word for word, and m4.
   The snapshot is taken with the world stopped, so the guard and candidate arrays the specialiser swaps
   are stable while described.
4. **OB121 (`56a479c10`).** `refuse_young_repossession_targets` runs after `collect_param_interns` and
   before the STable loop, so before any `repossess` or demand-time install (I2); a refusal goes through
   `fail_deserialize` (the reader removed, the gen2 counter restored by the unwinder entry). It covers
   object rows (`root_objects[orig_idx]`) and STable rows (`root_stables[orig_idx]`) (I3); rows it cannot
   place (dependency 0, an index out of range, an empty slot) are left to `repossess` and the demand, which
   allocates old. Texts word for word: "Object repossession slot %u targets an object that is not in the old
   generation", "STable repossession slot %u targets an STable that is not in the old generation". Unlocked
   reads: m2; the pass itself neither allocates nor blocks, so no collection runs during it on this thread
   and an object seen old stays old. Deterministic tests **[ran]** (`out/ob121/`, `out/ob121-repeat/`):
   on `kbs-c4`, `kbs-a4`, `kbs-d4`, `kbs-zz` the young object and young STable rows are refused with the
   texts and the slot keeps the fresh box untouched, the old rows load; repeated 8 times on c4, zz and d4:
   24/24 refused, 24/24 loaded, no ASan report.
5. **The Debug assertion (m9 of the proposal's review).** Compiled into `kbs-d4` only (the expression text
   is in its `libmoar.so`, not in c4's or zz's). By reading, every object `deserialize_object` gets is a
   stub allocated with `allocate_in_gen2` raised or a repossessed original the pass found old; the only way
   past it is m2's concurrent misuse. Not hit **[ran]**: the ob121 rows on `kbs-d4`, nqp's
   `t/serialization/*.t` and `t/moar/*.t` on `kbs-d4` and `kbs-a4` (20 files each, 2770 ok, no not ok, no
   assertion, no sanitizer report; `out/nqp-tests/`), and the Rakudo probe on `kbs-d4`.
6. **OB122 (`bcf8e4a22`).** `MVM_ASSIGN_REF(tc, &(root->header), body->fates, ...)` is the barrier every
   other reader uses; still needed under ruling B (a reference, not a repossession, can lead to a young
   object a program put into another context). The test reads a row whose fates are a young object into an
   NFA allocated old and checks `MVM_CF_IN_GEN2_ROOT_LIST`; the record shows it failing without the change.
   NativeCall's three stores are `MVM_ASSIGN_REF` since `09c79e33e` (read).
7. **The KB2 `first` amendment (traces `c0882cb`): the right reading.** The program makes a fresh P6opaque
   type into a hand-made context and loads a unit that repossesses its STable: OB121's STable case, which
   ruling B refuses by design. Its subject is P9's first layout, which needs an old target; two
   `nqp::force_gc()` promote the type (a nursery object is promoted on its second survival). **[ran]**
   (`review-fix/kb2-first.sh`, `out/kb2-first/`): the program before the amendment on `kbs-c4` and
   `kbs-a4` gives "refused: STable repossession slot 0 targets an STable that is not in the old
   generation" in both settings; the amended program gives, on `kbs-c4`, `kbs-a4` and `kbm-c4`, the old
   output line for line ("loaded without an exception", 200 of 200 read back).
8. **Ruling B's timing and Rakudo.** By reading: a repossession target is a slot of a dependency context,
   found by handle among loaded contexts; Rakudo fills such slots only through the reader (old: every
   reader entry raises `allocate_in_gen2`), and the core SC `__6MODEL_CORE__` is built during bootstrap
   under `allocate_in_gen2` (`moar.c` 257-574). Rakudo and nqp call `nqp::scsetobj` only on the context
   they are compiling (`HLL::World` `add_object`, RakuAST `ensure-sc`, the regex compiler's label arrays),
   which no precompiled unit can name as a dependency. The one young source I found is m3, which Rakudo's
   serializer refuses earlier. **[ran]** `review-fix/rakudo-augment/` (modules copied to a temporary
   directory, so the precompilations are made there): augment of a module's class twice (by two modules),
   augment of `Str` and `Int`, a store into another module's `our` hash at BEGIN, with fresh objects made
   at BEGIN before each `use`, and a run-time `require` of a fifth repossessing module after fresh
   allocations; first run (precompile and load) and second (load) on `kbs-zz`, `kbs-d4` and `kbm-zz`: all
   load, every augmented method is there, no refusal text. Rakudo tests **[ran]** in a temporary copy
   (`review-fix/rakudo-tests.sh`, `t/packages` and `lib/` copied without `.precomp`, `-Ilib`), on `kbs-zz`:
   `t/02-rakudo/` `begin-time-eval-own-export`, `begin-method-before-compose`, `16-begin-time-eval`,
   `19-begin-time-eval-sub`, `21-begin-time-eval-context`, `18-pseudostash`, `99-misc`,
   `begin-time-method-call`: exit 0 each, no "old generation" line; one `not ok` in `99-misc` is a TODO
   (".from-posix-nanos vs .from-posix"), the same on `kbm-zz`.

### Not checked by the reviewer

No build, so the unit tests (including the translate-c side and the safe build's OB35 trap) were not
rerun; the record's logs were read. The `ob42-snapshot` row was not rerun. No `-Dmimalloc=false` C-REPR
pair (the record's `kbs-nm` is default REPRs). No 32-bit or pre-GCC-8 build for OB35. No instruction counts
(m1 is call-site counts on stripped libraries). No full nqp or Rakudo suite, no roast (in particular not
roast's `augment` tests), no valgrind. m2 and m3 not reproduced. Rakudo's CompUnit code between loads
(how much it allocates in the nursery) was not measured; the conclusion of point 8 does not depend on it.

## Task 5, the fix, reviewed 2026-12-09

Reviewer: Opus. Reviewed: MoarVM `01e2f2f7a..5faf1b3b6`, twelve commits (`8c0728fcd` OB111/OB113, `6a87528d8`
OB33, `4132b9f5a` OB60, `7f7bbaea8` OB46, `3d3e24aaf` OB31, `17873bb99` OB32, `b65a073ba` OB23/OB117,
`769c141bd` D9, `5ca80115c` OB29, `a4c6e3718` OB56, `d35bbc898` OB63, `5faf1b3b6` OB110), read with
`git show` (sources at `5faf1b3b6`; the working tree's `src/` is another agent's), against
`kb-spesh-proposal.md` (P1-P12 and "The owner's answers (2026-12-09)") and the record `kb-spesh.md`. No build,
no edit under `src/`. Probes and outputs: `ob-repro/KB5-spesh/review-fix/`.

**Verdict: accept with fixes.** Every commit does what its ruling says; the texts are the ruled ones; the
rows give the interpreter's results on `kbj-c4`, `kbj-a4` and `kbj-d4`. One Important: OB56's fix still lets
one thread walk another thread's chain when two threads throw the same exception object for the first
time at once, and that is the cause of OB181 (found, below). Five Minor, record only.

### Findings

**Critical:** none.

**Important**

- **I1. OB56: `run_handler` walks `ex->body.origin`, not the frame its own throw set; OB181 is that race.**
  `MVM_exception_throwobj` tests `!ex->body.origin` and sets it with no atomic (exceptions.c 816-819).
  `run_handler` then reads `body.origin` again (406). Say two threads throw one exception object for the
  first time at once. Both see NULL, both set the origin, both walk, and one of them walks the other
  thread's chain. Two `MVM_frame_extra` calls on one frame both see NULL, both `calloc`, and one block is
  lost. Rakudo does this: `Channel.fail` stores one exception, every `receive` rethrows it, and
  `Exception.rethrow` makes `$!ex` lazily, with no lock. **[ran]** (`run-ob181.sh`, `run-ob181-parts.sh`,
  `out-ob181*.txt`, on `kbj-a4` with the runner of `kba-zz`):
  - no leak in any of these: one thread throwing 20,000 times; four `Thread.start` threads throwing;
    four pool threads throwing; the channel test's `close`/`poll`, `close`/`receive` and `fail`/`poll`
    parts; the `await` part;
  - `fail`/`receive` with four threads: a leak 5 of 5 runs (17 to 37 blocks), always the stack of the
    record (`MVM_frame_extra` <- `run_handler` 408 <- `MVM_exception_throwobj` 822);
  - the same part with one thread: no leak, 3 of 3 runs;
  - on `kbs-a4` (before the fix): `fail`/`receive` with four threads SEGVs 2 of 2 runs; with one thread it
    is clean.

  So OB181 is not caused by Task 5. It is what is left of OB56: before the fix every rethrow walked (crash,
  2,326 blocks), and now only this race does. The comment "it runs on the thread that runs the whole
  chain" is not true under the race. Writes into another thread's frames remain, at a lower rate. I saw
  no fault (0 of 10 Debug, 0 of 10 + 5 AddressSanitizer). **Fix**, within Q1 (b): pass `run_handler` the
  frame this throw set (`tc->cur_frame` at 817, the new exception's origin in
  `MVM_exception_throw_adhoc_free_va`, NULL for `throwcat`/`throwpayload` and for a rethrow) instead of a
  flag, and walk from that frame. Each thread then walks only its own chain. Optional: a CAS on `origin`,
  so that only one throw counts as the first. A test: `ob181-parts.raku fail-receive` under
  LeakSanitizer, 0 blocks in 5 of 5 runs.

**Minor**

- **m1. `MVM_coerce_u_s` writes its value as signed** (the implementer's question 5: yes, a bug). coerce.c 199
  calls `i64toa_jeaiii` where it should call `u64toa_jeaiii`, so 2^64-1 gives "-1" and 2^63 gives
  "-9223372036854775808". The buffer is sized for the unsigned form and the sign fits, so nothing
  overflows. The refusal text also uses `PRId64`. **[ran]** `coerce-us.nqp` (`out-coerce-us.txt`): the same
  on `kbj-c4` and `kbj-zz`, with and without the specialiser. Upstream `origin/main` has the same line.
  This is a C bug from before Task 5, in no Zig twin. It is reached by `nqp::coerce_us`, by the JIT's
  `coerce_us`, by OB32's `dispatch_s` translation, and by Rakudo's `uintarray.unique`/`.repeated`. Those
  two use the text only as a hash key, which stays one-to-one, so their results do not change. New
  candidate for the register. The fix is one word.
- **m2. `elems` of a type object whose type the specialiser knows gives 0, not the interpreter's
  refusal.** The VMArray REPR's spesh hook rewrites `elems` into `sp_get_i64` at the body's offset when the
  type is known, without asking for concreteness: VMArray.c, and its Zig twin `vmarray/spesh.zig` 52-63,
  called from `optimize_repr_op` (optimize.c 960-970). A hot routine always given the same VMArray type
  object is guarded as a type object, and its `elems` reads past the object. **[ran]**
  `elems-typeobj-hot.nqp` (`out-elems-typeobj-hot.txt`): the interpreter refuses 200,000 of 200,000;
  blocking, nojit and expr refuse 949 and then return 0 199,051 times. The same on `kbj-c4`, `kbj-zz`,
  `kbj-a4` (no sanitizer report) and on `kbs-c4`/`kbs-zz` before. The spesh log shows
  `sp_get_i64 ... litui16(24) # specialized from elems on VMArray`. This is outside OB23's ruling, which
  covers the JIT's calls. It was there before Task 5. Now that it is found, the owner's rule applies to the
  Zig twin too: fix it in the C and in the Zig alike, or record it. New candidate; nqp only by reading.
- **m3. A dispatch result into a str register: the interpreter refuses, specialised code converts**
  (question 3, read). `MVM_args_set_dispatch_result_uint` has no `MVM_RETURN_STR` arm and throws OB118's
  "from int NYI". The new translation (spesh/disp.c) emits `coerce_us`, which also has m1's sign. The int
  arm has the same split from before (`coerce_is` against the same refusal); the uint arm copies it. Above
  2^63, the obj (`autobox_uint`), num (`(MVMnum64)` of the unsigned value, `coerce_un`), int and uint
  (`set`, the same bits) paths agree with the interpreter. **[ran]** `ob32-contexts.nqp`
  (`out-ob32-contexts.txt`): from nqp every context goes through the object path (`nqp::dispatch` is
  compiled as `dispatch_o`) and gives -1, the bits of a signed `BOOTInt`. The interpreter, blocking and
  nojit agree, on `kbj-c4` and `kbj-zz`. A Raku probe was not completed. Record only.
- **m4. The record's OB181 paragraphs** (`kb-spesh.md` 4, 6.2, 6.4) say "cause not looked into". I1 gives
  the cause. Replace them with it when I1 is fixed.
- **m5. `tools/update_ops.raku` rewrites the untracked `tools/lib/MAST/Ops.rakumod`.** It is untracked
  and not committed, as ruled; the implementer restored it. A later run of the tool will rewrite it again.
  Fact only.

### The implementer's questions

1. **`elems`/`existskey` templates calling `MVM_repr_elems`/`MVM_repr_exists_key`: equivalent, acceptable.**
   The call does what the guarded template would do: the same check and the same REPR call. **[ran]** gdb
   disassembly on `kbj-c4`: each function is `testb $1,0xc(%rsi); jne` and then a tail `jmp *%rax` to the
   REPR. The extra cost is one direct call, with no extra frame. The lego JIT already compiles these ops so,
   and the `existspos` template does the same. Q5 (ii) asked for the refusal in the expression JIT, and
   it is there.
2. **OB29's extra condition (P6int/P6num width final): sound, and it costs nothing seen.** It only keeps
   pairs. Deserialized P6int/P6num types count as composed (P6int.c and P6num.c `deserialize_repr_data`,
   and the Zig twins, `p6/int.zig` 470), so every type from the settings keeps its elimination. A box type
   not yet composed can still be composed narrower (the same reason as OB46), so the condition is right.
   The P6opaque path needs no such test: P6opaque's compose marks its flattened attribute types used
   (P6opaque.c 1052, 1386). P6opaque's `set_uint`/`get_uint` fall back to the int slot with the slot's
   `set_uint`/`get_uint`, so the uint rule is right for Rakudo's `Int` (P6bigint).
3. See m3.
4. See I1: the comment is wrong under the race; OB181 is found, and it was there before Task 5.
5. See m1: a bug, in `MVM_coerce_u_s`.
6. **No detected bug reproduced on purpose in Zig.** No Zig twin is edited, and none needed to be.
   - `p6/int.zig` emits `sp_fastbox_u_ic` as P6int.c does, and its offset/size writes are `@bitCast`
     into the union, so they are correct under `uint16`.
   - The int cache (`intcache.zig`) is called with values 0 to 14, in range.
   - Zig P6int/P6num `composed` is asserted at the C layout's offsets (`p6/int.zig` 83-87, `p6/num.zig`
     82-85).
   - The Zig VMArray's REPR functions are behind the new C checks. Its JIT fast paths are taken only for a
     concrete object (graph.c 760, 2406, 2465).
   - Nothing in `src/zig` reads one of the changed operands.

   The one twin that carries a bug is m2's `elems` rewrite. It copies the C and was not known before this
   review.
7. **The regenerated and generated files are consistent.**
   - `ops.c` differs from its parent in exactly the 57 operand-flag lines of the 57 `oplist` lines.
   - A script compared every op's `int16`/`uint16` counts between `oplist` and `ops.c`: no mismatch for
     any `sp_` op. The only differences were my parser's, on register kinds.
   - `ops.h` and `oplabels.h` are unchanged. The new `MVMDispOpcodeResultValueUint` is in the same place
     in the enum (program.h) and in the label table (labels.h); a diff of the two orders is empty.
   - Every consumer of operands handles `MVM_operand_uint16`: codegen.c, graph.c, dump.c, expr.c,
     bytecodedump.c.
   - No `int16` offset read is left in emit.dasc. The remaining `lit_i16` reads are spesh slots and the
     cache index.
   - `tools/lib/MAST/Ops.rakumod` is not committed (still `??`).
8. **The intermediate commits, by reading: each one builds alone.**
   - `autobox_uint` is defined before `8c0728fcd` uses it.
   - The P6int/P6num REPR data headers come through `moar.h`.
   - `p6opaque_test.zig` at `3d3e24aaf` does not name `MVM_p6opaque_box_keeps_value`; its test comes with
     the function in `5ca80115c`.
   - `reprconv_test.zig` at `b65a073ba` has no D9 test yet; `769c141bd` adds it.
   - No commit after `b65a073ba` changes `core_templates.expr`.

   Not built.

### Rows **[ran]**

`ob-repro/KB5-spesh/run.sh` (all KB5 nqp cases, every setting):
- `kbj-c4` and `kbj-d4` (`review-fix/rows/`): 100 rows each. `kbj-c4` matches the record's after-run
  (`kb-spesh-raw/fix/after/kb5`) row for row. `kbj-d4` (Debug, no row run in the record) matches `kbj-c4`
  row for row. No assertion, no oops. The only non-zero exits are `ob31`'s ruled refusal.
- `kbj-a4` with `kba-zz`'s nqp (`review-fix/rows-asan/`): 100 rows, the same as the record's, and no
  sanitizer report.

### Not checked by the reviewer

- No build: no unit tests, no safe build. I1's fix is proposed, not tried.
- No suites, no roast, no valgrind (OB60), no instruction counts (E3).
- The Raku rows and KB3's rows were not rerun; the record's outputs were read.
- `kbj-zz` rows were not rerun beyond the probes above.
- OB56's instrumented counters (E2) were not run.
- m2 was not tried from Raku. m3's num and str translations were read, not run.
- I1's mechanism rests on the one-thread/four-thread split and on reading (`calloc` race in
  `MVM_frame_extra`). It was not traced with an instrumented build.

## The follow-up wave, reviewed 2026-12-09

Reviewer: Opus. Reviewed: MoarVM `fb1712ed7..3b7c7aca3`, four commits (`bf75537bf` P3's num switches,
`670251bf2` the leak test, `c294d9bb7` OB25's cold path, `3b7c7aca3` OB56/OB181), read with `git show` (sources
at `3b7c7aca3`: `exceptions.c`, `alloc.h`, `nativecall.c`, `wb.h`, `wb.c`, `collect.c`), against the findings
they answer ("Task 4, the fix wave" m1 and m2, "Task 6, the fix" m1, "Task 5, the fix" I1), the rulings (P3,
W2', Q1 (b)) and the records (`kb-small.md` "Follow-up after the reviews", `kb-spesh.md` "After the review",
`kb-small-raw/followup/`, `kb-spesh-raw/followup/`). No build, no edit under `src/`. Probes and outputs:
`ob-repro/KB5-spesh/review-followup/`.

**Verdict: accept.** Each commit does what its finding asked, within its ruling. No Critical, no Important;
one Minor (a sentence of the record and the commit message), five notes. OB181 is gone on `kbf-a4` (17 of 17
runs of the parts clean, against a control of 2 of 2 leaking on `kbj-a4`), and the backtraces of the
single-thread cases are the same as before Task 5.

### Findings

**Critical:** none. **Important:** none.

**Minor**

- **m1. A throw that loses the swap does more than put the exception in the remembered set.** `throwobj`
  calls `MVM_gc_write_barrier` before `MVM_trycas`. When the exception is old and the frame young, that is
  `MVM_gc_write_barrier_hit_by` (wb.c 14-18), which also sets `MVM_CF_REF_FROM_GEN2` on the *referenced*
  object, the loser's own current frame. At the next nursery collection that frame is promoted to gen2
  directly (collect.c 253-257; `collect.zig` 477 the same), though nothing old refers to it. The commit
  message and `kb-spesh.md` ("at most the exception sits in the remembered set once more") leave that out.
  It is harmless: it happens only in the race, and the frame is freed by the next full collection. **[read]**
  Either fix the sentence, or call the barrier only when the swap wins, after it. Nothing on this thread can
  reach a safepoint between the swap and the barrier, so no collection can see the store first. The order
  of `MVM_ASSIGN_REF` is not needed here.

**Notes**

- **n1. The `MVM_GC_DEBUG` checks of `MVM_ASSIGN_REF` are not on the new path** (wb.h 23-31: the panic for
  an `owner == 0` referent, `MVM_ASSERT_NOT_FROMSPACE`). The frame was forced to the heap at the top of
  `throwobj` and `tc->cur_frame` is read again at 828, so neither check would fire. Only a debugging aid is
  lost. **[read]** Optional: `MVM_ASSERT_NOT_FROMSPACE(tc, cur_frame)` before the barrier.
- **n2. The winner writes `throw_address` after the swap.** A loser whose handler reads the backtrace at once
  can see the origin set and `throw_address` still NULL. The backtrace's top line is then wrong
  (`MVM_exception_backtrace_line` resolves an offset from NULL). No fault: the annotation lookup is bounded.
  Before, both threads wrote both fields with no atomic, origin first, so the window was there already and
  is not wider. **[read]** Record only.
- **n3. The MSVC fallback of `MVM_ALLOC_COLD` is empty.** Under `/LTCG` MSVC may inline the helpers again.
  The meaning does not change, only the code size. `__declspec(noinline)` would have to go before the
  declarator, so a second macro would be needed. **[read]** Record only.
- **n4. Under spesh, a hot `die` loses its inlined subs from the backtrace, on every prefix.**
  `backtrace.raku`'s loop gives the full `inner-die middle-die outer-die` chain 20,000 of 20,000 times with
  spesh off. With spesh on it gives it 198 to 202 times. After that the chain is `die:252 die:252 :5 :5
  <unit>:6` (`out-backtrace-late.txt`). The counts are the same on `kbs-c4` (before Task 5), `kbj-c4`,
  `kbf-c4` and `kbf-zz` (`out-backtrace.txt`), so this wave did not cause it, nor did Task 5. **[ran]** It may
  be upstream's long-standing handling of inlined frames in backtraces; I did not look into it. A candidate
  for the register, if the owner wants it.
- **n5. The test's `slots_without_stable` block (64 KB from `page_allocator`) is never freed.** The leak
  measure is taken inside the child, so it does not see this block. Trivial.

### Per point of the brief

- **OB56 / OB181 (`3b7c7aca3`).**
  - *The swap.* `MVM_trycas` is `AO_compare_and_swap_full` (moar.h 162/164), which is a full barrier. The
    test before it (`!ex->body.origin`) is a plain read, but it only filters: a stale NULL leads to a failed
    swap, and a non-NULL value is never stale, because the origin is never cleared on this path. Only the
    winner sets `throw_address` and gets `walk_from = cur_frame`. The barrier: see m1 and n1.
  - *Every caller of `run_handler`* (there are four, `git grep`):
    - `throwcat` and `throwpayload` pass NULL. They never set an origin, before or now; the lexotic return
      is `throwcat`'s `MVM_EX_CAT_RETURN`, and its exception, if any, is made inside `run_handler` with no
      origin.
    - `throwobj` passes its own frame, and only when it wins the swap. A rethrow (the `rethrow` op, a Raku
      `.rethrow`, a channel's or a promise's stored exception) finds the origin set and passes NULL.
    - `throw_adhoc_free_va` passes `ex->body.origin` of the exception it has just made: `tc->cur_frame`, or
      NULL when there is no frame. No other thread can have that object yet.

    `MVM_exception_resume` reads the origin as its target and walks nothing (`in_caller_chain` refuses
    another thread's frame). `invoke_lexical_handler_hll_error` and the panics return before any origin is
    set, as before. `MVMContext.c` 277's walk is not an exception path and is unchanged.
  - *Can thread B walk an origin thread A set?* No. A walk starts only at `walk_from`, which is always the
    walking thread's own `tc->cur_frame`: in `throwobj` the frame it swapped in, in the ad hoc path the
    frame of an exception no other thread has seen. The `caller` chain of a thread's current frame is that
    thread's own. A continuation taken on A and invoked on B is spliced into B's chain and run by B, so it
    is B's from then on. Nothing allocates between the choice of `walk_from` and the walk, so the frame
    cannot move. In the ad hoc path, `search_for_handler_from` sits between the two, as it did before Task 5,
    when `run_handler` read `ex->body.origin` at the same point.
  - *Runs* **[ran]**, with `kba-zz`'s `rakudo-m`:
    - `review-fix/run-ob181-parts.sh` on `kbf-a4` (`out-ob181-parts-kbf-a4.txt`): `fail-receive` 10 of 10,
      `fail-receive-1` 3 of 3, `close-await` 2 of 2, and `close-receive`, `fail-poll`, `close-poll` once
      each. All exit 0, with 0 leak records.
    - The control on `kbj-a4` (`out-ob181-parts-kbj-a4-control.txt`): `fail-receive` exit 1 in 2 of 2 runs,
      27 and 54 blocks, at the record's stack (`MVM_frame_extra` <- `run_handler` 408 <-
      `MVM_exception_throwobj` 822).
    - `kb-spesh-raw/ob56/run-ob56.sh` (`ob56/runs.tsv`): 3 runs on `kbf-a4` and 2 on `kbf-d4` (the Rakudo
      checkout's `rakudo-m`). All exit 0, `ok 10`, and no sanitizer, oops or panic line in any output. The
      runs wrote nothing into the Rakudo checkout's `lib/.precomp` (no file there newer than the runs).

    So the OB181 test fails before the fix and passes after it.
  - *Backtraces* **[ran]** (`run-backtrace.sh`, `backtrace.raku`, `backtrace.nqp`; `out-backtrace.txt`):
    - The cases: a `die` three subs deep, a VM ad hoc throw (`atpos` on a hash) two subs deep, and a
      `.rethrow` from a `CATCH` two frames up. Each backtrace is read after the throwing frames have
      returned. The nqp program adds `nqp::rethrow` of a caught exception.
    - The prefixes: `kbf-c4`, `kbf-zz`, `kbj-c4` (Task 5, before this commit) and `kbs-c4` (before Task 5,
      when every throw walked), each with spesh on and off.
    - The result: the frames and the lines are identical on all four prefixes. The rethrow keeps the first
      throw's chain plus the `CATCH`'s frames, and the nqp rethrow keeps `inner middle`. The one difference
      is spesh on against spesh off, and it is the same on all four (n4).
  - *Zig.* The Zig port has no twin of `run_handler`, `throwobj`, `throw_adhoc`, the walk or `MVM_frame_extra`
    (`git grep` in `src/zig`: no `origin`, no `caller_info_needed`; `roots.zig` 571 only marks
    `frame.extra`). The write barrier and the promotion are Zig under `-Dzig-gc` and behave as the C does
    (m1 applies to both alike). So no detected bug is left in a Zig twin.
- **OB25's cold path (`c294d9bb7`).**
  - *W2'.* The helpers do exactly what the inline code did. `MVM_malloc_after_null(0)` returns
    `MVM_malloc(1)`, and a NULL from that comes back with 1 and panics with 1. `MVM_calloc_after_null` tests
    `num == 0 || size == 0`, never the product, and retries `MVM_calloc(1, 1)`. Any other request panics
    with `size` or `num * size`, as before (OB171 is unchanged). `MVM_realloc` and `MVM_recalloc` are
    untouched. Both helpers end in a `MVM_NO_RETURN` call, so falling off the end raises no warning.
  - *Names.* `MVM_malloc_after_null` and `MVM_calloc_after_null` are `MVM_PUBLIC` and follow
    `MVM_panic_allocation_failed` beside them, so they fit MoarVM's naming. Zig reaches them through the
    translate-c'd wrappers, and the record's unit runs cover both sides.
  - *Success path* **[ran]** (objdump of `kbf-c4`, three sites sampled). The helper call follows the
    `test`/`jne` after `_mi_malloc_generic`, which is mimalloc's slow path. The inlined fast path never
    returns NULL, so the success path is as before.
  - *Why 401 + 928 exceeds the 1068 of before Task 6* **[ran]** (`failure-blocks.awk`,
    `out-failure-blocks.txt`). The answer is tail merging.
    - In `kbm-c4`, 142 of the panic blocks are each entered by two or more branches (up to 39), and 477
      branches go into a block another site shares.
    - `MVM_panic_allocation_failed` does not return, so the compiler can share one `mov`/`call` block
      among every site of one function that panics with the same register.
    - The helpers return a value to their own site, so their blocks cannot be shared: in `kbf-c4` none of
      the 928 helper calls is shared.
    - The 401 panic calls that are left (realloc's, recalloc's and the direct callers) are still merged: 123
      shared blocks, 561 branches.

    So the count of call instructions overstates the cost against `kbm-c4`. Every extra block sits in a
    cold region, and the library is 20 KB smaller than Task 6's.
- **P3's num switches (`bf75537bf`).**
  - Both num switches (the P6opaque arm at 1110-1119 and the P6num arm at 1178-1187) now have
    `case 64: ...; break;` and a `default` with the existing "Internal error: unhandled target type".
    That is the same text and place as the integer switches, and every `switch` of the cast now has such
    a `default` (a grep finds no `case 64:` next to a `default:` left).
  - The throw comes before any allocation, inside the `MVMROOT2` as the other throws are.
  - NativeCall is C in every selection; there is no Zig twin.
  - The test fails before the fix in both arms (`kb-small-raw/followup/unit-dev/item1-before-default.log`:
    "arm P6opaque", "arm P6num") and passes after it. It is deterministic: a forked child and hand-made
    STables.
- **The leak test (`670251bf2`).**
  - The initialize-slot case now has 8,000 classes and 8,000 initialize slots, so a missed free shows as
    16 bytes × 8,000 = 128 KiB for the name map and 4 bytes × 8,000 = 32 KiB for the slots. Those are
    exactly the logs' 131,168 and 32,864 bytes (`item2-no-map-free.log`, `item2-no-slots-free.log`).
  - The old test passes with both frees taken out (`item2-old-test-no-both-frees.log`). So the test fails
    without the fix, and the old one did not.
  - The other four cases are unchanged. See n5.

### Not checked by the reviewer

- No build, so no unit test was rerun (the record's logs were read). No suite, no roast, no valgrind.
- No instrumented two-thread race of the swap beyond the Raku programs. The ASan runs cannot show that the
  loser's `REF_FROM_GEN2` promotion (m1) happens; that is by reading.
- Cross-thread reads of another thread's frames by a backtrace of a shared exception (reads only, as before
  Task 5) were not probed.
- `kbf-nm` was not run (the record's shim rows were read). No MSVC build (n3).
- The cause of n4 was not looked into.

## The last wave and Task 7, reviewed 2026-12-09

Reviewed: `0602263cd` (OB182), `ee7efb9a4` (OB183), `1d24998c6` (OB189, OB183's siblings), `619ec4a51` (OB188),
and Task 7's `d47a6874e` (OB27) and `14690dead` (OB15b), read with `git show` at `619ec4a51`. Records read:
`kb-last-wave.md`, `kb-task7.md` and their raw directories. The prefixes `kbw2-c4`, `kbw2-zz`, `kbw2-a4` (at
`619ec4a51`) and `kbo-c4`, `kb7-zz` (before) were run only, never built. Probes and outputs are in
`ob-repro/KB-last-wave/review/`.

**Verdict: accept.** There is no blocking or important finding. There are two nits and three observations.

### Findings

- **n1 (nit). Stale C line references in the P6 Zig twins' doc comments.** `p6/int.zig` cites "P6int.c 314-336
  and 337-359" for the unbox rewrite, "254-361" for `spesh` and "257-285 and 286-313" for the box rewrite.
  `p6/num.zig` cites "P6num.c 193-248" for `spesh`. At `619ec4a51`, P6int's `spesh` is lines 288-399 (`unbox_i`
  at 348, `unbox_u` at 373) and P6num's starts at 229 (`unbox_n` at 266). The drift is older than this
  wave, but `1d24998c6` edited these same doc blocks. In the same commit, `shared.zig` (348-371, 373-396,
  266-284, 102-120) and `str.zig` (72-123) were updated and are right. `vmarray/spesh.zig`'s new references
  (1722-1763, 1810, 1835, 1856-1896) are right [read].
- **n2 (nit). OB188's refusal says "Internal error" for what is a damaged file.** The record already says so
  under "Unsure". The text is the get's own, so the two paths agree. Whether the reader should refuse the row
  is the owner's question, and it is already open in the OB188 row.
- **o1 (observation, Rakudo, not MoarVM). `uintarray.join` and `.Str` still print 2**64-1 as `-1`.** Rakudo's
  `src/core.c/native_array.rakumod:2060-2066` boxes `nqp::atpos_u` with `nqp::p6box_i`. After OB182,
  `nqp::coerce_us` and `"$u"` are right, but `my uint @a = 2**64-1, 2**63; @a.Str` gives
  `-1 -9223372036854775808` on `kbo-c4`, `kbw2-c4` and `kbw2-zz` alike [ran, `raku-coerce-us.txt`]. This is
  another path besides the `.unique`/`.repeated` hash keys that the OB182 row names. It is a candidate row
  for the owner, on the Rakudo side.
- **o2 (observation). Using the fact has no cost here.** `MVM_spesh_get_and_use_facts` against
  `MVM_spesh_get_facts` makes no difference in either path, and no new deopt is pinned:
  - `elems` reaches the hook through `optimize_repr_op` (optimize.c:964-969), which has already used the
    whole facts record of the operand, before and after the hook.
  - The P6 hooks for `unbox_*`/`decont_*` run in `post_inline_pass` (optimize.c:2720-2737), and that pass
    reads the type with `get_facts`. It runs after `eliminate_unused_log_guards` (2911 before 2929), so using
    the facts there is a no-op. This is sound, though: the first pass already used the whole record of every
    `unbox_*`/`decont_*` operand of a known type (optimize.c:2239-2252). `MVM_spesh_use_facts` marks every
    log guard of the record, so the guard behind `CONCRETE` (`sp_guardconc` sets both flags) is kept. The
    concreteness fact therefore relies only on guards that were kept, and "must not add new fact
    dependencies" holds.
  - The Zig twins match the C exactly:
    - VMArray `elems` uses the fact unconditionally.
    - P6int uses it only when `directReadOpFor` gives an op (the C's `op > 0 &&`).
    - P6num uses it only at 64 bits (the C's `bits == 64 &&`).
    - P6str always uses it.

  [read]
- **o3 (observation, upstream). Other headers are missing from `build/Makefile.in` HEADERS.**
  `core/nativecall_dyncall.h`, `core/nativecall_libffi.h`, `spesh/dead_bb_elimination.h`,
  `strings/shiftjis.h` and `strings/unicode_ops.h` are included by `src/moar.h` but not listed. The port added
  none of them: the only header the port adds under `src/` besides the Zig-only `moar_c.h` is
  `hash_internal_strategies.h`, which OB15b adds [ran, `comm` of the includes against the list]. Upstream's,
  out of scope.

### Checks

- **OB182.**
  - `u64toa_jeaiii` writes exactly the digit count: `W` writes pairs inside the digits, `S` one digit, and
    there is no terminator. The buffer is `mag[msb] + 1`, with `mag[64] = 20`, the length of 2**64-1, so
    nothing is written past it. A value under 2**23 fits the in-situ 8 bytes.
  - The cache is shared with `MVM_coerce_i_s`, but it holds only 0 to SIZE-1, which print the same either
    way. The refusal's `PRIu64` matches the argument [read].
  - The record's probe, rerun, gives 0 wrong rounds of 200,000 in all four settings on `kbw2-c4` and
    `kbw2-zz` [ran, `rerun-probes.txt`]. From Raku, `nqp::coerce_us` gives `-1` before (`kbo-c4`) and
    `18446744073709551615` after [ran].
- **OB183 and OB189, behaviour.** The record's type-object probes for `unbox_i`, `decont_u`, `unbox_n`,
  `decont_s` and `elems` refuse 200,000 of 200,000 in all four settings on `kbw2-c4` and `kbw2-zz` [ran,
  `rerun-probes.txt`].
- **No lost rewrite in Rakudo code.** `run-spesh-count.sh` counts the rewritten instructions in every
  "After:" graph of a `MVM_SPESH_BLOCKING=1` log. `elems-unbox-loop.raku` covers `@a.elems` in a loop, a raw
  `nqp::elems` of `$!reified`, and unboxes of Int, Num and Str. `tight-loop.raku` adds a P6int, P6num and P6str
  box/unbox and an unbox of a boxed `int` passed as a parameter.
  - Every count is identical on `kbo-c4`, `kbw2-c4`, `kb7-zz` and `kbw2-zz`. The counts cover the setting's
    specialised code too: 117 `sp_get_i64`, 34 "specialized from elems on VMArray", 112 or 115 P6-family
    "<op> from a", 39 or 42 `elems` left, and 2 or 3 `unbox_*` left [ran, `spesh-count.txt`,
    `spesh-count-tight.txt`].
  - The facts are there: `raw-elems` keeps `sp_get_i64 ... # specialized from elems on VMArray` (the
    attribute read's `sp_guardconc` gives the fact). `p6-unbox` keeps `sp_get_i64 ... # unbox_i from a int`,
    with the fact from the parameter guard.
- **Cost.** `perf stat -r 5 -e instructions:u,task-clock` of `tight-loop.raku` (2,000,000 rounds) [ran,
  `perf-summary.txt`]:

  | Prefix | Instructions | Task clock |
  |---|---|---|
  | `kbo-c4` | 13,919,997,724 | 2332 ms |
  | `kbw2-c4` | 13,925,051,841 | 2320 ms |
  | `kb7-zz` | 13,916,887,375 | 2284 ms |
  | `kbw2-zz` | 13,910,567,905 | 2277 ms |

  Before and after are within 0.05% on each side. Each component alone (`split-loop.raku`, `perf-split.txt`)
  is equal on `kbw2-c4` and `kbw2-zz` to within 0.7%.

  (A first pass read `%*ENV` in the loop condition of the Zig pair only and showed a false 2x; that pass was
  discarded and all four were rerun on the corrected program.)
- **OB189 is plainly OB183's defect.** It has the same code shape: a REPR spesh hook turns a read of a
  known-type object's body into `sp_get_*` and checks `KNOWN_TYPE` but not `CONCRETE`. It has the same
  consequence, a value where the interpreter refuses, and the same fix and fact. Fixing it under the OB183
  ruling ("yes") is within that ruling, in the reviewer's reading. One difference worth telling the owner:
  P6str's case gives a null string, which fails later ("concatenate requires a concrete string") instead of
  returning a quiet wrong value. The sibling table was checked against the hooks of CPointer, P6opaque and
  CStruct (each asks for the fact) [read].
- **OB188.**
  - The callers are the only six, at CStruct.c:591/703, CPPStruct.c:578/690 and CUnion.c:473/604 [read,
    `git grep`]. Each comes after that REPR's own "must compose before using ..." refusal (571/683, 558/670,
    453/584), so the outer 0 is unreachable and `MVM_oops` fits.
  - The value branch's refusal comes before any write. `room` is only computed, and the memmove, the view and
    `MVM_ASSIGN_REF` come after it.
  - Rerun: `kbo-c4` bind exit 139. `kbw2-c4`, `kbw2-zz` and `kbw2-a4` give "bind refused: Internal error: an
    inlined member of a P6str", exit 0, with no AddressSanitizer report [ran, `rerun-ob188.txt`].
  - No Zig twin: nativecall is C in every selection.
  - The `-Wsign-compare` casts are the conversion the comparison already did.
- **OB27.**
  - `.use_llvm = true` sits only in `addShimTests` (zigimpl.zig:235). Those are the four libmoar-linked test
    roots (shim-test, hash-str-test, gc-test, repr-test; build.zig:157-171). The build-helper tests
    (build.zig:137), libmoar's Zig object (zigimpl.zig:91) and the executables are unchanged.
  - The reasoning holds. The disassembly in the record shows a local-exec sequence against an `UND TLS`
    symbol with no relocation, and the 20-line repro without MoarVM separates the code generator from the
    linker. `src/zig` writes the thread-local only at allocation_test.zig:182 and orchestrate_test.zig:192
    [read, `git grep`].
  - The residual hazard is already in the record: Zig code inside libmoar that touched the variable in Debug
    would need the same treatment.
- **OB15b.** `hash_internal_strategies.h` is included at `src/moar.h:186`, and the HEADERS list now names it
  [read].

### Not checked by the reviewer

- No build and no unit test run. The unit test of OB182 and its "fails before" log were read, not rerun.
- No suite, roast or KB rows rerun; the record's were read.
- OB32's uint-into-str `coerce_us` translation is not exercised, as the record says.
- No ASan rerun of the unbox and elems probes (`kbw2-a4` ran only OB188).
- The Debug unit-test runs of OB27 and the `make -n` count of OB15b were not repeated.
- The cost check is one Raku loop. No benchmark of NQP's own compiler, where P6-family boxes are more
  common.

## OB78 and OB92, reviewed 2026-12-10

Commits `34e89bd6e` (OB78) and `f5c28466b` (OB92) on `zig-known-bugs`, read with `git show`, sources read at
`f5c28466b`. No build, no edit under `src/`. Probes and outputs are in
`ob-repro/KB-final-review/ob78-review/` (`out/`; the home directory is written `<home>`). Prefixes were run only:
`kbq-c4`, `kbq-zz`, `kbq-a4` (after) and `kbr-c4`, `kbr-zz`, `kbr-a4` (before).

**Verdict: accept with fixes.** OB92 is accepted as it is. OB78 does what the ruling asks: a later lookup of a
slot that a refused run stubbed is refused with E1's text. It needs one fix before the hand-back (I1, a leak in
every program). Two findings are pre-existing, but they show that an emptied stub is not yet safe to collect (I2).
They are also not covered by the record's GC evidence (M1).

### Important

- **I1. The new lists leak whenever a reader is freed by the context's collection (every program with
  `--full-cleanup`).** `SCRef.c` `gc_free` (lines 134-142) frees the reader of a context that still has one. It
  frees `wl_objects.indexes` and `wl_stables.indexes`, but not `run_stubbed_objects.indexes` and
  `run_stubbed_stables.indexes`. `end_run` only resets `num_indexes`, so the blocks stay allocated. The
  record's point 7 ("freed on every path") holds for `free_reader` only.
  - Evidence [ran]: `nqp-m --full-cleanup -e 'say("hello")'` with `detect_leaks=1`. `kbr-a4` exits 0 with no
    report. `kbq-a4` exits 66: "27648 byte(s) leaked in 22 allocation(s)", and every stack is
    `worklist_add_index` from `stub_object` or `stub_stable` (`out/leak-hello-k*.txt`). The probe ROBInt shows
    the same (`out/leak-kbq-a4-ROBInt-3-row-start.txt`).
  - The record's ASan runs use `detect_leaks=0`, which is why they did not show it.
  - Fix: two `MVM_free` lines in `SCRef.c` `gc_free`, next to the work lists. A test could be a LeakSanitizer
    run of any unit, or the unwind test's style applied to `gc_free`.
- **I2. A concrete P6opaque stub whose type's STable row was refused crashes the next full collection, before and
  after the fix.** Pre-existing, but it is OB78's own class, and the record's point 1 is answered "safe" without a
  full collection (M1).
  - The stub object is allocated with the size that `deserialize_stable_size` gave the STable stub. The row's
    read is then refused before `deserialize_repr_data` sets `st->REPR_data`. P6opaque sets it only at the end
    (P6opaque.c 1582), so after any refusal in the row it is NULL.
  - Before the fix, the stub stays in its slot and is marked: `gc_mark` reads `repr_data->...` (P6opaque.c 144).
  - After the fix, the stub is unreferenced and freed: `gc_free` reads `repr_data->gc_cleanup_slots`
    (P6opaque.c 164).
  - Probe [ran] `ROBOpaque.nqp`: a `my constant` holding an instance of the unit's own class. Its STable row
    (slot 3) is damaged `row-start`, the instance is used once (refused), then there are real full collections
    (M1), then a second use.
    - Undamaged control on `kbq-c4`: exit 0, "first: 7 ... second: 7".
    - Damaged, `kbr-c4`, `kbq-c4`, `kbr-zz` and `kbq-zz`, both settings: exit 139 after "first: caught: Invalid
      dependencies table index ..." (`out/p6opaque-row-start.txt`).
    - ASan: `kbr-a4` SEGV in `gc_mark` P6opaque.c:144. `kbq-a4` SEGV in `gc_free` P6opaque.c:164, from
      `freeGen2Unmarked` (`out/p6opaque-row-start-asan.txt`).
  - Fix (suggested; the owner rules): `if (!repr_data) return;` at the top of P6opaque `gc_free` and `gc_mark`.
    `gc_free_repr_data` already says "May not have survived to composition" and checks. A new register row is
    needed. The same holds for any stub the program can still reach (m2), which `gc_mark` would meet.
  - The other kinds are clean [ran]. Each probe is a constant instance of the unit's own type, its STable row
    damaged `row-start` and `repr-data`, then full collections and a second use. The kinds are VMArray, VMHash,
    P6int, P6num and P6str. On `kbq-c4`, `kbq-zz` and `kbq-a4`, 60 runs exit 0, with the second use refused by
    E1 (or, where `repr-data` damages nothing the row reads, "7" twice) and no ASan report
    (`out/kinds-*.txt`).
  - Read only:
    - CStruct and CArray instances cannot be serialized ("Missing serialize REPR function"; `ROBCStruct.nqp` and
      `ROBCArray.nqp` do not compile), so only their type objects and STables are stubbed. CStruct, CPPStruct
      and CUnion `free_repr_data` check NULL. CArray, MultiDimArray, VMArray and NativeRef `MVM_free` a NULL
      pointer.
    - MultiDimArray `gc_free` frees zeroed body pointers, and `gc_mark_repr_data` checks NULL.
    - NativeCall, CStr and P6bigint `gc_free` look only at zeroed body fields.
    - KnowHOWREPR and Uninstantiable have no free hooks.
    - MultiDimArray, KnowHOW and NativeCall instances were not probed.

### Minor

- **M1. The record's GC runs collected the nursery only.** `kb-final-fixes.md` 5.1 says "Two full collections
  (`nqp::force_gc`)". `force_gc` is `MVM_gc_enter_from_allocator` (interp.c 4238), and a collection is full only
  past 20 MiB promoted since the last one (orchestrate.c `is_full_collection`). The reader allocates its stubs in
  the second generation, so `use-fr-gc.nqp` never freed one. `full-gc.nqp` here promotes about 60 MiB between
  collections. It is what turned ROBOpaque from exit 0 (with `force_gc` alone, slot 3, `kbq-c4`) into the crash
  of I2.
- **M2. A code object that the refused run read can still hand out a stub (point 3).** `deserialize_closure`
  binds the closure into `codes_list`, which is the context's `root_codes`, before it demands the closure's code
  object and reads its outer context. A refusal after that point empties the code object's slot. The closure
  keeps the stub in `body.code_object`, and the lexicals of its context keep theirs.
  `MVM_serialization_demand_code` without a reader returns what `root_codes` holds (serialization.c 3573-3579),
  so a later lookup of the closure returns it. The commit's unwinder comment lists "the code objects and
  contexts the run read" as staying, so this is documented, not hidden. It is still a path to OB78's stub, and
  to I2's mark crash. Read, not run. A register row, or emptying the `codes_list` entries the run bound, would
  close it.
- **M3. A lock-free lookup on another thread can still take a stub in a narrow window (point 4).** The emptying
  itself is done under the context's mutex for a demand: `fail_deserialize` runs inside the demand, and the
  unwinder empties before it unlocks. E1/E2's lock order is unchanged; no new lock is taken. But
  `MVM_sc_get_object` reads `roots[idx]` and then `sc_working` without the mutex (sc.c 218-223).
  `fail_deserialize` and the unwinder set `sr = NULL` before `free_reader` empties the slots. So another thread
  can load the stub, then load the NULL reader, and return the stub.
  - Moving the emptying before `sr = NULL` alone does not close it, because the two loads are still separated.
    The lookup would also have to read the reader before the slot.
  - Before the fix the stub was always returned. This is a much smaller form of the same thing. Read, not run.
- **M4. Cross-context cycles keep a finished context's objects pointing at an emptied stub (point 3).** Reader
  X's run demands context Y. Y's run returns (`end_run` on Y), and its objects may hold X's unfinished stubs
  (a demand at working above 1 returns the stub). If X's run is then refused, X's slots are emptied, but Y's
  objects keep the stubs, and a lookup in Y hands them on. Unit dependencies are normally acyclic, so this
  needs repossession or hand-made contexts. Read only. A note for the register.

### Points checked

- **(2) OB81.** No reproduction existed; the register row says "read, not run". I ran one [ran,
  `run-ob81.sh`, `use-ob81.nqp`, `out/ob81.txt`]:
  - KBWidthA is built at int 16 for KBWidthB, then at int 8 for the process. Its P6int row is damaged
    `row-start`. The demand of KBInts stubs kb_int with a size, and the row is refused. Then KBWidthB, which
    repossesses kb_int and kb_num, is loaded.
  - Before (`kbr-c4`), both settings: B's repossession passes STable 3 (kb_int: the sized stub without REPR
    data is accepted, OB81's state) and is refused at STable 4 ("No STable at index 4 ...").
  - After (`kbq-c4`): B is refused at STable 3 ("No STable at index 3 ... the slot is empty and the context
    has no reader"), so the exchange never sees the stub.
  - As far as this route goes, OB81's state no longer arises. The only stubbed STables left in slots are those
    of runs that returned, which read them, and the repossessed ones, which Task 2's read-aside keeps whole.
    The register row can say so (closed by OB78, with this probe). The refusal in the exchange is no longer
    needed for this route.
- **(5) Runs across nested demands [read].** Entries that do not raise the count from 0 do not run the loop and
  do not call `end_run`. That covers a demand inside a demand, `MVM_serialization_force_stable` (it runs inside
  the current run), and demands from REPR deserialize. So the notes belong to the outermost entry's run.
  - The repossess loop runs at count 0, so a demand there is a run of its own that ends.
    `MVM_serialization_deserialize`'s own loop is one run.
  - An inner refusal removes the reader, and it empties only the current run's notes: earlier runs cleared
    theirs at `end_run`.
  - One corner: the install path of `demand_object` (3420-3430) raises the count to 1 without a loop. A
    same-context demand inside `install_object_repos` would note a stub that no loop reads until the next run.
    That run reads it (the index is on `wl_objects`) or, if it is refused, empties it. Both are correct.
  - Everything after `end_run` in each entry does not throw (decrement, `leave_reader`; and in `deserialize`,
    demands that are runs of their own).
- **(6) OB92 [read].**
  - The interpreter reads `GET_UI16` for every `sp_get_*` and `sp_bind_*` (interp.c 6062-6177).
  - The lego JIT reads `lit_ui16` into `MVMuint16` (emit.dasc 881-950).
  - The expression JIT's `uint16` case reads `lit_ui16`, with its own `break` (expr.c 238-241), and the
    `sp_get_i*` templates are commented out (core_templates.expr 3061-3064).
  - Codegen writes a `uint16` operand's 16 bits unchanged (codegen.c 297), and the spesh dump prints
    `litui16`.
  - The bytecode disassembler never sees `sp_*` ops.
  - `struct_offsets` is `MVMint32`, and `offset_fits_operand` takes 0 to 65,535. A member whose offset fits
    but whose end lies beyond 65,535 is fine, because only the offset is in the operand.
  - CPPStruct and CUnion have `NULL` spesh hooks.
  - The record's runs (40008 and 65528 rewritten and right; 65536 and 70008 not rewritten) were read, not
    rerun.
- **(7) Memory.** `free_reader` frees both lists; `SCRef` `gc_free` does not (I1). `end_run` keeps the blocks
  for reuse, which is fine.
- The unit tests (both files) were read. They test what they claim. The demand test's "locks held 1" note is
  right: the child ends before the unwinder.

### Not checked by the reviewer

- No unit test, suite, roast or KB row rerun; `kbq-d4` was not run.
- The record's OB78 and OB92 runs were read, not rerun.
- MultiDimArray, KnowHOW, NativeCall and P6bigint instances were not probed, and nor was a P6opaque row damaged
  in its REPR data alone, or a container spec. M2, M3 and M4 were read, not run. The heap-profiler mode of
  `full-gc.nqp` (`ROB_FULL=heap`) was not used.
- Only `row-start` damage was run for ROBOpaque, and only on these prefixes.

## OB193 and OB194, reviewed 2026-12-10

Commits `091b13ef5` (OB193) and `1db91c0b0` (OB194) on `zig-known-bugs`, read with `git show`, sources read at
`1db91c0b0`. No build, no edit under `src/`, no MoarVM commit. Probes and outputs are in
`ob-repro/KB-final-review/ob193-review/` (the home directory is written `<home>`); their work directories are
under `.superpowers/pb/kbn2-work/ob197-review/` and `kbn2-work/ob193-review-probe/`, not committed. Prefixes were
run only: `kbn2-c4`, `kbn2-zz`, `kbn2-a4` (after), `kbp-c4` (before), `pb2-zz` (the start build), `kbq-d4`
(debug), `kbt-cs` and `kbt-gs` (`-Dgc-debug=1`; `kbt-gs` also `-Dzig-gc=false`).

**Verdict: accept.** Both commits do what the rulings ask, and I found no defect in either. There are three
Minor notes for the register. OB197 is not probe misuse. It is a VM defect, pre-existing and upstream's too:
`MVMHash`'s `deserialize` stores each key without a write barrier (I1 below). It is not in either commit and
not reached by unit loads.

### Important

- **I1 (OB197). `MVMHash.c` `deserialize` stores the key in a second-generation hash without a write barrier.**
  - The defect [read]. During a load or a demand the reader allocates in the second generation, so the hash
    stub is old. `MVM_str_hash_insert_nocheck` stores `key` into the entry (MVMHash.c 206). Only the value
    goes through `MVM_ASSIGN_REF` (207), and a deserialized value is in the second generation as well, so
    that barrier does nothing. If the key is a nursery string, nothing puts the hash on the
    inter-generational root list. The next nursery collection moves the string (the heap list still holds
    it) and leaves the hash with the old address. A full collection marks the hash's keys
    (`MVM_gc_worklist_add_include_gen2_nocheck`, 65), follows the stale pointer, and panics.
    - `bind_key` (123) and `copy_to` (45) do apply the barrier to the key. `origin/main` has the same
      `deserialize` without it.
    - Where the key comes from: `read_string_from_heap` returns the caller's `string_heap` entry
      (serialization.c 1633). A unit's strings come from `MVM_cu_obtain_string` (compunit.c 251-256), which
      allocates them in the second generation. The compiler's `nqp::deserialize` passes a `list_s` of
      `const_s` (QASTCompilerMAST.nqp 970-990), and those are compunit strings too. So only a caller that
      hands `nqp::deserialize` freshly made strings reaches it: nqp's `t/serialization` style, and this
      probe.
  - Evidence [ran] (`ob197.nqp`, `run-ob197.sh`, outputs `out-*.txt`). This is `clos-sc.nqp` cut down to
    context A, with `full-gc.nqp`'s full collections after the demand of object 1.
    - Undamaged, on both `kbn2-c4` and `pb2-zz`: exit 17, "MoarVM panic: Internal error: invalid thread ID
      ... in GC work pass". With no demand there is no panic (`out-first.txt`). So the start build has it too.
    - The probe still panics with every closure, code ref and code object taken out of object 1:
      `ROB_NOCODEOBJ`, `ROB_NOCLOSURE` (the hash holds the static code), and `ROB_HOLD=str`, `list` and
      `type` (the hash holds a string, a list or the type object). It also panics with spesh off and with
      the JIT off.
    - With `ROB_HOLD=arr` (a list that holds the closure, no hash) it exits 0 (`out-variants.txt`,
      `out-hold.txt`). So closures, contexts and the second compilation are not involved.
    - `ROB_PROMOTE=1` makes two nursery collections between `read_heap` and `nqp::deserialize`, so the heap's
      strings are old before the reader stores them. With it, `ROB_HOLD=code` and `str` exit 0. Without it,
      both panic (`out-promote.txt`).
    - gdb on `kbq-d4` (`ob197.gdb`, `out-gdb.txt`) shows exactly one insert, in the whole run, of a nursery
      key, and it is this one. The hash is old (`flags2` 2) and not on the root list. The key is in the
      nursery (`flags2` 0, inside the nursery's bounds). The value is old (`flags2` 6). At the panic the
      entry still holds the inserted address, now taken by another nursery object (`flags2` 1). The panic
      comes from `passLeftoverWork`, `pushWorkToThreadInTray`.
    - The GC debug builds name the cause at the first stale add (`out-gcdebug.txt`): `kbt-cs` "Invalid owner
      in item added to GC worklist", and `kbt-gs` (the C collector) "Adding pointer ... to past fromspace to
      GC worklist". Both exit 0 with `ROB_PROMOTE=1`. So the bug is in neither the Zig collector nor the Zig
      hash engine.
    - ASan cannot see it: the stale pointer stays inside the nursery mapping. That is why `kbp-a4` gave no
      report.
  - Why it is not probe misuse: handing `nqp::deserialize` a heap of new strings is the op's contract, as
    nqp's `t/serialization/03-closures.t` uses it. The static code refs from a second compilation play no
    part (`ROB_HOLD=str` reads none).
  - Also read, not run: with no full collection, a lookup in such a hash after a nursery collection compares
    against the stale key, so it can miss or read garbage.
  - Fix (suggested; the owner rules): `MVM_gc_write_barrier(tc, &(root->header), &(key->common.header));` after
    the insert in `MVMHash.c` `deserialize`, as `bind_key` does. `ob197.nqp ROB_HOLD=str` with full
    collections is a ready test, or a unit test. MVMHash is C in every selection, so there is no Zig mirror.
    The register row can be placed: `6model/reprs/MVMHash.c deserialize`, pre-existing, upstream.
    `clos-sc.nqp`'s header and `kb-final-fixes.md` 7.6 guess misuse or closures, and are superseded.

### Minor

- **M1 (OB193). The guards are silent. That is acceptable, and an assertion is not possible.** Every per-object
  hook the collector, the heap snapshot and global destruction call that reads REPR data now checks for NULL
  first or reads only a field that is zero in a stub [read].
  - A scan of every `gc_mark`, `gc_free`, `gc_cleanup`, `unmanaged_size` and `describe_refs` body in
    `src/6model/reprs/*.c` that names REPR data leaves only CArray `gc_cleanup` (`body->managed`) and
    MultiDimArray `gc_mark` (`body->slots.any`) without a guard, as the commit says.
  - In Zig: VMArray `gcMark` returns on `elems == 0` before the read, and `gcFree` does not read REPR data.
    P6str `gcMark` and `describeRefs` ignore `st`. P6int and P6num have no per-object hooks. Every
    `gc_mark_repr_data` and `gc_free_repr_data` already checks or frees NULL.
  - On a composed type the guard hides nothing reachable. P6opaque sets `st->size` and `REPR_data` in the same
    compose, and `allocate` refuses a size of 0 (P6opaque.c 93-96). CStruct, CPPStruct and CUnion objects
    cannot be serialized. NativeRef's `allocate` does not check, so an instance of an uncomposed NativeRef
    type is now marked as empty instead of crashing, which is better.
  - A debug assertion could not tell a stub from a broken STable (there is no stub flag), so it would fire on
    the case being fixed. No change is needed.
  - Rerun [ran] (`rerun-probe.sh`, `report-rerun-opaque-alloc.txt`): ROBOpaque STable 3 `row-start`, `alloc`,
    on `kbn2-c4`, `kbn2-zz` and `kbn2-a4`, both settings. All exit 0, with the second use refused by E1, as
    the record says.
- **M2 (OB194). `MVM_sc_disclaim` now throws partway through for a context whose load was refused.** It
  resets every object and STable first. It then demands each empty code slot (sc.c 426-431), and an emptied
  closure slot of a context without a reader throws (E1). The context is left half disclaimed.
  - This is pre-existing for a closure slot never read before the refusal, so OB194 adds one more such slot,
    not the class.
  - It belongs with OB198: disclaim should skip empty slots of a context with no reader instead of demanding
    them. Read, not run.
- **M3 (OB194). Where a clone of the refused run can still be reached.** Read, not run.
  - Inside context A, every object of the run that could hold the clone was stubbed in that run, and so is
    emptied with it.
  - Left over are two cases:
    - (a) A repossessed object whose new body the refused run read. Its slot is kept by design, and the
      body can hold the clone. The repossessed body is half rewritten anyway (pre-existing).
    - (b) OB196's cross-context case. B's run nested inside A's unfinished run demands A's closure (recorded
      in A's run), and B's run returns with an object that holds it. A's refusal then empties A's slot
      only.
  - OB196's row can name closures as well as stubs.
  - `MVM_sc_get_code` (sc.c 350-358) reads the slot before `sc_working`, without the mutex, which is
    `MVM_sc_get_object`'s shape. OB195's row can name both.

### Points checked

- **(1) OB193** [read]: see M1. The order in P6opaque `gc_free` is right: `MVM_p6opaque_real_data` reads only
  `body->replaced`, which is zero in a stub, and a replaced body is still freed. The Zig line references
  follow the moved C lines (4 after `unmanaged_size`, 9 after `describe_refs`).
- **(2) OB194** [read].
  - Bounds: each recorded slot is checked against `MVM_repr_elems(codes_list)`, and the record holds
    `MVMuint32` slots from `num_static_codes + i`.
  - `deserialize_closure` is called only from `MVM_serialization_demand_code`, for an empty slot, so a slot
    is noted at most once per run. A nested demand of a code object (at `working` above 1) notes the slot in
    the outer run, whose `end_run` clears it, as for stubs.
  - Every entry that ends a run (demand_object, demand_stable, demand_code, deserialize) clears all three
    lists, and only `free_reader` empties them. That is `fail_deserialize`, which sets `sr = NULL` first,
    and the unwinder. Both run `free_reader` with nothing allocated between clearing the reader and
    emptying the slots.
  - `codes_list` stays alive. It is the context's `root_codes` (`MVM_sc_set_code_list`, serialization.c
    3916-3917), marked through the SC after the reader has gone (the reader's own mark, SCRef.c 106, stops
    with `sr = NULL`).
  - `free_reader` is never called from the collector. SCRef `gc_free` calls only
    `MVM_serialization_free_reader_blocks`, which frees the new list, so no `bind_pos` runs during a
    collection.
  - Write barrier: binding NULL needs none, and `MVM_gc_write_barrier` tests `referenced` first (wb.h 10).
  - Rerun [ran] (`report-rerun-clos-context-sc*.txt`): `clos-sc.nqp context-sc`. On `kbp-c4` the closure is
    returned and "call: " is empty. On `kbn2-c4` and `kbn2-zz`, both settings, B is refused with E1's code
    text.
- **(3) OB197**: see I1.

### Not checked by the reviewer

- No unit test, suite, roast or KB row was rerun. The record's unit, row and suite results were read only.
  Only these probes were rerun: OB194 `context-sc` (not `context-code`, the ASan forms or `--full-cleanup`),
  and OB193 `alloc` (not `heap`, or ROBArray).
- I1's fix was not tried (no edits under `src/`). No upstream build was run, and that upstream has it rests on
  reading `origin/main`'s `MVMHash.c`. The stale-key lookup without a full collection was not run.
- `kbn2-a4` and `kbp-zz` were not given the OB197 probe. `kbt-gs`'s backtrace has no symbols for the frames
  under `MVM_gc_collect`. That the stale entry is the hash key rests on `kbq-d4`'s gdb run and the promotion
  control.
- M2 and M3 were read, not run. MultiDimArray, NativeCall and NativeRef stubs were not probed: OB193's fixes
  for the native-call REPRs rest on the unit test.

## OB197 and OB198, reviewed 2026-12-10

Commits `e55f0b85f` (OB197) and `a8fae9b6d` (OB198) on `zig-known-bugs`, read with `git show`, sources at
`a8fae9b6d`. Record `kb-final-fixes.md` section 8. Probes and outputs in
`ob-repro/KB-final-review/ob197-review/` (`run.sh`, `report.txt`, `exits.txt`; `run-ob142.sh`, `ob142.txt`;
`ob141-asan.txt`). Work directories under `/tmp/claude-1000/kb-ob197-review/`, not committed.

**Verdict: accept.** Both fixes are right and as ruled. One finding for the owner (m1: the OB198 fix moves an
existing probe from a caught throw onto OB141's crash), and register housekeeping (m2: OB142 is closed by OB198).

### OB197 (READ, RUN)

- **Key, not value, and the arguments.** `MVM_gc_write_barrier(tc, &(root->header), &(key->common.header))`
  matches `MVMHash_bind_key` (MVMHash.c 121-124) and `copy_to` (45). The value already goes through
  `MVM_ASSIGN_REF`. The barrier tests `root` gen2 and `key` young (wb.h 10), so it is a no-op for the
  precompiled path (unit-heap strings, old).
- **Placement.** The barrier names the hash object, not the entry, so where the hash engine keeps or moves the
  entry does not matter. `MVM_str_hash_insert_nocheck` allocates from malloc/FSA, not the GC heap, so no
  collection can run between the insert and the barrier, and `key` is the MVMROOTed (updated) pointer.
- **Other readers, spot check of five** (the record's table claims none omits a barrier):
  P6opaque `deserialize` (P6opaque.c 1639-1654: `set_obj_at_offset`, an `MVM_ASSIGN_REF`; flattened bodies get
  `root` passed down), KnowHOWREPR (`MVM_ASSIGN_REF` for name, attributes, methods), Zig VMArray
  `vmarray/serial.zig` `readArm` (`moar.assignRef` for reference kinds; `elem_type` and `WHAT` too),
  NativeCall (`arg_info[i]`, `resolve_lib_name`, `resolve_lib_name_arg` by `MVM_ASSIGN_REF`), and
  `read_hash_str_var` (serialization.c 1940-1965: `MVMHash_bind_key`, barriered). All confirm the claim.
- **Runs** (`run.sh`): `ob197.nqp` with `full-gc.nqp` spliced in, `ROB_WHAT=demand`, `ROB_HOLD=str` and
  `code`, 5 runs each on `kbm2-c4` and `kbm2-gs` (C collector, `-Dgc-debug=1`, 512 KiB nursery): 20/20 exit 0,
  each "after: object 1 is VMHash", no panic.

### OB198 (READ, RUN)

- **Meaning for a context mid-load (OB199).** Before the fix, a disclaim with the reader live crashed on the
  first unread object or STable slot, so it completed only when every object and STable had been read; it then
  demanded the remaining closures, only to clear their tags. Now it completes for any lazy context and leaves
  unread closures unread. The state after is OB199's, unchanged in kind: `num_objects`/`num_stables` 0 (a later
  `MVM_sc_get_object` throws "no object at index", sc.c 216-229), `root_codes` NULL (`MVM_sc_get_code` would
  crash in `MVM_repr_elems`, as for any disclaimed context before). With every object read, nothing can later
  ask the reader for a skipped closure except through `MVM_sc_get_code`, which crashed on the NULL list
  before the fix too. The SC's mark (SCRef.c 71-82) stops at the zeroed counts as before; the reader's mark
  covers only its dependencies and contexts. So OB199 becomes reachable from more inputs (a partial load,
  where there was a SEGV) but is not made worse: a clean throw or the same NULL code list. Not a blocker.
- **Users of `scdisclaim`.** The op (interp.c 4488) and the nqp mappings (MoarVM `QASTOperationsMAST.nqp`
  3378, JVM `Ops.java`); no nqp or Rakudo source calls it (grep of both checkouts), as the record says.
- **Runs** (`run.sh`): `disclaim.nqp` `refused-sc`, `refused-code`, `lazy`, `never` on `kbm2-a4` with
  `ASAN_OPTIONS=detect_leaks=1`: 4/4 exit 0, no AddressSanitizer or LeakSanitizer report, "disclaim: done"
  and the tags cleared.

### Findings

- **m1 (minor; owner's call). OB198 moves the E-wave probe `disclaim-hole.nqp` onto OB141's crash.** The probe
  (`KB2-repossession/review-ewave/`) disclaims a program-made context with an empty code slot, then disclaims it
  again on a second thread. On `kbn2-c4` (before) both disclaims threw E1's refusal and the probe ended, exit 0.
  On `kbm2-c4` and `kbm2-zz` (after) the first disclaim completes and sets `root_codes` to NULL, and the
  second segfaults, exit 139 (`ob142.txt`); ASan on `kbm2-a4`: SEGV in `MVM_repr_elems` (reprconv.c 715) from
  `MVM_sc_disclaim` sc.c 432 (`ob141-asan.txt`). That is OB141 (a second disclaim crashes, open), already
  reachable for any context the first disclaim finished; OB198 only lets more contexts get there. The probe is
  not in a KB row (the record's rows are unchanged). Fixing OB141 is one guard (`if (root_codes)` around the
  code loop, or an early return when the context is already disclaimed); whether it joins this campaign is the
  owner's ruling.
- **m2 (register). OB142 is fixed by `a8fae9b6d`.** OB142 ("`MVM_sc_disclaim` writes through null for a hole
  among a context's object slots", sc.c 409) is OB198's object half; its status row (cfix-open-bugs.md 371)
  still says "open; not in a task". Its probe `disclaim-object-hole.nqp` exits 0 ("end") on `kbm2-c4` and
  `kbm2-zz` (`ob142.txt`). The row should name OB198's commit.

### Not checked by the reviewer

- No unit test, suite, roast or KB row was rerun; the record's results were read only. No build.
- Of the readers, only the five above were read; the rest of the record's table was not re-read.
- OB197 was not rerun on `kbm2-zz`, `kbm2-cs`, `kbm2-a4` or `kbm2-d4`, nor without full collections.
- OB199 was reasoned, not probed (no program demands an object or code of a context after disclaiming it
  mid-load). A disclaim racing a demand on another thread (disclaim takes no SC mutex) was not looked at;
  it is pre-existing. The STable loop's clearing only `sc_idx`, not `idx`, is pre-existing and was not judged.
