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
