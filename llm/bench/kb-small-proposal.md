# Four small entries at the tip, and a proposal (Step 0 of Task 6)

Step 0 of Task 6 of "the other known bugs" (spec `traces/llm/specs/2026-12-07-known-bugs-design.md`,
"Approach" and "Task 6"): OB25, OB35, OB42, OB24. Written 2026-12-09 against MoarVM `240095695` (branch
`zig-known-bugs`), nqp `0a9a097f8`, Rakudo `96e42c25eb`. Sources were read with `git show 240095695:<path>`;
nothing under `src/` was changed and nothing was built. Upstream `fcbdd7ab7` has the same `alloc.h`,
`MVMSpeshCandidate.c`, `MVMStaticFrameSpesh.c` and `arg_guard.c` as the tip (`git diff --stat`); its
`moar.h` differs by one line elsewhere and its `normalize.c` lacks OB9's fix, which does not touch line 172.

Every statement of fact is marked **[run]** (a program ran here; the output is kept, path given) or
**[read]** (the source was read, nothing ran). "Decided by me" marks a choice with one defensible answer in my
reading; the owner can overrule any of them.

Paths below are relative to `traces/llm/bench/`. The programs are in `ob-repro/KB6-small/` (`run.sh`, `ob25/`,
`ob42/`), the outputs in `kb-small-raw/`: `summary.tsv` (one row per case, prefix and setting) and one
`<case>.<prefix>.<setting>.txt` per row. Prefixes: `kb5-c4` (C REPRs, `-Dzig-reprs=false`), `kb5-zz` (the
default build), `kb5-a4`, `kb5-az` (AddressSanitizer, run by the `nqp-m`/`rakudo-m` of `kba-zz`), `kb5-d4`
(Debug, C REPRs), all at the tip's code. `sh ob-repro/KB6-small/run.sh kb-small-raw` makes every row but the
census; `KB6_CENSUS=only` makes the census rows (section 7).

## 1. In short

| entry | at the tip | evidence | from Raku without `nqp::` ops | C site | Zig twin |
|---|---|---|---|---|---|
| OB25 | reproduced (by a debugger that answers the request as such a C library would) | `ob25-forced-*` rows: "MoarVM panic: Memory allocation failed; could not allocate 0 bytes" on `kb5-zz` and `kb5-c4`, from nqp, from `"".NFC` and from `"".ords` | yes: `"".NFC`, `.NFD`, `.NFKC`, `.NFKD`, `.ords` | `alloc.h` 1-56 (the wrappers); `normalize.c` 172 and the other callers of section 2.1 | none of its own: the Zig code calls the same C wrappers (translate-c) and never asks for 0 bytes |
| OB25, widened | read and run | census: 19 sites in nqp, 15 in Raku ask for 0 bytes; one of them in every frame without lexicals | yes, all of them | section 2.1, table | none |
| OB35 | confirmed by reading; the trap of a sanitized build is on record from 2026-12-05 | `p6-int-raw/unit-safe-probe-trap.log` (not run again) | not observable | `moar.h` 108-117; 39 uses in 13 REPR files, one in `moar.h` 121 | the Zig REPRs use `@alignOf`; `gc/allocation.zig` 42 has a wrong comment |
| OB42 | confirmed, and wider than registered: no candidate is in a heap snapshot at all | `ob42-snapshot` rows: "0 objects of type SpeshCandidate", 56 specialisations made in the same program | yes (any heap snapshot of a Raku program) | `MVMSpeshCandidate.c` 25-37, 171; `MVMStaticFrameSpesh.c` 72-76 (new, OB120) | none (shared C) |
| OB24 | not a defect as registered (the object being read is in the old generation on every path, and marked); one hole found: a repossessed object that is still young (new, OB121) | read | no (the hole needs `nqp::createsc`/`nqp::scsetobj`) | `serialization.c` 3035-3064 and every REPR's `deserialize` | the Zig `deserialize` of VMArray, P6int, P6num, P6str: the same argument |

- OB25 is not about `strtocodes`. Today every frame of a routine without lexicals asks `MVM_calloc(1, 0)` and
  `MVM_calloc(1, 0)` again (`bytecode.c` 712-713): on a C library whose `malloc(0)`/`calloc(1, 0)` is NULL, MoarVM
  panics before the first line of any program. The fix belongs in the wrappers. **[run]** (census) and **[read]**.
