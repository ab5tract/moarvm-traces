# P6opaque in Zig, after a C fix interlude: design

*   **Author:** ab5tract
*   **Status:** Approved section by section by the author, 2026-12-11. Revised the same day after the
    consolidated Goldfish review (`traces/llm/egm/p6opaque-port/review/consolidated_review_report.md`) with
    the author's three review rulings (R11-R13 below). Rulings R14-R35 added as the campaign went;
    built, gated (2026-12-16) and given an Errata section (the end of this file) for what was built
    differently from the text below, which is left as approved.
*   **Date:** 2026-12-11

Source: `traces/llm/egm/p6opaque-port/concepts_brief.md` (the 2026-12-06 brief, its author's decisions,
and the refresh against `0db6c385c`), and the refresh synthesis beside it
(`refresh-2026-12-11-synthesis.md`, whose table at lines 154-164 describes X1-X11). Base: branch
`zig-hash-engine` at `0db6c385c`. Line numbers are of that commit.

**Rulings.** Referred to below as R1-R13. R1-R10 are of 2026-12-11 (brief, "Refresh"), R11-R13 of the
review the same day. R8 is the controller's mechanical decision, not the author's.

| Ruling | Subject | Chosen |
|---|---|---|
| R1 | the cut | the hook is ported too, as the last task |
| R2 | the per-slot C/Zig table | only after a failed gate and a hunt that does not place the cause |
| R3 | OB79, OB80 | the reader refuses a NULL class key and a NULL name |
| R4 | OB116, X4, X5 | the reader checks each box slot; the two P6bigint-uint arms stay, made unsigned |
| R5 | X1-X3, X6-X10 | bugs pending a reproduction; only the exceptions return to the author |
| R6 | OB67, OB81 | fixed in the interlude |
| R7 | NULL REPR data (X11) | a check only at the sites a probe reaches |
| R8 | NULL conventions | NULL exactly where the C has it; `gc_free_repr_data` does not clear `st->REPR_data` |
| R9 | M10 | a bug, expected closed by OB81; one probe decides |
| R10 | the dump | ported, under `-Ddebug-helpers` |
| R11 | the default selection | the `[zig-reprs]` line is held back until the commit that passes the gate |
| R12 | `-Ddebug-helpers` | compiles the Zig dump only; Perl's `--debug` passes it through |
| R13 | the uint arms | `box_u` gets a new unsigned box op; `unbox_u` declines a known negative and reads unsigned otherwise; P6bigint's small-negative `get_uint` is a sibling bug (X12) |
| R14 | X12 (on Task 1's evidence: roast relies on the wrap) | not a bug: `get_uint` keeps wrapping a small negative and throwing for a big one; replaces R13's X12 half; `sp_p6oget_bu` copies `get_uint` |
| R15 | X3 | the delegate functions auto-vivify an unbound delegate slot |
| R16 | M10 (reproduces without OB81) | a `real_data` hop in `sp_add_I`, `sp_sub_I`, `sp_mul_I`, `sp_bool_I`, interp.c and the x64 JIT |
| R17 | X13 (new: bigint lowerings without a concreteness fact) | fixed in the interlude: `optimize.c` declines unless the operands are known concrete |
| R18 | X6 | the new message as proposed in the amendment |
| R19 | X10 + L | the reader's explicit refusal is kept although neither reproduced |
| R20 | X3, a delegate bound to a type object | register only; stays open |
| R21 | X3, nqp `@!list` without an auto-viv value | the refusal is accepted |
| R22 | OB217 (specialiser, write before `try` dropped) | register only |
| R23 | OB81's "stub already has objects" | `stub_object` marks the type used; replaces the spec's reliance on P6opaque setting `type_has_been_used` |
| R24 | `isrwcont` on a type object (exposed by OB67's fix, `S02-names/name.t`) | the interpreter's op uses `MVM_6model_container_iscont_rw` as the JIT does, and the value/descriptor container functions refuse a non-concrete container |
| R25 | OB220 (casattr's NULL witness) | register only |
| R26 | OB221 (attribute atomics on a type object) | fixed in the interlude; new C reference |
| R27 | OB221's texts | accepted as committed (27e61ceb1) |
| R28 | OB222 (positional/multidim reference int atomics on a type object) | fixed now, C and VMArray's Zig alike |
| R29 | OB222's multidim text | accepted ("atposnd_i requires a concrete object ...") |
| R30 | OB223 (reprconv multi-index positionals on a type object) | fixed now, OB23's shape |
| R31 | OB224 (P6bigint -2**31 small or big by origin) | a bug, register only |
| R32 | OB81 in the gate | its unit row in every selection is enough; no KB row |
| R33 | the two layout starts (stable_size from the object, compose/reader from the body; differ only for an alignment above 8, none exists) | not a bug; recorded only; the Zig keeps both starts |
| R34 | the hand-enabled (expression) JIT | project ruling 2026-12-16: needs no attention, ever; findings only under it (OB239) are out of scope; no checks under MVM_JIT_EXPR_ENABLE |
| R35 | 32-bit support | project ruling 2026-12-16: dropped; new and touched code is 64-bit only with a compile-time assertion; where removing 32-bit affects bytecode shapes, matching C's bytecode shape is waived |

Task split: one task for everything but the hook (the author, 2026-12-11). Hunt bound: three hypotheses
(the author, 2026-12-11).

--------------------------------------------------------------------------------

## Overview

P6opaque is the REPR of every ordinary class: every Rakudo and NQP class without a `repr` trait, every
mixin, every container type such as `Scalar`. It lays an object out as a list of attribute slots, some
holding object pointers and some holding native values (an `int`, a `num`, a `str`) flattened into the
object's own body. It also forwards boxing, positional and associative access to chosen attributes.

This campaign rewrites all of it in Zig: `src/6model/reprs/P6opaque.c` (2,980 lines) behind
`src/6model/reprs/P6opaque.h` (144 lines), including the specialiser hook (`spesh`, 1966-2629) and the
`DEBUG_HELPERS` dump (2846-2980). It is selected at build time with `-Dzig-reprs=...,P6opaque` against the
same-commit C file, as VMArray, P6int, P6num and P6str already are. Before any port code, a C interlude
fixes every detected bug in P6opaque and in the C next to it that the port would otherwise copy or depend
on, under the standing rule "no detected bug should ever by ported to Zig intentionally" (the author's
words).

The port is the third step of the order the author set on 2026-12-06: the ported-bugs interlude and the
"other known bugs" campaign are done (merged at `0db6c385c`); a Zig-specific allocator attempt follows this
campaign; MVMCode follows that.

## The Problem

**Why P6opaque, and why now.** The ported REPRs so far are leaves: VMArray holds a buffer, the P6 family
hold one native value. P6opaque is the REPR they are flattened into and the one nearly every object a Raku
program allocates uses. Until it is in Zig, the port has not shown that its mechanism (the `repr.Ops`
table builder, the frozen-layout contract, the same-commit control) holds for a REPR with:

- a large, path-dependent REPR data block (`MVMP6opaqueREPRData` and its `MVMP6opaqueNameMap`), read
  directly by C outside the file: the specialiser (`spesh/pea.c`, `optimize.c`), deoptimisation
  (`spesh/deopt.c`), the debug server, the serializer (`serialization.c` 2704-2732), the container specs
  (`containers.c`), the dispatcher (`disp/program.c`), `reprconv.c` and the interpreter's `sp_p6o*` ops;
- a body that can be replaced at run time (a mixin's `replaced` body, freed at a safepoint);
- calls into other REPRs' functions on flattened attributes (P6int, P6num, P6str, P6bigint);
- serialization and repossession paths that the last campaign changed (OB52, OB78, OB193, m1, P9);
- a specialiser hook of about 660 lines that rewrites the attribute, box and delegate ops into fixed-offset
  `sp_p6o*` forms.

**Why the interlude first.** The refresh found that the list of bugs to fix before porting was not
complete: two open register entries in the file (OB79, OB80) reach eight walkers, three outside it; OB116
has a sibling (X4) and a route from a crafted file (X5); eleven candidates (X1-X11) had no register entry;
two open entries outside the file touch the body the port relies on (OB67, OB81); and one question about
specialised reads of a replaced body (M10) had no answer. The review added a twelfth (X12). Porting first
would either copy those bugs into Zig or make the Zig differ from its control in ways the evidence could
not tell from port mistakes.

**What the campaign proposes.** Fix those in C, one commit per root cause, each with a test that fails
first. Record the C baseline (a vtable listing, a P6opaque differential set, a specialiser census, layout
probes). Then port the file to Zig in tasks, the hook last, test the Zig functions against the C ones in
one process before the first boot, and take one gate on the whole port against the fixed C. A per-slot
C/Zig table is designed only if that gate fails and a bounded hunt does not find the cause.

## Goals

1. **The interlude, in C, before any port code.** Each item of the candidate table (Technical Plan 1.1)
   fixed in its own commit (one per root cause), with a unit row that fails before the fix, a register
   entry in `traces/llm/bench/cfix-open-bugs.md`, and a before/after comparison against a written list of
   expected differences:
   - OB79 and OB80: the reader's first pass refuses a NULL class key and a NULL attribute name (R3);
   - OB116, X4, X5: the reader refuses a box slot that does not hold what compose would put there; the
     two P6bigint-uint hook arms made unsigned as R13 sets out (R4, R13);
   - X12: P6bigint's `get_uint` refuses a negative small integer, as it refuses a negative big one (R13);
   - X1-X3 and X6-X10: each probed; each that reproduces is registered and fixed; the exceptions go to the
     author (R5);
   - X11: each unchecked REPR-data read probed; each that reproduces gets a check (R7);
   - the layout-step divergence (Technical Plan 1.1, item L): the reader refuses a non-inlined flattened
     row;
   - OB67 (the container reads through `MVM_p6opaque_real_data`) and OB81 (the exchange refuses) (R6);
   - M10: one probe; closed by OB81 if no non-mixin object with a replaced body can be built after it (R9).
2. **A recorded C baseline** before the port, each item shown repeatable on the control:
   `p6opaque_vtable_c.tsv`, a `--programs=p6opaque` set in the differential driver, its specialiser
   census, and layout probes for the body, the REPR data and the name map.
3. **P6opaque in Zig** behind the same C symbols (`MVMP6opaque_initialize` and the six exports of
   `P6opaque.h` 137-144) and the same struct layouts, selectable with `-Dzig-reprs=...,P6opaque`; the
   selection line drops `P6opaque.c` whole. The line is committed only with the gate passed (R11).
4. **The specialiser hook in Zig** as the campaign's last port task, so the REPR is in one language and
   the attribute-name lookup has one implementation (R1).
5. **The dump in Zig** under a new zig build option `-Ddebug-helpers` (default off) that compiles only
   `dump.zig`; Perl's `Configure.pl --debug --zig` passes it to the zig build (R12).
6. **No difference from the fixed C on the gate's checks** (Technical Plan 4.1).
7. **A cost record**: instruction counts, wall time and RSS against the control, with no pass/fail bar.

## Non-Goals

- **A new allocator.** Allocation goes through `moar.mvm_allocator` and two named helpers beside it (a
  zeroing allocation and the safepoint free). The Zig-allocator attempt is the next step, measured Zig
  against Zig.
- **Changing any layout.** The body, `MVMP6opaqueREPRData` and `MVMP6opaqueNameMap` keep their struct
  definitions and conventions (sentinels, `-1` slot lists, NULL exactly where the C has NULL on each path).
  The header's inline readers stay C.
- **Making compose and the reader agree** on NULL-versus-allocated fields. That would change the bytes of
  precompiled files.
- **Building the per-slot table up front** (R2).
- **Touching the C readers of the layouts** (pea.c, deopt.c, the debug server, the interpreter, the JIT) in
  port commits. Interlude fix commits may touch them when the fix lives there (R13's new ops do).
- **OB61**, and any register entry not named in Goal 1. OB61 is the only known open crash; a crash with its
  signature is recorded with its rate on both sides. Any other crash on the head is a gate failure.
- **Defining `DEBUG_HELPERS` for C files** from the zig build (R12).
- **A speed bar.** A slower result is investigated and reported, not a failure.
- **Upstream PRs.** Fixes that are upstream candidates are listed; none is opened.

## Open Questions

- None. R11-R13 settled the review's three questions.

## Technical Plan (Architecture)

### 1. The interlude (C, before any port code)

**1.1 The candidate table.** Sites at `0db6c385c`; the descriptions are the synthesis's (lines 154-164).

| Item | Site | Suspected defect | Why the port depends on it |
|---|---|---|---|
| OB79, OB80 | `deserialize_repr_data` first pass, 1463-1478 | a NULL class key or attribute name accepted; eight walkers (three outside the file) then misread | the reader is ported |
| OB116 | `box_u` arm, 2342-2376; `sp_fastbox_bi` | the uint64 value is boxed as signed: above 2^63 it becomes a negative big integer | the hook is ported |
| X4 | `unbox_u`/`decont_u` arm, 2510-2565 | a known negative big folds to its magnitude; `sp_p6oget_bi` reads signed | the hook is ported |
| X5 | box-slot check in the reader, 1505-1519 | a crafted file can put a P6bigint (or any flattened REPR) in a box slot compose would not | the reader is ported |
| X12 | P6bigint `get_uint`, `P6bigint.c` 140-151 | a negative small integer is returned as is; only a negative big throws | R13's arms must match it |
| X1 | `mk_storage_spec`, 721-724 | `CAN_BOX_INT` added for the int and the uint slot: `can_box` reads as another flag | the storage spec is ported |
| X2 | `attribute_as_atomic`, 539-541 | an object store into a native or str slot: overrun, unmarked pointer | ported |
| X3 | delegates, 1812-1964 | an unbound delegate dereferenced | ported |
| X6 | `bind_attribute`, 413-417 | a type object of the attribute's type accepted, then copied past its end | ported |
| X7 | `box_n`/`unbox_n` arms, 2377-2408, 2566-2593 | num32 box targets lowered as 8-byte reads and writes | the hook is ported |
| X8 | atomic int check, 532-534 | a P6bigint attribute passes as an int | ported |
| X9 | `serialize`, 1663-1665, 1678 | throws without `MVM_gc_allocate_gen2_default_clear` | ported |
| X10 | reader first pass, 1307-1314, 1332 | `inlineable` not checked; a 0-byte flattened slot accepted on a read-aside | the reader is ported |
| X11 | `copy_to` 118-123, box functions 554-695, delegates, `deserialize` 1640-1641, `change_type` 1764, `get_boxed_ref` 687, `MVM_p6opaque_get_bigint_offset` 2826-2834, `offset_to_attr_idx` 2837-2840 | REPR data dereferenced unchecked | R7: a Zig optional forces a choice per site |
| L | `deserialize_stable_size` vs the reader's two passes | the size pass lays out a non-inlined flattened STable as a pointer; the reader's passes use `spec->align`/`bits`; the second pass skips the align-0 check | the layout step is shared in Zig |
| OB67 | `containers.c` 208-216, 366 | the value attribute read through `OBJECT_BODY`, not `MVM_p6opaque_real_data` | a mixin case in the gate |
| OB81 | `serialization.c` repossession exchange (`exchange_with_read_aside_stable`, 2863) | a row of another size installed over a stub that already has objects | the body is ported |
| M10 | `sp_add_I`, `sp_sub_I`, `sp_mul_I`, `sp_bool_I` (interp.c 6621-6681; optimize.c 1903-1911, 1945-1950; x64 JIT emit.dasc 2499-2582, graph.c 1871-1874) | a fixed-offset read of a replaced body | the body is ported |

**1.2 Order.**

1. *Records (Task 1).* Read `P6opaque.c` end to end. Write one probe per candidate under
   `traces/llm/bench/ob-repro/P6O-<item>/` (for example `P6O-X1/`; X11 as `P6O-X11-<function>/`), run it
   on the C build (ordinary, `-Dasan=true`, `-Doptimize=debug`), and register each item with what the probe
   showed. Under R5 every candidate that reproduces is a bug; one that does not, or that turns out to be
   relied on (a Rakudo or NQP test depends on it), or whose fix has more than one defensible shape, goes to
   the author before code. Task 1 ends with a plan amendment, approved by the author, that lists each fix's
   files and test rows.
2. *Fixes (Task 2),* one commit per root cause, each with a unit row in
   `src/zig/6model/test/p6opaque_test.zig` (or the serialization tests) that fails before the fix:
   - the reader's first pass of `deserialize_repr_data` refuses a NULL class key and a NULL name (OB79,
     OB80); a box slot whose flattened STable is not what compose would choose for that slot, reading the
     P6int/P6num/P6str REPR data compose reads (X5); a non-inlined flattened row (L). The first pass keeps
     each slot's flattened STable for these checks in a buffer freed on every throw and on return;
   - OB116: a new op pair `sp_fastbox_bu` and `sp_fastbox_bu_ic` (`r(uint64)`, as `sp_fastbox_u`) boxes the
     value unsigned into the P6bigint body (a small integer when it fits 32 bits signed, otherwise an
     `mp_int` from the uint64); the `box_u` arm emits it. The ops are appended at the end of
     `src/core/oplist`, so no existing op number moves; `tools/update_ops.raku` regenerates `src/core/ops.h`,
     `ops.c`, `oplabels.h` and `lib/MAST/Ops.nqp`; interp.c, `spesh/facts.c` and the JIT (graph.c,
     emit.dasc) handle them as their `_bi` forms do;
   - X12: P6bigint's `get_uint` throws "Cannot unbox negative bigint into native unsigned integer" for a
     negative small integer too;
   - X4: the `unbox_u`/`decont_u` arm declines the rewrite on a known negative value (the unspecialised op
     then throws, as X12 makes it), folds a known non-negative value as unsigned, and otherwise emits a new
     op `sp_p6oget_bu`, which reads the body with `get_uint`'s semantics (throws on a negative value, the
     whole uint64 range otherwise); appended and wired as above;
   - OB67: `containers.c` reads the value attribute through `MVM_p6opaque_real_data`;
   - OB81: the repossession exchange refuses a row whose size differs from a stub that already has objects
     (`MVMSTable.type_has_been_used`);
   - each reproduced X item and X11 site, fixed in the shape the amendment names. If M10 reproduces after
     OB81, its fix shape (a real-data hop in interp.c and the JIT for all four ops, or optimize.c declining
     the rewrite) goes to the author.
3. *New control.* After the last fix, the KB2 and KB3 rows (`traces/llm/bench/ob-repro/KB2-repossession/`,
   `KB3-p6opaque/`), the suites and the spectest re-run on C; that commit is the port's C reference.

**1.3 Evidence per fix.** The fix commit against its parent on the same build options, with a written list
of expected differences; nothing else may differ (`tools/bench/repr/diff.sh` and the KB rows).

**1.4 Mirror rule.** Where a fix changes code that also exists in a merged Zig REPR (VMArray, P6int, P6num,
P6str), the same commit changes the Zig, as in the last two campaigns. For REPR fixes outside P6opaque the
comparison pair is `-Dzig-reprs=false` (all C) against the default.

### 2. The C baseline (recorded on the C reference, before port code)

- `src/zig/6model/test/p6opaque_vtable_c.tsv`: the C table dumped by `dumpOps`, as for VMArray and P6int.
  Rows the Zig differs in by design (Task 4's `spesh null`) are listed in
  `src/zig/6model/test/p6opaque_vtable_intended.tsv`, which the vtable test applies before its exact
  comparison; the list is empty after Task 5.
- A `--programs=p6opaque` set for `tools/bench/repr/diff.sh`, each program printing its results to stdout
  and exiting 0, run twice on the C reference to show it repeatable:
  - `p6opaque-attrs.nqp`: attributes of every kind (object, int8-64, uint8-64, num32/64, str, bigint) read
    and bound through each class handle, with hints and without, under single and multiple inheritance;
  - `p6opaque-autoviv.nqp`: auto-viv, `is_attribute_initialized`, atomics (`casattr`, `atomicbindattr`):
    four threads each increment one attribute 10,000 times by compare-and-swap; only the final total is
    printed;
  - `p6opaque-box.nqp`: box/unbox for each primitive, including uint64 values above 2^63 and negative
    values into uint; the positional and associative delegates;
  - `p6opaque-mixin.raku`: `does` repeatedly (a replaced body freed at a safepoint), `but` with an
    attribute, `change_type` and its refusals;
  - `p6opaque-serial.nqp`: types and instances, mixed-in ones included, serialized by one build and read by
    the other, both directions, through diff.sh's existing `--read=` / `.roundtrip:` cross-read; Raku
    precompilation is exercised on each side by the suites, not across sides;
  - `p6opaque-errors.nqp`: one block per error message of the file, each caught and its message printed.

  Every program except `p6opaque-serial.nqp` is held to the rule that the specialiser settings print the
  same lines. `--programs=all` stays VMArray plus P6, so earlier records remain comparable.
- **Driver settings.** diff.sh gains `--settings=<list>`, default `spesh nospesh` (today's behaviour,
  unchanged): `spesh` (`MVM_SPESH_BLOCKING=1`), `nospesh` (`MVM_SPESH_DISABLE=1`), `spesh-async` (neither),
  `nojit` (`MVM_SPESH_BLOCKING=1 MVM_JIT_DISABLE=1`). The census is taken on `spesh` only.
- **The census.** `spesh-census.py` keeps its line format byte for byte for the P6 set. A `--ops=p6opaque`
  argument adds `const_i64`, `const_n64` and `const_s` to the instructions it keeps, for the p6opaque
  programs. The census compares instructions and the hook's comments line by line, so the Zig hook
  writes the C's comment text byte for byte (`%ld`/`%f` formatting, "P6Opaque" at 2625).
- **Layout probes:** offsets and sizes of the body, `MVMP6opaqueREPRData` and `MVMP6opaqueNameMap` in
  `src/zig/test/layout_probe.c` (every field), compared with the translate-c offsets by a test in
  `p6opaque_test.zig`, as `p6int_test.zig` 210-229 does.
- **Sides.** Each side runs its own prefix's libmoar with one nqp and one Rakudo (diff.sh's `--nqp` and
  `--rakudo`), named in `po-base.md`.

### 3. The port

**3.1 Build and the held-back line (R11).** The selection line
`src/zig/6model/reprs/P6opaque.zig: src/6model/reprs/P6opaque.c` in `[zig-reprs]` of `build/sources.list`
is committed only in the commit that passes the gate. Until then it is the single uncommitted change in the
working tree while Tasks 4-7 build (every commit of those tasks names its paths, so the line cannot slip
in), and every build record names "commit + the held-back line". The root import
`if (reprSelected("P6opaque")) _ = @import("6model/reprs/P6opaque.zig");` is committed in Task 4; with no
line it selects nothing. So a default zig build and a Perl `--zig` build of any commit before the gate
keep P6opaque in C, and the commit that adds the line has exactly the tree the gate measured.

**3.2 Files.** A root and a directory, in the VMArray and P6 pattern:

```text
src/zig/6model/reprs/P6opaque.zig       allocator line, the table (repr.Ops), initialize, the exports
src/zig/6model/reprs/p6opaque/
    layout.zig     translate-c views of the three structs, comptime offset asserts, the one shared
                   layout step (align, advance by attribute_storage_bytes), sentinel walkers
    compose.zig    compose and its refusals
    serial.zig     deserialize_stable_size, the REPR-data reader and writer, serialize/deserialize
    body.zig       allocate, initialize, copy_to, gc_mark, gc_free, gc_mark/free_repr_data,
                   the replaced body and change_type
    attrs.zig      the attribute functions, hint_for, attribute_as_atomic, the name lookup
    box.zig        the box functions, get_storage_spec, the storage spec
    delegate.zig   the positional and associative delegate functions, at_pos, elems
    spesh.zig      the hook (Task 5)
    dump.zig       MVM_dump_p6opaque, compiled only with -Ddebug-helpers (Task 6)
```

Each site keeps its own checks and messages; only the identical step is shared. Shared helpers come from
`p6/shared.zig` (`exportSymbols` at 551) by import; the hook uses `moar.OpInfoHead` (moar.zig 117-129) as
`vmarray/spesh.zig` does.

**3.3 The table.** Built by `repr.Ops` from a declaration, each slot under its C name. The four `pos_funcs`
slots that use the `MVM_REPR_DEFAULT_*_NO_MULTIDIM` variants are named explicitly. `type_object_for`
installs the Zig table. Until the hook task the `spesh` slot is NULL (no specialisation of P6opaque ops),
and the differential runs with `--settings=nospesh` only, for every program set.

**3.4 Layouts.** The three structs come from translate-c of `P6opaque.h`; nothing is redefined in Zig.
Conventions kept exactly: the NULL-key name-map sentinel, the `-1`-terminated slot lists, `-1` for "no
slot", `unbox_slots` of `MVM_REPR_MAX_COUNT` entries with 0xFFFF for none, the storage spec handed out by
pointer, and NULL exactly where the C has NULL on each path (compose, the reader, the exchange). The
per-field NULL table is written in Task 4 from the C and kept in `P6opaque.zig`'s header comment.
`gc_free_repr_data` does not clear `st->REPR_data`, as in C (R8).

**3.5 Allocation.** One declared allocator line, `moar.mvm_allocator`, with the length-ignoring raw calls
VMArray uses; two named helpers: `moar.freeAtSafepoint` (moar.zig 331) and a new
`moar.allocZeroed(byte_count: usize) [*]u8` in `src/zig/moar.zig` over `MVM_calloc`. (`ReprDataStore` in
`p6/shared.zig` is not reused: its free clears `st->REPR_data`, against R8.) No `MVM_malloc`/`MVM_free` call
under `src/zig/6model/reprs/`. Replaced bodies and REPR data that the serialization exchange moves between
STables stay `MVM_malloc`-backed by construction.

**3.6 Exports.** `MVMP6opaque_initialize` and the six functions of `P6opaque.h` 137-144, exported under
their names and signatures by the root through `shared.exportSymbols`. The header's inline readers stay C.
The exported dynamic symbols of the head equal the control's (`nm -D --defined-only` on each
`libmoar.so`, sorted, compared); with `-Ddebug-helpers=true` the head has `MVM_dump_p6opaque` in addition.

**3.7 NULL REPR data (R7).** Each site the interlude checked keeps its check; elsewhere the Zig unwraps where
C dereferences, with the panic message `P6opaque <function>: no REPR data`.

**3.8 Twin tests.** The P6 family's pattern (`p6int_test.zig` 4-11, 1152; docs/zig-build.md 1328-1334):
each test case runs through the Zig functions (`test_table`) and through the table the library links, in
one process. In the control selection the linked table is C, so the Zig compose, reader, attribute, box
and delegate functions are compared with the C on the same hand-made types, REPR data field by field,
before Zig P6opaque boots. Throwing paths run in a child (`childRun`).

**3.9 The hook.** Ported last (Task 5), from the fixed C, into `spesh.zig`; it calls the Zig name lookup, so
the REPR has one. Its evidence is the census equal to the C reference and the differential on every
setting.

**3.10 The dump (R12).** `-Ddebug-helpers` (default off) is a field of the `zig_options` module
(`build/zig/zigimpl.zig` 67-76), read by `src/zig/root.zig` to import `dump.zig`, which exports
`MVM_dump_p6opaque` (no header declares it; it is called from a debugger). The repr-test root's options
(`build.zig` 127-133, 165) carry it too, so the dump's unit test compiles only with it. No C define is
added. `Configure.pl` passes `-Ddebug-helpers=true` in `zig_build_flags` (869-874) when `--debug` is given,
so a Perl `--debug --zig` build keeps the dump. The dump's C leak (three unfreed
`MVM_string_utf8_maybe_encode_C_string` results, 2903-2905) is registered in Task 1 and fixed in the C, not
ported; its process-global `dump_p6opaque_seen` is accepted as a debugger-only design.

### 4. The gate, the hunt and the fallback

**4.1 The gate** (Task 7, on the whole port, at one tree: the port head plus the held-back line).
Control = that tree with `-Dzig-reprs=VMArray,P6int,P6num,P6str`; head = the same tree with
`-Dzig-reprs=VMArray,P6int,P6num,P6str,P6opaque`; the interlude's last commit is the recorded C reference.
Each check and its pass condition:

| Check | Passes when |
|---|---|
| `diff.sh --programs=all` and `--programs=p6opaque`, `--settings="spesh nospesh spesh-async nojit"` | exit 0 for both sets |
| the census (part of the above) | equal, line for line |
| the export set (3.6) | equal |
| unit tests (`po-raw/unit.sh`) in the selections `false`, `VMArray,P6int,P6num,P6str`, `VMArray,P6int,P6num,P6str,P6opaque`, `P6opaque`, and the last on `-Doptimize=safe` | every step passes |
| the dump's unit test on `-Ddebug-helpers=true` | passes |
| the collector oracle (`tools/bench/gc/oracle.sh`, `-Dgc-debug` builds of both sides) | exit 0 |
| nqp and Rakudo `make test` on each side (the checkouts' `nqp-m`/`rakudo-m` with each side's `LD_LIBRARY_PATH`, as `traces/llm/bench/ob-repro/maketest-driver.sh` re-pointed at the po prefixes) | the same per-file verdicts as the control |
| the spectest at the latest roast (fetched and detached at `origin/master`, commit recorded, both sides the same; `TEST_JOBS=24`, `make -o spectest_update spectest`) | zero new failures against the control |
| `tools/bench/gc/cleanup.sh --runs=20` and `--stress --runs=20`, each side | every run passes, apart from OB61's signature, recorded with its rate |
| a Perl `Configure.pl --zig` build of the gate tree, installed, nqp `make test` | builds, and the same results as the zig build's head |
| ASan with LeakSanitizer (`-Dasan=true`) on the control | no report other than those recorded on the C reference |
| `-Doptimize=safe` head under valgrind (in podman) on the p6opaque programs | no invalid read or write; leaks as the control's |
| cost: `perf stat` user instructions, spesh off and on, per kind (attribute get/bind per width, auto-viv, short-lived allocation on a small nursery, `does`/`but`, `raku -e ''`), then wall and RSS over eight layouts a side (`p6-bench-layouts-raw/build-all.sh`'s method) | recorded; no bar |

The gate passes when every row with a condition passes. Then the held-back line is committed.

**4.2 The hunt** (three hypotheses). A gate row that fails gets a hunt unless its cause is named, with
evidence, in the same record entry. Each hypothesis names a suspect slot or path and is tested by one build
or probe that confirms or refutes it. After three refuted hypotheses the hunt stops and reports: the
failing file or program, the reproduction rate, the suspects ruled in and out with their evidence, and the
cost so far.

**4.3 The fallback.** If the hunt does not place the cause, the per-slot table (R2) is designed then and
taken to the author before any code. The 2026-12-06 synthesis's group list (REPR data, body, attributes,
boxing, delegates, `change_type`, the hook) is the starting point.

```text
 interlude (C)                   baseline (C)                  port (Zig)
 records -> amendment -> fixes -> C reference -> tsv, diff set, census, probes
   -> all but hook (twin tests in the control selection; boot with the line; diff nospesh)
   -> hook (census, diff on every setting) -> dump -> gate on commit + line
        pass -> commit the line                fail -> hunt (3 hypotheses) -> per-slot table design -> author
```

### 5. Risks

- **Crafted precompiled files.** X5, OB79/OB80 and L change what the reader accepts. A file that loads
  today and is refused after the interlude would be a file compose never makes; the suites and the
  spectest show whether any real one exists.
- **The new ops.** Appending ops changes the op count that nqp's generated `lib/MAST/Ops.nqp` records. The
  ops are specialiser-only (`.s`), so no bytecode uses them; the suites after the regeneration show it.
- **The held-back line.** An uncommitted line is easy to lose or to commit early. Every Task 4-7 commit
  names its paths; build records name "commit + the held-back line"; the ledger records its state.
- **The spesh-off window** (Task 4): P6opaque ops are not specialised, so the P6 set's census changes;
  Task 4 runs `--settings=nospesh` only.
- **Open register entries next to the port:** OB61 (crash), OB195, OB196, OB200 (open), OB194 (fixed). A
  stub without REPR data is still reachable through them, so R7's unwraps can panic where the C crashes.
- **The hunt's cost:** each hypothesis is at least one LTO build under the 10 GB cap.
- **Upstream changes** during the campaign reach both sides of the gate through the same-tree control, and
  the mirror rule covers merged Zig REPRs.

## Alternatives Considered

### A. Keep the hook in C behind guards in `P6opaque.c` (the 2026-12-06 decision)

*   **Pros**: the file stays whole; upstream patches to the hook still apply; the riskiest code (the
    specialiser's rewrites) is not retranslated.
*   **Cons**: the build has no way to do it: a selected `[zig-reprs]` line drops its C file, there is no
    per-REPR C define, and the Perl build applies every line. It needs a new line form or define in both
    parsers, leaves the name lookup in two languages, and the per-slot table would have no C slots to point
    at.
*   **Reason for Rejection**: Rejected by the author (R1): new machinery in both parsers costs more than
    porting 660 lines whose evidence (the census) already exists; one lookup serves the hook and the
    attribute functions.

### B. Move the hook into an always-compiled `P6opaque_spesh.c`

*   **Pros**: no new build machinery; the existing line drops `P6opaque.c`; porting the hook later is a
    one-line change.
*   **Cons**: a large C code move that makes every upstream change to the hook a hand port; one new export
    in every selection; the lookup still exists twice; the dump has to move.
*   **Reason for Rejection**: Rejected by the author (R1): the move costs a hand port per upstream change
    either way, and only porting removes the split.

### C. Build the per-slot table now

*   **Pros**: a regression could be bisected from the first boot.
*   **Cons**: about 45 static C functions compiled under external names in a build that never ships;
    `type_object_for` and the six exports bypass a table and would mix C and Zig in one measurement; a slot
    cannot swap without its static callees.
*   **Reason for Rejection**: Rejected by the author (R2): the twin tests compare the Zig and C functions
    before the first boot at a fraction of the cost; the table is designed only if the gate and a hunt
    leave a cause unplaced.

### D. Split the port into slot-group tasks, or into producers then consumers

*   **Pros**: smaller writing units with their own records.
*   **Cons**: nothing boots until the whole file exists, so the boundaries add records without adding a
    boot; the twin tests already check each group against the C inside one task.
*   **Reason for Rejection**: Rejected by the author (task split): one task for everything but the hook,
    then the hook.

### E. Bound a hunt by agent dispatches or by builds

*   **Pros**: dispatches cap cost directly; builds cap machine time, which the 10 GB cap and LTO make
    scarce.
*   **Cons**: neither forces a written suspect per step; a single wrong lead can use the whole budget.
*   **Reason for Rejection**: Rejected by the author (hunt bound): a hypothesis count bounds the reasoning,
    and each hypothesis's one build bounds the machine time too.

### F. Fix OB79/OB80 by skipping NULL entries in every walker

*   **Pros**: any file that loads today keeps loading; `serialization.c:2725` already tolerates NULL names.
*   **Cons**: eight walkers (three outside the file) and every future one must carry the skip; a NULL class
    key cannot be skipped (it is the sentinel), so half of it is a refusal anyway.
*   **Reason for Rejection**: Rejected by the author (R3): one refusal in the reader instead of a skip in
    every walker, present and future.

### G. OB116/X4: delete the arms, fix them without a reader check, or decline the `box_u` rewrite

*   **Pros**: deleting or declining gives the least code; fixing alone keeps crafted files loading.
*   **Cons**: deleting has to come back if compose ever allows a big-integer uint box; declining loses the
    fast box for a case that is reachable through crafted files only; fixing alone leaves the reader
    accepting slot layouts compose never makes.
*   **Reason for Rejection**: Rejected by the author (R4, R13): the reader check closes the crafted route,
    and a new unsigned op keeps the arm's fast path correct for the whole uint64 range.

### H. Default selection: P6opaque in the branch's default from Task 4

*   **Pros**: no uncommitted line; every commit builds the head by default.
*   **Cons**: every default and Perl `--zig` build of the branch uses an unvalidated P6opaque, with no
    specialiser hook until Task 5.
*   **Reason for Rejection**: Rejected by the author (R11): only a gate-passing commit makes it the
    default.

### I. Rule X1-X3 and X6-X10 one by one after the probes

*   **Pros**: each ruling made with its evidence, as the P6 family's table was.
*   **Cons**: one more round of rulings before any fix.
*   **Reason for Rejection**: Rejected by the author (R5): the standing rule already makes a reproduced
    defect a bug; only the exceptions need a ruling.

### J. Leave OB67 and OB81 open

*   **Pros**: the interlude stays inside `P6opaque.c`.
*   **Cons**: both are known bugs on the paths the port takes, and a mixin case in the gate could hit them
    and look like a port bug.
*   **Reason for Rejection**: Rejected by the author (R6): the standing rule applies to known bugs the port
    depends on, wherever they live.

### K. Check every NULL REPR-data read, or make NULL REPR data impossible after load

*   **Pros**: checking everywhere leaves no unwrap; making it impossible needs the fewest checks.
*   **Cons**: checking everywhere adds about a dozen checks no probe asked for; "impossible" depends on
    OB195/OB196 (open) never producing a stub.
*   **Reason for Rejection**: Rejected by the author (R7): a check where a probe shows a route; a panic
    with a message where the C would crash elsewhere.

### L. M10 fixed regardless, or ruled harmless

*   **Pros**: fixing regardless does not depend on OB81 closing every route; harmless costs nothing.
*   **Cons**: an extra check on an `Int` fast path; "harmless" fails if the original body was never filled.
*   **Reason for Rejection**: Rejected by the author (R9): one probe after OB81 decides between no cost and
    a fix.

### M. Keep the dump in C in its own file, or drop it

*   **Pros**: no port work; or the least code.
*   **Cons**: untested C reading Zig-built data drifts silently; dropping it goes against upstream's
    "Please don't delete".
*   **Reason for Rejection**: Rejected by the author (R10): a ported dump is tested with the rest; R12
    keeps its option to the dump alone.

### N. A new allocator inside the port

*   **Pros**: one campaign instead of two.
*   **Cons**: a regression would have three possible causes (C to Zig, the allocator, both); replaced bodies
    and exchanged REPR data must stay `MVM_malloc`-backed in any case.
*   **Reason for Rejection**: Rejected by the author (2026-12-06): one change at a time keeps a regression's
    cause single; the allocator attempt follows, measured Zig against Zig.

## Detailed Implementation Plan

Branch `zig-p6opaque` off `zig-hash-engine` (`0db6c385c`). Records in the `traces/` submodule: bench
records with the prefix `po-` under `traces/llm/bench/`, raw output under `traces/llm/bench/po-raw/`,
probes under `traces/llm/bench/ob-repro/P6O-<item>/`, this spec, the plan at
`traces/llm/plans/2026-12-11-zig-p6opaque-repr.md`, the ledger at
`.superpowers/sdd/2026-12-11-p6opaque/progress.md`. Build prefixes under `.superpowers/pb/po*`, built by
`traces/llm/bench/pb-base-raw/build.sh` (which runs under `MemoryMax=10G` itself). Nothing is pushed or
merged until the author says.

### Task ladder

| Task | Content | Ends with |
|---|---|---|
| 1 | Interlude records: read `P6opaque.c`; one probe per candidate of 1.1; register entries | the bug list, the exceptions for the author, and the plan amendment (fix files and rows) approved by the author |
| 2 | Interlude fixes, one commit per root cause (1.2) | each fix's row failing on its parent and passing on it; each before/after comparison equal to its expected-differences list; KB2/KB3 rows, suites and spectest on C recorded at the C reference |
| 3 | C baseline (section 2) | each item run twice on the C reference with identical output |
| 4 | The port of everything but the hook; root import committed; the held-back line in the tree | the twin tests passing in the control selection; unit tests passing in the four selections and on `-Doptimize=safe`; boot; `diff.sh --settings=nospesh` exit 0 for all, p6opaque |
| 5 | The hook | the census equal; diff.sh exit 0 on every setting; the intended-rows list empty |
| 6 | The dump, `-Ddebug-helpers` and the Perl pass-through | the dump's unit test passing on `-Ddebug-helpers=true`; a Perl `--debug --zig` build exporting `MVM_dump_p6opaque` |
| 7 | The gate (4.1); a hunt per failing row (4.2); on an unplaced cause, back to the author (4.3) | every gate row passing and the line committed, or the hunt's report handed to the author |
| 8 | Docs and the whole-branch review | the review record with every finding fixed or ruled on by the author |

### Target Files to Create/Modify

#### Interlude (Tasks 1-2)

1. **`src/6model/reprs/P6opaque.c`** (Modify, C). The reader's first pass refuses a NULL class key, a NULL
   name (OB79, OB80), a box slot whose flattened STable is not what compose would choose (X5) and a
   non-inlined flattened row (L); the `box_u` arm emits `sp_fastbox_bu[_ic]` (OB116); the `unbox_u`/`decont_u`
   arm declines a known negative and emits `sp_p6oget_bu` (X4); the dump's leak; each reproduced X item and
   X11 site fixed as the amendment says (for example `mk_storage_spec` setting `CAN_BOX_INT` once, X1).
   Why: R3-R5, R7, R13.
2. **`src/6model/reprs/P6bigint.c`** (Modify, C). `get_uint` throws for a negative small integer (X12). Why:
   R13.
3. **`src/core/oplist`** (Modify), **`src/core/ops.h`, `src/core/ops.c`, `src/core/oplabels.h`,
   `lib/MAST/Ops.nqp`** (regenerated by `tools/update_ops.raku`; `tools/lib/MAST/Ops.rakumod` is regenerated
   but not committed). `sp_fastbox_bu`, `sp_fastbox_bu_ic`, `sp_p6oget_bu` appended. Why: R13.
4. **`src/core/interp.c`, `src/spesh/facts.c`, `src/jit/graph.c`, `src/jit/x64/emit.dasc`** (Modify). The
   three ops, as their `_bi` forms. Why: R13. If M10 reproduces after OB81, the same files or
   `src/spesh/optimize.c` in the shape the author rules.
5. **`src/6model/containers.c`** (Modify, C). The value-attribute container reads through
   `MVM_p6opaque_real_data` (OB67). Why: R6.
6. **`src/6model/serialization.c`** (Modify, C). The repossession exchange refuses a row whose size differs
   from a stub that already has objects (OB81). Why: R6, R9.
7. **`src/zig/6model/reprs/P6int.zig`, `P6num.zig`, `P6str.zig`, `VMArray.zig`, `src/zig/6model/reprs/p6/`,
   `src/zig/6model/reprs/vmarray/`** (Modify only where a fix changes code they share; the amendment lists
   the files). Why: the mirror rule (1.4).
8. **`src/zig/6model/test/p6opaque_test.zig`, `src/zig/6model/test/serialization_demand_test.zig`,
   `src/zig/6model/test/serialization_unwind_test.zig`** (Modify, unit tests). One row per fix that fails
   before it; each row's input and exact message are in the amendment.
9. **`traces/llm/bench/ob-repro/P6O-<item>/`** (Create, probes) and **`traces/llm/bench/cfix-open-bugs.md`**
   (Modify, register). Entries for X1-X12, L, M10 and the dump's leak; state rows for OB67, OB79-OB81,
   OB116.
10. **`traces/llm/bench/po-interlude.md`** (Create, record). Probes, fixes, before/after comparisons, the
    expected-differences lists, the C reference commit.

#### Baseline (Task 3)

11. **`src/zig/6model/test/p6opaque_vtable_c.tsv`, `p6opaque_vtable_intended.tsv`** (Create). The C table
    by `dumpOps`; the intended rows (2).
12. **`tools/bench/repr/p6opaque-attrs.nqp`, `p6opaque-autoviv.nqp`, `p6opaque-box.nqp`,
    `p6opaque-mixin.raku`, `p6opaque-serial.nqp`, `p6opaque-errors.nqp`** (Create, differential programs).
13. **`tools/bench/repr/diff.sh`, `tools/bench/repr/README.md`** (Modify). `--programs=p6opaque` (its
    program, serial, census and same-setting lists and the `command_of`, `serial_source_of`,
    `census_source_of` arms) and `--settings`.
14. **`tools/bench/repr/spesh-census.py`** (Modify). `--ops=p6opaque`.
15. **`src/zig/test/layout_probe.c`** (Modify). Every field of the three structs.
16. **`traces/llm/bench/po-base.md`** (Create, record). Repeatability of each item, the nqp and Rakudo used.

#### The port (Tasks 4-6)

17. **`build/sources.list`** (Modify, committed only with the gate passed). The P6opaque line in
    `[zig-reprs]`.
18. **`src/zig/root.zig`** (Modify). The P6opaque import (Task 4) and the `dump.zig` import under
    `debug_helpers` (Task 6).
19. **`src/zig/moar.zig`** (Modify). `allocZeroed`.
20. **`src/zig/6model/reprs/P6opaque.zig`** (Create). The allocator line, the table by `repr.Ops`,
    `initialize`, `MVMP6opaque_initialize` and the six exports, the interface contracts (sentinels, the
    NULL table, allocation owners) in its header comment.
21. **`src/zig/6model/reprs/p6opaque/layout.zig`, `compose.zig`, `serial.zig`, `body.zig`, `attrs.zig`,
    `box.zig`, `delegate.zig`, `spesh.zig`, `dump.zig`** (Create). As in 3.2.
22. **`src/zig/6model/repr_test.zig`** (Modify). Its header comment (3-5) rewritten.
23. **`src/zig/6model/test/p6opaque_test.zig`** (Modify). Header comment (1-5) rewritten; the twin tests
    (3.8); the vtable test against both tsv files; the layout-probe test; the dump test (only with
    `debug_helpers`).
24. **`build/zig/options.zig`, `build/zig/zigimpl.zig`, `build.zig`** (Modify). `-Ddebug-helpers` and its
    `zig_options` field, in the object's and the repr-test root's options.
25. **`Configure.pl`** (Modify). `-Ddebug-helpers=true` in `zig_build_flags` with `--debug`.
26. **`docs/zig-build.md`** (Modify). P6opaque added to the REPR list and the selection examples;
    `-Ddebug-helpers`; the line at 1207 ("In P6opaque, which is C in every build") rewritten; the "Adding
    the next REPR" section (1318) gets what this campaign found.
27. **`traces/llm/bench/po-port.md`, `po-spesh.md`** (Create, records). Tasks 4-6.

#### Gate and close (Tasks 7-8)

28. **`traces/llm/bench/po-raw/unit.sh`** (Create). `zig build unit-test --summary all` per selection of
    4.1, one log each, as `kb-final-fixes-raw/unit.sh`.
29. **`traces/llm/bench/po-evidence.md`** and `po-raw/` (Create). Every gate row, the cost numbers, any
    hunt.
30. **`traces/llm/bench/po-final-review.md`** (Create). The whole-branch review.
31. **This spec** (Modify at the end). An errata section for what was built differently.

### Verification Plan

*   **Compilation/Build**: `PB_BUILD_MAX_LOAD=12 sh traces/llm/bench/pb-base-raw/build.sh "<prefix>
    <opts>"`; equal-length prefix names within a comparison. Builds: the control and head selections of
    4.1, `-Dzig-reprs=false`, `-Doptimize=safe`, `-Doptimize=debug`, `-Dasan=true` (control),
    `-Ddebug-helpers=true`, `-Dgc-debug` for the oracle; one Perl `Configure.pl --zig` build.
*   **Unit Tests**: `traces/llm/bench/po-raw/unit.sh` in the selections of 4.1; every interlude row fails on
    its fix's parent.
*   **Static checks**: the export sets (3.6); the vtable tsv equal apart from the intended rows; the layout
    probes equal to the translate-c offsets.
*   **Differential**: `tools/bench/repr/diff.sh --programs=all` and `--programs=p6opaque` with the settings
    of 4.1, exit 0; the census equal.
*   **E2E/Integration**: the rows of 4.1, each with its pass condition.
*   **Cost** (recorded, no bar): the cost row of 4.1.

## Errata

Written in Task 8 (2026-12-16), after the gate passed, and brought up to date with Task 8's code fix wave
(`52b1f16cd` ... `bce81db8a`; `po-evidence.md` section 6), the fixes of OB240-OB243 and the scoped re-review
(2026-12-17; `po-final-review.md`). Where the built port, its records or its C differ
from the text above. MoarVM commits are on `zig-p6opaque`; the records are under `traces/llm/bench/`.
The rulings table at the top already carries R14-R35; each erratum below names the ruling it follows.

### E1. Text above that a ruling superseded

- **X12** (Goals 1, 1.2, Target Files 2): P6bigint's `get_uint` was **not** changed. R14: roast relies on
  the wrap of a small negative (`S02-types/signed-unsigned-native.t`), so a negative small integer still
  wraps and a negative big one still throws (register OB212, "not a bug"). `P6bigint.c` gained no
  `get_uint` change (it changed later for OB234, OB237 and OB238, E5).
- **X4** (1.2): the `unbox_u`/`decont_u` arm declines only a known negative *big* value; a known small
  negative is folded to its wrapped value, and `sp_p6oget_bu` reads as `get_uint` does (R14).
- **OB81** (1.2, Target Files 6): the exchange's refusal rests on `stub_object` marking the type used
  (`MVM_6model_note_type_used`, 586313d49, R23), not on P6opaque setting `type_has_been_used`, which it never
  did. OB81 is evidenced by its unit row in every selection, not by a KB row of the gate (R32).
- **M10, X13** (1.1, 1.2): both fixed in the interlude, M10 by a `real_data` hop in the four `sp_*_I` ops in
  interp.c and the x64 JIT (31db690c4, R16), X13 by `optimize.c` declining the big-integer lowerings for an
  operand not known to be concrete (ab565e0c7, R17); `src/spesh/optimize.c` joined the interlude's files.
- **X3** (1.2): the delegates auto-vivify an unbound delegate (4e1c94243, R15); a delegate bound to a type
  object stays open (R20), and nqp's `@!list` without an auto-viv value is refused (R21).
- **Builds** (Detailed Implementation Plan, Verification Plan): every build went through
  `traces/llm/bench/po-raw/build.sh`, a copy of `pb-base-raw/build.sh` that records under `po-raw/`.

### E2. Where the files differ from 3.2, 3.3 and Target Files 20-21

- **The declaration and the table are in `p6opaque/table.zig`**, not in the root `P6opaque.zig`
  (`po-port.md` section 4). A test cannot import a REPR's root file, whose exported symbols the linked
  library defines too, and the table test and every twin test need the table that ships, not a copy of its
  declaration; P6int has the same shape (`p6/int.zig`). The root keeps the allocator line, `Source`,
  `initialize`, the exports and `ops_table`, and takes `&Repr(Source).table`. The `spesh` slot is set in
  `table.zig` (Task 5).
- **`tryGetSlot`, the name lookup, is in `layout.zig`**, not `attrs.zig`: the hook calls it too (3.9), and
  no file of the directory imports `attrs.zig` for it. `layout.zig` also holds `freeBlock`, the one free of
  the directory (4c3ab3384, after Task 6's review), and a comptime assertion of 64-bit pointers beside the
  layout asserts (Task 4; R35 later made 64-bit only the project's rule).
- **The root's header states the sentinels and the owners** as well as the NULL table (b28bfe3db).
- **`P6opaque.zig` changed in Task 6** by five comment lines naming `dump.zig`; the plan's Task 6 files do not
  name it (`po-dump.md` section 6).
- **`build.zig`** puts `zig_reprs` (the names `-Dzig-reprs` selected) into the options module the test roots
  import, so that the table test can hold the linked table to the selection (0e7b92710, `po-port.md`
  section 7, M2). Not in the spec's files.
- **Task 8's code fix wave** moved no file. `bce81db8a` (the comprehension check's findings, the whole-branch
  review's minors; no function behaves differently): `layout.zig` asserts every layout its comment claims
  (all three slot lists and all six slot fields signed 16 bits) and states the two spellings of a call through
  another REPR's table; `table.zig` states the rules of `repr.Ops` it relies on; the root file has a glossary
  of the records' names; the short names are spelled out; `p6/shared.zig`'s `decontIsAFetch` calls
  `MVM_6model_container_decont_is_a_fetch` in place of a copy. `7bf7c1154`: `serial.zig` has no version test
  (E5, I2). `5bb5ebb22`: E6.

### E3. The root import of the dump is gated on the selection (3.10, Target Files 18)

The line is `if (zig_options.debug_helpers and reprSelected("P6opaque")) _ = @import(...dump.zig)`, not
`if (zig_options.debug_helpers)` (fcf2d15e0; `po-dump.md` section 6). With the spec's line a Perl
`--debug --zig` build whose P6opaque is C would define `MVM_dump_p6opaque` twice: `P6opaque.c` defines it
under `DEBUG_HELPERS`, which `--debug` sets for the C files. So `-Ddebug-helpers=true` adds the one symbol
where P6opaque is Zig and none where it is C (checked with a scratch `po-c-dbgh`). The dump's unit tests
are compiled with the option in every selection; where the library's P6opaque is C they run the Zig
function on the C's objects. The review ruled the gating sound.

### E4. The exports and the marker (3.6, Review Focus 4)

- **3,050 names, not 3,049.** `src/zig/root.zig` exports `MVM_zig_repr_ops` in every build with the Zig
  implementations, whatever the selection (8f3ef42b1, tests 2e665f7dd; the author's ruling of 2026-12-15;
  `po-spesh.md` section 13). The head's list equals the control's at 3,050; `-Ddebug-helpers=true` makes the
  head 3,051 (`MVM_dump_p6opaque`), `-Dgc-debug=1` both sides 3,052. Counts of 3,049 in `po-port.md`,
  `po-dump.md` and `po-spesh.md` sections 1-12 are from before the marker.
- **The marker** is a `repr.ZigReprOps`, an extern struct of one optional table pointer per `[zig-reprs]`
  line: the library's Zig table where the REPR is selected, null where it is C. The tests'
  `expectLinkedTableAsSelected` (`test/p6_support.zig`) asserts it for P6opaque and, beyond this spec, for
  VMArray and the P6 family. Before it, Task 4's table test told the linked table by its dump (one slot
  differed until the hook existed), and Task 5's by a behaviour of OB225 (`po-spesh.md` section 6); the
  marker replaced both once OB225 was fixed in the C hooks.
- **`src/zig/6model/repr.zig` changed** (the `ZigReprOps` type, 8f3ef42b1), which the plan's Global
  Constraints said was not expected; it was done under the author's ruling. Beyond it, `a3d188b9d` gave
  `repr.Ops` back its doc comment, which 8f3ef42b1 had left attached to `ZigReprOps` (the whole-branch
  review's I1; no code), and `a24d8401c` changed its file comment: MVMContinuation.c's `elems` is no longer
  named as a C table's null slot beside P6opaque.c's `ass_funcs.get_value_storage_spec`, since OB240 gave it
  the default function (comments only; E5). The builder needed nothing for P6opaque (`po-port.md` section 3,
  `po-spesh.md` section 3).

### E5. C changes made under rulings, beyond the interlude's list (Non-Goals, 3, Target Files)

The spec put C changes in the interlude and none in port commits. Defects found later were each ruled on
by the author and fixed in commits of their own, between the port's commits, each followed by a C reference
run (E7; the seventh, after Task 8's fix waves and OB240-OB243, names `e35468d15`). In the order they were made:

| Item | Ruling | What changed | MoarVM |
|---|---|---|---|
| OB218, OB219 | R24 | `isrwcont` in the interpreter and the expression JIT uses `MVM_6model_container_iscont_rw`; `value_desc_cont` reads no body of a container's type object | f5e3e1b30, 4af5a87b0 |
| OB221, OB222, OB223 | R26-R30 | the attribute atomics (reprconv.c), the integer atomics of a positional or multidim reference (`NativeRef.c`, shared C: it covers the C and the Zig VMArray alike; no Zig line changed) and reprconv.c's multi-index positionals refuse a type object | 27e61ceb1, c4238bbb2, f95602a80 |
| OB225 | author 2026-12-14, twice on 2026-12-15 | a `decont_*` of a type with a container spec is not lowered to a read of the type's own box target: the P6 family's Zig hooks (73015a25d); `optimize.c`'s box/unbox elimination for a known type with a container spec and for a box into an unknown type (f398ebefa, 01f6c438a, 143455958); the C hooks of P6int, P6num, P6str and P6opaque, through `MVM_6model_container_decont_is_a_fetch` in `containers.h` (0bbe7c736). The Zig P6opaque hook never had the defect (`decontIsAFetch`) | C: f398ebefa, 01f6c438a, 143455958, 0bbe7c736; Zig: 73015a25d (the hooks), 4c15b2a89 (comments); tests: fe93b36b6, b0d6c6d90 |
| OB228-OB231 | author 2026-12-14 | the C's dump fixed to print what the Zig dump prints: the body read after the concreteness test; a code type object or a frameless code object printed as any object; an unsigned native printed unsigned; the attribute count in 32 bits. The spec had only the leak (OB215) fixed in the C | 6a13e4869, 1adadb866, d9ba7d382, a04c326bb |
| OB232 | author 2026-12-14, shape accepted 2026-12-15 | not C: the Zig object is built by LLVM in every mode and without stack probes in Debug (`build/zig/zigimpl.zig`), so a Perl `--debug --zig` build's `moar` links. Neither shape the ruling first named links (`po-dump.md` 8.3) | 607172f42, be0cf7b22 |
| OB233 (a) | author 2026-12-15 | `optimize.c`'s `box_keeps_value` pairs a str box with its unbox only in a known type that boxes a str (a P6str, or a P6opaque with a str box target); CStr audited and left out (its `set_str` throws on a surrogate and on a null string). Facet (b), an unread box removed by the dead-instruction pass, is register only | d652a39bc, d82d6761b |
| OB234 | author 2026-12-15, three rulings | P6bigint's `set_int`, `set_uint` and `copy_to` free the `mp_int` a body held, at once. A free at a safe point was made and measured, then reverted on the owner's ruling; a read that races the write can read the freed `mp_int` (accepted, recorded) | 9d6ce945b; c4e847233, 87cc76f7e, a09dc3288, reverted (a09dc3288 by c853263d2, 87cc76f7e by a9b1c57f2, c4e847233 by 52d07eb51); 8b47532f1 |
| OB235 | author 2026-12-15 | `MVM_serialization_serialize` keeps its writer in `tc->serialization_writer`, and an ad hoc throw frees it | d362b00b2 |
| OB237 | author 2026-12-15 | P6bigint's `set_uint` keeps 2147483647 small (`<=`), as the fast box does | ec1848876 |
| OB238 | author 2026-12-15, 2026-12-16 twice; R35 | a P6bigint body is one 64-bit word, written with one release store and read with one acquire load by every reader of a live body, in C and in the Zig P6opaque; bigintops.c reads each operand once; `sp_p6oget_bi` has no expression template; the small arms of `sp_add_I`, `sp_sub_I`, `sp_mul_I` load each body once in the interpreter and the x64 emitter; the helpers assert 64-bit pointers | 19ac7e214, 01d8fc6c9, 59a1c0a37, b981f199a, f5457bcd1, 2683329be, 5ba35fe37, 817a08d33 |
| I2 (the whole-branch review: a version-23 row whose int box target is an unsigned P6int was refused by X5's check) | author 2026-12-16 | `MIN_VERSION` 24 in serialization.c: a file of version 23 is refused ("Unsupported serialization format version 23 (current version is 24)"). The version tests went with it: P6opaque.c's writer and both reader passes (the uint box slot is written and read in every row) and `CPointer.c`'s `deserialize` arm for a version below 19 (left by upstream e80869eb6); `MVM_serialization_read_int64` keeps no caller and stays exported. Every bytecode file found here is version 24 (`po-evidence.md` 6.1) | 52b1f16cd (Zig mirror 7bf7c1154) |
| the review's minors | none (comments) | who calls `MVM_p6bigint_get_uint64` (P6bigint.c); the hook's P6bigint arms of the uint box slot marked unreachable through compose and the reader, kept by R4 (P6opaque.c) | b169c3420 |
| OB240 (found by `5bb5ebb22`, E6) | author 2026-12-16, "Keep, fix C too" | MVMContinuation's table holds `MVM_REPR_DEFAULT_ELEMS` in its `elems` slot, which was NULL: an `elems` of a continuation (directly, through a P6opaque delegate, as a list of the attribute protocol or as a splice's source) throws the default function's text where it called through NULL. The Zig's `moar.nullDeref(0)` calls of `5bb5ebb22` stay; the Zig comments follow in `a24d8401c`, with three unit rows (`po-evidence.md` 6.5) | d66b807a7 (Zig comments and tests a24d8401c) |
| OB241 (found by OB240's survey) | author 2026-12-16: reproduce, then fix in the C if real; on the fix, "Accept the move" | `repossess` called `change_type` through a slot 46 of the 47 tables leave NULL, for an object whose REPR is not P6opaque under a row of another STable (a dependency built again under the same handle): reproduced, SIGSEGV through NULL. It now reads the row's STable and refuses such a row through `fail_deserialize` before the body is cleared, so the object keeps what it held; unit row in `serialization_demand_test.zig` (`po-evidence.md` 6.6) | ea0aff227 |
| OB242 (found beside OB241) | author 2026-12-16: fix both in C; the remainder registered open | `repossess` cleared the object and then called `change_type`, so a refusal of P6opaque's `change_type` left a zeroed body (a flattened P6bigint a NULL big integer, a crash on read). `change_type` now runs before the clear, and every refusal `repossess` makes for an object row comes before that row's clear. Open: an object cleared by its row and still waiting on the worklist when a later row is refused, the work loop throws or its own deserialize throws (`po-evidence.md` 6.7); and, recorded in Task 8 Step 4 and not ruled, the object of an empty slot that `install_object_repos` re-homed to the context before the row was refused, which keeps it claimed after the load | 335804518 (unit row d248b4d82) |
| OB243 (found beside OB241) | author 2026-12-16: fix both in C | `repossess` ran the REPR's `gc_free` on whatever its slot held, a type object included (reproduced, SIGSEGV in `mi_free`), and did not compare the row's concreteness flag with the object's. Both are refused through `fail_deserialize` before anything is cleared (`po-evidence.md` 6.7) | e35468d15 (unit row d248b4d82) |

Registered and not fixed: OB61, OB203's type-object case (R20), OB209 (not reproduced), OB211's other sites
without a check (R7: a check only where a probe reaches), OB217 (R22), OB220 (R25), OB224 (R31), OB225's case
of a type given its container spec after a routine was specialised (the hooks' decline leaves no guard; by
the code, not probed), OB226, OB227, OB233 (b), OB236 (not ruled), OB239 (R34: the expression JIT is out of
scope). Each is in `cfix-open-bugs.md`. Registered in OB238's row, not ruled: OB238's M2 (`gc_free` and
`gc_cleanup` of P6bigint read a dead body with no NULL test; `po-evidence.md` 4.3-4.4). Not registered and
not ruled: the writer of OB235's fix (`tc->serialization_writer` is overwritten by a nested serialize, not
saved and restored; no nested path found). Accepted: OB234's race between a reader and the free at once.
Open by ruling: OB242's remainder (an object cleared by its row is still found cleared when a later row is
refused, when the work loop throws before the object's turn, or when its own deserialize throws; the
author's ruling 2026-12-16: register the rest as open; `po-evidence.md` 6.7). Recorded beside it in Task 8
Step 4, not ruled: on a refusal of the row, `install_object_repos` has already re-homed the object of an
empty slot (its context and index set to the failing context's, a backup pushed onto `repo_conflicts` when
another context had re-homed it already), so after the refused load the dependency's object stays claimed by a context whose
reader is gone; not new (P6opaque's own refusal in `change_type` did the same before OB242's fix).

### E6. The port's other deviations, from its records

From `po-port.md` (Task 4):

- The twin tests compare each side's serialized row byte for byte and each side reads its own row; no side
  reads the other's bytes (3.8 is silent on it). The 41 older tests run on both sides as well.
- `layout.Cursor` keeps the C's two starting points (`at_instance_start` for `deserialize_stable_size`,
  `at_body_start` for compose and the reader), which differ only for an alignment above 8 (R33).

From `po-spesh.md` (Task 5):

- The hook's three commits are grouped so that each builds: `spesh.zig` alone (4b7e3a4d9, which is therefore
  not analysed), the decision rows (4707038b4), then the slot, the emptied intended-rows list and the twin and
  container tests (8d4f9bac0), the first commit at which the hook is compiled.
- The arms for a big integer as a uint box target are reached by no program (compose never makes the slot;
  X5 refuses it from a file): they are held by unit rows on each arm's decision and by a twin test of the
  two hooks on made-up instructions, not by the census (3.9).
- The census keeps more than section 2 says: besides `const_i64`, `const_n64`, `const_s`, `--ops=p6opaque` keeps
  `sp_getvc_o`/`sp_getvt_o` and any instruction carrying the default arm's comment or "unboxed literal
  string" (0e1f7633c, after Task 3's review).
- The comment of the "unboxed literal string" fold is written without the C's unused argument; the text is
  the same. The C's `%ld` printing of an unsigned fold is reproduced, not corrected.

From `po-dump.md` (Task 6):

- The record is `po-dump.md`, not a section of `po-spesh.md` as the plan's Task 6 names.
- The dump's tests asked for the option through `@hasDecl` until the option existed; **781b57a8d is red as a
  commit**: Zig loads every file an `@import` names, taken or not, and `dump.zig` came in 11c4e1901. The
  history was not rewritten.
- Three dump tests beyond the plan's one, for the port's answers to OB229-OB231; the export is left out of a
  test binary (`builtin.is_test`); the dump's seen list is private, so the library exports one symbol where
  the C exported four.
- **gdb's call.** On a build with debug info (a Perl `--debug` build, the zig build with `-Doptimize=debug`
  or `-Dstrip=false`) the plain `call MVM_dump_p6opaque(tc, obj)` works, as 3.10 assumes; without debug
  info (a default zig build) gdb asks for `call (void)MVM_dump_p6opaque(tc, obj)`. Before OB232's fix the
  plain call failed on the Perl build too (the self-hosted backend's debug info); the help texts say both
  (7eecc5948).

From `po-evidence.md` section 6 (Task 8's code fix wave):

- **The u32 JIT probe: not real, nothing changed.** `sp_p6oget_u32` in `src/jit/x64/emit.dasc` (895) reads
  through `[TMP2d]`, a 32-bit register as the base. DynASM emits no address-size prefix: the bytes are `44 8b
  02`, `mov r8d, DWORD PTR [rdx]`, a 32-bit read through the full pointer, in the generated action list and
  in the JIT's own dumps of a probe on both sides; a probe that reads a uint32 and an int32 attribute 300,000
  times from an object above 4 GiB prints the same on `po-o-base` and `po-c-base`. No fix, no OB row.
- **`5bb5ebb22`, beyond the listed findings.** P6opaque calls another REPR's
  `elems` for a delegate (`delegate.zig`) and for the attribute protocol's lists (`layout.zig` `elemsOf`); a
  REPR may leave the slot NULL (`MVMContinuation`). The C calls through NULL and faults; the Zig unwrapped the
  slot (`.?`), illegal behaviour in a release build. Both now go through `moar.nullDeref(0)`, as the other
  slots a REPR may leave NULL do. The author ruled on 2026-12-16, "Keep, fix C too": registered as OB240 and
  fixed in the C (`d66b807a7`, E5); since then no core table leaves `elems` NULL, and the Zig's fault stays for
  a table that would (`po-evidence.md` 6.5).

### E7. The C reference ran seven times; the gate ran twice, and its rows again at the final tree (1.2 item 3, 4.1)

- **The C reference** is `e35468d15`, not the interlude's last fix. Every change to the library's C after the
  interlude (E5), up to the gate's second pass, was followed by the C reference run again (KB2/KB3 rows, nqp
  and Rakudo `make test`, the spectest at the latest roast, against `0db6c385c`): `4af5a87b0` (the second
  run; the first stopped on `S02-names/name.t`, which R24 fixed), `f95602a80`, `d82d6761b`, `817a08d33`. Each was clean; roast
  `9d4a9873ce59` throughout (`po-interlude.md` section 4). Task 8's code fix wave changed the library's C
  again (`52b1f16cd`, `MIN_VERSION` 24; `b169c3420`, comments; `d66b807a7`, OB240), and the sixth run (at
  `a24d8401c`, 2026-12-16, roast `9d4a9873ce59` again) was clean: KB2/KB3 rows equal, nqp and Rakudo `make
  test` with `0db6c385c`'s verdicts, four spectest runs with byte-identical lists, and named `d66b807a7`. OB241,
  OB242 and OB243 then changed `serialization.c` (`ea0aff227`, `335804518`, `e35468d15`), and the seventh run (at
  `d248b4d82`, 2026-12-17, roast `9d4a9873ce59` again, its `make test` and spectest shared with the gate's rows
  at the final tree, compared with the sixth run's `0db6c385c` lists) was clean: it names `e35468d15`
  (`e35468d15..d248b4d82` changes a Zig unit test only).
- **The gate's first pass** (at `cfff11084` + the held-back line, the library of `d82d6761b`) passed rows
  3.1-3.8 and stopped at the ASan row on the control: OB234 and OB235, two leaks in P6bigint.c and
  serialization.c, which are C on both sides. The author ruled both fixed in the C (E5); the valgrind
  and cost rows were not run.
- **The second pass** (`po-evidence.md` section 5, the library of `817a08d33` + the held-back line) ran every
  row again: all pass. One short hunt, on the valgrind row's possibly-lost block count in
  `p6opaque-autoviv` (8 against 9, spesh): H1, run-to-run variation of glibc's thread TLS blocks, confirmed
  (7 to 9 on each side). The line was then committed alone (`555370bb3`), and a default build of it exports
  the head's 3,050 names with P6opaque Zig by the marker.
- **Task 8's fix wave was checked, not gated** (`po-evidence.md` 6.3, at `bce81db8a`, `po-c-base`, `po-o-base`
  and `po-f-base` rebuilt): exports equal (3,050 each, as the second pass's); nqp `make test` passes on both
  sides; unit tests 411/423 in four selections and on safe, 415/427 with the dump; `diff.sh` all and
  p6opaque on four settings exit 0, census equal; gcc with `-Werror` on the changed C, both atomics
  settings; Rakudo boots and writes no precompiled file. Rakudo's `make test`, the spectest, the oracle, the
  full-cleanup runs, ASan and valgrind were not run again.
- **The gate's rows at the final tree** (`po-evidence.md` section 7, at `d248b4d82`, 2026-12-17): the fix
  waves changed the library after the second pass, so the rows their checks did not run were run again: the
  oracle 8/8; nqp and Rakudo `make test` with the control's verdicts; four spectest runs with byte-identical
  lists; `cleanup.sh` 240/240; the Perl `--zig` build; ASan with LeakSanitizer on the control and, for the first
  time, on the head (`po-o-asan`), no report on either. All pass; valgrind and the cost row were not repeated.
- **How rows were run, where 4.1 is not specific or differs:** the valgrind row built both sides in podman
  from `git archive` of the tree, the held-back line as a patch, with `-Dmimalloc=false -Dstrip=false`, and
  ran the programs with `--full-cleanup` (the host's `po-o-safe` links the host's C library and mimalloc);
  the cost row's small-nursery kind ran on `po-c-nsml`/`po-o-nsml` (`-Dnursery-size=524288`), and the layouts
  ran five rounds a setting where the P6 family's experiment ran ten; no KB row (R32).
- **The cost** (no bar; `po-evidence.md` 5.12): user-space instructions per kind 0.981 to 1.038 of the
  control's (object attributes equal to the instruction; native reads 0.5 to 2 % fewer; auto-vivification of
  an object 1.9 % more without the specialiser and 3.8 % with it); over eight layouts a side no kind's
  seconds or wall interval excludes 1 (the means 0.966 to 1.032); the largest resident set within 0.4 % but
  nospesh `attr_o_bind` (0.985, the head smaller).

--------------------------------------------------------------------------------

*Drafted with EGM*
