# P6opaque in Zig, after a C fix interlude: design

*   **Author:** ab5tract
*   **Status:** Approved section by section by the author, 2026-12-11; the two additions of the
    finalisation (default selection after the gate; `-Ddebug-helpers`) reported to the author
*   **Date:** 2026-12-11

Source: `concepts_brief.md` in this directory (the 2026-12-06 brief, its author's decisions, and the
refresh against `0db6c385c` with the author's ten rulings of 2026-12-11). Base: branch `zig-hash-engine`
at `0db6c385c`. Line numbers are of that commit.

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
on, under the standing rule "no detected bug should ever by ported to Zig intentionally".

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
  `sp_p6o*` forms (27 kinds by the 2026-12-06 review's count).

**Why the interlude first.** The refresh found that the list of bugs to fix before porting was not
complete: two open register entries in the file (OB79, OB80) reach eight walkers, three outside it; OB116
has a sibling (X4) and a route from a crafted file (X5); eleven candidates (X1-X11) had no register entry;
two open entries outside the file touch the body the port relies on (OB67, OB81); and one question about
specialised reads of a replaced body (M10) had no answer. Porting first would either copy those bugs into
Zig or make the Zig differ from its control in ways the evidence could not tell from port mistakes.

**What the campaign proposes.** Fix those in C, one commit per root cause, each with a test that fails
first. Record the C baseline (a vtable listing, a P6opaque differential set, a specialiser census, layout
probes). Then port the file to Zig in tasks, the hook last, and take one gate on the whole port against the
fixed C. A per-slot C/Zig table is built only if that gate fails and a bounded hunt does not find the cause.

## Goals

1. **The interlude, in C, before any port code.** Each item below fixed in its own commit (one per root
   cause), with a unit test or probe that fails before the fix, a register entry in
   `traces/llm/bench/cfix-open-bugs.md`, and a before/after comparison with a list of expected
   differences:
   - OB79 and OB80: the reader's first pass refuses a NULL class key and a NULL attribute name;
   - OB116, X4, X5: the reader refuses a box slot that does not hold what compose would put there; the
     two P6bigint-uint hook arms read unsigned and throw on a negative value;
   - X1-X3 and X6-X10: each probed; each that reproduces is registered and fixed; the exceptions go to the
     author;
   - X11: each unchecked REPR-data read probed; each that reproduces gets a check;
   - OB67 (the container reads through `MVM_p6opaque_real_data`) and OB81 (the exchange refuses);
   - M10: one probe; closed by OB81 if no non-mixin object with a replaced body can be built after it.
2. **A recorded C baseline** before the port, each item shown repeatable on the C build:
   `p6opaque_vtable_c.tsv`, a `--programs=p6opaque` set in the differential driver, a P6opaque specialiser
   census, and layout probes for the body, the REPR data and the name map.
3. **P6opaque in Zig** behind the same C symbols (`MVMP6opaque_initialize` and the six exports of
   `P6opaque.h` 137-144) and the same struct layouts, selectable with `-Dzig-reprs=...,P6opaque`; the
   selection line drops `P6opaque.c` whole.
4. **The specialiser hook in Zig** as the campaign's last port task, so the REPR is in one language and
   the attribute-name lookup has one implementation.
5. **The dump in Zig** under a new zig build option `-Ddebug-helpers`, which defines `DEBUG_HELPERS` for the
   C files that use it with the meaning Perl's `--debug` gives it.
6. **Behaviour identical to the fixed C**, shown by the whole-port gate (section to come): the
   differential and serialization cross-reads byte-identical, the collector oracle, the suites, the
   spectest at the latest roast with zero new failures, full-cleanup and stress runs, ASan with LeakSanitizer
   on the control, and the safe build plus valgrind (in podman) on the Zig head; specialiser on, off and
   blocking; JIT on and off.
7. **A cost record**: instruction counts, wall time and RSS against the control, with no pass/fail bar.

## Non-Goals

- **A new allocator.** Allocation goes through `moar.mvm_allocator` and two named helpers beside it
  (calloc and the safepoint free). The Zig-allocator attempt is the next step, measured Zig against Zig.
- **Changing any layout.** The body, `MVMP6opaqueREPRData` and `MVMP6opaqueNameMap` keep their struct
  definitions and conventions (sentinels, `-1` slot lists, NULL exactly where the C has NULL on each path).
  The header's inline readers stay C.
- **Making compose and the reader agree** on NULL-versus-allocated fields. That would change the bytes of
  precompiled files.
- **Building the per-slot table up front.** It is a fallback (ruling 2).
- **Touching the C readers of the layouts** (pea.c, deopt.c, the debug server, the interpreter, the JIT) in
  port commits. Interlude fix commits may touch them when the fix lives there.
- **OB61 and OB13**, and any register entry not named in Goal 1. A crash with OB13's signature met during
  the runs is classified and counted, not chased.
- **A speed bar.** A slower result is investigated and reported, not a failure.
- **Upstream PRs.** Fixes that are upstream candidates are listed; none is opened.

## Open Questions

- None open after the Technical Plan's rulings (task split "C", hunt bound "A", both 2026-12-11). The
  interlude's mirror rule is stated in the plan (section 1.3).

## Technical Plan (Architecture)

### 1. The interlude (C, before any port code)

**1.1 Order.** Records first, then fixes, then a new control commit:

1. *Records.* Read `P6opaque.c` end to end at the interlude's base. Write one probe per candidate (X1-X3,
   X6-X10, each X11 site, M10) under `traces/llm/bench/ob-repro/P6O-*/`, run it on the C build (ordinary,
   ASan, Debug), and register each in `cfix-open-bugs.md` with what the probe showed. Under ruling 5 every
   candidate that reproduces is a bug; one that does not, or that turns out to be relied on (a Rakudo or
   NQP test depends on it), or whose fix has more than one defensible shape, goes to the author before
   code.
2. *Fixes,* one commit per root cause, each with a unit row in `src/zig/6model/test/p6opaque_test.zig` (or
   the serialization tests) that fails before the fix:
   - the reader's first pass of `deserialize_repr_data`: refuse a NULL class key and a NULL name (OB79,
     OB80); refuse a box slot whose flattened STable is not what compose would choose for that slot (X5),
     reading the P6int/P6num/P6str REPR data compose reads;
   - the two P6bigint-uint hook arms (OB116 `box_u`, X4 `unbox_u`/`decont_u`): read unsigned, throw on a
     negative value with P6bigint `get_uint`'s text;
   - OB67: `containers.c` reads the value attribute through `MVM_p6opaque_real_data`;
   - OB81: the repossession exchange refuses a row whose size differs from a stub that already has objects;
   - each reproduced X item and X11 site, fixed in the shape its record names.