- OB42 as registered (a candidate's references reported "unknown") does not happen: candidates never reach a
  snapshot, because `MVMStaticFrameSpesh`'s `describe_refs` names only the statistics, not its candidates or its
  argument guard. Installing OB42's function alone would change no snapshot. **[run]**
- OB24: sound for every object deserialization itself allocates; the one way a young object becomes "the object
  being read" is a repossession of an object a program put into a serialization context at run time.
  **[read]**
- Three questions for the owner (section 5); three new register entries, OB120 to OB122 (section 6.3).

## 2. Each entry at the tip

### 2.1 OB25: `MVM_malloc(0)`, and every caller that asks for 0 bytes

**The wrappers** (`src/core/alloc.h` 1-56, the same upstream) **[read]**:

| wrapper | calls | what it does with a NULL result |
|---|---|---|
| `MVM_malloc(size)` | `mi_malloc` / `malloc` | panics, whatever the size |
| `MVM_calloc(num, size)` | `mi_calloc` / `calloc` | panics, whatever the size |
| `MVM_realloc(p, size)` | `mi_realloc` / `realloc` | panics only for `size > 0`; NULL for size 0 is returned |
| `MVM_recalloc(p, old, size)` | `mi_realloc` / `realloc` | the same as `MVM_realloc` |

The fixed-size allocator named in the brief no longer exists: upstream removed it in `2a8c494e1` ("Remove the
fixed size allocator (FSA)"); `git grep fixed_size` finds nothing in `src/` at the tip. **[read]**

**What the allocators do with 0** **[read]**:

- mimalloc (the port's default and upstream's default where `<stdatomic.h>` exists, Configure.pl 419-431;
  v3.7.0, `3rdparty/mimalloc/src/alloc/alloc.c`): `mi_malloc(0)` returns a block (209: a zero size becomes one
  word); `mi_calloc(n, 0)` the same through `mi_theap_zalloc`; `mi_realloc(p, 0)` "reallocate[s] to a
  zero-sized block (and don't return NULL, just as mi_malloc(0))" (542). None returns NULL for 0.
- glibc: `malloc(0)` and `calloc(n, 0)` return a unique minimal chunk; `realloc(p, 0)` with `p` not NULL frees
  `p` and returns NULL, which `MVM_realloc` accepts. So upstream on glibc never panics for 0 bytes either.
- The C standard (C17 7.22.3p1): "If the size of the space requested is zero, the behavior is
  implementation-defined: either a null pointer is returned, or the behavior is as if the size were some
  nonzero value". C23 makes `realloc(p, 0)` undefined behaviour.
- AddressSanitizer's allocator (`kb5-a4`, `kb5-az`, mimalloc off) returns a block for 0 bytes: the
  `ob25-nqp`/`ob25-raku` rows on those prefixes return like the others. **[run]**

So no build here shows OB25 by itself. **[run]**: `ob25-nqp` and `ob25-raku` on the four prefixes, specialiser
on and off for nqp, all "returned; elems 0" / "()".

**The reproduction** **[run]**: `ob25/force-null.gdb` plays a C library whose `malloc(0)` is NULL for one
request, the first allocation of `MVM_unicode_string_to_codepoints` (`normalize.c` 172). In the release builds
`mi_malloc` is inlined there (a fast path tested at +149, the slow path's result at +1346); the script prints
those instructions, then sets the block to NULL when the size register is 0. `kb5-zz` and `kb5-c4` compile the
function to the same instructions. Result, rows `ob25-forced-nqp`, `ob25-forced-raku-NFC`,
`ob25-forced-raku-ords` on both prefixes:

```
ENTERED MVM_unicode_string_to_codepoints
FORCED the block of MVM_malloc(0) (fast path) to NULL
FORCED the block of MVM_malloc(0) (slow path) to NULL
MoarVM panic: Memory allocation failed; could not allocate 0 bytes
```

The control `ob25-forced-raku-chars` (`"".chars`, which does not reach the function) prints `.chars of "":
(0,)` and exits 0: nothing in Rakudo's start-up reaches the function with "". From Raku, `Str.NFC`/`NFD`/`NFKC`/
`NFKD` (`unicodey.rakumod` 308-319) and `Str.ords` (`unicodey.rakumod` 68-74) call `nqp::strtocodes`.

**Who else asks for 0 bytes** **[run]**, census on the Debug prefix (at -O0 `mi_malloc`, `mi_calloc` and
`mi_realloc` are functions, so a breakpoint sees every request; `ob25/zero-size-census.py`), for
`ob25/empty-inputs.nqp` (string, encoding and array operations on empty inputs, 50 steps) and
`ob25/empty-inputs.raku` (the same from Raku without `nqp::` ops, 38 steps). Sites (first frame outside the
wrappers), with the number of requests:

| request | asking site | nqp program | Raku program |
|---|---|---|---|
| calloc | `MVM_bytecode_finish_frame src/core/bytecode.c:712` | 798 | 2088 |
| calloc | `MVM_bytecode_finish_frame src/core/bytecode.c:713` | 798 | 2088 |
| calloc | `build_cfg src/spesh/graph.c:244` | 140 | 455 |
| calloc | `sim_stack_push src/spesh/stats.c:268` | 139 | 3405 |
| calloc | `cleanup_dead_bb_instructions src/spesh/dead_bb_elimination.c:32` | 74 | 300 |
| realloc | `merge_graph src/spesh/inline.c:1007` | 45 | 130 |
| malloc | `add_type_tuple_at_offset src/spesh/stats.c:231` | 24 | 196 |
| malloc | `copy_nameds src/core/callsite.c:153` | 3 | 8 |
| malloc | `MVM_string_utf16_decode_main src/strings/utf16.c:248` | 3 | - |
| calloc | `MVM_serialization_deserialize src/6model/serialization.c:3692` | 2 | 5 |
| malloc | `MVM_string_windows125X_decode src/strings/windows1252.c:488` | 2 | - |
| malloc | `MVM_string_ascii_decode src/strings/ascii.c:14` | 1 | 1 |
| malloc | `MVM_string_flip src/strings/ops.c:2490` | 1 | 1 |
| malloc | `MVM_string_gb18030_decode src/strings/gb18030.c:54` | 1 | - |
| malloc | `MVM_string_gb2312_decode src/strings/gb2312.c:9` | 1 | - |
| malloc | `MVM_string_shiftjis_decode src/strings/shiftjis.c:221` | 1 | - |
| malloc | `MVM_string_utf8_decode src/strings/utf8.c:241` | 1 | - |
| malloc | `MVM_unicode_string_to_codepoints src/strings/normalize.c:172` | 1 | 5 |
| realloc | `MVM_string_shiftjis_decode src/strings/shiftjis.c:322` | 1 | - |
| calloc | `plan_for_cs src/spesh/plan.c:114` | - | 10 |
| calloc | `plan_for_cs src/spesh/plan.c:116` | - | 10 |
| malloc | `MVM_spesh_plan_copy_type_tuple src/spesh/plan.c:73` | - | 4 |

Reading the sites **[read]**:

- `bytecode.c` 712-713 (`MVM_bytecode_finish_frame`): `MVM_calloc(1, num_lexicals * sizeof(MVMRegister))` and
  `MVM_calloc(1, num_lexicals)`: every static frame without lexicals, at its first call. This one alone makes
  OB25's library unusable: the first such frame panics, at start-up.
- `serialization.c` 3692: `MVM_calloc(num_contexts, sizeof(MVMFrame *))`, a unit with no serialized contexts.
- The decoders of an empty buffer: `utf8.c` 241, `utf16.c` 248, `windows1252.c` 488, `gb2312.c` 9,
  `gb18030.c` 54, `shiftjis.c` 221 and its `MVM_realloc(buffer, 0)` at 322; `ascii.c` 14 only before the empty
  string constant exists (start-up). From nqp (`nqp::decode`; `utf16.c` 248 three times: utf16, utf16le, utf16be). The Raku census does not
  reach these lines (`Buf.new.decode(...)` in twelve encodings; the Raku rows have none of them, only
  `ascii.c` 14 from start-up); why not was not looked into.
- `ops.c` 2490 (`MVM_string_flip` of ""), `normalize.c` 172 (OB25 itself), `callsite.c` 153 (`copy_nameds` of a
  callsite whose name list is empty but present).
- The specialiser: `stats.c` 231 and 268, `graph.c` 244, `dead_bb_elimination.c` 32, `plan.c` 73, 114, 116,
  `inline.c` 1007 (`MVM_realloc` of the lexical types to 0 when neither frame has lexicals). Their counts
  depend on what the specialiser thread did; they are reached by any program.
- The census is a lower bound: 501 lines of `src/` call a wrapper with a size that is not a plain `sizeof`;
  only the ones the two programs reached are listed.

**The Zig side** **[read]**: no Zig function is a wrapper of its own. Zig code calls the C inline functions
through translate-c (`c.MVM_malloc` ...), so a change in `alloc.h` reaches it unchanged. The callers do not ask
for 0: `std.mem.Allocator` returns an empty slice without calling the vtable for 0 bytes (Zig std
`mem/Allocator.zig` 295, 318, 359), so `moar.mvm_allocator` never sees 0; VMArray's `storage.alloc` returns NULL
for a zero length (`vmarray/storage.zig` 56-61) and `grow` skips the allocator (227-236); the collector's
direct calls (`gc/gen2.zig`, `worklist.zig`, `roots.zig`, `orchestrate.zig`, `finalize.zig`) ask for fixed
sizes or counts that start above 0; `hash/fixkey.zig` 162 only with `entry_size != 0`. The C VMArray
(`kb5-c4`) can pass 0 (`VMArray.c` 515-516 for a kind without storage), which the Zig twin documents as its one
pointer-value difference (`vmarray/serial.zig` 268-273).

### 2.2 OB35: `ALIGNOF`

**[read]** `src/moar.h` 107-117: `HAVE_ALIGNOF` is defined nowhere (`git grep HAVE_ALIGNOF 240095695` finds
only line 108), so GCC and Clang (and zig cc, which is Clang) take the third definition,
`((char *)(&((struct { char c; t _h; } *)0)->_h) - (char *)0)`. Uses at the tip (`git grep -o`, `src/zig` left out): 39 in 13
REPR files and one in `moar.h` 121 (`MVM_ALIGN_SECTION_MASK`); upstream `fcbdd7ab7` has 35 and the one. Types:
`void *` (22), `MVMObject *` (4), `MVMint64`, `MVMnum64` (3 each, one of the `MVMint64` in `moar.h`), `AO_t`
(2), `MVMint8`, `MVMint16`, `MVMint32`, `MVMnum32`, `MVMNativeCallBody`, `MVMP6bigintBody` (1 each).
(`test/layout_probe.c`'s `MOAR_PROBE_ALIGNOF` is its own macro, not counted.)

What the standard and the compilers make of it **[read]**:

- C17 6.5.6p9: a subtraction of two pointers is defined only when both point into the same array object; a
  null pointer points to none. 6.5.2.3 with 6.3.2.3: `->` on a null pointer is a member access through a
  pointer that points to no object. Undefined behaviour by the letter. The result is also not an integer
  constant expression (6.6), so `ALIGNOF` cannot appear in a `_Static_assert` or a case label in strict C.
- Clang: `-fsanitize=null` (part of `-fsanitize=undefined`) checks a member access through a null pointer;
  the port's safe test build trapped on it with "Undefined Behavior Sanitizer: Alignment, null, or object-size
  error" (`p6-int-raw/unit-safe-probe-trap.log`, 2026-12-05, a probe in test C). Clang 13 and later also has
  the warning `-Wnull-pointer-subtraction` ("performing pointer subtraction with a null pointer has undefined
  behavior"); as I recall Clang's documentation it is in `-Wextra`, which both builds pass (`build/setup.pm`
  340, `build/zig/config.zig` 233). Not checked: I compiled nothing to see whether it fires through this macro,
  and the Zig build does not print the warnings of a C file that compiles.
- GCC: `-fsanitize=null` covers member access through a null pointer as well; GCC has no warning for the
  subtraction that I know of.
- Without a sanitizer both compilers fold the expression to the padding before `_h`, which is the type's ABI
  alignment; nothing observable.

**The Zig side** **[read]**: the ported REPRs take their alignments from `@alignOf` (`p6/int.zig` 197-201,
`p6/num.zig` 153-157, P6str's storage spec), and the unit tests compare them with C probes that measure the
padding with `offsetof` (`test/layout_probe.c` 50: `offsetof(struct { char c; t _h; }, _h)`; `p6int_test.zig`
238-239, `p6num_test.zig` 255, `p6str_test.zig` 172). `gc/allocation.zig` 49 computes the section mask from
`@alignOf(c.MVMint64)`; its comment (42) says the C uses `__alignof__`, which is wrong at the tip (it uses the
padding form). VMArray does not use `ALIGNOF`.

**The fix candidates** **[read]**:

| form | value on x86-64 | value on 32-bit x86 for `MVMint64`/`MVMnum64` | defined behaviour | note |
|---|---|---|---|---|
| today (padding through NULL) | ABI alignment | 4 | no | |
| `_Alignof(t)` | ABI alignment | 4 | yes (C11; GCC and Clang accept it in `-std=gnu99` as an extension) | equals today everywhere |
| `__alignof__(t)` (defining `HAVE_ALIGNOF`) | ABI alignment | 8 (the preferred alignment) | yes | changes the storage specs, P6opaque layouts and the nursery's section size on 32-bit x86 |
| `offsetof(struct { char c; t _h; }, _h)` | ABI alignment | 4 | C23 7.21p3 makes a new type in `offsetof`'s argument undefined | what the test probe uses |

Since GCC 8 and Clang 8, `_Alignof` gives the ABI alignment (the one the padding gives) and `__alignof__` the
preferred one where they differ (their release notes, from memory; not re-read for this document).

### 2.3 OB42: MVMSpeshCandidate's `describe_refs`, and why no candidate reaches a snapshot

**[read]** `MVMSpeshCandidate.c` 25-37 defines `describe_refs` (spesh slots as "Spesh slot entry", inlines'
static frames as "Spesh inlined static frame"); the table's line 171 is `NULL /* describe_refs */`. Its
`gc_mark` (45-60), line by line against the function:

| `gc_mark` | `describe_refs` |
|---|---|
| `type_tuple[i].type`, for `i < cs->flag_count`, when `type_tuple` is set | missing |
| `type_tuple[i].decont_type`, the same | missing |
| `spesh_slots[i]`, `i < num_spesh_slots` | "Spesh slot entry" |
| `inlines[i].sf`, `i < num_inlines` | "Spesh inlined static frame" |

`MVM_profile_heap_add_collectable_rel_const_cstr` skips NULL (heapsnapshot.c 711-716), as the collector's
worklist does, so empty slots need no test of their own.

**What a snapshot holds today** **[run]**: `ob42/candidate-snapshot.nqp` calls a sub with two objects of a class
100,000 times with `MVM_SPESH_BLOCKING=1`, then writes a heap snapshot; `../PB-F-heap-snapshot-refs.py` reads
it. Rows `ob42-snapshot` and `ob42-spesh-log`, the same on `kb5-c4`, `kb5-zz`, `kb5-a4`, `kb5-az`:

```
0 objects of type SpeshCandidate in the last snapshot
1033 objects of type StaticFrameSpesh in the last snapshot
StaticFrameSpesh: lists of references that name a candidate or a guard: 0
specialisations made ("Specialization of" lines): 56
Specialization of 'sum_of_points' (cuid: <n>)
```

(The type's name in a snapshot is `SpeshCandidate`, from `bootstrap.c` 708; `MVMSpeshCandidate` finds nothing.)

**Why** **[read]**: a heap snapshot finds an object's references through `describe_refs` if the REPR has one,
else through `gc_mark` (heapsnapshot.c 474-479). `MVMStaticFrameSpesh` has one (72-76), and it describes only
the statistics (`MVM_spesh_stats_gc_describe`); its `gc_mark` (26-36) also marks the argument guard's STables
(`MVM_spesh_arg_guard_gc_mark`) and every candidate. So the snapshot never reaches a candidate from its static
frame. The other place the collector finds a candidate, a frame's `spesh_cand` (`gc/roots.c` 420), is not a
reference in a snapshot either: the snapshot's frame item (heapsnapshot.c 563-) adds caller, outer, registers
and lexicals. `MVM_spesh_arg_guard_gc_describe` (arg_guard.c 623-637) exists and nothing calls it (`git grep`
finds the definition and the declaration only). This is OB120 (new, section 6.3).

So installing OB42's function alone changes no snapshot: the objects it would describe are not in the
snapshot. OB42 and OB120 are one fix.

### 2.4 OB24: the object being read, in unrooted C locals

**[read]**, `serialization.c` at the tip unless named.

**The locals.**

| site | locals held across a call that can allocate or block | the calls |
|---|---|---|
| `deserialize_object` 3035-3064 | `obj` | `REPR(obj)->deserialize(...)` |
| P6opaque.c `deserialize` | `root`, `data` (after `MVM_p6opaque_real_data`) | `allocate_replaced_body`, the flattened REPRs' `deserialize`, `MVM_serialization_read_ref` |
| MVMHash.c `deserialize` | `root`, `body`, `hashtable` (`key` is rooted since OB5) | `MVM_serialization_read_str`, `read_ref`, `MVM_str_hash_insert_nocheck` (malloc) |
| VMArray.c `deserialize` and Zig `vmarray/serial.zig` 274-286 | `root`, `body` | `read_ref`, `read_str` (OBJ, STR kinds) |
| MultiDimArray.c, KnowHOWREPR.c, KnowHOWAttributeREPR.c, CStr.c, NFA.c, NativeCall.c, P6bigint.c `deserialize` | `root`, `body` | `read_ref`, `read_str` |
| P6str.c and Zig `p6/str.zig` 182-186; P6int, P6num (C, and Zig `p6/shared.zig` 407) | `root`, `data` | `read_str` (P6str); P6int and P6num read numbers only and do not allocate |
| `deserialize_stable` 2815- | `st`, and the second STable `read_aside_st`, which is rooted (2858-2860) | the REPR's `deserialize_repr_data` |

**Is `allocate_in_gen2` raised on every path that reaches them?** Yes. `deserialize_object` is called only from
`work_loop` (3087-3109, the call at 3103), and `work_loop` only from four places, each after raising it:
`MVM_serialization_demand_object` (3319, loop 3328), `MVM_serialization_demand_stable` (3385, 3394),
`MVM_serialization_demand_code` (3427, 3435) and `MVM_serialization_deserialize` (3683, 3741). The
repossession loops (3727-3730) run inside the last one's raised span, and the demand's install of a
repossession target raises it too (3279-3283). Task 2's unwinder (`MVM_serialization_unwind_reader_entries`,
3217-3238) puts back the count each entry found when an exception abandons the reader; nothing in the reader
runs after it, and the next demand raises it again. The Zig collector reads the same flag: its object
allocators go through `c.MVM_gc_allocate_zeroed` (`gc/allocation.zig` 96-98), the C inline that tests
`tc->allocate_in_gen2` (allocation.h 12-16).

**Can a collection run at those calls?** Not one this thread starts: with the flag raised it allocates in the
old generation and never fills its nursery. But another thread's can: `MVM_serialization_read_ref` of a
reference into another serialization context reaches `MVM_sc_get_object` -> `MVM_serialization_demand_object`
(or the STable or code demand) of that context, whose `MVM_reentrantmutex_lock` marks the thread blocked
(ReentrantMutex.c, `MVM_gc_mark_thread_blocked` around `uv_mutex_lock`) unless the thread already holds that
mutex. While it is blocked, a collection another thread starts runs, and collects this thread's nursery for it.
Nothing in the reader or a REPR's `deserialize` runs bytecode, so there is no other safepoint.

**Is the object being read in the nursery?** It is `root_objects[i]` of the reader's context, put there by one
of:

- `stub_object` (2285-2302): `st->REPR->allocate` or `MVM_gc_allocate_type_object`, called only from the
  demand (inside the raised span, 3323) and `MVM_serialization_deserialize`'s path (inside it). Old generation.
- `install_object_repos` / `repossess` (3130-3163, 3478-3527): the object of *another* context that this unit
  repossesses, `MVM_sc_get_object(orig_sc, ...)`. It is in the old generation when that context was itself
  deserialized, which is the case for every repossession nqp and Rakudo make (the original is in a unit loaded
  earlier). It can be a young object only when a program made that context at run time and put a fresh object in
  it (`nqp::createsc` with the handle the unit depends on, `nqp::scsetobj`) before loading the unit. That is
  OB121 (new).
- The parameterization intern path (3299-3313) puts an existing parameterization in the slot and adds no work:
  `deserialize_object` does not run on it.

**Is it marked in a full collection?** Yes: it is in `root_objects` of the reader's context, which is rooted
for the whole read (`MVMROOT(tc, sc)` in each demand; the operand register of the `deserialize` op for
`MVM_serialization_deserialize`), and the context's `gc_mark` marks `root_objects`. A repossession target is
stored in the slot before it is queued (3158 for an install; 3498-3501, queued at 3526). So an old object being read is neither moved nor
swept.

**Conclusion per site.** Every row of the table is sound for an object in the old generation, which every
object deserialization allocates is; the body pointers are sound with it (an old object's body does not move;
P6opaque re-derives `data` after `allocate_replaced_body`). The one case that is not: a repossession target that
is still in the nursery (OB121). Then `obj`, `root` and the body pointers of whichever REPR reads it go stale if
another thread's collection runs while this one waits for a context's mutex, and the plain stores of NFA.c
(`body->fates`) and NativeCall.c (`arg_info[i]`, `resolve_lib_name`, `resolve_lib_name_arg`), which have no
write barrier, would leave an old object pointing at a young one if the value read were young (only in the
same case: everything a read creates is old).

**Smallest reproduction (not made).** A unit B compiled with nqp that repossesses an object of unit A (e.g. B
adds a method to a class of A at compile time); a process that does not load A but makes a context with A's
handle (`nqp::createsc`), puts a fresh object of the repossessed REPR in the repossessed slot (`nqp::scsetobj`),
then loads B; and a collection while the REPR's `deserialize` waits in a cross-context demand. The last part
needs a second thread allocating at the right moment (timing), or a debugger `call` into the collector at that
point; there is no build option that collects at every `MVM_gc_mark_thread_blocked`, so a deterministic row
would need a new debug option. I did not write it.

## 3. The proposal

### P1. OB25: the wrappers never answer 0 bytes with NULL

**Definition.** `MVM_malloc`, `MVM_calloc`, `MVM_realloc` and `MVM_recalloc` ask the allocator for at least one
byte: `MVM_malloc(0)` asks for 1, `MVM_calloc(num, size)` with `num * size == 0` asks for `calloc(1, 1)`,
`MVM_realloc(p, 0)` and `MVM_recalloc(p, old, 0)` ask for 1. Their result is never NULL; a NULL from the
allocator is a panic, as today for every other size. Callers are not changed. (Candidate W2 of question 1;
section 5.)

What changes for a caller: nothing on mimalloc and glibc for `malloc` and `calloc` (both already return a block
for 0). On glibc `MVM_realloc(p, 0)` returns a one-byte block where it returned NULL after freeing `p`; the
callers that do it (`inline.c` 1007, `shiftjis.c` 322 in the census) store the pointer and free it later, which
works with either. On a C library whose `malloc(0)` is NULL, MoarVM starts.

**Sites.** C: `src/core/alloc.h` 1-56. Zig: none to change; the Zig callers get the C inline functions through
translate-c; the `orelse unreachable` and `.?` on `c.MVM_malloc` in `moar.zig` 334, `fixkey.zig` 162,
`gen2.zig` 211 stay true. `mvmAlloc`/`mvmRemap` (`moar.zig` 346-365) need no change.

**Tests.**
- A unit test (C test file in the repr-test root, or a Zig test that calls the wrappers): `MVM_malloc(0)`,
  `MVM_calloc(0, 8)`, `MVM_calloc(8, 0)`, `MVM_realloc(NULL, 0)`, `MVM_realloc(block, 0)`,
  `MVM_recalloc(block, 8, 0)` each return a non-NULL pointer that `MVM_free` takes. On mimalloc all six are
  non-NULL today, so this test pins the contract; it does not fail first.
- The test that fails first: the census (`KB6_CENSUS=only`, Debug prefix) lists no zero-byte request from a
  wrapper after the fix, where it lists the sites of section 2.1 today. The census sees `mi_*` calls, so it
  needs a Debug build with mimalloc (`kb5-d4`'s configuration) of the fixed code.
- `ob25/force-null.gdb` is tied to today's instructions and is not rerun after the fix (its offsets move); the
  census replaces it.

### P2. OB42 and OB120: candidates in a heap snapshot, with every reference described

**Definition.**
- `MVMSpeshCandidate`'s `describe_refs` describes what its `gc_mark` marks, in the same order: when
  `type_tuple` is set, for each `i < cs->flag_count`, `type_tuple[i].type` as "Spesh type tuple type" and
  `type_tuple[i].decont_type` as "Spesh type tuple deconted type"; then the spesh slots and the inlines as today.
  The REPR table names it (line 171).
- `MVMStaticFrameSpesh`'s `describe_refs` describes what its `gc_mark` marks: the statistics (as today), the
  argument guard through `MVM_spesh_arg_guard_gc_describe(tc, ss, MVM_load(&body->spesh_arg_guard))` (its
  existing texts: the node index), and each `spesh_candidates[i]` as "Spesh candidate".
- Decided by me, and a candidate for the owner's "no": the snapshot's frame item also adds the frame's
  `spesh_cand` as "Spesh candidate", as `gc/roots.c` 420 marks it. Left out if the owner wants the change kept to
  the two REPRs.

Texts, beside their neighbours (section 4).

**Sites.** C only: `src/6model/reprs/MVMSpeshCandidate.c` 25-37 and 171, `src/6model/reprs/MVMStaticFrameSpesh.c`
72-76, and (the frame item) `src/profiler/heapsnapshot.c` 563-. No Zig twin.

**Tests.** `ob42/candidate-snapshot.nqp` with `../PB-F-heap-snapshot-refs.py`: after the fix, "N objects of type
SpeshCandidate" with N > 0, the verdict "fixed (every reference is described)", at least one candidate whose
references include "Spesh type tuple type" (the sub `sum_of_points` is specialised for its two `Point`
arguments), and StaticFrameSpesh lists that name "Spesh candidate". Today: 0 objects, 0 lists (section 2.3).
The row is cheap enough for the nqp-level test list of the task; the PB-F reader needs Python's `zstandard`.

### P3. OB35: `ALIGNOF` is `_Alignof` on GCC and Clang

**Definition.** In `src/moar.h`, the third branch becomes `#define ALIGNOF(t) _Alignof(t)` for compilers that
define `__GNUC__` (GCC, Clang, zig cc) or `__STDC_VERSION__ >= 201112L`; the padding form stays only for a
compiler that is neither (none known to build MoarVM), and the MSVC branch is unchanged. `HAVE_ALIGNOF` and its
`__alignof__` branch are left as they are (nothing defines it), with a comment that `__alignof__` is the
preferred alignment and would change layouts on 32-bit x86. Decided by me (section 5, "decided by me"): the
only candidate that is defined and gives today's values everywhere.

`gc/allocation.zig` 42: the comment says the mask is taken from `ALIGNOF(MVMint64)` as `_Alignof` (today: "the
padding form") and that `@alignOf` is its twin.

**Sites.** C: `src/moar.h` 107-117. Zig: none (the comment only).

**Tests.** The values: new probes in `src/zig/test/layout_probe.c` that return `ALIGNOF(t)` through `moar.h` for
the eleven types of section 2.2, compared in a unit test with `offsetof` padding (the probe that is there) and
with Zig's `@alignOf` of the translated type, in the safe build (`zig build unit-test -Doptimize=safe
-Dstrip=false`, whose test C has the undefined-behaviour sanitizer). Today it traps at the first probe (the
2026-12-05 log); after the fix it passes, and the equality shows the values did not change on this platform.
`_Alignof` is an integer constant expression, so the same file can also hold `_Static_assert(ALIGNOF(MVMint64)
== offsetof(struct { char c; MVMint64 h; }, h), ...)` per type, which the padding form cannot.

### P4. OB24: struck as registered; the young repossession target refused (OB121)

**Definition.**
- `deserialize_object` gets a comment that states section 2.4's argument (the flag is raised on every path;
  the object is old and in the context's `root_objects`), and a debug assertion that the object is in the old
  generation (`obj->header.flags2 & MVM_CF_SECOND_GEN`).
- With question 2's B: `repossess` (object branch, after the slot holds `orig_obj`) and
  `install_object_repos` refuse a target that is not in the old generation, through `fail_deserialize`, with
  the text of section 4 (R1), before anything is freed or changed. Then no young object is ever read.
- OB24 is struck; OB121 is fixed by the refusal (B) or stays open (A).

**Sites.** C: `src/6model/serialization.c` 3035- (comment, assertion), 3130- and 3478- (refusal). Zig: none (the
Zig `deserialize` functions are called by the C reader and get the same guarantee).

**Tests.** For B: an nqp program in the task's tests that makes the context of unit A at run time with A's
handle, puts a fresh object in the slot B repossesses, and loads B: today it loads (and reads a young object);
after the fix it dies with R1. Writing it is part of Step 1; it needs two small units compiled with
`--target=mbc`, as `ob-repro/KB2-repossession/` does.

## 4. Every message, word for word

New descriptions in a heap snapshot (P2), beside the existing ones of the same functions:

```
existing  Spesh slot entry                       (MVMSpeshCandidate.c 32)
existing  Spesh inlined static frame             (MVMSpeshCandidate.c 36)
existing  type tuple type                        (stats.c, MVM_spesh_stats_gc_describe)
existing  type tuple deconted type               (stats.c, the same)
new       Spesh type tuple type                  (candidate's type_tuple[i].type)
new       Spesh type tuple deconted type         (candidate's type_tuple[i].decont_type)
new       Spesh candidate                        (StaticFrameSpesh's spesh_candidates[i]; a frame's spesh_cand)
```

The argument guard's references keep the form `MVM_spesh_arg_guard_gc_describe` gives them (by index).

New refusal (P4, with question 2's B), beside its neighbours in `repossess`:

```
existing  Invalid object repossession slot %u encountered
existing  Object repossession slot %u already held an unexpected object
new  R1   Object repossession slot %u targets a young object, which this unit cannot repossess
```

`fail_deserialize` puts its usual prefix in front of each. No message changes for P1 (the panic text stays for
a real out-of-memory) or P3.

## 5. Questions for the owner

1. **OB25: where is the zero-byte request fixed?** W2: the four wrappers ask for at least one byte (P1). W1: the
   wrappers accept NULL for a zero size as success and return NULL (callers then get NULL for 0 bytes, which
   every caller that indexes `count` elements tolerates; a caller that tests the pointer for "is there
   storage" would change meaning on such a library only). C: fix the callers (`normalize.c` 172 as OB9's fix did
   for `normalizecodes`, and the others of section 2.1). Facts: today every frame without lexicals asks for 0
   bytes, so with C the list is long and open-ended (501 lines of `src/` compute a size); W1 and W2 are one file;
   W2 makes every build behave as mimalloc and glibc do today (a block for 0 bytes), also for `realloc(p, 0)`,
   which C23 leaves undefined. *Recommendation: W2.*
2. **OB24 and OB121: the young repossession target.** A: strike OB24 with the comment and assertion of P4, and
   leave OB121 open, read only. B: A, and refuse a young target at the load with R1 (P4). C: root the object
   in `deserialize_object` and re-derive every body pointer after each call that can block, in every REPR's
   `deserialize` (C and the four Zig ones), and add the write barriers NFA.c and NativeCall.c lack. Facts: no
   nqp or Rakudo load reaches OB121; only a program that builds a context by hand with the handle of a unit
   it then loads does; the failure needs a collection by another thread while the reader waits for a mutex.
   *Recommendation: B*: one test at two places, and no program loses anything it could rely on.
3. **The texts**: the three snapshot descriptions and R1 (section 4), and whether the frame's `spesh_cand` is
   added to the snapshot (P2, third item). *Recommendation: as proposed, frame item included.*

| question | options | recommendation |
|---|---|---|
| 1. OB25 | W2 wrappers ask for one byte; W1 wrappers accept NULL for 0; C fix the callers | W2 |
| 2. OB24 / OB121 | A strike + assertion; B A + refuse with R1; C root and re-derive everywhere | B |
| 3. Texts and the frame item | as proposed; other words; frame item out | as proposed, frame item in |

**Decided by me** (one defensible answer each; the owner can overrule):

- OB42 and OB120 are fixed together, in this task: OB42's fix is invisible without OB120's.
- OB35: `_Alignof` (P3), not `HAVE_ALIGNOF`'s `__alignof__` (changes values on 32-bit x86) and not the
  `offsetof` form (a new type inside `offsetof` is undefined in C23); the MSVC branch is not touched; the Zig
  comment in `allocation.zig` is corrected.
- OB25 needs no change in `normalize.c` under W2.
- The plain stores of NFA.c and NativeCall.c get write barriers only under question 2's C; under B no young
  value can reach them.

## 6. For the register

Text for `cfix-open-bugs.md`; that file is not edited in this step.

### 6.1 Notes per entry

- **OB25.** Reproduced at `240095695` by `ob25/force-null.gdb` on `kb5-zz` and `kb5-c4` (the request of
  `normalize.c` 172 answered NULL: "MoarVM panic: Memory allocation failed; could not allocate 0 bytes"), from
  nqp and from Raku (`"".NFC`, `"".ords`). Not observable on mimalloc, glibc or AddressSanitizer's allocator
  (all return a block for 0). Widened: on such a C library MoarVM would not start, `bytecode.c` 712-713 asks
  `calloc(1, 0)` for every frame without lexicals; census of 19 sites (nqp) and 15 (Raku) in `kb-small-raw/`. Fix: P1.
- **OB35.** Confirmed by reading at `240095695`; uses recounted: 39 in 13 REPR files plus `moar.h` 121 at the tip (35 plus one upstream). The fix
  sketch's `offsetof` form is undefined in C23 (a type defined in `offsetof`'s argument); fix P3 (`_Alignof`).
- **OB42.** Confirmed at `240095695` and corrected: a snapshot does not take a candidate's references from
  `gc_mark`; it holds no candidate at all (`ob42-snapshot` rows: 0 objects of type SpeshCandidate after 56
  specialisations), because of OB120. Fix: P2 with OB120.
- **OB24.** Not a defect as registered: `allocate_in_gen2` is raised on every path to `deserialize_object`,
  every object deserialization allocates is old and stays marked through its context's `root_objects`; a
  collection can run during a read only while the thread waits for another context's mutex. Strike, with the
  comment and assertion of P4; the one exception is OB121.

### 6.2 To strike

- **OB24**, after P4's comment and assertion land (section 2.4 is the argument).

### 6.3 New entries

- **OB120. MVMStaticFrameSpesh's `describe_refs` omits its candidates and its argument guard** (added
  2026-12-09). `MVMStaticFrameSpesh.c` 72-76 describes only the statistics; `gc_mark` (26-36) also marks the
  argument guard's STables and every `spesh_candidates[i]`. A heap snapshot therefore holds no specialisation
  candidate (`ob42-snapshot` rows at `240095695`: 0 objects of type SpeshCandidate, 56 specialisations made)
  and none of the guard's STables through this path. `MVM_spesh_arg_guard_gc_describe` (arg_guard.c 623-637)
  is never called. A frame's `spesh_cand`, which the collector marks (`gc/roots.c` 420), is not a reference in
  the snapshot either. Run. Every heap snapshot of a process with specialised code; from Raku. Shared C, not in
  a port. Fix: P2 of `kb-small-proposal.md`, with OB42.
- **OB121. A repossession target that is still young is read through unrooted locals** (added 2026-12-09).
  `repossess` / `install_object_repos` (`serialization.c` 3478-, 3130-) put the original object of another
  context in the slot and queue it for `deserialize_object` without checking its generation. When a program has
  made that context by hand (`nqp::createsc` with the handle the unit depends on) and put a fresh object in the
  slot (`nqp::scsetobj`), the object being read is in the nursery; a collection by another thread while the
  reader waits for a context's mutex moves it, and `obj`, `root` and the REPR's body pointers go stale. Read,
  not reproduced (section 2.4 says what a reproduction needs). nqp only. Shared C reader; the Zig REPRs'
  `deserialize` are called by it. Fix: P4 with question 2.
- **OB122. NFA.c and NativeCall.c store references read during deserialization without a write barrier**
  (added 2026-12-09). NFA.c `deserialize` (`body->fates = MVM_serialization_read_ref(...)`) and NativeCall.c
  `deserialize` (`arg_info[i]`, `resolve_lib_name`, `resolve_lib_name_arg`) assign plainly where the other REPRs
  use `MVM_ASSIGN_REF`. Harmless while every value the reader returns is old (everything the reader allocates
  is); a young value (OB121's case, or an object of a hand-made context) would leave an old object pointing at a
  young one without a remembered-set entry. Read. Shared C. Fix: `MVM_ASSIGN_REF` at the four stores, with OB121
  or on its own (one line each; no question asked: decided by me if the owner wants it in this task).

## 7. Runs for the evidence job

- `sh ob-repro/KB6-small/run.sh <out>` at the fix's tip, on the new `kb*-c4`, `kb*-zz`, `kb*-a4`, `kb*-az`
  prefixes (rename `kb5-*` in `run.sh`): `ob25-nqp`, `ob25-raku` must stay as today; `ob42-snapshot` must show
  SpeshCandidate objects with every reference described. The `ob25-forced-*` rows are tied to the instructions
  of `240095695` and are not expected to apply to another build (the script prints the instructions it
  patches; a mismatch shows there).
- `KB6_CENSUS=only sh ob-repro/KB6-small/run.sh <out>`: needs a Debug prefix with mimalloc of the fixed code
  (`kb5-d4`'s configuration); after P1 no zero-byte request comes from a wrapper. The Raku half takes a few
  minutes under gdb.
- The safe unit tests of P3 (`zig build unit-test -Doptimize=safe -Dstrip=false`).

## 8. Not run, and unsure

- No build. OB35's diagnostics are from the compilers' documentation and the 2026-12-05 trap log; I did not
  check whether `-Wnull-pointer-subtraction` fires through the macro in either build.
- OB25 on a real C library whose `malloc(0)` is NULL was not run; the debugger stands in for it at one request.
  The census covers what two programs reached, not every caller.
- OB24/OB121: no reproduction; the claim that no nqp or Rakudo load repossesses a young object is by reading
  (a repossession target belongs to a unit loaded earlier, whose objects the reader made old).
- Both census rows end with exit status 1: after the program's last step, as the process ends, gdb's Python
  reports "Cannot find user-level thread for LWP <n>" once (outside the breakpoint's own handler, which catches
  its errors). Every step of both programs ran (50 and 38 `STEP` lines); at most the requests of the exiting
  threads are missing.
- Zig std was read at 0.16.0 (the copy in this workspace); the port is on 0.17.1, whose `Allocator` I did not
  read.

## 9. Files

- `ob-repro/KB6-small/run.sh`, `ob25/strtocodes-empty.nqp`, `ob25/strtocodes-empty.raku`,
  `ob25/force-null.gdb`, `ob25/zero-size-census.py`, `ob25/summarise-census.awk`, `ob25/empty-inputs.nqp`,
  `ob25/empty-inputs.raku`, `ob42/candidate-snapshot.nqp`.
- `kb-small-raw/summary.tsv` and the per-row outputs; `kb-small-raw/ob25-census-*.kb5-d4.sites.tsv`.


## The owner's answers (2026-12-09)

Verbatim, 2026-12-09: "E5 = <unknown>; the rest with your recommendations". The questions as put to the owner after the review
(`kb-reviews.md`, "Task 6, the proposal before the owner's rulings"):

| | Ruled |
|---|---|
| S1 (OB25) | W2': the wrappers keep today's path and retry with one byte only when the allocator returns NULL for a zero size (`num == 0 || size == 0`, never the product); `realloc`/`recalloc` ask for at least one byte |
| S2 (OB24, OB121) | B: strike OB24 with the comment and assertion; a load whose repossession table names a young object or STable is refused before any repossession is made (a pass over the table before the STable loop), texts below |
| S3 (OB42) | as proposed, the frame's `spesh_cand` included in the snapshot; snapshot labels "Spesh type tuple type", "Spesh type tuple deconted type", "Spesh candidate" |
| S4 | OB120 and OB122 fixed in this task |

Texts of S2 (the reviewer's wording, as put to the owner):
`Object repossession slot %u targets an object that is not in the old generation`
`STable repossession slot %u targets an STable that is not in the old generation`

The review's findings (I1 to I6, m1 to m10) are applied by the implementer.
