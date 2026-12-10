# The other known bugs: C commits that could go upstream

The C commits of the campaign "the other known bugs" (branch `zig-known-bugs`) that fix a defect upstream
MoarVM has as well, one line each, with what a pull request would need. None is open: the owner ruled on
2026-12-07 that no new upstream pull requests are opened for now. The hashes are those of the branch as it
is when the task's record was written; a rebase changes them.

"Applies" below is **[read]**: from the diff of the port's file against the merge base with upstream
(`fcbdd7ab7`), not from applying the commit to an upstream tree.

| commit | task, record | what it fixes | what a pull request would need |
|---|---|---|---|
| `5284efcb0` P6int, P6num: a stubbed type answers its own width | Task 1, `kb-ob44.md` | OB44: a class read from a precompiled file while its native attribute types are stubs is laid out with 8 bytes an attribute | The port's P6int.c and P6num.c differ from upstream's (the refusals of the ported-bugs interlude, `composed`, `MVM_6model_note_type_used`): the stub-time read has to be written again on upstream's `deserialize_stable_size` and `deserialize_repr_data`, without those. A test: nqp's `t/serialization` has no case with a native type narrower than 64 bits and a class of it in one precompiled unit; `ob-repro/OB44-mixin-stub-layout/same-file/` is one. |
| `44e05a5fb` Read a repossessed STable's row aside, and exchange when it is whole | Task 2 (P1), `kb-repossession.md` | OB38, OB47, OB49: the REPR data, type check cache, boolification spec and debug name of a repossessed STable are freed before its row is read | `serialization.c` applies: the port's file differs from upstream's only in `read_array_var`, `read_hash_str_var` and `deserialize_context`. One line does not: the exchange carries `type_has_been_used`, a byte of the port's `MVMSTable`; upstream has neither the byte nor `MVM_6model_note_type_used`, so the three lines go. The comment hunks of P6int.c and P6num.c are the port's and go as well. A test needs two compilations and a third process (`ob-repro/KB2-repossession/window`, `throw`); nqp's test suite has no such harness, so the pull request would carry the reproduction as text. Reviewers will ask about the second STable's cost (one `MVMSTable` a repossession, freed by the collector; start cost in the record, section 8). Completed after the review by `8141d6314` (Store a repossessed STable's type check cache in an order by length), whose logic `0e8defeaf` replaces (Keep every torn pair of a repossessed STable's type check cache inside an array: a cache that the row makes shorter gets an array of the old length with a null tail, and the array is stored before the length; `serialization.c` only, applies with the commit), and by the comment commit `b8b74a539` (Repossession of an STable: two comments say what the code does); a pull request would carry the four as one commit. Reviewers will ask why the exchange takes more care of the unlocked reader of the cache than `settypecache` does, which frees the old array at once (record, section 12.2). From the review (M5): the exchange carries `type_has_been_used` over and calls `MVM_6model_note_type_used`, which upstream does not have, and the `P6int.c`/`P6num.c` comment hunks describe port-only text (OB44's stub-time read): a pull request drops the carry-over and those hunks. |
| `1bb6296c7` Refuse the repossession of an STable with another layout | Task 2 (P2) | OB40, OB45, OB50: a row with another layout than the type has is stored over a type that has objects | Needs the commit above (it compares what was read aside with what is held). The fields it reads exist upstream under the same names in all ten REPRs **[read: the struct definitions; not compiled against upstream]**. The message is new text, approved by the owner for the port; upstream may want its own. What a reviewer has to agree to: that a refusal is right where upstream today goes on (a stale precompiled dependant now fails to load with a message, where it used to load and misread); the census of the record (section 7) is the argument that no sound load is refused. Completed after the review by the comment commit `b8b74a539` (the refusal's comment, and the description of `repossessed_layout_differs` moved to its function); one commit with it in a pull request. From the review (M1): the commit message says the STable "keeps what it held"; a pull request's message says it keeps its REPR data, type check cache, boolification spec and debug name (the rest of the row is written in place by then). |
| `bfdd27f90` Check the row that repossesses an STable: its slot and its REPR | Task 2 (P3) | OB51: the slot of an STable repossession is not checked against the table, nor the row's REPR against the STable's | Applies as it is; independent of the two above. Uses the conflict message `repossess` already has. Completed after the review by `8a5bb530d` (Refuse a repossessed row with an unknown REPR name as a conflict: the row's name is compared with `tc->instance->repr_names[...]` of the STable's REPR in place of the lookup by name, which throws its own exception for a name that is no REPR's); a pull request needs the two as one commit, since `bfdd27f90` alone has that throw. `repr_names` is upstream's (`instance.h`; the writer takes the name from it) **[read: the merge base `fcbdd7ab7`]**. A test for it: `ob-repro/KB2-repossession`, the `repr` rows and `damage-row.py repr-name`, `repr-name-none`. |
| `3bd9ddd23` P6opaque: a replaced body copies what the old body holds | Task 2 (P4) | OB52 and the write of review finding M4: `allocate_replaced_body` copies the type's size out of a body that can be smaller, into a block that can be smaller | Applies as it is (the function is upstream's, unchanged in the port); independent of the others. No test that fails without it short of an instrumented build: the read is inside the collector's heap (record, section 6.3). |

## Every C commit of the campaign (added 2026-12-10, after the final review)

Added for the final review's I4 (`kb-final-review.md`; spec goal 4), from Task 8's check (`kb-evidence.md`
section 12; the script `kb-evidence-raw/upstream-apply.sh`, its output `kb-evidence-raw/upstream/apply.tsv`).
The owner's ruling of 2026-12-07 stands: no new upstream pull requests for now. The five rows above keep
what a pull request would need for those commits; the rows below give, for each of the 95 commits from
`8ca3f7528` to `518e404b5` that change C outside `src/zig/`, the task, the register entry and the result of
the check.

What the check is: whether the commit's diff of those files applies with `git apply` to upstream's tree at
the port's merge base `fcbdd7ab7`, alone, and stacked on the earlier commits of the list that applied
(temporary index files only). **It is textual only: nothing was compiled or tested against upstream**, and
whether upstream has each defect is the register's column, not this check. "Applies alone": the diff
applies to upstream's tree as it is. "Stacked": it applies only on top of earlier commits of the list.
"Neither: needs rewriting": it applies neither way, because it touches port-only lines (the P6 family's
stub width and `composed`, `6model.h`'s `type_has_been_used`, the repossession exchange built on them, the
P6 family's lowering) or follows a commit that did not apply; it has to be written again on upstream's
text first. Totals: 43 apply alone, 29 stacked, 23 neither.

Comment-only and test-support commits are listed too, since they change C; "comment" in the entry column
says so. The hashes are the branch's at 2026-12-10 (`zig-known-bugs`, code at `518e404b5`); a rebase
changes them.

| commit and subject | task, record | entry | applies |
|---|---|---|---|
| `5284efcb0` P6int, P6num: a stubbed type answers its own width | Task 1, `kb-ob44.md` | OB44 | neither: needs rewriting |
| `fd47ce6c1` 6model.h: say that a stubbed P6int or P6num type counts as used | Task 1, `kb-ob44.md` | OB44 (a comment) | neither: needs rewriting |
| `44e05a5fb` Read a repossessed STable's row aside, and exchange when it is whole | Task 2, `kb-repossession.md` | OB38, OB47, OB49 | neither: needs rewriting |
| `1bb6296c7` Refuse the repossession of an STable with another layout | Task 2, `kb-repossession.md` | OB40, OB45, OB50 | neither: needs rewriting |
| `bfdd27f90` Check the row that repossesses an STable: its slot and its REPR | Task 2, `kb-repossession.md` | OB51 | applies alone |
| `3bd9ddd23` P6opaque: a replaced body copies what the old body holds | Task 2, `kb-repossession.md` | OB52 | applies alone |
| `8a5bb530d` Refuse a repossessed row with an unknown REPR name as a conflict | Task 2, `kb-repossession.md` | OB51 (after the review) | stacked |
| `8141d6314` Store a repossessed STable's type check cache in an order by length | Task 2, `kb-repossession.md` | OB49 (after the review) | neither: needs rewriting |
| `b8b74a539` Repossession of an STable: two comments say what the code does | Task 2, `kb-repossession.md` | comments | neither: needs rewriting |
| `0e8defeaf` Keep every torn pair of a repossessed STable's type check cache inside an array | Task 2, `kb-repossession.md` | OB49 (after the review) | neither: needs rewriting |
| `3758f6557` Repossession of an STable: the comment names two more limits of the exchange | Task 2, `kb-repossession.md` | a comment | neither: needs rewriting |
| `76fdc99f5` An exception puts back what the entries into the serialization reader changed | Task 2 part 2, `kb-repossession-part2.md` | OB53 | applies alone |
| `9d4b3f891` A refused deserialization frees the reader's two work lists | Task 2 part 2, `kb-repossession-part2.md` | OB68 | stacked |
| `39ab3df93` A reader that an exception leaves is whole for the collector | Task 2 part 2, `kb-repossession-part2.md` | OB53 | applies alone |
| `17447ad80` Read a repossessed STable's container spec aside with the rest of its row | Task 2 part 2, `kb-repossession-part2.md` | OB54 | neither: needs rewriting |
| `4e2dafe1c` P6opaque: name the associative delegates in the message for a second one | Task 3, `kb-p6opaque.md` | OB43 | applies alone |
| `d56ae135b` P6opaque: print the second box target's slot in the duplicate message | Task 3, `kb-p6opaque.md` | OB66 | applies alone |
| `b5b4d711c` P6opaque: refuse a flattened attribute as a delegate | Task 3, `kb-p6opaque.md` | OB71 | stacked |
| `cb918374b` P6opaque: refuse the slice of an object with a positional delegate | Task 3, `kb-p6opaque.md` | OB22 | applies alone |
| `e8211b6d7` P6opaque: refuse to give an attribute offset of a type that has none | Task 3, `kb-p6opaque.md` | OB62 | applies alone |
| `fa04cb853` P6opaque: answer attrinited for a flattened attribute without reading it | Task 3, `kb-p6opaque.md` | P6opaque table row 7 | applies alone |
| `1f3ab385f` P6opaque: compose checks the whole protocol before it allocates | Task 3, `kb-p6opaque.md` | P6opaque table rows 5, 9 | stacked |
| `51a0e1e26` P6opaque: the reader checks a row of REPR data before it allocates | Task 3, `kb-p6opaque.md` | OB55 (P6opaque's item), row 4 | applies alone |
| `972308381` P6opaque: refuse a type beyond what a layout's fields can hold | Task 3, `kb-p6opaque.md` | OB65 | neither: needs rewriting |
| `cb06d49bf` P6opaque: the reader checks every slot number of a row | Task 3, `kb-p6opaque.md` | OB64 | neither: needs rewriting |
| `81ae10fdf` P6opaque: refuse a change of type to a type that is not composed | Task 3, `kb-p6opaque.md` | OB70 | applies alone |
| `63d873e2a` P6opaque: change_type compares the layouts of the classes two types share | Task 3, `kb-p6opaque.md` | the `change_type` row | stacked |
| `6e44154e1` P6opaque: change_type initializes the flattened attributes it adds | Task 3, `kb-p6opaque.md` | OB69 | applies alone |
| `aa0787fd8` P6opaque: say why the copy of a replaced body needs no write barrier | Task 3, `kb-p6opaque.md` | row 12 (a comment) | stacked |
| `e60e9d5f9` The second STable of a repossessed row has no size until a REPR gives it one | Task 3, the wave after it, `kb-p6opaque.md` 10 | P9 (the second STable's size) | neither: needs rewriting |
| `a96719895` P6opaque: the reader compares a row's layout with the size of the STable | Task 3, the wave after it, `kb-p6opaque.md` 10 | P9, M10 | neither: needs rewriting |
| `c51191956` deserialize_stable: the comment on the post deserialize handler names its branch | Task 3, the wave after it, `kb-p6opaque.md` 10 | a comment (Task 2 part 2, m6) | neither: needs rewriting |
| `0bb1a6ef1` The reader's unwinder: say what its absolute stores do to a concurrent demand | Task 3, the wave after it, `kb-p6opaque.md` 10 | a comment (Task 2 part 2, m2) | stacked |
| `f4ce83272` P6opaque: compose refuses an attribute name that holds no string | Task 3, the wave after it, `kb-p6opaque.md` 10 | review m1 | neither: needs rewriting |
| `0bb59e94a` P6opaque: compose's comment says in which order the first pass reads | Task 3, the wave after it, `kb-p6opaque.md` 10 | a comment (review m2) | neither: needs rewriting |
| `a1dfae9af` P6opaque: compose's second pass stays within what the first pass counted | Task 3, the wave after it, `kb-p6opaque.md` 10 | review m3 | stacked |
| `5dba7e2c0` P6opaque: the reader roots the class keys of a row with its auto-viv values | Task 3, the wave after it, `kb-p6opaque.md` 10 | review m5 | neither: needs rewriting |
| `542683e4d` A demand of an empty slot of a context without a reader throws | the E wave, `kb-ewave.md` | OB72 (E1) | stacked |
| `3a656277e` Every exception that leaves the serialization reader removes it | the E wave, `kb-ewave.md` | E2 (OB78 narrowed) | stacked |
| `1002953da` P6opaque: a class's number of names out of range has a text of its own | the E wave, `kb-ewave.md` | E3 | neither: needs rewriting |
| `ab8bcec29` P6opaque: compose refuses a flattened type with an alignment of 0 | the E wave, `kb-ewave.md` | OB82 (E4) | neither: needs rewriting |
| `bc2251242` The refresh after a native call keeps what C did not replace (OB101, OB104) | Task 4, `kb-nativecall.md` | OB101, OB104 | applies alone |
| `fd5f357a6` CArray: a negative index into a managed array is refused (OB91) | Task 4, `kb-nativecall.md` | OB91 | applies alone |
| `ee95b9204` CArray: an array that does not own its memory can have a length | Task 4, `kb-nativecall.md` | OB86 (P7, a view's length) | stacked |
| `d3d614cb2` An inlined struct member is bytes in the outer's memory (OB84, OB86, OB87) | Task 4, `kb-nativecall.md` | OB84, OB86, OB87, OB93, OB94 | stacked |
| `49d8db74c` CUnion: a CPPStruct or CUnion value bound to a pointer member (OB96) | Task 4, `kb-nativecall.md` | OB96 | applies alone |
| `4ae04dde9` CUnion: a write drops the cached children of the other members (OB106) | Task 4, `kb-nativecall.md` | OB106 | applies alone |
| `524b5085f` CUnion: an inlined (HAS) array is refused at compose (Q1e) | Task 4, `kb-nativecall.md` | OB95 (CUnion, Q1e) | applies alone |
| `f6f736a15` CStruct, CPPStruct: an inlined array's dimension is checked (OB89, row 8) | Task 4, `kb-nativecall.md` | OB89, row 8 | stacked |
| `81ef08fa6` CStruct's specialiser leaves alone an offset its operand cannot hold (OB92) | Task 4, `kb-nativecall.md` | OB92 | applies alone |
| `32c2c3a77` CArray: a clone has its own strings and a child table (OB102) | Task 4, `kb-nativecall.md` | OB102 | stacked |
| `a595383fe` A struct type that is not composed is refused where it was used (OB88) | Task 4, `kb-nativecall.md` | OB88 | stacked |
| `2995079a3` nativesizeof and nativecast: a type of 1, 2 or 4 bits is one byte (D12, OB83) | Task 4, `kb-nativecall.md` | D12, OB83, OB41 | applies alone |
| `8faa5b78e` A variadic unsigned argument is read by the box's signedness (OB34) | Task 4, `kb-nativecall.md` | OB34 | applies alone |
| `0ab69ded5` A second compose of a native-call REPR is refused or changes nothing (OB58, OB85) | Task 4, `kb-nativecall.md` | OB58, OB85 | neither: needs rewriting |
| `421911eac` Native-call REPRs mark a type used where they take its width (OB39) | Task 4, `kb-nativecall.md` | OB39 | neither: needs rewriting |
| `24ae5d051` A native call site is built once; MultiDimArray frees two blocks (OB57) | Task 4, `kb-nativecall.md` | OB57, OB98 | applies alone |
| `b977cdeca` A string argument at a parameter of another type throws (OB108) | Task 4, `kb-nativecall.md` | OB108 | applies alone |
| `09c79e33e` The native-call readers check a row before they allocate (OB48, OB55, OB59) | Task 4, `kb-nativecall.md` | OB48, OB55, OB59, OB97, OB122 (NativeCall.c) | stacked |
| `4383f9474` The struct REPRs bound a name map's slot and a hint where they use them (OB103) | Task 4, `kb-nativecall.md` | OB103 | applies alone |
| `e44dc7859` The struct composes store their member types with a barrier (OB107) | Task 4, `kb-nativecall.md` | OB107 | neither: needs rewriting |
| `6c60d4c6e` A struct's row carries its inlined arrays' dimensions in a tail (Q1g (i-b)) | Task 4, `kb-nativecall.md` | Q1g (i-b), OB86 | stacked |
| `7a6a9b1a3` A removed serialization reader is freed at the next safe point (OB143) | the E wave, `kb-ewave.md`, after its review | OB143 | stacked |
| `7baac6c47` A struct row's tail is read only when its integers end inside the row (OB151) | Task 4, the fix wave, `kb-nativecall.md` 9 | OB151 | stacked |
| `fd7cd09f2` The struct reader's first pass allocates nothing | Task 4, the fix wave, `kb-nativecall.md` 9 | OB48 (m1) | stacked |
| `af27d16a8` The cast to a P6opaque integer box refuses a width it has no case for (P3) | Task 4, the fix wave, `kb-nativecall.md` 9 | OB83, P3 (m2) | applies alone |
| `0915c55d7` A struct row with an inlined array of no element size reads no tail | Task 4, the fix wave, `kb-nativecall.md` 9 | OB86 (m3) | stacked |
| `eff2c4952` An empty slot's refusal names a context without a description <unknown> | Task 4, the fix wave, `kb-nativecall.md` 9 | OB72 (E5) | stacked |
| `3d570cf61` No allocation wrapper answers a request for 0 bytes with NULL (OB25) | Task 6, `kb-small.md` | OB25 | applies alone |
| `7f2ba3cc4` ALIGNOF is C11's _Alignof on GCC and Clang, checked at compile time (OB35) | Task 6, `kb-small.md` | OB35 | applies alone |
| `bf4c75589` Specialisation candidates are in a heap snapshot, every reference described (OB42, OB120) | Task 6, `kb-small.md` | OB42, OB120 | applies alone |
| `56a479c10` A load whose repossession targets a young object or STable is refused (OB121; OB24 struck) | Task 6, `kb-small.md` | OB121, OB24 struck | applies alone |
| `bcf8e4a22` NFA's reader stores the fates through the write barrier (OB122) | Task 6, `kb-small.md` | OB122 | applies alone |
| `8c0728fcd` An unsigned result taken into an object is boxed as unsigned (OB111, OB113) | Task 5, `kb-spesh.md` | OB111, OB113 | applies alone |
| `6a87528d8` captureposarg_u takes an unsigned argument (OB33) | Task 5, `kb-spesh.md` | OB33 | applies alone |
| `4132b9f5a` Inlining does not reallocate an empty type map to a size of 0 (OB60) | Task 5, `kb-spesh.md` | OB60 | applies alone |
| `7f7bbaea8` objprimspec of a P6int type is folded only once its answer is final (OB46) | Task 5, `kb-spesh.md` | OB46 | applies alone |
| `3d3e24aaf` dispatcher-track-attr refuses a native attribute narrower than 64 bits (OB31) | Task 5, `kb-spesh.md` | OB31 | applies alone |
| `17873bb99` A dispatch value outcome of kind uint is delivered, not an oops (OB32) | Task 5, `kb-spesh.md` | OB32 | applies alone |
| `b65a073ba` The positional and associative ops refuse a type object in JIT-compiled code (OB23, OB117) | Task 5, `kb-spesh.md` | OB23, OB117 | applies alone |
| `769c141bd` box_u of 0 to 14 gives the int cache's object everywhere, tested as unsigned (D9) | Task 5, `kb-spesh.md` | D9 | applies alone |
| `5ca80115c` A box/unbox pair is removed only when the box keeps every value (OB29) | Task 5, `kb-spesh.md` | OB29 | applies alone |
| `a4c6e3718` Only the throw that sets an exception's origin marks its caller chain (OB56) | Task 5, `kb-spesh.md` | OB56 | stacked |
| `d35bbc898` The JIT reads attribute offsets and object sizes as unsigned 16 bits (OB63) | Task 5, `kb-spesh.md` | OB63 | stacked |
| `5faf1b3b6` Partial escape analysis reads attribute offsets as unsigned (OB110) | Task 5, `kb-spesh.md` | OB110 | applies alone |
| `bf75537bf` The cast to a num box refuses a width it has no case for (P3) | Task 4, the follow-up, `kb-small.md` | OB83, P3 | applies alone |
| `c294d9bb7` The allocation wrappers' path after a NULL is one cold call (OB25) | Task 6, `kb-small.md`, the follow-up | OB25 | stacked |
| `3b7c7aca3` Only the throw that sets an origin walks, from the frame it set (OB56, OB181) | Task 5, `kb-spesh.md`, after the review | OB56, OB181 | stacked |
| `c0c9064c5` The sleep op unblocks in C before it returns to JIT code (OB13) | OB13, `kb-ob13.md` | OB13 | applies alone |
| `b40c6b0e6` A throw that loses the origin swap runs no write barrier (K21) | Task 5, `kb-spesh.md`, K21 | OB56 | stacked |
| `0602263cd` coerce_us prints its value as unsigned (OB182) | the last wave, `kb-last-wave.md` | OB182 | applies alone |
| `ee7efb9a4` VMArray's spesh hook rewrites elems only on a concrete object (OB183) | the last wave, `kb-last-wave.md` | OB183 | applies alone |
| `1d24998c6` The P6 family lowers an unbox only of a concrete object (OB183's siblings) | the last wave, `kb-last-wave.md` | OB189 | neither: needs rewriting |
| `619ec4a51` An inlined member's bind refuses a value that is no struct (OB188) | the last wave, `kb-last-wave.md` | OB188 | stacked |
| `a99a98ddc` The struct readers refuse an inlined member of another REPR (OB188) | the last wave, `kb-last-wave.md` | OB188 | stacked |

A proposed order, when the owner reopens upstream work (`kb-evidence.md` 12): the 43 that apply alone, one
pull request an area as the VMArray interlude did (spesh and JIT: Task 5's; serialization: OB121, OB122,
`bfdd27f90`; native call: Task 4's; allocation: OB25, OB35), then the stacked series with their bases.
Two of the stacked series are best sent as one commit each, as the rows above say for Task 2: OB56
(`a4c6e3718`, `3b7c7aca3`, `b40c6b0e6`) and OB25 (`3d570cf61`, `c294d9bb7`). The fix of the final
review's I1 (OB192), being made now, is not in this list.