3. *New control.* After the last fix, KB2/KB3 rows, the suites and the spectest re-run on C; that commit is
   the port's control.

**1.2 Evidence per fix.** The fix commit against its parent on the same build options, with a written list
of expected differences; nothing else may differ (`tools/bench/repr/diff.sh` and the KB rows).

**1.3 Mirror rule.** Where a fix changes code that also exists in a merged Zig REPR (VMArray, P6int, P6num,
P6str), the same commit changes the Zig, as in the last two campaigns. For REPR fixes outside P6opaque the
comparison pair is `-Dzig-reprs=false` (all C) against the default.

### 2. The C baseline (recorded on the control, before port code)

- `src/zig/6model/test/p6opaque_vtable_c.tsv`: the C table dumped by `dumpOps`, as for VMArray and P6int.
- A `--programs=p6opaque` set for `tools/bench/repr/diff.sh`: one program per category below, each
  printing its results, run twice on the control to show it repeatable.
  - attributes of every kind (object, int8-64, uint8-64, num32/64, str, bigint) read and bound through each
    class handle, with hints and without, under single and multiple inheritance;
  - auto-viv, `is_attribute_initialized`, atomics (`casattr`, `atomicbindattr`) under racing threads;
  - box/unbox for each primitive; the positional and associative delegates;
  - mixins: `does` repeatedly (a replaced body freed at a safepoint), `but` with an attribute,
    `change_type` and its refusals;
  - serialization: types and instances (including mixed-in ones) precompiled by one build and loaded by
    the other, both directions; KB2 `layout` rows;
  - one program per error message of the file.
- A specialiser census: for each `sp_p6o*` op and each hook arm, how often the hook emits it over the
  differential set and a Rakudo startup, with `MVM_SPESH_BLOCKING=1`.
