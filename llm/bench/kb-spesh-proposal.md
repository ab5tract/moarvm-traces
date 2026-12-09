# The specialiser, the JIT and the dispatcher: a proposal (Step 0 of Task 5)

Step 0 of Task 5 of "the other known bugs" (spec `llm/specs/2026-12-07-known-bugs-design.md`, Task 5).
It covers ten entries: OB29, OB46, OB31, OB32, OB33, D9, OB23, OB56, OB60 and OB63. OB63 is here by the
owner's ruling of 2026-12-08: the JIT reads 16-bit offset operands as signed, and it is fixed in the JIT
for the attribute offsets and for `sp_fastcreate`'s size; P6opaque's limit of 65,528 bytes stays. Two new
entries were found on the way: OB110 (partial escape analysis maps an offset through `MVMint16`) and OB111
(a native call's unsigned result boxed as signed). The form is that of `kb-nativecall-proposal.md`.

Every source line below is read at MoarVM `240095695` (`git show 240095695:<path>`), not in the working
tree, which another agent was editing. Nothing under `src/` was changed or committed. "[run]" marks what
was run at the tip; "[read]" what was only read.

Prefixes (all built at `240095695`, run-only): `kb5-c4` (`-Dzig-reprs=false`, the C control), `kb5-zz`
(the default build: Zig collector and the Zig P6 family and VMArray), `kb5-a4` and `kb5-az` (the same two
with AddressSanitizer), `kb5-d4` (Debug). One scratch build, `kbt-ob56`, was made from an export (section
2.8) and removed at the end.

Settings, as in the rows (`ob-repro/KB5-spesh/run.sh`):

| Name | Variables |
|---|---|
| spesh | none |
| blocking | `MVM_SPESH_BLOCKING=1` |
| nojit | `MVM_SPESH_BLOCKING=1 MVM_JIT_DISABLE=1` |
| expr | `MVM_SPESH_BLOCKING=1 MVM_JIT_EXPR_ENABLE=1` (the expression JIT is off by default) |
| nopea | `MVM_SPESH_BLOCKING=1 MVM_SPESH_PEA_DISABLE=1` |
| nospesh | `MVM_SPESH_DISABLE=1` |

Outputs: `kb-spesh-raw/repro/` (`kb5-c4`, `kb5-zz`; nqp rows `summary.tsv`, Raku rows `summary-raku.tsv`),
`kb-spesh-raw/repro-asan/` (`kb5-a4`, `kb5-az`), `kb-spesh-raw/ob56/` (OB56's build, runs and
instrumentation). The 100 nqp rows give the same exit status and the same output on `kb5-c4` and `kb5-zz`,
and the same exit status on `kb5-a4` and `kb5-az`. None of the code these fixes touch has a Zig twin
(section 1 says where a Zig REPR is on the path).

## 1. In short

| Entry | Status at the tip | Reach from Raku | Fix | Zig twin |
|---|---|---|---|---|
| OB29 | reproduced | `use nqp` only | P2: remove a box/unbox pair only when the box keeps all 64 bits | none (optimize.c) |
| OB46 | reproduced | `use nqp` only | P4: do not fold `objprimspec` of a P6int type that is not composed | none (optimize.c; reads P6int's REPR data, the same layout in C and Zig) |
| OB31 | reproduced | none found (no shipped tracker names a native attribute) | P5: refuse a native attribute narrower than 64 bits (Q3) | none (P6opaque.c, program.c) |
| OB32 | reproduced (MoarVM oops) | none found | P6: a uint value outcome, a new dispatch opcode | none (program.c, spesh/disp.c) |
| OB33 | reproduced | none found | P7: `captureposarg_u` takes what `captureposarg_i` takes | none (MVMCapture.c) |
| D9 | reproduced | `.WHERE` and `nqp::eqaddr` only (not `WHICH`, not `===`) | P3: `box_u` uses the int cache (Q2) | none (reprconv.c) |
| OB23 | reproduced, memory-unsafe | none found (nqp only) | P1: the JIT checks concreteness where the interpreter does (Q5) | none (the JIT); the Zig VMArray is on the path and stops at its null check |
| OB56 | reproduced on `kb5-d4` and the AddressSanitizer builds; counted on an instrumented build | yes: Rakudo's own `t/02-rakudo/26-channel-closed-promise-race.t` | P9: the walk keeps to the thread's own frames (Q1) | none (exceptions.c) |
| OB60 | confirmed by reading (no change since the valgrind runs) | any inlining | P10: no `realloc` to 0 | none (inline.c) |
| OB63 | reproduced, memory-unsafe | yes, plain Raku, a class of 4,200 attributes | P11: the JIT reads offsets and sizes as unsigned | none (the JIT) |
| OB110 (new) | reproduced (MoarVM oops in the spesh thread) | not found in two tries; nqp yes | P12: partial escape analysis reads offsets as unsigned | none (pea.c) |
| OB111 (new) | reproduced | yes, plain Raku with NativeCall | P8: box with `autobox_uint` | none (args.c) |

## 2. Each entry at the tip

### 2.1 OB29: a box/unbox pair of a narrow type is removed

[run] `KB5-spesh/ob29-box-unbox-width.nqp`, on all four prefixes: with `blocking` and `nojit`, after 200,000
calls `unbox_i(box_i(128))` into an int8 type gives 128 (the interpreter gives -128), `unbox_u(box_u(65537))`
into a uint16 gives 65537 (the interpreter 1), a num32 gives 0.1 (the interpreter 0.10000000149011612);
`nospesh` gives the interpreter's values. From Raku, `ob29-box-unbox-width.raku` (`use nqp`,
`nqp::unbox_i(nqp::box_i($value, int8))`): `blocking` first -128, after 200,000 calls 128; `nospesh` -128
both times. Rakudo itself boxes into `Int` (P6opaque with a P6bigint), which keeps every value, so no
Raku program without `nqp::` ops was found that reaches it.

[read] `try_eliminate_one_box_unbox` (optimize.c 2545-2558) rewrites the unbox into a `set` of the value
that was boxed, without asking what the box type keeps. It is reached from the box/unbox pairs
(`try_eliminate_box_unbox_pair`, 2573) and from the boolification of a boxed int
(`try_eliminate_bool_unbool_pair`, 2613-2634): the same defect gives `True` for `256` boxed into an int8
and boolified, where the interpreter gives `False` (by reading; not run).

### 2.2 OB46: `objprimspec` folded before the first compose

[run] `KB5-spesh/ob46-objprimspec.nqp` (the reviewer's program, copied), `kb5-c4` and `kb5-zz`:
`blocking` gives "after compose, specialised ask: 1; direct: 10"; `nospesh` gives 10 both ways. AddressSanitizer:
no report (it is a wrong value, not a wrong read).

[read] Only P6int can change its answer: P6num always answers 2, P6str 3; P6opaque answers 0 before and
after its compose (a probe that composed a P6opaque type with an int box target after 200,000 folded asks
gave 0 both ways [run]; P6opaque refuses any second compose, P6opaque.c 752-753). A P6int type's answer is
final once its `composed` byte (offset 16 of `MVMP6intREPRData`, the same in the Zig twin, asserted in
`p6/int.zig`) is set: a later compose with another signedness is refused ("MVMP6int: Type %s is already
composed with another width or signedness").

args.c `prim_spec` (80-89) reads a parameter type's spec the same way [read]. It is not a wrong-value path:
a type can carry a stale spec only while no object of it exists, and only a type object can then arrive;
unboxing a type object throws on every path. It is left as it is.

### 2.3 OB31: a tracked narrow attribute is read as 64 bits

[run] `KB5-spesh/ob31-track-attr.nqp`, every setting, every prefix: "the dispatcher while recording:
primspec=1 value=-33645715804376286", "WIDER THAN THE ATTRIBUTE". AddressSanitizer reports nothing: the
attribute is not last in the object, so the eight bytes stay inside it.

[read] `MVM_p6opaque_attr_offset_and_arg_type` (P6opaque.c 2715-2738) is called only from
`MVM_disp_program_record_track_attr` (program.c 1068), which reads eight bytes (1076-1082); the recorded
program does the same (`MVMDispOpcodeLoadAttributeInt`/`...Num`), and the specialiser's translation
emits `sp_p6oget_i`/`_n` (spesh/disp.c 363). Every `nqp::track('attr', ...)` in nqp's and Rakudo's sources
names an object attribute (the register, OB31 "Reach").

### 2.4 OB32: a value outcome of kind uint

[run] `KB5-spesh/ob32-uint-outcome.nqp`, every setting, every prefix: "MoarVM oops: Unknown result kind in
dispatch value outcome", exit 1.

[read] The two switches (program.c 2985-3000 and 3137-3152) know obj, int64, num64 and str. The run-time
setter that a uint arm would call exists, `MVM_args_set_dispatch_result_uint` (args.c 843-864), but it
boxes with `autobox_int` (OB111).

### 2.5 OB33: `captureposarg_u` refuses an unsigned argument

[run] `KB5-spesh/ob33-captureposarg-u.nqp`, every setting, every prefix: on a uint argument (primspec 10)
`captureposarg_u` throws "Capture argument is not an integer argument for captureposarg_u" and
`captureposarg_i` gives 5; on an int argument `captureposarg_u` gives 6.

[read] MVMCapture.c 249 tests `& MVM_CALLSITE_ARG_INT` only; `captureposarg_i` (238) tests
`& (MVM_CALLSITE_ARG_INT | MVM_CALLSITE_ARG_UINT)`. `MVM_CALLSITE_ARG_UINT` is 128, a bit of its own
(callsite.h 27).

### 2.6 D9: `box_u` of a small value is a new object each time, but not in specialised code

[run] `KB5-spesh/d9-box-u-identity.nqp`, `blocking`: `box_i` of 7 twice gives one object in 200,000 of
200,000 calls; `box_u` of 7 in 199,326 of 200,000 (the specialised `sp_fastbox_u_ic` uses the int cache,
the interpreter's `MVM_repr_box_uint` does not); `box_u` of 20 in 0. `nospesh`: `box_u` of 7 in 0.
From Raku (`d9-box-u-identity.raku`, no `nqp::` ops): two reads of 7 from `my int @` give one object
(`.WHERE`) in 200,000 of 200,000; from `my uint @` in 0 of 200,000, with both settings; `WHICH` gives
`Int|7` for both and `===` is `True`.

**Which way is right.** The int cache is used by `MVM_repr_box_int` (reprconv.c 738-746), by `autobox_uint`
(args.c 456-470, guarded by `(MVMint64)result < 0`), and by the specialiser's `sp_fastbox_u_ic`. Only
`MVM_repr_box_uint` (764-768) and the lego JIT's `box_u` (which calls it) allocate every time. The answer
for 7 should not depend on whether the box was boxed as signed or unsigned, nor on whether the code is
specialised: `box_u` should use the cache for 0 to 14.

**Who can observe it.** Only object identity: `nqp::eqaddr`, `.WHERE`, and `=:=` on containers that hold
the boxes (a probe with sigilless bindings gave `=:=` False even for int, so `=:=` is not a clean witness).
`WHICH` is `Int|7` either way, `===` is `True` either way. No test in nqp's `t/`, Rakudo's `t/` or roast
(latest `t/spec` at `9d4a9873c`) combines a native unsigned value with `.WHERE`, `nqp::eqaddr` or `=:=` [run:
grep]. Rakudo relies on the cache only as an allocation saving.

### 2.7 OB23: positional and associative ops on a type object in JIT-compiled code

[run] `KB5-spesh/ob23-typeobj-repr-ops.nqp` (generated by `make-ob23.py`; one routine per op, 200,000
rounds on two concrete objects of two types in turn, then 3 on the type object), `kb5-c4` and `kb5-zz`:

| Op | `blocking` and `expr` | `nojit` and `nospesh` |
|---|---|---|
| bindpos_i, push_i, unshift_i, setelems | exit 139 | "bindpos_i requires a concrete object (got a BOOTIntArray type object instead)" and so on |
| atpos_i, elems, existspos, splice, bindkey_o, existskey, deletekey | return a value, no throw | the interpreter's text |
| pop_i, shift_i | "MVMArray: Can't pop from an empty array" / "... shift ..." | the interpreter's text |
| atpos_o, atkey_o (controls) | null in every setting | null in every setting |

AddressSanitizer: on `kb5-a4` "unknown-crash ... WRITE of size 54060822074228744" in VMArray.c
`zero_slots` under `set_size_internal_with`, from `MVM_repr_bind_pos_i` called by JIT code; unshift_i a
SEGV in VMArray.c 891. On `kb5-az` the Zig VMArray stops at its null check (`moar.nullDeref`,
`src/zig/moar.zig` 106) under `vmarray.kinds.dispatch`: a crash, not a wild write.

[read] The interpreter checks with `CHECK_CONC` and then calls the REPR directly (interp.c 2120-2128,
2419-2428, 2447-2453). The lego JIT calls the `MVM_repr_*` functions of `op_to_func` (graph.c 205 and the
rest of that table) with no check; of them only `MVM_repr_at_pos_o` and `MVM_repr_at_key_o` handle a type
object. The expression JIT's templates (`core_templates.expr` 1144-1580) call the REPR functions directly,
with no check. The lego JIT already has the idiom (emit.dasc 2064-2067, `assign`: `test_type_object`,
then `throw_for_object MVM_exception_throw_not_concrete, op_name, ...`), and so do the templates
(`core_templates.expr` 1776, 1788, `markcodestatic`).

From Raku: not reached. 32 Raku methods called on type objects (`Array.push`, `Hash.AT-KEY`, `Buf.elems`
and so on) never let a type object reach a raw op [run].

### 2.8 OB56: `run_handler` walks frames that another thread is leaving

**Who stores, who reads** [read, then counted]. The only store of NULL into a heap frame's `extra` is
`exit_heap_frame` (callstack.c 600-616): the thread that leaves the frame frees the block at its next
safepoint and stores NULL. callstack.c 200 touches only new stack frames. The reader is `run_handler`
(exceptions.c 397-402): on an `INVOKE` handler it walks the exception's `origin` and its `caller` chain and
calls `MVM_frame_extra` on each frame, which reads `f->extra`, allocates a block and stores it when the
field is NULL, and returns `f->extra` (frame.c 1750-1754, a second load). The exception object may come
from another thread: `MVM_exception_throwobj` (807-812) sets `origin` only when it is NULL, so a rethrow
on thread B of an exception first thrown on thread A walks A's frames, while A may be leaving them.

[run] A build of the export with counters (`kb-spesh-raw/ob56/ob56-instrument.py`, `build-export.sh`;
`kbt-ob56`, default options, built 2026-12-09 07:58:38 CET in 67 s), ten runs of Rakudo's
`t/02-rakudo/26-channel-closed-promise-race.t`, all passing:

| Per run | Range over the ten runs |
|---|---|
| NULL stores into a heap frame's `extra` | 429,280 to 697,925 |
| of them by a thread that does not own the frame | 0 |
| frames walked by `run_handler` | 1,782,870 to 2,127,862 |
| of them owned by another thread | 351,138 to 383,572 |
| of those being left by their owner at that moment | 319 to 1,963 |
| `MVM_frame_extra` returned NULL | 0 |
| `extra` changed between two reads in the walk | 489 to 2,849 |

Lines such as "extra of a frame owned by thread 23 changed while thread 22 walked it: before set, returned
set, after the same" show the walker allocating a block into another thread's frame after the owner
cleared it (a leak, and a store that races with the owner's).

[run] The same file, uninstrumented: `kb5-c4` and `kb5-zz` 10 of 10 pass (exit 0). `kb5-d4` (Debug)
10 of 10 exit 139 after test 4. `kb5-a4` and `kb5-az` (with the AddressSanitizer runner `kba-zz`) 4 of 5
each end with "AddressSanitizer: SEGV on unknown address 0x000000000012 ... WRITE" at exceptions.c 401:39
in `run_handler` (`extra->caller_info_needed = 1` with `extra` NULL), under `MVM_exception_throwobj`
(812); the fifth run of each passes all tests and exits 1 for leaks only. Where the compiler loads
`f->extra` twice in `MVM_frame_extra`, the owner's NULL store between the two loads gives the walker NULL;
the ordinary builds load once, which is why they do not crash.

**Reach from Raku.** A Rakudo test file of the shipped suite, through `Channel`/`Promise`: an exception
broken into a promise on one thread and rethrown by `await` on another.

**Options** (Q1).

- (a) The walk stops at the first frame whose `header.owner` is not `tc->thread_id`. Cost: one compare per
  walked frame, on the exception path only. The other thread's frames keep their callers only if the
  first throw marked them (it does, when it was caught by an `INVOKE` handler, which Rakudo's `CATCH` is).
  It changes who may write `extra`: only the owner.
- (b) The walk runs only on the throw that sets `origin` (the first). Cost: none. A rethrow on the same
  thread no longer marks either; same reasoning about the first throw.
- (c) Atomics: `MVM_frame_extra` stores with a compare-and-swap, `exit_heap_frame` with an exchange. The
  walker can still mark a frame whose owner then frees the block, so the mark is lost or leaks;
  `exit_heap_frame` is on every return from a heap frame.
- (d) A lock: rejected, `exit_heap_frame` is hot.

Recommendation: (a). MVMContext.c 277 marks `caller_info_needed` the same way while walking a context's
callers; whether that walk can reach another thread's frames was not worked out.

### 2.9 OB60: `realloc` with a size of 0

[read] inline.c 996-997 and 1007-1008 at `240095695` are the lines valgrind reported at `14ad9984a`
(`git diff 14ad9984a 240095695 -- src/spesh/inline.c` is empty). `MVM_realloc` (alloc.h 27-37) panics only
for a size above 0. Not run again (valgrind runs in podman; the valgrind runs of `kb-valgrind.md` section
8 stand).

### 2.10 OB63: the JIT reads 16-bit offsets and sizes as signed

[run] `kb5-c4` and `kb5-zz` (and the AddressSanitizer pair, the same exit statuses):

| Row | spesh / blocking | nojit / nospesh |
|---|---|---|
| KB3's big row, 4,200 attributes, slot 4,150 (offset 33,232) read by a method, nqp | exit 139 (`blocking`, `nopea`); AddressSanitizer: SEGV READ in `MVM_spesh_log_return_type` | right |
| `make-big-spesh.py alloc 4200 4150`, objects made by a hot routine (`sp_fastcreate` of size 33,632) | lego: right; `expr`: exit 139, AddressSanitizer: SEGV READ in P6opaque `gc_mark` | right |
| Raku, `KBBig.new(slot4150 => $v).slot4150` (`make-big-raku.py 4200 4150`, no `nqp::` ops) | `spesh`: exit 139 on `kb5-c4`, a wrong object on `kb5-zz` ("Cannot resolve caller infix:<===>(BOOTStaticFrame, Str:D)"); `blocking`: a wrong object (`NQPRoutine`, `BOOTStaticFrame`) | right |
| Raku, KB3's big row (`make-big-class.py raku 4200 4150`) | `spesh`: exit 139; `blocking`: "some gave something else than the bound string" | right |
| the same with 100 attributes | right | right |

**Sites** [read]:

| Where | Ops | Today |
|---|---|---|
| emit.dasc 781 | `sp_p6oget_*`, `sp_p6ogetvc_o`, `sp_p6ogetvt_o`, `sp_getvc_o`, `sp_getvt_o` | `MVMint16 offset = ins->operands[2].lit_i16` |
| emit.dasc 890 | `sp_bind_*` | the same, operand 1 |
| emit.dasc 918, 927, 941 | `sp_get_*` | the same |
| emit.dasc 954, 965 | `sp_deref_get_*`, `sp_deref_bind_*` | the same |
| emit.dasc 980 | `sp_p6obind_*` | the same |
| emit.dasc 2441 | `sp_fastbox_*` (the offset of the boxed value) | the same |
| emit.dasc 2496, 2576 | `sp_add_I`/`sub_I`/`mul_I`, `sp_bool_I` (bigint offsets) | the same |
| emit.dasc 417 (`emit_fastcreate`) | `sp_fastcreate` size | already `MVMuint16` |
| expr.c 234-236 | every operand declared `int16` | sign-extended |
| `core_templates.expr` 2931-2939 | `sp_fastcreate` size | through expr.c |
| `core_templates.expr` 2941-2967, 2969-2975, 2977, 2988 | `sp_p6oget_*`, `sp_p6ogetvt_o`, `sp_p6oget_bi`, `sp_p6obind_*`, `sp_get_o`, `sp_bind_o` | through expr.c |

The interpreter reads all of them with `GET_UI16` (interp.c 6082, 6186). The oplist declares the offsets
and the size `int16` (oplist 983-1055). graph.c's `lit_i16` reads are hints, spesh slots and argument
indices, not offsets. Spesh slot indices are also read as `MVMint16` in emit.dasc (418, 806, ...); they
are below 32,768 in every row and are not part of this fix.

**Who emits a value of 32,768 or more.** P6opaque's spesh hook (`sp_p6oget_*`/`sp_p6obind_*` offsets and
the create rewrite's `sp_fastcreate` of `st->size`, P6opaque.c 1983-2004); spesh/disp.c
`emit_load_attribute` (363, from a dispatch program's attribute load); partial escape analysis
materialising an object (pea.c); CStruct's hook (`sp_get_*`/`sp_bind_*` with `struct_offsets[slot]`,
CStruct.c 1010-1015, 1048-1055). For CStruct, OB92 (Task 4) is the narrowing of a 32-bit offset into
the 16-bit operand at the hook; P11 makes 32,768 to 65,535 right in the JIT and leaves offsets of 65,536
and more to OB92.

**Rows that show it already.** KB3's `big-attr-4200` (`KB3-p6opaque/run.sh` and `run-raku.sh`), and the
`ob63` rows of `KB5-spesh/run.sh` and `run-raku.sh`.

### 2.11 OB110 (new): partial escape analysis maps an offset through `MVMint16`

[run] `make-big-spesh.py pea 4200 4150` (an object made, bound, read back, not escaping) and
`create 4200 4150` with `blocking` and with `nojit`, on all four prefixes: "MoarVM oops in spesh thread:
P6opaque: slot offset not found", exit 1. With `nopea`: `pea` right; `create` 1,000 of 1,000 wrong, which
is OB63's JIT.

[read] pea.c 392-395 `attribute_offset_to_reg(..., MVMint16 offset)` passes the offset to
`MVM_p6opaque_offset_to_attr_idx(..., size_t offset)` (P6opaque.c 2752-2758), which compares it with
`attribute_offsets[i]`; the callers pass `ins->operands[1].lit_i16` or
`ins->operands[1].lit_i16 - (MVMint16)sizeof(MVMObject)` (606-609) and `ins->operands[2].lit_i16` (643).
An offset of 32,768 or more becomes a negative `MVMint16` and then a huge `size_t`. Reach from Raku: two
attempts (a class of 4,200 attributes, the object made and read in one hot routine) did not trigger the
analysis; from nqp it is reached.

### 2.12 OB111 (new): a native call's unsigned result is boxed as signed

[run] `KB5-spesh/ob111-native-uint-return.raku` (NativeCall, `-I<rakudo>/lib`), `kb5-c4` and `kb5-zz`, both
settings: `strtoul` (`--> ulong`) of "18446744073709551615" into a scalar gives -1, into a native `uint`
18446744073709551615; `--> ulonglong` and `--> uint64` in a string give -1.

[read] `MVM_args_set_dispatch_result_uint` (args.c 843-864) boxes the `MVM_RETURN_OBJ` case with
`autobox_int`; `autobox_uint` (456-470) exists. Callers: nativecall_dyncall.c 1249-1316, nativecall_libffi.c
1241 and 1275.

## 3. The proposal

Every fix goes test first, then the C, then the Zig twin where there is one; for these sites there is
none, so the third step is "none" and the test runs on `kb5-c4`'s and `kb5-zz`'s selections alike.

### P1. OB23: the JIT checks concreteness where the interpreter does

**Behaviour.** In JIT-compiled code, each op of section 2.7 on a type object throws the interpreter's
exception, "<op> requires a concrete object (got a <type> type object instead)", instead of calling the
REPR. Where the specialiser's facts say the operand is concrete, no check is emitted.

Testable: `ob23-typeobj-repr-ops.nqp` for every op gives "died 3" and the interpreter's text with
`blocking`, `expr`, `nojit` and `nospesh`; `atpos_o` and `atkey_o` keep returning null on a type object.

**Where** (Q5 (i), the recommendation). Lego JIT: in emit.dasc, for the ops of graph.c's `op_to_func`
table that take an object operand to a positional or associative REPR function, emit `test_type_object`
and `throw_for_object MVM_exception_throw_not_concrete, "<op>", <reg>` before the call, as `assign` does
(2064-2067), unless the operand's facts carry `MVM_SPESH_FACT_CONCRETE`. Expression JIT: the templates of
those ops get the guard that `markcodestatic` has (`core_templates.expr` 1776). `MVM_repr_*` do not change.

**Callers.** JIT code only. An nqp program that does this today crashes or returns a value that the
interpreter refuses, depending on whether the routine is compiled yet.

**Message.** None new: the interpreter's text (exceptions.c 924).

**Test.** A new `t/` file of MoarVM's nqp tests is not the form here; the test is a row: `ob23` in
`KB5-spesh/run.sh` with the expectation "died 3" for every op on every setting, plus a check that the
controls are unchanged.

### P2. OB29: remove a box/unbox pair only when the box keeps every value

**Behaviour.** `try_eliminate_one_box_unbox` removes the pair only when the box type is known to the
specialiser and stores what is boxed without change: a P6int or P6num of 64 bits, or a P6opaque whose
unbox slot for that primitive is a P6bigint or a 64-bit P6int or P6num (Rakudo's `Int` and `Num`).
Otherwise the pair stays. The bool/unbool path goes through the same function and gets the same rule.

Testable: `ob29-box-unbox-width.nqp` and `.raku` give the interpreter's values with every setting; a
spesh log of `round_trip` with a 64-bit type still shows the pair turned into a `set`.

**Callers.** Code that boxes into a narrow type and unboxes in the same routine gets the interpreter's
(narrowed) value instead of the full one. Code that boxes into `Int`, `Num`, `int`/`num` (64-bit) keeps the
elimination. A box whose type the specialiser does not know loses the elimination (cost row P2).

**Messages.** None.

**Where.** optimize.c 2545. Reading P6opaque's unbox slots needs a P6opaque function (P6opaque.c is Task 3's
file): `MVM_p6opaque_box_keeps_value(tc, st, primitive)`, beside `MVM_p6opaque_get_bigint_offset`.

### P3. D9: `box_u` uses the int cache

**Behaviour.** `MVM_repr_box_uint` returns the cached object for a value from 0 to 14 when the type has a
cache, as `MVM_repr_box_int` does for -1 to 14; the value is tested as unsigned (`val < 15`), so 2^64-1
is never taken as -1.

Testable: `d9-box-u-identity.nqp` gives one object in 200,000 of 200,000 for `box_u` of 7 with every
setting, 0 for 20; `d9-box-u-identity.raku` gives one object for the uint array; `box_u` of 2^64-1 into
`BOOTInt` unboxes as 2^64-1 (not the cached -1).

**Callers.** Code that boxes a small unsigned value gets a shared object, as it already does in
specialised code and through `autobox_uint`. Code that compared two such boxes by identity and relied on
their being different breaks; none was found (section 2.6). The alternative (Q2 (ii)) is to drop the cache
from `sp_fastbox_u_ic` and `autobox_uint`, so that unsigned boxes are never shared.

**Messages.** None. **Where.** reprconv.c 764-768.

### P4. OB46: do not fold `objprimspec` of a type whose answer can change

**Behaviour.** `optimize_objprimspec` folds only when the known type is not a P6int, or is a P6int whose
REPR data says composed. Otherwise the instruction stays and is asked at run time.

Testable: `ob46-objprimspec.nqp` gives "after compose, specialised ask: 10; direct: 10" with `blocking`; a
spesh log of a routine that asks a composed P6int type still shows `const_i64_16`.

**Callers.** None that can see a difference, but code that asks about a P6int type before it is composed
(the case of the bug). The rejected alternative (Q4 (ii)) marks the type used in `optimize_objprimspec`;
it makes the compose's refusal depend on whether the specialiser has run yet.

**Messages.** None. **Where.** optimize.c 559-568; it reads `MVMP6intREPRData.composed`, whose layout the
Zig P6int asserts.

### P5. OB31: refuse to track a native attribute narrower than 64 bits

**Behaviour** (Q3 (i)). `MVM_p6opaque_attr_offset_and_arg_type` throws when the attribute is a P6int or a
P6num of fewer than 64 bits. A 64-bit native, a string or an object attribute are as today.

Testable: `ob31-track-attr.nqp` dies with the text below while recording; the same program with a 64-bit
attribute gives the value; every setting alike.

**Callers.** A dispatcher that tracks such an attribute gets an exception instead of a wrong value. None in
nqp or Rakudo (section 2.3); the census (section 7, C1) counts every tracked attribute's kind and width
in the suites.

**Message.** New, beside its neighbours in program.c 1057-1060 (it is thrown in P6opaque.c, from the only
caller):

| New | Neighbours |
|---|---|
| `Can only use dispatcher-track-attr on a native attribute of 64 bits (attribute %s is %d bits)` | `Can only use dispatcher-track-attr on a P6opaque`; `Can only use dispatcher-track-attr on a concrete object`; P6opaque.c 2736 `Cannot use this kind of attribute like an argument` |

`%s` is the attribute's name, `%d` its width.

**Where.** P6opaque.c 2725-2737 (Task 3's file).

### P6. OB32: a value outcome of kind uint

**Behaviour.** A dispatch whose outcome is a tracked value of kind uint sets the result through
`MVM_args_set_dispatch_result_uint`, in the recorded program and in specialised code alike.

Testable: `ob32-uint-outcome.nqp` gives the attribute's value (2^64-1 for an all-ones uint64 attribute)
with every setting; in an object context it is boxed as unsigned (with P8).

**Where.** A new `MVMDispOpcodeResultValueUint`: program.h, labels.h, the two switches of program.c
(2985-3000, 3137-3152), the run loop (416), the dump (3515), the mark (3871), spesh/disp.c (576, 1067). The
alternative, mapping it onto the int opcode, boxes 2^63 and above as negative.

**Callers.** A dispatcher that does this today stops the VM with a MoarVM oops. **Messages.** None new; the
"Unknown result kind" oops stays for kinds that do not exist.

### P7. OB33: `captureposarg_u` takes an unsigned argument

**Behaviour.** MVMCapture.c 249 tests `& (MVM_CALLSITE_ARG_INT | MVM_CALLSITE_ARG_UINT)`, as
`captureposarg_i` does. An int argument is still read as its bits.

Testable: `ob33-captureposarg-u.nqp`: a uint argument gives its value, an int argument 6 as today.
**Callers.** Code that caught the exception now gets a value. **Messages.** None.

### P8. OB111: a native call's unsigned result is boxed as unsigned

**Behaviour.** `MVM_args_set_dispatch_result_uint`'s `MVM_RETURN_OBJ` arm uses `autobox_uint`.

Testable: `ob111-native-uint-return.raku` prints 18446744073709551615 on every line, both settings.
**Callers.** A Raku program that got -1 for ULONG_MAX now gets 18446744073709551615. **Messages.** None.
**Where.** args.c 860. Whether it belongs to Task 4 (native calls) or here is Q6.

### P9. OB56: the walk keeps to the thread's own frames

**Behaviour** (Q1 (a)). `run_handler`'s walk (exceptions.c 397-402) stops at the first frame whose
`header.owner` is not `tc->thread_id`.

Testable: `t/02-rakudo/26-channel-closed-promise-race.t` passes 10 of 10 on `kb5-d4`'s and the
AddressSanitizer selections; with `ob56-instrument.py` applied to an export of the fixed tree, "frames
walked ... owned by another thread" is 0. A backtrace of an exception rethrown on another thread still
names the frames of the thread that threw it (a new row: `start { die "x" }` awaited, `.backtrace` lists
the `start` block).

**Callers.** A backtrace of a rethrown exception whose first throw was caught by a `GOTO` handler only, on
another thread, may stop earlier. **Messages.** None.

### P10. OB60: no `realloc` to 0

**Behaviour.** `merge_graph` reallocates `local_types` and `lexical_types` only when the new count is above
0. Testable: valgrind (in podman) on KB2's specialiser-on rows reports no "realloc() with size 0", with
the `merge_graph` line removed from `kb-valgrind-raw/kbv.supp`. **Callers.** None. **Messages.** None.

### P11. OB63: the JIT reads offsets and sizes as unsigned

**Behaviour.** Every site of the table in section 2.10 reads its offset or size as unsigned 16 bits:
emit.dasc's `MVMint16 offset = ...lit_i16` become `MVMuint16 ... lit_ui16`; in the oplist the offset and
size operands of `sp_fastcreate`, `sp_get_*`, `sp_bind_*`, `sp_deref_*`, `sp_p6oget*`, `sp_p6obind_*`,
`sp_getvc_o`/`sp_getvt_o`, `sp_fastbox_*` and the bigint ops become `uint16`, so that expr.c zero-extends
them (the generated ops files and `tools/lib/MAST/Ops.rakumod` regenerated; nqp's bytecode writer does not
write `sp_` ops).

Testable: the rows of section 2.10 give the interpreter's results with `spesh`, `blocking`, `expr` and
`nopea`; the 100-attribute rows are unchanged.

**Callers.** None can rely on the wrong read. **Messages.** None. The limit of 65,528 bytes stays.

### P12. OB110: partial escape analysis reads offsets as unsigned

**Behaviour.** pea.c 392-395 takes `MVMuint16 offset`; 606-609 and 643 read `lit_ui16` and subtract
`sizeof(MVMObject)` as unsigned. Testable: `make-big-spesh.py pea 4200 4150` and `create 4200 4150` right
with `blocking` and `nojit` (the `create` row needs P11 too). **Callers.** None. **Messages.** None.

## 4. Every message, word for word

| Fix | Site | Text | Neighbour |
|---|---|---|---|
| P1 | JIT, the ops of section 2.7 | none new: `%s requires a concrete object (got a %s type object instead)` | the same text from the interpreter (`CHECK_CONC`, exceptions.c 924) |
| P5 | P6opaque.c `MVM_p6opaque_attr_offset_and_arg_type` | `Can only use dispatcher-track-attr on a native attribute of 64 bits (attribute %s is %d bits)` | program.c 1058 `Can only use dispatcher-track-attr on a P6opaque`; 1060 `... on a concrete object`; P6opaque.c 2736 `Cannot use this kind of attribute like an argument` |
| P6 | program.c | none new; `Unknown result kind in dispatch value outcome` stays | |
| others | | none | |

## 5. Questions for the owner

Each question stands alone. A line per question answers it ("Q1: (a)").

**Q1. OB56: who may write a frame's `extra`.** Today any thread that handles an exception whose origin is a
frame of another thread reads and writes that frame's `extra` while its owner may be clearing it (section
2.8: 0 of ~500,000 NULL stores per run by a non-owner, but 351,138 to 383,572 frames per run walked by a
non-owner; 8 of 10 AddressSanitizer runs and 10 of 10 Debug runs crash). (a) Only the owner: the walk stops
at the first frame of another thread; one compare per walked frame on the exception path. (b) Only the
first throw walks (the one that sets `origin`); no cost; a same-thread rethrow no longer marks. (c)
Atomics in `MVM_frame_extra` and `exit_heap_frame`; a cost on every return from a heap frame, and the
mark can still be lost. **Recommended: (a).**

**Q2. D9: which way `box_u` goes.** (i) `MVM_repr_box_uint` uses the int cache for 0 to 14, as `box_i`,
`autobox_uint` and the specialised code do; a small unsigned box is shared everywhere. (ii) No unsigned
box is shared: `sp_fastbox_u_ic` and `autobox_uint` stop using the cache. Observable only by identity
(`.WHERE`, `nqp::eqaddr`); no test relies on either. **Recommended: (i)** (fewer allocations, the same
answer as a signed box of the same value).

**Q3. OB31: refuse or support a narrow tracked attribute.** (i) Refuse it, with the text of section 4.
(ii) Support it: the dispatch program records the width and signedness, new load opcodes for 8, 16 and 32
bits and num32, and the specialiser's translation emits the narrow `sp_p6oget` forms. Nothing in nqp or
Rakudo tracks a native attribute. **Recommended: (i).**

**Q4. OB46: how the fold is kept from going stale.** (i) Do not fold while a P6int type is not composed
(P4). (ii) Fold, and mark the type used, so that a compose with another signedness is refused afterwards;
whether the compose is refused then depends on when the specialiser ran. **Recommended: (i).**

**Q5. OB23: where the check goes.** (i) In the JIT only (lego: before each call; expression JIT: in the
templates), skipped where the facts say concrete; `MVM_repr_*` unchanged. (ii) In the `MVM_repr_*`
functions themselves, which every C caller goes through: one more test on each call from C, and any C
caller that passes a type object today starts throwing (the census, section 7 C1, counts them).
**Recommended: (i).**

**Q6. OB111: in Task 5 or Task 4.** The fix is one line in args.c, beside OB32's setter (P6), but its
callers are the native-call back ends. (i) Here, with P6. (ii) Task 4. **Recommended: (i).**

| | Choice | Recommended |
|---|---|---|
| Q1 | OB56: (a) owner only / (b) first throw only / (c) atomics | (a) |
| Q2 | D9: (i) `box_u` uses the cache / (ii) no unsigned box shared | (i) |
| Q3 | OB31: (i) refuse / (ii) support | (i) |
| Q4 | OB46: (i) no fold before compose / (ii) fold and mark used | (i) |
| Q5 | OB23: (i) check in the JIT / (ii) check in `MVM_repr_*` | (i) |
| Q6 | OB111: (i) here / (ii) Task 4 | (i) |

### Decided by the author

- OB63: both the oplist declaration and the lego JIT's reads change (the oplist alone does not reach
  emit.dasc, which reads `lit_i16` itself). Spesh slot indices stay signed (all below 32,768).
- OB29: the rule is "the box keeps every value", not "the type is 64 bits", so that Rakudo's `Int` and
  `Num` keep the elimination.
- OB32: a new opcode, not a mapping onto the int opcode (which would box 2^63 and above as negative).
- OB46: args.c `prim_spec` is left as it is (section 2.2).
- OB60: skip the call, rather than allocate one element.
- OB110 goes with OB63 (the same reading of the same operands), in Task 5.

## 6. For the register

New entries (numbers from OB110 to OB119 are this Step's):

- **OB110. Partial escape analysis maps an attribute offset through `MVMint16`.** pea.c 392-395, 606-609,
  643; "MoarVM oops in spesh thread: P6opaque: slot offset not found" for a class with an attribute at
  32,768 or more; run on all four prefixes; section 2.11. Fix P12. Not in a port: shared C.
- **OB111. A native call's unsigned result is boxed as signed.** args.c 843-864 (`autobox_int` in
  `MVM_args_set_dispatch_result_uint`); from Raku, `--> ulong` of ULONG_MAX gives -1; section 2.12. Fix P8.
  Not in a port: shared C.
- **OB112. `nqp::existspos` on a native array throws.** `MVM_repr_exists_pos` (reprconv.c 88-93) asks
  `MVM_repr_at_pos_o`, which a native VMArray refuses: "MVMArray: atpos with an object register, but array
  type 2 is not MVM_ARRAY_OBJ" [run: nqp, and Raku with `use nqp`; Raku's `:exists` is right]. Not fixed
  here; a candidate for the next campaign.

Notes for existing entries:

- OB29: the bool/unbool elimination is the same defect (by reading).
- OB46: P6opaque does not change its `objprimspec` answer on compose [run]; only P6int is affected.
- OB56: the owner of the store and the reader are settled (section 2.8); Debug and AddressSanitizer
  builds crash on a shipped Rakudo test file.
- OB63: the list of sites (section 2.10); CStruct offsets of 65,536 and more stay with OB92.
- D9: observable by `.WHERE` from plain Raku; not by `WHICH` or `===`.

## 7. Runs for the evidence job

- **E1. The rows**, before and after, on the C control and the default build, ordinary and AddressSanitizer:
  `ob-repro/KB5-spesh/run.sh <out> kb5-c4 kb5-zz` (and `kb5-a4 kb5-az` with
  `KB5_NQP_BIN=<MoarVM>/.superpowers/pb/kba-zz/bin/nqp-m`), and `ob-repro/KB5-spesh/run-raku.sh <out> kb5-c4
  kb5-zz`, then the same on the fixed prefixes; KB3's `run.sh` and `run-raku.sh` for the big rows.
- **E2. OB56**: `kb-spesh-raw/ob56/run-ob56.sh <out> 10 <prefix>` on the fixed `-d4` and, with
  `<MoarVM>/.superpowers/pb/kba-zz/rakudo-m` as the fourth argument, on the fixed `-a4` and `-az`; and
  `kb-spesh-raw/ob56/build-export.sh kbt-ob56-after` on an export of the fixed tree, then `run-ob56.sh`
  on it (the "owned by another thread" count must be 0).
- **E3. Cost**: `kb-spesh-raw/evidence-cost.sh kb5-c4 <fixed c4> <out>/cost.txt`, and the same for
  `kb5-zz`. It counts instructions (`perf stat -e instructions:u`, five runs, ten for a start) for: P1
  (`cost/cost-repr-ops.nqp`, lego and expression JIT), P2 (`cost/cost-box-unbox.nqp`, 64 and 8 bits), P3
  (`cost/cost-box-u.nqp`), P8 (`ob111-native-uint-return.raku`), P9 (`cost/cost-throw.raku`), P11 (KB3's
  `rebless-loop.nqp`, 1, 8 and 64 attributes) and `rakudo-m -e ''` for the fixes on specialiser-time or
  rare paths. Not run by this Step.
- **C1. The census** (Q3 and Q5 (ii)): export `240095695` (or the fixed tree) into a `mktemp -d`
  directory, `python3 kb-spesh-raw/census-instrumentation.py apply <export>`, build it as
  `build-export.sh` does (prefix `.superpowers/pb/kbt-census5`, `-Dzig-reprs=false`), then nqp's and
  Rakudo's build and `make test` with `MVM_KB5_CENSUS=<file>`. Read: every `TRACKATTR` key (P5 refuses
  `repr=P6int` or `P6num` with `bits` below 64) and every `TYPEOBJ` key (what Q5 (ii) would make throw).
  The instrumentation was applied to and removed from a partial export and restored the files byte for
  byte; it has not been compiled.
- **The suites**: nqp's and Rakudo's `make test` and the spectest (latest roast) on the fixed `-c4`, `-zz`
  and `-d4`, as in earlier tasks.

## 8. Not run, and unsure

- No fix was written or built; the costs are not measured.
- The census was not built or run (only one scratch build, `kbt-ob56`, was used); its C was not compiled.
- OB60 was not run again (section 2.9).
- OB29's bool/unbool arm and OB46's args.c path were read, not run.
- OB110 and OB23 were not reached from Raku; that does not show they cannot be.
- MVMContext.c 277's walk (section 2.8) was not worked out.
- The Raku rows were not run on the AddressSanitizer prefixes (the nqp rows were).
- OB56's crash on `kb5-d4` was seen as exit 139 only (core dumps off); the AddressSanitizer stack is the
  evidence of where.

## 9. Files

- `ob-repro/KB5-spesh/`: `run.sh`, `run-raku.sh`, the programs and generators, `cost/`.
- `kb-spesh-raw/repro/`, `kb-spesh-raw/repro-asan/`: the rows.
- `kb-spesh-raw/ob56/`: `ob56-instrument.py`, `build-export.sh`, `builds.tsv`, `run-ob56.sh`, `runs/`.
- `kb-spesh-raw/census-instrumentation.py`, `kb-spesh-raw/evidence-cost.sh`.
