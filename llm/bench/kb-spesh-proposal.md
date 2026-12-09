# The specialiser, the JIT and the dispatcher: a proposal (Step 0 of Task 5), revised after the review

Step 0 of Task 5 of "the other known bugs" (spec `llm/specs/2026-12-07-known-bugs-design.md`, Task 5).
It covers ten entries: OB29, OB46, OB31, OB32, OB33, D9, OB23, OB56, OB60 and OB63. OB63 is here by the
owner's ruling of 2026-12-08: the JIT reads 16-bit offset operands as signed, and it is fixed in the JIT
for the attribute offsets and for `sp_fastcreate`'s size; P6opaque's limit of 65,528 bytes stays. Entries
found on the way: OB110 (partial escape analysis maps an offset through `MVMint16`) and OB111 (a native
call's unsigned result boxed as signed) by the first version; OB112 (a candidate, not proposed); OB113 by
the review (`return_u`'s object result boxed as signed); OB114 to OB118 by this revision (section 6). The
form is that of `kb-nativecall-proposal.md`.

This is the second version. The first (traces `be1b2e6`) was reviewed on 2026-12-09 (`kb-reviews.md`,
"Task 5, the proposal before the owner's rulings, reviewed 2026-12-09": one Critical, five Important, ten
Minor). Section 0 says what became of each finding. A section that changed is marked **(revised after the
review)** or **(new)**. Section 5, the owner's questions, is in its final form.

Every source line below is read at MoarVM `240095695` (`git show 240095695:<path>`), not in the working
tree, which another agent was editing. Nothing under `src/` was changed or committed. "[run]" marks what
was run at the tip; "[read]" what was only read. The revision's probes are under
`ob-repro/KB5-spesh/revision/` with their outputs (`out-*.txt`); the reviewer's are under
`ob-repro/KB5-spesh/review/`. The census of C1 was built and run in this revision
(`kb-spesh-raw/census/`).

## 0. What became of each finding of the review (new)

| # | Finding | Taken or refuted | Where, and the evidence |
|---|---|---|---|
| C1 | Q1 (a) rests on `header.owner`, which is the promoting thread, not the running one; recommend (b) | **taken**: (b) is recommended, and found wider | 2.8, P9, Q1. The loss under (b) made concrete by two runs: a rethrow on another thread by `await` gives the same 14 frames as the first catch on the throwing thread, so (b) loses nothing there (`revision/ob56-rethrow-backtrace.raku`, both prefixes, both settings); the one case (b) loses, a first throw handled by a GOTO handler and a later same-thread rethrow, gives 13 frames today and would give 1 (`revision/ob56-goto-then-rethrow.nqp`: today's "goto only" row is what (b) gives). Reachable only by an exception object kept and thrown twice; nqp and Rakudo generate GOTO handlers only for loop control and payloads, and Rakudo makes a new exception object per control throw [read]. A variant (b') that keeps that case at the cost of a walk of the rethrowing thread's own stack is put to the owner. Wider, by reading: a second writer of another thread's `extra`, the dynamic-variable cache written by a start block's fallback lookup (OB114), which no option of Q1 fixes; the reviewer's "`MVM_frame_extra`'s only cross-thread caller is `run_handler`" does not hold for `frame.c` 1443 |
| I1 | D9: JIT-compiled `sp_fastbox_u_ic` does not use the cache; P3 needs the lego JIT arm with an unsigned test | **taken** | 2.6, P3, Q2. All sites listed: under (i) reprconv.c 764-768 and emit.dasc 2433-2456 (no expression template exists for fastbox); `containers.c` 259, 561 and `frame.c` 909 call `MVM_repr_box_uint` and follow it. Under (ii) the interpreter's `sp_fastbox_u_ic` (interp.c 6392-6405) and `autobox_uint`, or P6int's rewrite (P6int.c 320-334) and its Zig twin. One correction to the review: P6opaque.c 2320-2350 never emits `sp_fastbox_u_ic`; it is an arm for a P6bigint uint slot that cannot exist (OB116), so (ii) does not touch it |
| I2 | OB29's boolification arm has no defect; P2 must leave it alone | **taken** | 2.1, P2, section 6 corrected; the reviewer's `review/ob29-bool-path.nqp` stands (0 in every setting) |
| I3 | P1's lego JIT site does not exist; the calls are built in graph.c | **taken** | 2.7, P1, Q5. Three JIT-only mechanisms, with their cost in instructions from the code (2.7): a checking helper call before the call node (8 instructions on the fast path), JIT-only checking wrappers in `op_to_func` (3), a new node kind with an inline test (3, five files). Against them (ii), the test in the `MVM_repr_*` functions (2, and every C caller covered). The census (below) finds no type object at any function (ii) changes, from any caller; the recommendation is now (ii) with the expression templates' guard. No scratch build was needed for the estimate |
| I4 | OB113, a sibling of OB111 in `MVM_args_set_result_uint` | **taken** (entered by the controller as OB113) | 2.12, P8, Q6 worded as the reviewer asks. A third sibling found by reading: `MVM_args_set_result_num`'s exit-handler arm boxes a num with `MVM_repr_box_int` (OB115), not reached from Raku in one try |
| I5 | OB110 decided by the author where the spec asks the owner | **taken** | Q7; the line is gone from "Decided by the author" |
| m1 | "a leak" is wrong; the block goes with the frame | **taken** | 2.8 |
| m2 | MVMContext.c 277 is not a cross-thread walk; the backtrace functions are a read-only race | **taken**, with one exception found | 2.8 settles MVMContext.c 277 as the reviewer says. The read-only race of `MVM_exception_backtrace` is a note for OB56, not fixed by P9. But `MVM_context_dynamic_lookup` (`getlexreldyn`, MVMContext.c 450-457) does walk another thread's frames and writes their `extra` (OB114) |
| m3 | OB63 details: `val_offset`, the `_ic` index, generated files, the validator, negative offsets | **taken**; (4) settled | P11 and its table. (4): the validator refuses any spesh op before it reads an operand ("Illegal appearance of spesh op", validation.c 603-604), so a literal `uint16` in a unit never reaches `validate_literal_operand` [read] |
| m4 | P5's text reads as if only natives may be tracked | **taken** | P5, section 4, Q3: the reviewer's text |
| m5 | Q4 misses two facts (P6int's box rewrite marks the type used; P4 may fold a used type) | **taken** | P4, Q4 |
| m6 | Order against Task 3 in P6opaque.c | **taken** | Section 3, "Order and files" |
| m7 | The Zig twin column and sentence | **taken** | Section 1 |
| m8 | No cost row for a specialised, JIT-compiled box | **taken** | Section 7, E3; `evidence-cost.sh` has the row (and one for OB113) |
| m9 | The census was not compiled or run; its header numbers OB31's fix P3 | **taken**: built, run, summarised | Section 7, C1, and the figures in Q3 and Q5: 1,668 processes; 4,635,646 tracked attributes, every one an object attribute; 435,662 type objects at the counted functions, every one at `at_key_o` or `at_pos_o` and from JIT code; none at a function (ii) changes; none from a C caller. Header fixed; a `caller=` field added to tell JIT code from C |
| m10 | P9's test is true by construction under (a) | **taken** | P9, E2: tests for (b) |

Nothing of the review is refuted. Two statements of it are made more exact: the cross-thread callers of
`MVM_frame_extra` (m2 and C1: there is a second one, OB114), and the P6opaque site of I1 (OB116).

Found by this revision and not asked for: OB114 to OB118 (section 6); E2's AddressSanitizer runner path
was wrong (`kba-zz/rakudo-m`; it is `kba-zz/bin/rakudo-m`).

Prefixes (all built at `240095695`, run-only): `kb5-c4` (`-Dzig-reprs=false`, the C control), `kb5-zz`
(the default build: Zig collector and the Zig P6 family and VMArray), `kb5-a4` and `kb5-az` (the same two
with AddressSanitizer), `kb5-d4` (Debug). Scratch builds, each from an export and removed at the end:
`kbt-ob56` (the first version, section 2.8) and `kbt-census5` (this revision, the census, section 7 C1).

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
and the same exit status on `kb5-a4` and `kb5-az`. No fix edits a file that has a Zig twin, but two read
REPR data whose Zig layout is asserted and one option of Q2 would change a Zig file (section 1, last column).

## 1. In short (revised after the review)

| Entry | Status at the tip | Reach from Raku | Fix | Zig twin |
|---|---|---|---|---|
| OB29 | reproduced | `use nqp` only | P2: remove a box/unbox pair only when the box keeps every value (the boolification pair is left alone) | none to edit (optimize.c); P2 reads P6int/P6num REPR data, whose Zig layouts are asserted (`p6/int.zig` 83-86, `p6/num.zig` 82-84); its P6opaque helper needs a twin when P6opaque is ported |
| OB46 | reproduced | `use nqp` only | P4: fold `objprimspec` of a P6int type only once its answer is final (composed, or used) | none to edit (optimize.c); reads `MVMP6intREPRData.composed`, asserted in `p6/int.zig` |
| OB31 | reproduced | none found; the census finds no native attribute tracked | P5: refuse a native attribute narrower than 64 bits (Q3) | none (P6opaque.c, program.c) |
| OB32 | reproduced (MoarVM oops) | none found | P6: a uint value outcome, a new dispatch opcode | none (program.c, spesh/disp.c) |
| OB33 | reproduced | none found | P7: `captureposarg_u` takes what `captureposarg_i` takes | none (MVMCapture.c) |
| D9 | reproduced | `.WHERE` and `nqp::eqaddr` only (not `WHICH`, not `===`) | P3: `box_u` uses the int cache everywhere, the lego JIT's arm included (Q2) | none under (i): the int cache is Zig in both builds (`intcache.zig`), called as today. Under (ii) the Zig P6int's box rewrite (`p6/int.zig` 586-620) may change |
| OB23 | reproduced, memory-unsafe | none found (nqp only) | P1: a type object is refused at the `MVM_repr_*` functions and in the expression templates (Q5) | none (reprconv.c, the JIT); the Zig VMArray is on the path and stops at its null check |
| OB56 | reproduced on `kb5-d4` and the AddressSanitizer builds; counted on an instrumented build | yes: Rakudo's own `t/02-rakudo/26-channel-closed-promise-race.t` | P9: only the throw that sets the origin walks it (Q1) | none (exceptions.c) |
| OB60 | confirmed by reading (no change since the valgrind runs) | any inlining | P10: no `realloc` to 0 | none (inline.c) |
| OB63 | reproduced, memory-unsafe | yes, plain Raku, a class of 4,200 attributes | P11: the JIT reads offsets and sizes as unsigned | none (the JIT) |
| OB110 (new) | reproduced (MoarVM oops in the spesh thread) | not found in two tries; nqp yes | P12: partial escape analysis reads offsets as unsigned (Q7) | none (pea.c) |
| OB111 (new) | reproduced | yes, plain Raku with NativeCall | P8: box with `autobox_uint` (Q6) | none (args.c) |
| OB113 (review) | reproduced by the reviewer | yes, plain Raku: `sub f(--> uint)` into a scalar | P8: box with `autobox_uint` and `MVM_repr_box_uint` (Q6) | none (args.c) |
| OB117 (new) | reproduced: a different text | `use nqp` only | P1, if Q8: the interpreter's `atkey_u` checks concreteness | none (interp.c) |

## 2. Each entry at the tip

### 2.1 OB29: a box/unbox pair of a narrow type is removed (revised after the review)

[run] `KB5-spesh/ob29-box-unbox-width.nqp`, on all four prefixes: with `blocking` and `nojit`, after 200,000
calls `unbox_i(box_i(128))` into an int8 type gives 128 (the interpreter gives -128), `unbox_u(box_u(65537))`
into a uint16 gives 65537 (the interpreter 1), a num32 gives 0.1 (the interpreter 0.10000000149011612);
`nospesh` gives the interpreter's values. From Raku, `ob29-box-unbox-width.raku` (`use nqp`,
`nqp::unbox_i(nqp::box_i($value, int8))`): `blocking` first -128, after 200,000 calls 128; `nospesh` -128
both times. Rakudo itself boxes into `Int` (P6opaque with a P6bigint), which keeps every value, so no
Raku program without `nqp::` ops was found that reaches it.

[read] `try_eliminate_one_box_unbox` (optimize.c 2545-2558) rewrites the unbox into a `set` of the value
that was boxed, without asking what the box type keeps. The defect is reached from the box/unbox pairs
(`try_eliminate_box_unbox_pair`, 2573). The first version said that the boolification arm
(`try_eliminate_bool_unbool_pair`, 2613-2634) has the same defect; it has not (the review's I2):
that arm is entered only from `hllbool` (2661-2662) and pairs `hllbool` with `boolify_boxed_int`, and
replacing that pair by the int that was boxed gives the same truth; a `box_i` into a narrow type that is
then boolified is never eliminated, since `try_eliminate_box_unbox_pair` looks only at unbox and decont
users [read]. The reviewer's `review/ob29-bool-path.nqp` (256 boxed into an int8 type and boolified, hot,
by `??` and by `istrue`) gives 0 in every setting on both prefixes [run, the reviewer's]. P2 leaves the
boolification arm as it is.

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

### 2.6 D9: `box_u` of a small value is a new object each time, but not in interpreted specialised code (revised after the review)

[run] `KB5-spesh/d9-box-u-identity.nqp`, `blocking`: `box_i` of 7 twice gives one object in 200,000 of
200,000 calls; `box_u` of 7 in 199,326 of 200,000; `box_u` of 20 in 0. `nospesh`: `box_u` of 7 in 0.
From Raku (`d9-box-u-identity.raku`, no `nqp::` ops): two reads of 7 from `my int @` give one object
(`.WHERE`) in 200,000 of 200,000; from `my uint @` in 0 of 200,000, with both settings; `WHICH` gives
`Int|7` for both and `===` is `True`.

The 199,326 of the first row come from specialised code that the interpreter runs: the calls are inlined
into the mainline, whose JIT compilation fails, so `sp_fastbox_u_ic` runs in the interpreter (interp.c
6392-6405, which asks the cache for `value < 15`). JIT-compiled `sp_fastbox_u_ic` does not ask the cache:
the lego JIT's fastbox arm sets `use_cache` only for `sp_fastbox_i_ic` and `sp_fastbox_bi_ic` (emit.dasc
2439), and there is no expression template for any fastbox op [read; the review's I1]. The reviewer's
`review/d9-jit-fastbox-u-ic.nqp` (the same two routines called from a JIT-compiled driver) gives `box_u` of
7 one object in 0 of 10,000 with `spesh`, `blocking`, `expr` and `nopea`, 10,000 with `nojit`, 0 with
`nospesh`; `box_i` 10,000 everywhere [run, the reviewer's].

**Today, who shares a small unsigned box.** The interpreter's `box_u` (`MVM_repr_box_uint`, reprconv.c
764-768) and JIT-compiled `sp_fastbox_u_ic` allocate every time; so do the lego JIT's and the expression
JIT's `box_u` (graph.c 163, `core_templates.expr` 1108, both `MVM_repr_box_uint`) and the C callers of
`MVM_repr_box_uint` (`containers.c` 259 and 561, `frame.c` 909). Interpreted `sp_fastbox_u_ic` and
`autobox_uint` (args.c 456-470, guarded by `(MVMint64)result < 0`) share. `MVM_repr_box_int` (reprconv.c
738-746) shares for -1 to 14.

**Which way is right.** The answer for 7 should not depend on whether it was boxed as signed or unsigned,
nor on whether the code is specialised or compiled. Either every `box_u` of 0 to 14 shares (Q2 (i)), or
none does (Q2 (ii)).

**Sites under each way** [read]:

| | (i) shared everywhere | (ii) shared nowhere |
|---|---|---|
| reprconv.c 764-768 `MVM_repr_box_uint` | ask `MVM_intcache_get` when `val < 15` (tested unsigned) | as today |
| emit.dasc 2433-2456, the lego JIT's fastbox arm | `sp_fastbox_u_ic` asks the cache with an unsigned test (`cmp TMP1, 14; ja >1`), not the arm's signed one (`jg`/`jl`, -1 to 14, which would take 2^64-1 as the cached -1) | as today |
| interp.c 6392-6405, `sp_fastbox_u_ic` | as today | allocate always; or no `_u_ic` is emitted (next row) |
| P6int.c 320-334 and `p6/int.zig` 586-620, the box rewrite | as today | emit `sp_fastbox_u` only |
| args.c 456-470, `autobox_uint` | as today | drop the cache |
| `containers.c` 259, 561; `frame.c` 909 | follow `MVM_repr_box_uint` (shared) | as today |

P6opaque.c 2320-2350, named by the review for (ii), never emits `sp_fastbox_u_ic`: its `box_u` arm needs
the unbox-uint slot to be a P6bigint, and compose sets that slot only for an attribute whose boxed primitive
is `BP_UINT64` (P6opaque.c 854-858), which a P6bigint never is. The arm is dead (OB116, a candidate). Rakudo's
`Int` boxes a uint with a plain `box_u` [run: a spesh log of `revision/box-u-into-int.raku` shows `box_u`
kept for `Int` and `sp_fastbox_u_ic` only for `BOOTInt`; the program gives 18446744073709551615 and
9223372036854775808 with and without the specialiser, `revision/out-box-u-into-int.txt`].

**Who can observe it.** Only object identity: `nqp::eqaddr`, `.WHERE`, and `=:=` on containers that hold
the boxes (a probe with sigilless bindings gave `=:=` False even for int, so `=:=` is not a clean witness).
`WHICH` is `Int|7` either way, `===` is `True` either way. No test in nqp's `t/`, Rakudo's `t/` or roast
(latest `t/spec` at `9d4a9873c`) combines a native unsigned value with `.WHERE`, `nqp::eqaddr` or `=:=` [run:
grep]. Rakudo relies on the cache only as an allocation saving.

### 2.7 OB23: positional and associative ops on a type object in JIT-compiled code (revised after the review)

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

[read] The interpreter checks with `CHECK_CONC` (interp.c 70, `error_concreteness` 84-86, the text of
`MVM_exception_throw_not_concrete`) and then calls the REPR directly. The ops that check are `atpos_i`,
`_n`, `_s`, `_u`; `bindpos_i`, `_n`, `_s`, `_o`, `_u`; `push_*`, `pop_*`, `shift_*`, `unshift_*` (`i`,
`n`, `s`, `o`); `splice`; `setelemspos`; `existspos`; `atkey_i`, `_n`, `_s`; `bindkey_i`, `_n`, `_s`,
`_o`; `existskey`; `deletekey`; `elems`. `atpos_o` and `atkey_o` hand a type object back as null.
`atkey_u` (interp.c 5235-5241) has no check (OB117): on a `BOOTHash` type object it throws the REPR's
"MVMHash representation does not support native type storage" where `atkey_i` throws "atkey_i requires a
concrete object (got a BOOTHash type object instead)" [run, `revision/atkey-u-typeobj.nqp`].

**How the JIT compiles these ops (revised after the review, I3).** They are not primitives of emit.dasc.
In the lego JIT, graph.c's `consume_reprop` (661-1290) calls the REPR function directly only where the
operand's facts say known type *and* concrete (759-760), so no check is needed there; otherwise it builds a
call node to the function of `op_to_func` (graph.c 105 onward; for these ops 163-272; `jg_append_call_c`, 1293-1484), an
`MVM_repr_*` function of reprconv.c. Of those, only `MVM_repr_at_pos_o` and `MVM_repr_at_key_o` handle a
type object. `assign`'s idiom (emit.dasc 2058-2067: `test_type_object`, then `throw_for_object
MVM_exception_throw_not_concrete`) works because `assign` is a primitive; the first version's site for P1
does not exist. The expression JIT's templates (`core_templates.expr` 1144-1625, 2851, 2878) call the
REPR's function through its vtable (`^getf (^repr $1) MVMREPROps ...`), or `MVM_repr_exists_pos`
(1485), with no check; `markcodestatic` (1776) has the guard `(when (^is_type_obj $0) (callv
MVM_exception_throw_not_concrete ...))`.

reprconv.c already refuses a type object in some functions (`MVM_repr_get_int`/`num`/`str`/`uint`
698-720, `get_attr_*` 770-800, `set_dimensions`, `dimensions`) [read; the review's I3].

**Mechanisms and their cost** (new). Each count is the instructions added on the path of a concrete
object, read from the code (emit.dasc 2938-2950 `MVM_jit_emit_call_c`, `emit_posix_callargs`; the
`test_type_object` macro 283-285; `IS_CONCRETE` is one test of `header.flags1`; `^is_type_obj`,
`macro.expr` 96-97). They are estimates, not measured; E3 measures the one chosen.

| | Mechanism | Fast-path cost per call | What it covers | Files |
|---|---|---|---|---|
| (i-a) | a call node to a checking helper `(tc, obj, op_name)` before the call node, in graph.c | 8: three argument moves (`TC`, the register, a 64-bit literal), `mov64` and `call`, and the helper's test, branch, `ret` | lego JIT | graph.c, a helper (exceptions.c or jit) |
| (i-b) | JIT-only checking wrappers returned by `op_to_func` for these ops (`if (!IS_CONCRETE(obj)) throw; return MVM_repr_...(...)`, a tail call) | 3: test, branch, `jmp` | lego JIT | graph.c (or a new file), 38 wrappers (39 with `atkey_u`) |
| (i-c) | a new node kind with the `assign` idiom inline | 3: load, test, branch | lego JIT | graph.h, graph.c, compile.c, emit.dasc, dump.c |
| (ii) | the test in the `MVM_repr_*` functions themselves, as `MVM_repr_get_int` does | 2: test, branch | lego JIT and every C caller | reprconv.c |
| all | the expression templates: `markcodestatic`'s guard around the call | 3: load, test, branch | expression JIT | `core_templates.expr` |

Under every option the expression templates need their guard: they do not go through `MVM_repr_*`. The
interpreter and the devirtualised lego path are unchanged under every option.

**What (ii) would make throw: the census** [run, section 7 C1]. Over the nqp build, nqp's `make test`, the
Rakudo build and Rakudo's `make test` (1,668 processes), a type object reached a counted `MVM_repr_*`
function 435,662 times: 427,810 at `MVM_repr_at_key_o` and 7,852 at `MVM_repr_at_pos_o`, all from JIT code,
none from a C caller. Those two functions hand a type object back as null and (ii) leaves them so. At every
other counted function: 0. So no C caller in the suites passes a type object to a function that (ii) would
change.

From Raku: not reached. 32 Raku methods called on type objects (`Array.push`, `Hash.AT-KEY`, `Buf.elems`
and so on) never let a type object reach a raw op [run].

### 2.8 OB56: `run_handler` walks frames that another thread is leaving (revised after the review)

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
cleared it: a store that races with the owner's (a block lost if both store; otherwise the block goes with
the frame, `MVM_frame_destroy`, frame.c 133-135; the first version called it a leak, the review's m1).

[run] The same file, uninstrumented: `kb5-c4` and `kb5-zz` 10 of 10 pass (exit 0). `kb5-d4` (Debug)
10 of 10 exit 139 after test 4. `kb5-a4` and `kb5-az` (with the AddressSanitizer runner `kba-zz`) 4 of 5
each end with "AddressSanitizer: SEGV on unknown address 0x000000000012 ... WRITE" at exceptions.c 401:39
in `run_handler` (`extra->caller_info_needed = 1` with `extra` NULL), under `MVM_exception_throwobj`
(812); the fifth run of each passes all tests and exits 1 for leaks only. Where the compiler loads
`f->extra` twice in `MVM_frame_extra`, the owner's NULL store between the two loads gives the walker NULL;
the ordinary builds load once, which is why they do not crash.

**Reach from Raku.** A Rakudo test file of the shipped suite, through `Channel`/`Promise`: an exception
broken into a promise on one thread and rethrown by `await` on another.

**What the walk is for** [read]. It sets `caller_info_needed` on each frame of the origin chain, so that a
frame keeps its `caller` when it exits (`need_caller`, callstack.c 606-620) and a backtrace taken later
(`MVM_exception_backtrace`, exceptions.c 539-625, walks `origin` up `caller`) is whole. A mark matters only
while its frame is live: `need_caller` is read and the block freed at exit. The walk runs only in the
`INVOKE` arm of `run_handler` (383-402); a GOTO handler walks nothing. An `INVOKE` handler runs on top of
the throwing frames, before any of them is unwound, so the first `INVOKE` handling of a throw marks the
whole chain while it is live.

**Who runs a frame** (the review's C1) [read, and the reviewer's run]. `header.owner` is the thread that
promoted the frame to the heap (`MVM_gc_allocate_frame`), and changes only at thread exit. Continuations
move heap frames to another thread (`continuationinvoke`, callstack.c 470-500; continuation.c 130-165), and
Rakudo's non-blocking `await` in a pool thread does that (the reviewer's `review/ob56-await-migrates.raku`:
175 to 188 of 200 start blocks resumed on another thread). So `header.owner` does not tell who runs a frame,
and the first version's (a) both drops marks of a migrated chain and keeps the race when the promoting
thread rethrows.

**What a rethrow's walk adds today** [run, new]. Two probes, `kb5-c4` and `kb5-zz`, with and without the
specialiser, the same result each time:

- `revision/ob56-rethrow-backtrace.raku`: a `die` three subs deep in a `start` block. The frames of the
  exception, read in a `CATCH` on the throwing thread while the chain is live: 14. The same exception's
  frames read on the main thread after `await` rethrew it (the start block's frames have exited): 14, the
  same frames; one line number differs, that of Rakudo's `run-one`, a frame still running on the pool
  thread. Without a `CATCH` of the program's: 13 frames, `inner`, `middle` and `outer` among them. So the
  rethrow on another thread adds no frame to the backtrace: the first throw's `INVOKE` handling (Rakudo's
  own, in `start`) marked the chain. (`revision/out-ob56-rethrow-backtrace.txt`.)
- `revision/ob56-goto-then-rethrow.nqp`: an exception object of category `CONTROL_LAST` is thrown inside a
  `while` loop, so the loop's GOTO handler in the same frame catches it; that throw sets `origin` and walks
  nothing. The frame then rethrows the same object as a `CATCH` exception, caught by an nqp `CATCH`
  (`INVOKE`) two frames up. Read after every frame has exited, its backtrace names 13 frames
  (`origin_frame level_two level_three level_four <mainline> ...`). Without the rethrow ("goto only") it
  names 1, `origin_frame`. (`revision/out-2026-12-09-revision.txt`.)

**Who else writes another thread's `extra`** (new; the review's m2 and C1) [read]. The callers of
`MVM_frame_extra` are MVMContext.c 276, args.c 660, exceptions.c 400, frame.c 1443 and frame.c's own.
MVMContext.c 276-277 (`snapshot_frame_callees`) runs only on `tc->cur_frame`'s chain or for the debug
server on a suspended thread, as the review says. args.c 660 is `tc->cur_frame`. But frame.c 1443 is in
`try_cache_dynlex` (1430-1458), called by `MVM_frame_find_dynamic_using_frame_walker` (1461-1555) for every
dynamic lookup that walks more than one frame, and that walker can start at a context's frame:
`MVM_context_dynamic_lookup` (MVMContext.c 450-457, the op `getlexreldyn`). Rakudo calls it from a start
block's fallback for a dynamic variable the block does not see (`DYNAMIC`, `stubs.rakumod` 36-48: it looks
the name up relative to `Promise.$!dynamic_context`, an `nqp::ctx()` taken in `Promise.start` on the
starting thread, `Promise.rakumod` 367). So a pool thread walks the starting thread's frames and stores a
new `extra` block and the cache's name, register and type into them, with no synchronisation, while their
own thread may leave them or write its own cache entry there. It is OB114. Two probes did not show it:
`revision/dynlex-foreign-cache.raku` (the main thread leaves the frames at once) 3 runs on `kb5-d4`, 3 on
`kb5-a4` and 3 on `kb5-az` (AddressSanitizer), all right, no report; `revision/dynlex-shared-cache.raku`
(the main thread stays in the frames and reads another dynamic variable) 0 wrong of 800,000 on each
thread side, 2 runs each on `kb5-c4` and `kb5-zz` [run]. No option of Q1 touches it.

`MVM_exception_backtrace` and `MVM_exception_backtrace_strings` (538-660) walk another thread's frames when
the exception came from there, but only read (`caller`, `extra` through local copies; blocks are freed at a
safepoint): a read race with no store, not fixed by P9 (a note for OB56).

**Options** (Q1; revised after the review).

- (b) Only the throw that sets `origin` walks it. `MVM_exception_throwobj` passes "this throw set the
  origin" to `run_handler`, `MVM_exception_throw_adhoc_free_va` always (it makes the exception),
  `throwcat` and `throwpayload` never (their exception, if any, is made in `run_handler` with no origin).
  That throw runs on the thread executing the whole chain (`origin` is its `cur_frame`), while every frame
  is live. Cost: none. Loss: the marks of a later same-thread rethrow when the first throw was handled by a
  GOTO handler; today that rethrow keeps 13 frames where (b) keeps 1 (the probe above). Reaching it needs
  an exception object kept and thrown twice, the first time to a GOTO handler: nqp and Rakudo make GOTO
  handlers only for loop control and payloads (`QASTOperationsMAST.nqp` 1298-1448, 2051-2070; `handle` is
  `INVOKE`, 2039), and Rakudo makes a new exception object for each control throw (`control.rakumod` 7-19,
  `Label.rakumod` 31-47) [read].
- (b') As (b), and a throw that did not set the origin walks it too when the origin frame is on the
  throwing thread's own caller chain (found by walking up from `tc->cur_frame`); every frame of that chain
  is then run by this thread. Keeps the GOTO case. Cost: on a rethrow only, a walk up the rethrowing
  thread's stack until the origin or the bottom (the bottom for every rethrow on another thread, such as
  `await`'s), on the exception path.
- (a) The walk stops at the first frame whose `header.owner` is another thread. As above, `header.owner` is
  the promoting thread: the race stays when the promoting thread rethrows while another runs the chain,
  and the running thread's own marks are lost.
- (c) Atomics in `MVM_frame_extra` and `exit_heap_frame`: a cost on every return from a heap frame, and a
  mark can still be lost.
- (d) A lock: rejected, `exit_heap_frame` is hot.

Recommendation: (b). The one loss is a pattern nothing in nqp or Rakudo produces, and (b') pays a stack walk
on every rethrow to keep it.

### 2.9 OB60: `realloc` with a size of 0

[read] inline.c 996-997 and 1007-1008 at `240095695` are the lines valgrind reported at `14ad9984a`
(`git diff 14ad9984a 240095695 -- src/spesh/inline.c` is empty). `MVM_realloc` (alloc.h 27-37) panics only
for a size above 0. Not run again (valgrind runs in podman; the valgrind runs of `kb-valgrind.md` section
8 stand).

### 2.10 OB63: the JIT reads 16-bit offsets and sizes as signed (revised after the review: one row)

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
| emit.dasc 2497, 2577 (the review's m3) | the same ops, `val_offset = offset + 4` | `MVMint16` too; widens with the offset |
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

### 2.12 OB111 (new), OB113 and OB115: unsigned and num results boxed by the wrong function (revised after the review)

[run] `KB5-spesh/ob111-native-uint-return.raku` (NativeCall, `-I<rakudo>/lib`), `kb5-c4` and `kb5-zz`, both
settings: `strtoul` (`--> ulong`) of "18446744073709551615" into a scalar gives -1, into a native `uint`
18446744073709551615; `--> ulonglong` and `--> uint64` in a string give -1.

[read] `MVM_args_set_dispatch_result_uint` (args.c 843-864) boxes the `MVM_RETURN_OBJ` case with
`autobox_int`; `autobox_uint` (456-470) exists. Callers: nativecall_dyncall.c 1249-1316, nativecall_libffi.c
1241 and 1275-1287.

**OB113** (the review's I4). [read] `MVM_args_set_result_uint` (args.c 776-818, the interpreter's and the
lego JIT's `return_u`: interp.c 558, graph.c 127) boxes its `MVM_RETURN_OBJ` arm with `autobox_int` (807),
and its `MVM_RETURN_VOID` arm boxes the result for an exit handler with `MVM_repr_box_int` (793-794). [run,
the reviewer's `review/ob111-sibling-return-u.raku`] From plain Raku, `sub f(--> uint)` returning
18446744073709551615 taken into a scalar gives -1 interpreted and 18446744073709551615 once specialised,
on both prefixes; into a native `uint` it is right.

**OB115** (new) [read]. `MVM_args_set_result_num`'s `MVM_RETURN_VOID` arm boxes the num for an exit handler
with `MVM_repr_box_int(tc, ...->num_box_type, result)` (args.c 881-883): the num is converted to an integer
and set into the num box type with `set_int`. The value reaches the HLL's exit handler (frame.c 916-920).
One try from Raku did not reach it (`sub f(--> num) { KEEP ...; UNDO ...; 0.5e0 }; f()`: no error, and the
phasers do not show the value); Rakudo's calls want an object, not void, as far as was seen.

The uint dispatch setter's refusal says "Result return coercion from int NYI" (args.c 862), copied from
the int setter (OB118, cosmetic). `MVM_args_set_result_uint` says "from uint" (815) [read].

## 3. The proposal (revised after the review)

Every fix goes test first, then the C, then the Zig twin where there is one; for these sites there is
none (under Q2 (ii) there would be one, `p6/int.zig`), so the third step is "none" and the test runs on
`kb5-c4`'s and `kb5-zz`'s selections alike. Each fix below is written for the owner's recommended answer;
the other answers are in section 5.

**Order and files** (new; the review's m6). P2 adds a function to P6opaque.c and P5 changes
`MVM_p6opaque_attr_offset_and_arg_type`; Task 3's commits in that file (`1002953da`, `ab8bcec29`, on the
branch after `240095695`) come first, and Task 5's P6opaque.c commits are written at the line numbers of
the branch's tip then, not at the numbers cited here. P2's helper needs a twin when P6opaque is ported (the
next campaign). No other file of these fixes is touched by Task 3 or Task 4, but args.c, which Task 4's
native-call fixes may touch for OB111 if Q6 is (ii).

### P1. OB23: a type object is refused at the `MVM_repr_*` functions and in the templates (revised after the review)

**Behaviour** (Q5 (ii), the recommendation). Each `MVM_repr_*` function behind an op that the interpreter
checks (section 2.7: `MVM_repr_at_pos_i`/`_n`/`_s`/`_u`, `bind_pos_i`/`_n`/`_s`/`_o`/`_u`, `push_*`,
`pop_*`, `shift_*`, `unshift_*`, `pos_splice`, `pos_set_elems`, `exists_pos`, `at_key_i`/`_n`/`_s`,
`bind_key_i`/`_n`/`_s`/`_o`, `exists_key`, `delete_key`, `elems`; 38 functions, and `at_key_u` if Q8 is
yes) throws `MVM_exception_throw_not_concrete` with the op's name when given a type object, before calling
the REPR. `MVM_repr_at_pos_o` and `MVM_repr_at_key_o` keep handing back null. In the expression JIT the
templates of the same ops get `markcodestatic`'s guard,
`(when (^is_type_obj $n) (callv (^func &MVM_exception_throw_not_concrete) (arglist (carg (tc) ptr) (carg (const_ptr "<op>") ptr) (carg $n ptr))))`,
before their call. The lego JIT's devirtualised calls (known type and concrete) and the interpreter do not
change.

Testable: `ob23-typeobj-repr-ops.nqp` for every op gives "died 3" and the interpreter's text with
`blocking`, `expr`, `nojit` and `nospesh`; `atpos_o` and `atkey_o` keep returning null on a type object.

**Under Q5 (i)** instead: the same behaviour in JIT code only, by one of (i-a), (i-b), (i-c) of section
2.7 in graph.c, the same template guards; `MVM_repr_*` unchanged.

**Callers.** JIT code that passes a type object (today it crashes, writes wildly, or returns a value the
interpreter refuses, depending on whether the routine is compiled yet) and any C caller that does (today
the same; the census finds none in the suites, section 2.7). A C caller of `MVM_repr_elems` and the others
now gets an exception naming an op (`elems requires a concrete object ...`) rather than a crash.

**Cost.** Two instructions per call of these functions on a concrete object, from JIT code that is not
devirtualised and from C; three per templated op in the expression JIT (section 2.7). E3's
`cost-repr-ops.nqp` measures it, lego and expression JIT.

**Message.** None new: the interpreter's text, `%s requires a concrete object (got a %s type object
instead)` (exceptions.c 923-926), with the op's name as the interpreter gives it.

**Test.** A row: `ob23` in `KB5-spesh/run.sh` with the expectation "died 3" for every op on every
setting, plus a check that the controls are unchanged.

### P2. OB29: remove a box/unbox pair only when the box keeps every value (revised after the review)

**Behaviour.** `try_eliminate_one_box_unbox`, when called for a box/unbox pair
(`try_eliminate_box_unbox_pair`), removes the pair only when the box type is known to the specialiser and
stores what is boxed without change: a P6int or P6num of 64 bits, or a P6opaque whose unbox slot for that
primitive is a P6bigint or a 64-bit P6int or P6num (Rakudo's `Int` and `Num`). Otherwise the pair stays.
The rule reads the box type's facts, since the elimination runs before the REPR lowers the box
(optimize.c 2214-2223, 2873). The boolification pair (`try_eliminate_bool_unbool_pair`, entered from
`hllbool`) is left as it is: it has no defect (section 2.1).

Testable: `ob29-box-unbox-width.nqp` and `.raku` give the interpreter's values with every setting; a
spesh log of `round_trip` with a 64-bit type still shows the pair turned into a `set`;
`review/ob29-bool-path.nqp` still gives 0 everywhere and a spesh log of a hot `hllbool` of a boxed int
still shows the boolification pair eliminated.

**Callers.** Code that boxes into a narrow type and unboxes in the same routine gets the interpreter's
(narrowed) value instead of the full one. Code that boxes into `Int`, `Num`, `int`/`num` (64-bit) keeps the
elimination. A box whose type the specialiser does not know loses the elimination (cost row P2).

**Messages.** None.

**Where.** optimize.c 2545 (the box/unbox path only). Reading P6opaque's unbox slots needs a P6opaque
function: `MVM_p6opaque_box_keeps_value(tc, st, primitive)`, beside `MVM_p6opaque_get_bigint_offset`
(after Task 3's commits; a twin when P6opaque is ported).

### P3. D9: `box_u` uses the int cache, everywhere (revised after the review)

**Behaviour** (Q2 (i)). A `box_u` of a value from 0 to 14 into a type that has an int cache gives the
cached object in the interpreter, in interpreted specialised code and in JIT-compiled code, as `box_i`
does for -1 to 14; the value is tested as unsigned, so 2^64-1 is never taken as the cached -1.

**Where.** reprconv.c 764-768: `MVM_repr_box_uint` asks `MVM_intcache_get(tc, type, (MVMint64)val)` when
`val < 15` and allocates when that gives NULL (the type has no cache). emit.dasc 2433-2456: `use_cache`
also for `sp_fastbox_u_ic`, with the test `cmp TMP1, 14; ja >1` for it (the signed `jg`/`jl` pair stays for
`_i_ic` and `_bi_ic`). Nothing else: interpreted `sp_fastbox_u_ic` and `autobox_uint` already share, the
expression JIT has no fastbox template and its `box_u` calls `MVM_repr_box_uint`, and the C callers of
`MVM_repr_box_uint` (`containers.c` 259, 561; `frame.c` 909) follow it. The int cache is Zig in both builds
(`intcache.zig`); it is called as today.

Testable: `d9-box-u-identity.nqp` gives one object in 200,000 of 200,000 for `box_u` of 7 with every
setting, 0 for 20; `review/d9-jit-fastbox-u-ic.nqp` gives 10,000 of 10,000 with every setting;
`d9-box-u-identity.raku` gives one object for the uint array; `box_u` of 2^64-1 into `BOOTInt` unboxes as
2^64-1 (not the cached -1), interpreted and in JIT code.

**Callers.** Code that boxes a small unsigned value gets a shared object. Code that compared two such
boxes by identity and relied on their being different breaks; none was found (section 2.6).

**Under Q2 (ii)** instead: interp.c 6392-6405 allocates always (or P6int.c 320-334 and `p6/int.zig`
586-620 emit only `sp_fastbox_u`), and `autobox_uint` (args.c 456-470) drops the cache.

**Messages.** None.

### P4. OB46: fold `objprimspec` only once the answer is final (revised after the review)

**Behaviour** (Q4 (i)). `optimize_objprimspec` folds when the known type is not a P6int, or is a P6int
whose REPR data says composed, or whose STable says `type_has_been_used`: in both cases a compose with
another width or signedness is refused (P6int.c 202-212), so the answer cannot change. Otherwise the
instruction stays and is asked at run time.

Testable: `ob46-objprimspec.nqp` gives "after compose, specialised ask: 10; direct: 10" with `blocking`; a
spesh log of a routine that asks a composed P6int type still shows `const_i64_16`.

**Callers.** None that can see a difference, but code that asks about a P6int type before it is composed
or used (the case of the bug).

**Messages.** None. **Where.** optimize.c 559-568; it reads `MVMP6intREPRData.composed`, whose layout the
Zig P6int asserts, and `st->type_has_been_used`.

### P5. OB31: refuse to track a native attribute narrower than 64 bits (revised after the review)

**Behaviour** (Q3 (i)). `MVM_p6opaque_attr_offset_and_arg_type` throws when the attribute is a P6int or a
P6num of fewer than 64 bits. A 64-bit native, a string or an object attribute are as today.

Testable: `ob31-track-attr.nqp` dies with the text below while recording; the same program with a 64-bit
attribute gives the value; every setting alike.

**Callers.** A dispatcher that tracks such an attribute gets an exception instead of a wrong value. The
census (section 7, C1): 4,635,646 tracked attributes in 1,668 processes of the nqp and Rakudo builds and
`make test`, every one an object attribute; none native.

**Message.** New, beside its neighbours in program.c 1057-1060 (it is thrown in P6opaque.c, from the only
caller; the review's m4 wording):

| New | Neighbours |
|---|---|
| `Cannot use dispatcher-track-attr on a native attribute narrower than 64 bits (attribute %s is %d bits)` | `Can only use dispatcher-track-attr on a P6opaque`; `Can only use dispatcher-track-attr on a concrete object`; P6opaque.c 2736 `Cannot use this kind of attribute like an argument` |

`%s` is the attribute's name, `%d` its width.

**Where.** P6opaque.c 2725-2737 at `240095695` (after Task 3's commits).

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

### P8. OB111 and OB113: unsigned results boxed as unsigned (revised after the review)

**Behaviour** (Q6 (i)). An unsigned result taken into an object is boxed as unsigned, by the native-call
setter and by `return_u` alike, interpreted or specialised:

- args.c 858 (`MVM_args_set_dispatch_result_uint`, `MVM_RETURN_OBJ`): `autobox_uint` (OB111);
- args.c 807 (`MVM_args_set_result_uint`, `MVM_RETURN_OBJ`): `autobox_uint` (OB113);
- args.c 793-794 (the same function, `MVM_RETURN_VOID`, the value for an exit handler):
  `MVM_repr_box_uint` (OB113).

Testable: `ob111-native-uint-return.raku` prints 18446744073709551615 on every line, both settings;
`review/ob111-sibling-return-u.raku` gives 18446744073709551615 into a scalar first and after 200,000 calls,
with and without the specialiser.

**Callers.** A Raku program that got -1 for ULONG_MAX from a native call, or from a `--> uint` sub run by
the interpreter, now gets 18446744073709551615, as specialised code already gives for the sub. An exit
handler (Rakudo's phasers) of a `--> uint` routine called in void context gets the unsigned value.
**Messages.** None. OB115 (the num arm) and OB118 (the refusal's "from int") are not in these lines and are
not proposed (section 6).

### P9. OB56: only the throw that sets the origin walks it (revised after the review)

**Behaviour** (Q1 (b)). `run_handler` takes one more argument, "this throw set the origin", and walks the
origin chain (exceptions.c 397-402) only when it is true. `MVM_exception_throwobj` passes whether it set
`origin` (807-810); `MVM_exception_throw_adhoc_free_va` passes true (it makes the exception and sets
`origin`, 981); `throwcat` and `throwpayload` pass false (they pass no exception; one made in `run_handler`
has no origin, so nothing is walked today either). A rethrow, on any thread, walks nothing.

**Under Q1 (b')** instead: when the argument is false and the exception has an origin, `run_handler` walks
up from `tc->cur_frame` looking for the origin; if found, it walks the origin chain as today.

Testable:
- `t/02-rakudo/26-channel-closed-promise-race.t` passes 10 of 10 on the fixed `-d4`, `-a4` and `-az`.
- On an export of the fixed tree with an instrument (the evidence job's, after `ob56-instrument.py`): the
  number of walks on a throw that did not set the origin is 0; the frames walked that another thread was
  leaving at that moment are 0 (the reviewer's m10: "owned by another thread" is not the property, since a
  migrated chain is walked by the thread running it).
- `revision/ob56-rethrow-backtrace.raku` gives 14 and 14 frames and 13 without the program's `CATCH`, as
  today; `review/ob56-await-migrates.raku` gives the same backtrace length as today.
- `revision/ob56-goto-then-rethrow.nqp`: the "goto then rethrow" row names 1 frame (`origin_frame`) where it
  names 13 today. That is the loss Q1 rules on; under (b') it stays 13.

**Callers.** A backtrace of an exception whose first throw was handled by a GOTO handler and which is then
rethrown on the same thread stops at the origin frame once that frame has exited. **Messages.** None.
**Cost.** None on a path that does not throw; E3's `cost-throw.raku` row.

OB114 (the dynamic-variable cache written into another thread's frames) is not fixed by P9 under any
answer to Q1 (section 2.8, Q9).

### P10. OB60: no `realloc` to 0

**Behaviour.** `merge_graph` reallocates `local_types` and `lexical_types` only when the new count is above
0. Testable: valgrind (in podman) on KB2's specialiser-on rows reports no "realloc() with size 0", with
the `merge_graph` line removed from `kb-valgrind-raw/kbv.supp`. **Callers.** None. **Messages.** None.

### P11. OB63: the JIT reads offsets and sizes as unsigned (revised after the review)

**Behaviour.** Every site of the table in section 2.10 reads its offset or size as unsigned 16 bits:
emit.dasc's `MVMint16 offset = ...lit_i16` become `MVMuint16 ... lit_ui16`, and so does the derived
`val_offset = offset + 4` of the bigint ops (emit.dasc 2497, 2577; the review's m3); in the oplist the
offset and size operands of `sp_fastcreate`, `sp_get_*`, `sp_bind_*`, `sp_deref_*`, `sp_p6oget*`,
`sp_p6obind_*`, `sp_getvc_o`/`sp_getvt_o`, `sp_fastbox_*` and the bigint ops become `uint16`, so that
expr.c zero-extends them. The last operand of the `_ic` forms (the int cache's index) stays `int16`, as do
spesh slot indices.

**Generated files** (the review's m3). Only `src/core/ops.c` changes (the operand flags), regenerated with
`tools/update_ops.raku`; `oplabels.h` and `ops.h` do not. `lib/MAST/Ops.nqp` leaves `sp_` ops out
(update_ops.raku 353), so nqp and Rakudo need nothing. `tools/lib/MAST/Ops.rakumod` is not tracked at
`240095695` (an untracked copy sits in the working tree): it is regenerated if the tool writes it, and it is
not committed. The Perl and Zig template compilers map `int16` and `uint16` alike to `reg`, so the
generated template header does not change. The validator knows no literal `uint16` (validation.c
222-245), but it refuses any spesh op before it reads an operand ("Illegal appearance of spesh op",
603-604), so no unit can reach that [read]. No negative offset is written by any writer (every one uses
`offsetof`, `attribute_offsets`, struct offsets or the bigint offset; the review's m3 (5)).

Testable: the rows of section 2.10 give the interpreter's results with `spesh`, `blocking`, `expr` and
`nopea`; the 100-attribute rows are unchanged.

**Callers.** None can rely on the wrong read. **Messages.** None. The limit of 65,528 bytes stays. CStruct
offsets of 65,536 and more stay with OB92 (Task 4).

### P12. OB110: partial escape analysis reads offsets as unsigned (if Q7 is yes)

**Behaviour.** pea.c 392-395 takes `MVMuint16 offset`; 606-609 and 643 read `lit_ui16` and subtract
`sizeof(MVMObject)` as unsigned. Testable: `make-big-spesh.py pea 4200 4150` and `create 4200 4150` right
with `blocking` and `nojit` (the `create` row needs P11 too). **Callers.** None. **Messages.** None.

## 4. Every message, word for word (revised after the review)

| Fix | Site | Text | Neighbour |
|---|---|---|---|
| P1 | reprconv.c, the 38 functions of P1 (39 with Q8); `core_templates.expr`, the same ops | none new: `%s requires a concrete object (got a %s type object instead)`, `%s` the op's name (`bindpos_i` for `MVM_repr_bind_pos_i`, `setelemspos` for `MVM_repr_pos_set_elems`, `splice` for `MVM_repr_pos_splice`, `existspos` for `MVM_repr_exists_pos`, and so on) and the type's debug name | the same text from the interpreter (`CHECK_CONC`, interp.c 84-86, exceptions.c 923-926) |
| P1, Q8 | interp.c `atkey_u` | none new: the same text with `atkey_u` | `atkey_i` beside it |
| P5 | P6opaque.c `MVM_p6opaque_attr_offset_and_arg_type` | `Cannot use dispatcher-track-attr on a native attribute narrower than 64 bits (attribute %s is %d bits)` | program.c 1058 `Can only use dispatcher-track-attr on a P6opaque`; 1060 `... on a concrete object`; P6opaque.c 2736 `Cannot use this kind of attribute like an argument` |
| P6 | program.c | none new; `Unknown result kind in dispatch value outcome` stays | |
| others | | none | |

## 5. Questions for the owner (revised after the review)

Each question stands alone: the choice, the facts needed to choose, the recommendation, and the texts word
for word where there are any. A line per question answers it ("Q1: (b)"). The census is this revision's
(`kb-spesh-raw/census/summary.txt`: 1,668 processes, the nqp build and `make test`, the Rakudo build and
`make test`, a build of `240095695` with `-Dzig-reprs=false`). Q7, Q8 and Q9 are new; Q7 is the review's,
Q8 and Q9 are this revision's.

**Q1. OB56: which throw marks the origin chain.** Today every throw handled by an `INVOKE` handler walks
the exception's origin chain and writes each frame's `extra` (to keep its caller for a later backtrace).
A rethrow on another thread, such as `await` rethrowing a broken promise's exception, writes the frames of
the thread that threw it while that thread may be leaving them: Debug builds crash in 10 of 10 runs and
AddressSanitizer builds in 8 of 10 on Rakudo's own `t/02-rakudo/26-channel-closed-promise-race.t`.

- (b) Only the throw that sets the origin walks. It runs on the thread executing the whole chain while
  every frame of it is live. No cost.
- (b') As (b), and a later throw also walks when the origin frame is on the throwing thread's own call
  chain. Costs, on every rethrow only, a walk up the rethrowing thread's stack (to the bottom for a
  rethrow on another thread).
- (a) The walk stops at the first frame whose `header.owner` is another thread. `header.owner` is the
  thread that moved the frame to the heap, not the one running it once a continuation moves it (Rakudo's
  `await` in pool threads: 175 to 188 of 200 start blocks resumed elsewhere in one run). The race stays
  when the promoting thread rethrows, and the running thread's own marks are lost.
- (c) Atomics in `MVM_frame_extra` and `exit_heap_frame`: a cost on every return from a heap frame, and a
  mark can still be lost.

What (b) loses, run today on both prefixes: an exception rethrown on another thread by `await` lists the
same 14 frames as when it was first caught on the throwing thread, so a rethrow's walk adds nothing there.
The one loss: an exception object first thrown to a GOTO handler (which never walks) and later rethrown on
the same thread to an `INVOKE` handler, its backtrace read after the frames have exited, names 13 frames
today and 1 under (b) (the origin frame). That needs one exception object thrown twice, the first time to
a GOTO handler; nqp and Rakudo make GOTO handlers only for loop control and payloads, and Rakudo makes a
new exception object for every control throw. (b') keeps it.

Not answered by any option: a start block's lookup of a dynamic variable also writes another thread's
frames' `extra` (OB114, Q9).

*Recommended: (b).* No texts.

**Q2. D9: whether a small unsigned box is shared.** Today the interpreter's `box_u` and JIT-compiled
`sp_fastbox_u_ic` allocate every time, while specialised code run by the interpreter and `autobox_uint`
(arguments boxed for a callee) hand out the cached object for 0 to 14; `box_i` shares for -1 to 14
everywhere. Observable only by identity (`.WHERE`, `=:=`, `nqp::eqaddr`), from plain Raku through
`.WHERE` of two reads of 7 from a `my uint @`; not by `WHICH` or `===`. No test in nqp, Rakudo or roast
relies on either.

- (i) Shared everywhere: `MVM_repr_box_uint` and the lego JIT's fastbox arm use the cache for 0 to 14,
  tested as unsigned (the arm's present signed test would take 2^64-1 for the cached -1).
- (ii) Shared nowhere: the interpreter's `sp_fastbox_u_ic` and `autobox_uint` stop using the cache (or
  P6int's box rewrite and its Zig twin stop emitting `sp_fastbox_u_ic`).

*Recommended: (i)* (fewer allocations; the same object as `box_i` of the same value). No texts.

**Q3. OB31: refuse or support a narrow tracked attribute.** `nqp::track('attr', ...)` of a native attribute
narrower than 64 bits reads 8 bytes today, the attribute and the bytes after it (a wrong value; inside the
object unless the attribute is last).

- (i) Refuse it, with the text below.
- (ii) Support it: the dispatch program records width and signedness, new load opcodes for 8, 16 and 32
  bits and num32, and the specialiser's translation emits the narrow `sp_p6oget` forms.

Census: 4,635,646 tracked attributes in the 1,668 processes, every one an object attribute; 0 native of any
width. *Recommended: (i).* Text:
`Cannot use dispatcher-track-attr on a native attribute narrower than 64 bits (attribute %s is %d bits)`
(`%s` the attribute's name, `%d` its width).

**Q4. OB46: how the `objprimspec` fold is kept from going stale.** The specialiser folds `objprimspec` of a
known type to a constant; a P6int type that is not yet composed answers "int" and, composed unsigned later,
answers "uint", but the folded code keeps "int".

- (i) Fold a P6int type only when it is composed or already used (`type_has_been_used`); in both cases a
  compose with another width or signedness is refused, so the answer is final. Otherwise ask at run time.
- (ii) Fold, and mark the type used there, so that a later compose with another signedness is refused.

Facts: P6int's box rewrite already marks a type used at specialisation (P6int.c 300-302), so whether such a
compose is refused already depends on when the specialiser ran; (ii) adds one more such place. Only P6int
can change its answer (P6num, P6str fixed; P6opaque answers 0 before and after its compose).
*Recommended: (i).* No texts.

**Q5. OB23: where a type object is refused for the positional and associative ops in JIT code.** In
JIT-compiled code these ops on a type object crash, write out of bounds or return a value, where the
interpreter throws "<op> requires a concrete object (got a <type> type object instead)". The lego JIT
compiles them as calls to `MVM_repr_*` functions built in graph.c (no check), the expression JIT as calls
from templates straight to the REPR (no check).

- (i) In JIT code only: before each call that the facts do not show concrete, by a call to a checking
  helper (8 instructions per call), JIT-only checking wrappers (3), or a new node kind with an inline test
  (3, five files); the templates get `markcodestatic`'s guard (3).
- (ii) In the 38 `MVM_repr_*` functions (2 instructions per call, from JIT code and from C), as
  `MVM_repr_get_int`, `get_attr_*` and `set_dimensions` already do; the templates get the same guard (3).
  A C caller that passes a type object starts throwing.

The counts are read from the code, not measured; E3 measures the chosen one. Census: a type object reached
these functions 0 times from any caller; it reached `MVM_repr_at_key_o` 427,810 times and
`MVM_repr_at_pos_o` 7,852 times, all from JIT code, which hand it back as null and stay so under both.
The interpreter and the lego JIT's devirtualised calls are unchanged under both.

*Recommended: (ii)* (the smallest cost, one file besides the templates, and the C callers covered too).
Text: none new; the interpreter's `%s requires a concrete object (got a %s type object instead)` with the
op's name.

**Q6. OB111 and OB113: unsigned results boxed as signed, both found on the way.**
`MVM_args_set_dispatch_result_uint` (native calls: a NativeCall sub `--> ulong` returning ULONG_MAX gives
-1 in a scalar) and `MVM_args_set_result_uint` (`return_u`: a Raku `sub f(--> uint)` returning the largest
value, taken into a scalar, gives -1 interpreted and 18446744073709551615 specialised; its exit-handler arm
boxes with `MVM_repr_box_int`). Each fix is one line, `autobox_uint` (and `MVM_repr_box_uint` in the
exit-handler arm), in args.c beside OB32's setter.

- (i) Both here, with P6.
- (ii) OB111 in Task 4 (native calls), OB113 here.
- (iii) Recorded, not fixed now.

A third sibling, OB115 (a num result for an exit handler boxed with `MVM_repr_box_int`), was found by
reading and not reached from Raku; it is not in this question. *Recommended: (i).* No texts.

**Q7. OB110: partial escape analysis reads an attribute offset through `MVMint16`** (pea.c 392-395,
606-609, 643). Found on the way, outside the lines of OB63's fix (OB63's ruling names the JIT). A MoarVM
oops in the spesh thread ("P6opaque: slot offset not found") for a class with an attribute at offset 32,768
or more, from nqp; not reached from Raku in two tries. The fix is P12 (`MVMuint16`, `lit_ui16`).
Fix it here, with OB63? *Recommended: yes.* No texts.

**Q8. OB117: the interpreter's `atkey_u` does not check concreteness**, where `atkey_i`, `atkey_n` and
`atkey_s` do (interp.c 5235-5241 against 2355-2380): on a hash type object it throws the REPR's "MVMHash
representation does not support native type storage" instead of "atkey_u requires a concrete object (got
a BOOTHash type object instead)". Found on the way. Under Q5 (ii) `MVM_repr_at_key_u` would check while the
interpreter does not. Add `CHECK_CONC` to `atkey_u` and the check to `MVM_repr_at_key_u` and its template,
here? *Recommended: yes.* Text: the interpreter's, with `atkey_u`.

**Q9. OB114: a start block's dynamic-variable lookup writes the cache into another thread's frames.**
Rakudo looks up a dynamic variable that a start block does not see relative to the context of the thread
that called `start` (`getlexreldyn` on `Promise.$!dynamic_context`); MoarVM's lookup then stores a new
`extra` block and its dynamic-variable cache into that thread's frames (frame.c 1430-1458), with no
synchronisation, while that thread may leave them or write its own cache entry there: the race of OB56 by
another path. Found by reading while answering the review; two probes did not show it (9 runs on the Debug
and AddressSanitizer prefixes, 4 on the ordinary ones). No option of Q1 fixes it; a fix (do not cache when
the walk starts in a context of another thread, or never cache a context-relative lookup) is not designed
here. Fix it in Task 5, or record it for the next campaign? *Recommended: record it for the next campaign.*
No texts.

| | Question | Options in a few words | Recommended |
|---|---|---|---|
| Q1 | OB56: which throw marks the origin chain | (b) the first only; (b') the first, and a rethrow on the chain's own thread; (a) stop at another owner; (c) atomics | (b) |
| Q2 | D9: whether a small unsigned box is shared | (i) everywhere, unsigned test; (ii) nowhere | (i) |
| Q3 | OB31: a narrow tracked attribute | (i) refuse; (ii) support | (i) |
| Q4 | OB46: the stale fold | (i) fold only when composed or used; (ii) fold and mark used | (i) |
| Q5 | OB23: where a type object is refused | (i) JIT only (helper, wrappers or node); (ii) in `MVM_repr_*`; templates guarded in both | (ii) |
| Q6 | OB111, OB113: unsigned results | (i) both here; (ii) OB111 in Task 4; (iii) record only | (i) |
| Q7 | OB110: pea's signed offset | yes; no | yes |
| Q8 | OB117: `atkey_u` unchecked | yes; no | yes |
| Q9 | OB114: the cross-thread dynamic-variable cache | here; next campaign | next campaign |

### Decided by the author

- OB63: both the oplist declaration and the lego JIT's reads change (the oplist alone does not reach
  emit.dasc, which reads `lit_i16` itself). Spesh slot indices and the `_ic` cache index stay signed (all
  below 32,768).
- OB29: the rule is "the box keeps every value", not "the type is 64 bits", so that Rakudo's `Int` and
  `Num` keep the elimination; the boolification pair is left alone.
- OB32: a new opcode, not a mapping onto the int opcode (which would box 2^63 and above as negative).
- OB46: args.c `prim_spec` is left as it is (section 2.2).
- OB60: skip the call, rather than allocate one element.
- OB56: under (b), the "set the origin" flag is an argument of `run_handler`, not a field of the exception.
- D9: under (i), the lego JIT arm tests `_u_ic` unsigned; the other two `_ic` forms keep their signed test.

## 6. For the register (revised after the review)

Entered by the controller since the first version: OB110, OB111, OB112 (candidate), OB113. New candidates
of this revision (numbers OB114 to OB119 are this Step's; OB119 is not used):

- **OB114. A start block's dynamic-variable lookup writes the dynamic-lexical cache into another thread's
  frames.** frame.c 1430-1458 (`try_cache_dynlex`, `MVM_frame_extra` at 1443), reached through
  `MVM_context_dynamic_lookup` (MVMContext.c 450-457, `getlexreldyn`) from Rakudo's `DYNAMIC`
  (`stubs.rakumod` 36-48) on `Promise.$!dynamic_context` (`Promise.rakumod` 367). A store of a new `extra`
  block and of the cache's three fields into frames that their own thread may be leaving or caching into:
  the race of OB56 by another path. By reading; `revision/dynlex-foreign-cache.raku` (9 runs on `kb5-d4`,
  `kb5-a4`, `kb5-az`) and `revision/dynlex-shared-cache.raku` (4 runs on `kb5-c4`, `kb5-zz`) did not show
  it. Reach: plain Raku, a start block reading a dynamic variable of its starter. Not fixed by P9. Q9. Not
  in a port: shared C.
- **OB115. `MVM_args_set_result_num` boxes a num for an exit handler with `MVM_repr_box_int`.** args.c
  881-883 (`num_box_type` with `MVM_repr_box_int`, the num converted to an integer). By reading; one try
  from Raku did not reach it. Sibling of OB113. Not proposed. Shared C.
- **OB116. P6opaque's `box_u` spesh rewrite has an arm that cannot fire.** P6opaque.c 2320-2350 rewrites
  `box_u` into `sp_fastbox_bi[_ic]` when the unbox-uint slot is a P6bigint, but compose sets that slot only
  for a `BP_UINT64` attribute (854-858). Had it fired, it would read the value as signed (the `_bi` forms
  test -1 to 14 and store as signed). Dead code; [read], and a spesh log showing Rakudo's `Int` keeps a plain
  `box_u` [run]. Not proposed. Shared C.
- **OB117. The interpreter's `atkey_u` does not check concreteness.** interp.c 5235-5241; `atkey_i`, `_n`,
  `_s` do. On a `BOOTHash` type object: the REPR's text instead of the interpreter's [run,
  `revision/atkey-u-typeobj.nqp`, both prefixes]. `use nqp` only. Q8. Shared C.
- **OB118. The uint dispatch setter's refusal says "from int".** args.c 862 ("Result return coercion from
  int NYI") in `MVM_args_set_dispatch_result_uint`, copied from the int setter; `MVM_args_set_result_uint`
  says "from uint" (815). Cosmetic. Not proposed.

Notes for existing entries:

- OB29: the bool/unbool elimination has no defect (the review's I2; the first version's note is withdrawn).
- OB46: P6opaque does not change its `objprimspec` answer on compose [run]; only P6int is affected; P6int's
  box rewrite already marks a type used at specialisation.
- OB56: the store and the reader are settled (section 2.8); Debug and AddressSanitizer builds crash on a
  shipped Rakudo test file. `header.owner` is the promoting thread, not the running one. The backtrace
  functions read another thread's frames without a store (a read race, not fixed by P9). A second writer of
  another thread's `extra` is OB114.
- OB63: the list of sites (section 2.10), with the bigint ops' `val_offset`; CStruct offsets of 65,536 and
  more stay with OB92.
- D9: observable by `.WHERE` from plain Raku; not by `WHICH` or `===`. JIT-compiled `sp_fastbox_u_ic` does
  not share; interpreted specialised code does.
- OB23: the census finds no type object at the functions Q5 (ii) changes, from any caller.

## 7. Runs for the evidence job (revised after the review)

- **E1. The rows**, before and after, on the C control and the default build, ordinary and AddressSanitizer:
  `ob-repro/KB5-spesh/run.sh <out> kb5-c4 kb5-zz` (and `kb5-a4 kb5-az` with
  `KB5_NQP_BIN=<MoarVM>/.superpowers/pb/kba-zz/bin/nqp-m`), and `ob-repro/KB5-spesh/run-raku.sh <out> kb5-c4
  kb5-zz`, then the same on the fixed prefixes; KB3's `run.sh` and `run-raku.sh` for the big rows. The
  review's probes with `review/run-review.sh` and `review/run-raku-review.sh`, and this revision's:
  `revision/run-goto.sh <prefix>...`, and `review/run-raku-review.sh` with
  `revision/ob56-rethrow-backtrace.raku`, `revision/box-u-into-int.raku`; `revision/atkey-u-typeobj.nqp`
  with `MVM_SPESH_DISABLE=1` and with `MVM_SPESH_BLOCKING=1`. Expected after the fixes: section 3's
  "Testable" lines.
- **E2. OB56**: `kb-spesh-raw/ob56/run-ob56.sh <out> 10 <prefix>` on the fixed `-d4` and, with
  `<MoarVM>/.superpowers/pb/kba-zz/bin/rakudo-m` as the fourth argument (the first version's path lacked
  `bin/`), on the fixed `-a4` and `-az`. On an export of the fixed tree, built as
  `kb-spesh-raw/ob56/build-export.sh` does, an instrument that counts (1) walks on a throw that did not set
  the origin (must be 0 under (b)), (2) frames walked while another thread was leaving them (must be 0),
  (3) NULL stores into `extra` by a thread other than the one that walked last; then `run-ob56.sh` and the
  reviewer's `review/ob56-await-migrates.raku` with its backtrace length, and
  `revision/ob56-goto-then-rethrow.nqp` (1 frame under (b), 13 under (b')). `ob56-instrument.py` is
  written for `240095695`'s `run_handler`; counter (1) is new.
- **E3. Cost**: `kb-spesh-raw/evidence-cost.sh kb5-c4 <fixed c4> <out>/cost.txt`, and the same for
  `kb5-zz`. It counts instructions (`perf stat -e instructions:u`, five runs, ten for a start) for: P1
  (`cost/cost-repr-ops.nqp`, lego and expression JIT), P2 (`cost/cost-box-unbox.nqp`, 64 and 8 bits), P3
  (`cost/cost-box-u.nqp`, the interpreter's `box_u`, and, new, `review/d9-jit-fastbox-u-ic.nqp`, a
  specialised and JIT-compiled `sp_fastbox_u_ic`), P8 (`ob111-native-uint-return.raku` and, new,
  `review/ob111-sibling-return-u.raku`), P9 (`cost/cost-throw.raku`), P11 (KB3's `rebless-loop.nqp`, 1, 8
  and 64 attributes) and `rakudo-m -e ''` for the fixes on specialiser-time or rare paths. Not run by this
  Step.
- **C1. The census** (Q3, Q5): done in this revision, not to be run again unless the fixes are to be
  checked against it. Built from an export of `240095695` (`kb-spesh-raw/census/build-census.sh
  kbt-census5 -Dzig-reprs=false`, which applies `kb-spesh-raw/census-instrumentation.py`; 63 s, exit 0,
  `census/builds.tsv`), run with `census/run-census.sh <lib> <work dir>` (nqp's build and `make test`,
  Rakudo's build and `make test`, each with `MVM_KB5_CENSUS`; nqp `0a9a097f8`, Rakudo `96e42c25eb`, roast
  `9d4a9873c`; `census/stages.log`), summarised by `census/summarise-census.py` into `census/summary.txt`;
  the logs, home replaced, in `census/logs/*.tsv.xz`. Rakudo's `make test` failed 2 of 24 tests of
  `t/04-nativecall/02-simple-args.t` (17 and 18), as in Task 4's census on the same checkouts
  (`census/rakudo-test-summary.txt`); every other file passed. The prefix and the export are removed.

  | Stage | Processes | Tracked attributes (all object) | Native tracked | Type objects at `at_key_o` / `at_pos_o` (all from JIT code) | At any other counted function | From a C caller |
  |---|---|---|---|---|---|---|
  | nqp build | 25 | 5,877 | 0 | 6,634 / 0 | 0 | 0 |
  | nqp `make test` | 152 | 26,735 | 0 | 120 / 0 | 0 | 0 |
  | Rakudo build | 66 | 249,012 | 0 | 330,597 / 7,833 | 0 | 0 |
  | Rakudo `make test` | 1,425 | 4,354,022 | 0 | 90,459 / 19 | 0 | 0 |
  | all | 1,668 | 4,635,646 | 0 | 427,810 / 7,852 | 0 | 0 |

  Every process wrote its counts at exit. "From JIT code" is the census's `caller=jit`: `dladdr` found no
  loaded object at the return address. The census does not cover roast.
- **The suites**: nqp's and Rakudo's `make test` and the spectest (latest roast) on the fixed `-c4`, `-zz`
  and `-d4`, as in earlier tasks.

## 8. Not run, and unsure (revised after the review)

- No fix was written or built; the costs are not measured. The per-call instruction counts of section 2.7
  are read from the code.
- The census was built and run once, on the C control; not on the default build, not on roast.
- `caller=jit` rests on `dladdr` finding no object for JIT code; it was not checked against the JIT's own
  code ranges.
- OB114 was not reproduced; whether its race can give a wrong value or a crash in practice is not known.
- OB115 was not reached from Raku; whether Rakudo ever calls a `--> num` routine with phasers in void
  context was not settled.
- The loss of Q1 (b) is shown with today's build and a program whose second half stands in for (b) ("goto
  only"); (b) itself was not built. Under (b) the migrated-chain case (`review/ob56-await-migrates.raku`) was
  not run with a backtrace comparison.
- OB60 was not run again (section 2.9). OB46's args.c path was read, not run.
- OB110 and OB23 were not reached from Raku; that does not show they cannot be.
- The Raku rows were not run on the AddressSanitizer prefixes (the nqp rows were; `dynlex-foreign-cache.raku`
  was).
- OB56's crash on `kb5-d4` was seen as exit 139 only (core dumps off); the AddressSanitizer stack is the
  evidence of where.
- The expression templates of the repr ops were read for their call form, not line by line for every op;
  the new opcode's sites for P6 were not read line by line.

## 9. Files (revised after the review)

- `ob-repro/KB5-spesh/`: `run.sh`, `run-raku.sh`, the programs and generators, `cost/`; `review/` (the
  reviewer's probes and output); `revision/` (this revision's probes: `ob56-rethrow-backtrace.raku`,
  `ob56-goto-then-rethrow.nqp` with `run-goto.sh`, `dynlex-foreign-cache.raku`, `dynlex-shared-cache.raku`,
  `box-u-into-int.raku`, `atkey-u-typeobj.nqp`; outputs `out-*.txt`).
- `kb-spesh-raw/repro/`, `kb-spesh-raw/repro-asan/`: the rows.
- `kb-spesh-raw/ob56/`: `ob56-instrument.py`, `build-export.sh`, `builds.tsv`, `run-ob56.sh`, `runs/`.
- `kb-spesh-raw/census-instrumentation.py` (header fixed, `caller=` added), `kb-spesh-raw/census/`
  (`build-census.sh`, `builds.tsv`, `run-census.sh`, `stages.log`, `summarise-census.py`, `summary.txt`,
  `rakudo-test-summary.txt`, `logs/`), `kb-spesh-raw/evidence-cost.sh` (two rows added).


## The owner's answers (2026-12-09)

Verbatim, 2026-12-09: "E5 = <unknown>; the rest with your recommendations".

| | Ruled |
|---|---|
| Q1 (OB56) | (b): only the throw that sets the origin walks the chain |
| Q2 (D9) | (i): small unsigned boxes shared everywhere, tested as unsigned |
| Q3 (OB31) | (i): refuse, with "Cannot use dispatcher-track-attr on a native attribute narrower than 64 bits (attribute %s is %d bits)" |
| Q4 (OB46) | (i): fold a P6int type only when composed or used |
| Q5 (OB23) | (ii): the check in the `MVM_repr_*` functions, the templates guarded |
| Q6 (OB111, OB113) | (i): both fixed here |
| Q7 (OB110) | yes, with OB63 |
| Q8 (OB117) | yes |
| Q9 (OB114) | recorded for the next campaign |