- Layout probes: offsets and sizes of the body, `MVMP6opaqueREPRData` and `MVMP6opaqueNameMap` in
  `src/zig/test/layout_probe.c`, asserted again at comptime in the Zig.

### 3. The port

**3.1 Build.** One new line in `[zig-reprs]` of `build/sources.list`:
`src/zig/6model/reprs/P6opaque.zig: src/6model/reprs/P6opaque.c`, and its import in `src/zig/root.zig`.
Selecting it drops `P6opaque.c` whole, as for the other four. The Perl build is unchanged (OB15b's limits
stand). The default selection becomes all five REPRs only after the gate.

**3.2 Files.** A root and a directory, in the VMArray and P6 pattern:

```text
src/zig/6model/reprs/P6opaque.zig       allocator line, the table (repr.Ops), initialize, the exports
src/zig/6model/reprs/p6opaque/
    layout.zig     translate-c views of the three structs, comptime offset asserts, the one
                   layout-step function (replacing the five copies in C), sentinel walkers
    compose.zig    compose and its refusals
    serial.zig     deserialize_stable_size, the REPR-data reader and writer, serialize/deserialize
    body.zig       allocate, initialize, copy_to, gc_mark, gc_free, gc_mark/free_repr_data,
                   the replaced body and change_type
    attrs.zig      the attribute functions, hint_for, attribute_as_atomic, the name lookup
    box.zig        the box functions, get_storage_spec, the storage spec
    delegate.zig   the positional and associative delegate functions, at_pos, elems
    spesh.zig      the hook (last task)
    dump.zig       MVM_dump_p6opaque, compiled only with -Ddebug-helpers
```

Files that end up under about 80 lines are merged into a neighbour.

**3.3 The table.** Built by `repr.Ops` from a declaration, each slot under its C name. The four `pos_funcs`
slots that use the `MVM_REPR_DEFAULT_*_NO_MULTIDIM` variants are named explicitly. `type_object_for`
installs the Zig table. Until the hook task, the `spesh` slot is NULL (no specialisation of P6opaque
ops); the differential is run with the specialiser off for that stage.

**3.4 Layouts.** The three structs come from translate-c of `P6opaque.h`; nothing is redefined in Zig.
Conventions kept exactly: the NULL-key name-map sentinel, the `-1`-terminated slot lists, `-1` for "no
slot", `unbox_slots` of `MVM_REPR_MAX_COUNT` entries with 0xFFFF for none, the storage spec handed out by
pointer, and NULL exactly where the C has NULL on each path (compose, the reader, the exchange), from a
table in the record. `gc_free_repr_data` does not clear `st->REPR_data`, as in C.

**3.5 Allocation.** One declared allocator line, `moar.mvm_allocator`, with the length-ignoring raw calls
VMArray uses; two named helpers beside it, calloc and `moar.freeAtSafepoint`. No `MVM_malloc`/`MVM_free`
call under `src/zig/6model/reprs/`. Replaced bodies and REPR data that the serialization exchange moves
between STables stay `MVM_malloc`-backed by construction.

**3.6 Exports.** `MVMP6opaque_initialize` and the six functions of `P6opaque.h` 137-144, exported under
their names and signatures by the root (`shared.exportSymbols` pattern). The header's inline readers stay C.
The exported symbol set must equal the control's.

**3.7 NULL REPR data.** Per ruling 7: each site the interlude checked keeps its check; elsewhere the Zig
unwraps where C dereferences (a panic with a message where C would crash).

**3.8 The hook.** Ported last, from the fixed C, into `spesh.zig`; it calls the Zig name lookup, so the
REPR has one. Its evidence is the census (same counts per op and arm as the control) and the differential
with the specialiser on and in blocking mode, JIT on and off.

**3.9 The dump.** A new zig build option `-Ddebug-helpers` (default off) adds `DEBUG_HELPERS` to the C
flags and compiles `dump.zig`; `bytecodedump.c`, `spesh/dump.c` and `strings/utf8.c` then compile their
helpers as Perl's `--debug` does. One unit test calls the dump on a mixed-in object with every attribute
kind.

### 4. The gate, the hunt and the fallback

**4.1 The gate** (on the whole port, after the hook), control = the interlude's last commit with
`-Dzig-reprs=VMArray,P6int,P6num,P6str`, head = the same commit with P6opaque added:

- `diff.sh --programs=all` and `--programs=p6opaque`, byte-identical, specialiser on, off and blocking,
  JIT on and off; the serialization cross-read both directions; the census equal;
- the collector oracle; the export set equal;
- unit tests in all selections and on `-Doptimize=safe`;
- nqp and Rakudo `make test`; the spectest at the latest roast (commit recorded, both sides the same),
  zero new failures;
- full-cleanup and stress runs (OB13's signature counted against the control's rate, not chased);
- ASan with LeakSanitizer on the control; the safe build and valgrind (podman) on the head;
- cost: instruction counts first (spesh off and on; attribute get/bind per width, auto-viv, short-lived
  allocation on a small nursery, `does`/`but`, `raku -e ''`), then wall and RSS; recorded, no bar.

**4.2 The hunt** (ruling: three hypotheses). A gate difference that is not explained at once gets a
hunt: each hypothesis names a suspect slot or path and is tested by one build or probe that confirms or
refutes it. After three refuted hypotheses the hunt stops and reports: the failing file or program, the
reproduction rate, the suspects ruled in and out with their evidence, and the cost so far.

**4.3 The fallback.** After a hunt that did not place the cause, the per-slot table is built (ruling 2):
a compile-time option of a diagnostic build in which `P6opaque.c` is compiled with its statics under
external names; groups REPR data, body, attributes, boxing, delegates, `change_type`, the hook; groups
chosen at comptime; `type_object_for` and `initialize` always Zig; each export moves with its group; one
unit test that "every group C" dumps as the C table. A spectest regression the fallback does not place
goes to the author.

```text
 interlude (C)          baseline (C)              port (Zig)                       gate
 records -> fixes -> control commit -> tsv, diff set, census, probes -> all but hook -> boot,
 spesh slot NULL, diff spesh-off -> hook -> census + diff spesh on/blocking -> whole gate
                                                     |
                                     difference? -> hunt (3 hypotheses) -> per-slot table -> author
```

## Alternatives Considered

### A. Keep the hook in C behind guards in `P6opaque.c` (the 2026-12-06 decision)

*   **Pros**: the file stays whole; upstream patches to the hook still apply; the riskiest code (the
    specialiser's rewrites) is not retranslated.
*   **Cons**: the build has no way to do it: a selected `[zig-reprs]` line drops its C file, there is no
    per-REPR C define, and the Perl build applies every line. It needs a new line form or define in both
    parsers. It leaves the name lookup in two languages, and the per-slot table would have no C slots to
    point at.
*   **Reason for Rejection**: Rejected by author (2026-12-11, ruling 1 "C"): the hook is ported as the
    last task, so the REPR is in one language and one lookup serves the hook and the attribute functions.

### B. Move the hook into an always-compiled `P6opaque_spesh.c`

*   **Pros**: no new build machinery; the existing line drops `P6opaque.c`; porting the hook later is a
    one-line change.
*   **Cons**: a large C code move that makes every upstream change to the hook a hand port; one new export
    in every selection; the lookup still exists twice; the dump has to move.
*   **Reason for Rejection**: Rejected by author (ruling 1): porting the hook removes the split instead of
    relocating it.

### C. Build the per-slot table now

*   **Pros**: a regression could be bisected from the first boot.
*   **Cons**: about 45 static C functions compiled under external names in a build that never ships;
    `type_object_for` and the six exports bypass a table and would mix C and Zig in one measurement; a slot
    cannot swap without its static callees.
*   **Reason for Rejection**: Rejected by author (ruling 2 "B"): built only if the whole-port gate fails
    and a three-hypothesis hunt does not place the cause, then by slot group, compile-time.

### D. Split the port into slot-group tasks, or into producers then consumers

*   **Pros**: smaller writing units with their own unit tests; the producer/consumer cut lets a REPR-data
    dump check compose and the reader before any consumer exists.
*   **Cons**: nothing boots until the whole file exists, so the boundaries add records without adding a
    boot; the producer half cannot run alone (compose calls other REPRs; boot needs both halves).
*   **Reason for Rejection**: Rejected by author (2026-12-11, task split "C"): one task for everything but
    the hook, then the first boot with the specialiser slot NULL, then the hook.

### E. Bound a hunt by agent dispatches or by builds

*   **Pros**: dispatches cap cost directly; builds cap machine time, which the 10 GB cap and LTO make
    scarce.
*   **Cons**: neither forces a written suspect per step; a single wrong lead can use the whole budget.
*   **Reason for Rejection**: Rejected by author (hunt bound "A"): three hypotheses, each tested by one
    build or probe.

### F. Fix OB79/OB80 by skipping NULL entries in every walker

*   **Pros**: any file that loads today keeps loading; `serialization.c:2725` already tolerates NULL names.
*   **Cons**: eight walkers (three outside the file) and every future one must carry the skip; a NULL class
    key cannot be skipped (it is the sentinel), so half of it is a refusal anyway.
*   **Reason for Rejection**: Rejected by author (ruling 3 "A"): the reader refuses both.

### G. OB116/X4: delete the arms, or fix the arms without a reader check

*   **Pros**: deleting gives the least code to port; fixing alone keeps crafted files loading.
*   **Cons**: deleting has to come back if compose ever allows a big-integer uint box; fixing alone leaves
    the reader accepting slot layouts compose never makes.
*   **Reason for Rejection**: Rejected by author (ruling 4 "B"): the reader checks each box slot and the
    arms stay, made unsigned.

### H. Rule X1-X3 and X6-X10 one by one after the probes

*   **Pros**: each ruling made with its evidence, as the P6 family's table was.
*   **Cons**: one more round of rulings before any fix.
*   **Reason for Rejection**: Rejected by author (ruling 5 "A"): bugs pending a reproduction; only the
    exceptions return.

### I. Leave OB67 and OB81 open

*   **Pros**: the interlude stays inside `P6opaque.c`.
*   **Cons**: a mixin case in the gate could hit OB67 and look like a port bug.
*   **Reason for Rejection**: Rejected by author (ruling 6 "A").

### J. Check every NULL REPR-data read, or make NULL REPR data impossible after load

*   **Pros**: checking everywhere leaves no unwrap; making it impossible needs the fewest checks.
*   **Cons**: checking everywhere adds about a dozen checks no probe asked for; "impossible" depends on
    OB194-OB196 (open) never producing a stub.
*   **Reason for Rejection**: Rejected by author (ruling 7 "B"): only the sites a probe reproduces.

### K. M10 fixed regardless, or ruled harmless

*   **Pros**: fixing regardless does not depend on OB81 closing every route; harmless costs nothing.
*   **Cons**: an extra check on an `Int` fast path; "harmless" fails if the original body was never filled.
*   **Reason for Rejection**: Rejected by author (ruling 9 "A"): a bug, expected closed by OB81's fix; one
    probe decides.

### L. Keep the dump in C in its own file, or drop it

*   **Pros**: no port work; or the least code.
*   **Cons**: untested C reading Zig-built data drifts silently; dropping it goes against upstream's
    "Please don't delete".
*   **Reason for Rejection**: Rejected by author (ruling 10 "A"): ported, under `-Ddebug-helpers`.

### M. A new allocator inside the port

*   **Pros**: one campaign instead of two.
*   **Cons**: a regression would have three possible causes (C to Zig, the allocator, both); replaced bodies
    and exchanged REPR data must stay `MVM_malloc`-backed in any case.
*   **Reason for Rejection**: Rejected by author (2026-12-06): the allocator attempt follows the port,
    measured Zig against Zig.

### Not taken, kept available: an in-process REPR-data differential

A unit test that builds the same types through C and Zig compose and compares every REPR-data field
(synthesis alternative G). It is not part of the plan because nothing compiles C and Zig P6opaque into one
binary outside the deferred per-slot table; a hunt (section 4.2) may propose it as a hypothesis's test.

## Detailed Implementation Plan

Branch `zig-p6opaque` off `zig-hash-engine` (`0db6c385c`). Records in the `traces/` submodule: bench
records with the prefix `po-` under `traces/llm/bench/`, probes under `traces/llm/bench/ob-repro/P6O-*/`,
the spec at `traces/llm/specs/2026-12-11-zig-p6opaque-repr-design.md` (this draft, finalised), the plan at
`traces/llm/plans/2026-12-11-zig-p6opaque-repr.md`, the ledger at
`.superpowers/sdd/2026-12-11-p6opaque/progress.md`. Build prefixes under `.superpowers/pb/po*`. Nothing is
pushed or merged until the author says.

### Task ladder

| Task | Content | Ends with |
|---|---|---|
| 1 | Interlude records: read `P6opaque.c`; one probe per candidate (X1-X3, X6-X10, each X11 site, M10); register entries | the list of bugs to fix, and the exceptions for the author |
| 2 | Interlude fixes, one commit per root cause (section 1.1 of the Technical Plan) | each fix's before/after comparison; the new control commit; KB2/KB3 rows, suites and spectest on C |
| 3 | C baseline: vtable tsv, `--programs=p6opaque`, census, layout probes | each shown repeatable on the control |
| 4 | The port of everything but the hook | unit tests in all selections and `-Doptimize=safe`; boot; differential with the specialiser off |
| 5 | The hook | census equal; differential with the specialiser on and blocking, JIT on and off |
| 6 | The dump and `-Ddebug-helpers` | its unit test |
| 7 | The whole gate (Technical Plan 4.1); the hunt and the fallback only if needed | the evidence record and a hand-back |
| 8 | Docs and the whole-branch review | review clean |

### Target Files to Create/Modify

#### Interlude (Tasks 1-2)

1. **`src/6model/reprs/P6opaque.c`** (Modify, C). The reader's first pass of `deserialize_repr_data`
   refuses a NULL class key, a NULL name (OB79, OB80) and a box slot whose flattened STable is not what
   compose would choose (X5); the two P6bigint-uint hook arms read unsigned and throw on a negative value
   (OB116, X4); each reproduced X item and X11 site fixed as its record says (for example `mk_storage_spec`
   setting `CAN_BOX_INT` once for X1). Why: rule 6; the port is written to the fixed C.
2. **`src/6model/containers.c`** (Modify, C). The value-attribute container reads through
   `MVM_p6opaque_real_data` (OB67). Why: ruling 6.
3. **`src/6model/serialization.c`** (Modify, C). The repossession exchange refuses a row whose size
   differs from a stub that already has objects (OB81). Why: ruling 6; also closes M10 if Task 1's probe
   finds no other route.
4. **`src/core/interp.c`, `src/spesh/optimize.c`** (Modify only if M10's probe reproduces after OB81).
   `sp_add_I`, `sp_bool_I` and the `get_bigint_offset` users follow the replaced body. Why: ruling 9.
5. **`src/zig/6model/reprs/p6/*.zig`, `src/zig/6model/reprs/vmarray/*.zig`** (Modify only where a fix
   changes code they share). Mirror in the same commit. Why: the mirror rule (Technical Plan 1.3).
6. **`src/zig/6model/test/p6opaque_test.zig`, `serialization_demand_test.zig`,
   `serialization_unwind_test.zig`** (Modify, unit tests). One row per fix that fails before it.
7. **`traces/llm/bench/ob-repro/P6O-*/`** (Create, probes) and **`traces/llm/bench/cfix-open-bugs.md`**
   (Modify, register). Entries for X1-X11 and M10, state rows for OB67, OB79-OB81, OB116.
8. **`traces/llm/bench/po-interlude.md`** (Create, record). Probes, fixes, before/after comparisons, the
   expected-differences lists, the new control commit.

#### Baseline (Task 3)

9. **`src/zig/6model/test/p6opaque_vtable_c.tsv`** (Create). The C table by `dumpOps`; the Zig table must
   match it apart from rows recorded as intended.
10. **`tools/bench/repr/p6opaque-diff.nqp`, `p6opaque-diff.raku`, `p6opaque-serial.nqp`** (Create,
    differential programs). The categories of Technical Plan section 2.
11. **`tools/bench/repr/diff.sh`, `tools/bench/repr/README.md`** (Modify). A `p6opaque` program set and
    its description.
12. **`tools/bench/repr/spesh-census.py`** (Modify). Counts per `sp_p6o*` op and per hook arm.
13. **`src/zig/test/layout_probe.c`** (Modify). Offsets and sizes of the body, `MVMP6opaqueREPRData`,
    `MVMP6opaqueNameMap`.
14. **`traces/llm/bench/po-base.md`** (Create, record). Repeatability of each item on the control.

#### The port (Tasks 4-6)

15. **`build/sources.list`** (Modify). `src/zig/6model/reprs/P6opaque.zig: src/6model/reprs/P6opaque.c`
    in `[zig-reprs]`.
16. **`src/zig/root.zig`** (Modify). The import of `P6opaque.zig`.
17. **`src/zig/6model/reprs/P6opaque.zig`** (Create). The allocator line, the table by `repr.Ops`,
    `initialize`, `MVMP6opaque_initialize` and the six exports of `P6opaque.h`, the interface contracts (sentinels, NULL table, allocation owners)
    in its header comment.
18. **`src/zig/6model/reprs/p6opaque/{layout,compose,serial,body,attrs,box,delegate,spesh,dump}.zig`**
    (Create). As in Technical Plan 3.2; files under about 80 lines merged into a neighbour.
19. **`src/zig/6model/repr_test.zig`** (Modify). Wires any new test file.
20. **`src/zig/6model/test/p6opaque_test.zig`** (Modify). Header comment (lines 1-5 say P6opaque is C in
    every selection) rewritten; tests now run on whichever table the selection links; new rows for the
    dump, the NULL table, the layout step.
21. **`build/zig/options.zig`, `build/zig/moar.zig`** (Modify). `-Ddebug-helpers` (default off): adds
    `-DDEBUG_HELPERS` to `cflags` and to the translate-c defines list kept in step with it, and compiles
    `dump.zig`.
22. **`docs/zig-build.md`** (Modify). P6opaque added to the REPR list and the selection examples;
    `-Ddebug-helpers`; the line at 1207 ("In P6opaque, which is C in every build") rewritten; the "Adding
    the next REPR" section gets what this campaign found.
23. **`traces/llm/bench/po-port.md`, `po-spesh.md`** (Create, records). Tasks 4-6.

#### Gate and close (Tasks 7-8)

24. **`traces/llm/bench/po-evidence.md`** and `po-evidence-raw/` (Create). Every gate item, the cost
    numbers, any hunt.
25. **`traces/llm/bench/po-final-review.md`** (Create). The whole-branch review.
26. **`traces/llm/specs/2026-12-11-zig-p6opaque-repr-design.md`** (Modify at the end). An errata section
    for what was built differently.

### Verification Plan

*   **Compilation/Build**: `PB_BUILD_MAX_LOAD=12 sh traces/llm/bench/pb-base-raw/build.sh "<prefix>
    <opts>"` under `systemd-run --user --scope -q -p MemoryMax=10G`; the control
    `-Dzig-reprs=VMArray,P6int,P6num,P6str` and the head with P6opaque added, at one commit; also
    `-Dzig-reprs=false`, `-Doptimize=safe`, `-Doptimize=debug`, `-Dasan=true` (control),
    `-Ddebug-helpers=true`. Equal-length prefix names within a comparison.
*   **Unit Tests**: `unit.sh` in all three selections (all C, the default, P6opaque only); on the safe
    build. Every interlude fix's row fails on its parent.
*   **Static checks**: the export set of head and control equal; the vtable tsv equal apart from recorded
    rows; comptime layout asserts and `layout_probe.c` agree.
*   **Differential**: `tools/bench/repr/diff.sh --programs=all` and `--programs=p6opaque`, byte-identical,
    specialiser on, off and `MVM_SPESH_BLOCKING=1`, JIT on and off; the serialization cross-read both
    directions; the census equal.
*   **E2E/Integration**: nqp and Rakudo `make test`; the spectest (`TEST_JOBS=24`,
    `make -o spectest_update spectest`, roast fetched and detached at `origin/master`, commit recorded,
    both sides the same), zero new failures; full-cleanup and stress runs with OB13's signature counted;
    the collector oracle; ASan with LeakSanitizer on the control; valgrind in podman on the safe head.
*   **Cost** (recorded, no bar): `perf stat` user instructions per kind (Technical Plan 4.1), spesh off and
    on; then wall and RSS with layout randomisation, eight layouts a side.

--------------------------------------------------------------------------------

*Drafted with EGM*
