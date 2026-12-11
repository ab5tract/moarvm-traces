# P6opaque to Zig, with a bug-fix interlude and an allocator attempt: concept brief

* **Author:** ab5tract
* **Date:** 2026-12-06

## Overview

This brief tests the author's concept from 2026-12-06 with seven read-only reviewers, all on Opus. The concept has three parts:

1. **An interlude.** Before the next campaign, fix in C every detected bug that the P6 family kept on purpose, under the rule "no detected bug should ever by ported to Zig intentionally".
2. **The port.** In one campaign, port `src/6model/reprs/P6opaque.c` to Zig except its specialiser hook.
3. **An allocator.** In the same campaign, try a Zig-specific allocator for the memory the REPR owns.

All seven reviewers completed, none needed a retry, and none ran builds or changed files.

| Reviewer | Role title | Status |
| --- | --- | --- |
| `egm-design` | Skeptical Architect Brainstormer | completed |
| `egm-codebase-details` | Codebase Accuracy Brainstormer | completed |
| `egm-zoom-out` | Scope & Simplicity Brainstormer | completed |
| `egm-comprehension` | Naive Reader Brainstormer | completed |
| `egm-implementation-readiness` | Implementation Readiness Brainstormer | completed |
| `egm-structural` | Structural Brainstormer | completed |
| `egm-inventive-catalyst` | Inventive Catalyst Brainstormer | completed |

How to read the labels: **checked** means a reviewer read the cited lines. **Inferred** means a reviewer reasoned to the claim without confirming it. The synthesizer re-read four claims itself:
- the delegate message at P6opaque.c:998-1001;
- the bounds check at 1200;
- the zero padding at 1128-1131;
- `allocate_replaced_body` at 1303-1325.

Line numbers refer to P6opaque.c unless another file is named.

**Bottom line.** The direction holds up: fix the C first, write the Zig to the fixed behaviour, keep the layouts, and keep the hook in C. But the concept cannot be planned as written, for three reasons:
- **The cut around the hook is not clean.** The hook reads the whole REPR-data struct. Also, the build switch drops the C file entirely, so "one small change to the C file" cannot work as stated.
- **The interlude's bug list is incomplete,** and the rule as worded reaches past the P6 family.
- **Too much changes at once.** One switch over about 1,880 lines, with an allocator change inside it, would give a regression three possible causes and no way to tell them apart.

Six of the seven reviewers said, without being prompted, to take the allocator out of the port. Four proposed the same staging device: a temporary table in which each slot points at either the C or the Zig function.

## Analysis

### Blockers

**B1. The hook depends on the whole REPR-data struct, not on two helper functions.** Raised by design, codebase-details, structural and implementation-readiness; checked.
- **Helpers.** The hook (1615-2245) calls `try_get_slot` (defined at 32, called at ten sites from 1651 to 1907) and `spesh_attr_name` (1603). It also calls a third static helper, `add_slot_name_comment` (1583-1602), which the concept leaves out.
- **Fields it reads directly:**
  - `initialize_slots[0] < 0`, used as a sentinel (1623);
  - `flattened_stables`;
  - `auto_viv_values`, which may be NULL (1655);
  - `attribute_offsets`, `num_attributes`, the `unbox_*_slot` fields, and `st->size` (1631, 1924-2235).
- **Other REPRs.** It calls `get_storage_spec` on other REPRs, reads the storage spec of P6int's REPR data (OB30's site), and reads a P6bigint body (2079-2081).
- **Other C readers of the same struct:**
  - spesh/pea.c:147, 184, 308, 425;
  - spesh/deopt.c:172-189;
  - debug/debugserver.c:2319-2338 and 2590;
  - CStruct.c:166 and CPPStruct.c:158.

  None of these frees the struct's arrays (checked by grep).
- **Consequence.** Constraint 3 fixes the layout of the header and the body. It must also fix `MVMP6opaqueREPRData`, `MVMP6opaqueNameMap` and their invariants:
  - the `-1`-terminated slot lists;
  - the name map that ends in a NULL-key sentinel;
  - `unbox_slots`, an array of `MVM_REPR_MAX_COUNT` entries;
  - when an array may be NULL and when it is empty.

  The Zig side must use the translate-c struct, with comptime offset asserts and entries in `src/zig/test/layout_probe.c`.
- **Two shapes for the same data (design; checked).** With zero attributes, compose leaves the arrays NULL (775-780). Deserialize allocates `P6OMAX(n,1)` entries instead (1168, 1245) and may leave `auto_viv_values` NULL (1184). The Zig code must reproduce both shapes, or choose one on purpose under a ruling.

**B2. "One small change to the C file" cannot work as stated.** Raised by all four code-reading lenses; checked.
- **Why.** A selected `[zig-reprs]` line drops its whole C file from the build (docs/zig-build.md:753-755; build/sources.list:203, 229-244). With `-Dzig-reprs=...,P6opaque`, P6opaque.c is not compiled, so the hook inside it does not exist either.
- **Common to every option.** The hook must become non-static, for example as `MVM_P6opaque_spesh`, declared in P6opaque.h. `repr.zig` already accepts a C function pointer in a table slot (repr.zig:18-22, `fits` 332-335; checked). The Zig declaration is then `pub const spesh = &c.MVM_P6opaque_spesh;`.
- **Where the hook can live.** The reviewers disagree:
  - **(a) Move the hook and its three helpers to `P6opaque_spesh.c`,** compiled in every configuration. Implementation-readiness and structural lean this way.
    - Cost: no change to the build mechanism.
    - Cost at rebase: upstream patches to the hook no longer apply to P6opaque.c, because git does not follow code moved inside a file. Each one becomes a conflict ported by hand, for about 670 lines, for as long as the fork lasts (inferred).
  - **(b) Keep P6opaque.c compiled, and put everything except the hook under `#ifndef MVM_ZIG_P6OPAQUE`.** Design prefers this.
    - Cost: the smallest diff to the file. Upstream patches still apply.
    - Cost to build: it needs a define passed only for this selection, which does not exist today because cflags are global (build.zig:56; checked).
    - Structural warns that a global define changes the C flags of every object in that selection.
  - **(c) A hybrid.** `P6opaque_spesh.c` is `#define MVM_P6OPAQUE_SPESH_ONLY` followed by `#include "P6opaque.c"`.
    - Cost: upstream diffs keep applying, and no global define is needed.
    - Cost to build: the `[zig-reprs]` grammar must learn to add a C file as well as replace one.
  - **(d) Port the hook too, as the campaign's last task.** Design suggests this. VMArray's hook is already Zig (vmarray/spesh.zig:33-65; checked).
    - Cost: about 633 mechanical lines.
    - Gain: it removes the split, the duplicated lookup and the rebase mirroring.
- **One name-to-slot lookup, not two (structural).** In (a) to (c), `try_get_slot` exists in C for the hook and in Zig for the attribute functions. If the two disagree for some MRO or mixin, specialised code uses a wrong offset, which is memory corruption the differential may never reach (inferred). Structural's requirement:
  - export a single `MVM_p6opaque_try_get_slot`;
  - C provides it when P6opaque is C, and Zig provides it when P6opaque is Zig;
  - the hook calls only that.

  This also keeps the 3,037-name export set equal between head and control.
- **Effect on the export gate.** The hook's new symbol is not in upstream, so it is fork debt. It also changes the export set, which is a gate (plan:39).

**B3. The interlude's bug list is neither defined nor complete.** Raised by comprehension, implementation-readiness, inventive-catalyst, design and codebase-details.

- **No defined source list.** A bug could come from any of these places:
  - the OB table;
  - `p6-differences.md` C1-C9 / D1-D15;
  - review notes in the ledgers;
  - the "considered and not listed" section of `cfix-open-bugs.md` (1747-1749);
  - bugs found during the port.
- **The rule reaches past the P6 family as worded.** Already-merged Zig keeps OB2, 6, 7, 8, 11, 12 and 16-19 in VMArray, and OB28 and OB36 in P6int. OB11 is still open and is kept in `serial.zig:271-291` (comprehension and zoom-out; checked against the `cfix-open-bugs.md` index 40-77).
- **Defects in P6opaque itself that the concept does not list.** The register was grepped and none of these was found, unless noted:

  | # | Defect | Where | Status |
  | --- | --- | --- | --- |
  | 1 | The "Duplicate associative delegate" error prints `pos_del_slot`. | 998-1001 | Checked, also by the synthesizer. |
  | 2 | `serialize_repr_data` pads the unbox list with (0,0) pairs. The reader stores them, and its bounds check `slot > num_attributes` also lets `slot == num_attributes` through. Effect after a precomp round trip: `unbox_slots[0] = 0`. | 1128-1131, 1200-1206 | Writer, padding and check read by the synthesizer; the effect is inferred. |
  | 3 | `MVM_p6opaque_attr_offset` indexes `attribute_offsets` with a not-found slot of -1. Its sibling at 2338 checks for this. Reachable from containers.c:202. | 2325-2330 | Code checked; reachability inferred. |
  | 4 | `deserialize_repr_data` allocates the REPR data before any of its reads (1164-1298), and a read can throw. This is the OB36 pattern. | 1164-1298 | Checked. |
  | 5 | Compose frees the REPR data only on its own throw paths. Callees such as `MVM_repr_at_pos_o`, `MVM_repr_get_str` (847) and `get_storage_spec` can throw without that cleanup. | compose | Inferred. |
  | 6 | `deserialize` triggers `allocate_replaced_body` on `root->header.size != st->size` (1332). That function copies `STABLE(obj)->size` bytes (1310). With repossession (serialization.c:2284) the copy could read past the original body. | 1310, 1332 | Inferred; needs a reproduction. Lines read by the synthesizer. |
  | 7 | `is_attribute_initialized` reads the bytes of a flattened slot as a pointer. | 477 | Checked. |
  | 8 | CStruct.c casts the REPR data of any `dimensions` object to P6opaque's. | CStruct.c:166 | Checked. |
  | 9 | During compose, a string fresh from `MVM_repr_get_str` sits in `name_map->names` while the REPR data is not yet installed, so a collection at that point does not mark it. | 847 vs 1047 | Inferred. |
  | 10 | `attribute_offsets` is `MVMuint16`, so offsets past 64 KiB are cut short. | 957, 1259, 1287 | Inferred. |
  | 11 | The only check that two layout computations agree is an `assert`, which the `-DNDEBUG` build removes. | 1293 | Checked. |
  | 12 | `allocate_replaced_body` carries upstream's own "XXX Need more care here, as may have to re-barrier pointers". | 1313-1314 | Checked by the synthesizer. |
  | 13 | OB22, `oslice` passing its own `dest` to the delegate. | — | Already registered. |
  | 14 | The `nqp::slice` sibling of OB2. | — | Already registered. |

  The register's own OB24 and OB35 probably also apply to P6opaque (comprehension; inferred).
- **What is not a bug.** Comprehension sorted C1-C9 and D1-D15 from the cited lines; the sorting itself is inferred.
  - **Bugs:**
    - C1, D4, D13, D7, C6 and OB30. These share one root: compose stores `bits` before checking it. One fix covers them, so the rule should be one commit per root cause, not per entry.
    - D14, C4, C3, and D1 at 1, 2 or 4 bits (that is OB28).
  - **Keep:** C5, C7, D6, D8, D10 and D11. C2 also, after checking whether Rakudo depends on it.
  - **Need the author's ruling:** C9, D2, D3, D5, D9, D12, and C8, which is moot once C1 is fixed.
  - `p6-differences.md:16-17` says every entry's decision was kept on purpose, accidents included. So calling the whole set "accidental" overstates it.

**B4. The OB28 fix changes the layout, but decision 3 says the layout is unchanged.** Raised by inventive-catalyst and design; checked.
- **Where the bug is.** `bits / 8` appears in three places:
  - compose (1021);
  - `deserialize_stable_size` (1064), next to a "TODO: Review if/when we get sub-byte things";
  - `deserialize_repr_data` (1290).

  Two `int4` attributes in a row get the same byte.
- **Why the fix moves the layout.** P6int has no bit-offset parameter (inferred), so the fix must give the attribute a whole byte, or refuse the width. A whole byte changes `st->size` and the offsets of any type with sub-byte attributes. `sp_fastcreate` embeds `st->size` (1631).
- **Where to fix it.** Fixing compose alone would make deserialized types lay out differently from composed ones. Inventive-catalyst proposes that the C commit first pull the three computations into one function, then fix it there.
- **Effect on precompiled files.** The size is recomputed on load, not stored (1051-1079), so old precomp files stay readable.
- **Rewording needed.** Decision 3 should say "struct definitions unchanged; the sizes of types with sub-byte attributes may change".

**B5. Fixing the C changes the control; nothing then checks the fixes themselves.** Raised by comprehension, design, codebase-details and inventive-catalyst.
- **The ordering is sound.** C fixes land first, the Zig is written to the fixed C, and a same-commit control stays byte-identical. Every reviewer who discussed it kept this.
- **The gaps:**
  - The differential can no longer show that a fix is right. Each fix needs its own before/after run: the fix commit against its parent, with a list of the expected differences.
  - For fixes to REPRs that are already Zig (OB28 and OB36 in P6int, C1 and D13), the default control `-Dzig-reprs=VMArray,P6int,P6num,P6str` compiles the fixed C on neither side. A `-Dzig-reprs=VMArray` pair is needed to compare the fixed C with the fixed Zig.
  - The P6 differential programs avoid known bugs on purpose (`hide()`, 64-bit-only tracking; `p6-differences.md:409-430`). Those workarounds should come out, and the reproducers should join the compared output.
  - Fix 2 in the table above changes the bytes that `serialize_repr_data` writes. The commit needs a reader-only fix, or a guard on `writer->root.version` (the version-24 pattern at 1113 and 1188), plus a precomp cache wipe (implementation-readiness).

### Major

**M1. One switch over about 1,880 lines gives a regression no findable cause.** Raised by zoom-out, inventive-catalyst, implementation-readiness and design.
- **Why it matters.** In the P6 family, the whole-program gates passed and the benchmark missed. The cause was still unexplained at merge after a hunt and an eight-layout experiment (plan Outcome:233, 257-268; checked). At ten times the size, the same miss would be harder to place.
- **The device four reviewers proposed: a temporary hybrid table.**
  - P6opaque.c is compiled with its static functions exported under a prefix, for example `MVM_p6o_c_*`.
  - The Zig table takes each slot from a comptime list, Zig or C.
  - Each task moves one group of slots, with its own differential and oracle run.
  - The final task removes the scaffolding. The export-set gate applies only at that point.
- **Why mixing works.** The REPR-data struct is already fixed by its external C readers (B1).
- **Which slots must move together.** Some slots share allocations:
  - compose with `gc_free_repr_data`, `free_repr_data` and `deserialize_repr_data`;
  - `change_type` with `gc_free` and `deserialize`.
- **Proposed staging.** Implementation-readiness gave the fullest version, with rough line counts:

  | Task | Content | Lines | Gate |
  | --- | --- | --- | --- |
  | T0 | The interlude. | — | — |
  | T1 | Prerequisites: the REPR-data struct and layout probes, `realData`, the shim, `dumpOps` into `p6opaque_vtable_c.tsv`, and P6opaque differential programs recorded on C. | — | Every throw site, about 30, is reached or named as unreachable. |
  | T2 | Read-only paths: lookup, `hint_for`, the storage spec, the exported offset helpers, `elems`, and the 17 delegate functions. | about 150 | — |
  | T3 | `get_attribute`, `bind_attribute`, `is_attribute_initialized`, `attribute_as_atomic`, including auto-viv and the two `MVMROOT2` re-reads (272-280, 323-336). | about 350 | — |
  | T4 | The box functions. | about 150 | Includes the boxing benchmark's instruction counts. |
  | T5 | Lifecycle: `allocate`, `initialize`, `copy_to`, `gc_mark`, `gc_free`, `gc_mark_repr_data`. | about 150 | Collector oracle, cleanup runs, safe build. |
  | T6 | Compose with `free_repr_data` and `gc_free_repr_data`. | about 350 | — |
  | T7 | Serialization. | about 300 | Cross-read in both directions. |
  | T8 | `change_type`. | about 150 | — |
  | T9 | Remove the shim and run the full evidence set. | about 100 | — |

- **Other cuts proposed:**
  - **By data contract (design and inventive-catalyst).** Stage 1 ports the consumers of the REPR data: attributes, boxing, pos/ass, mark, free, `copy_to`. Stage 2 ports the producers: compose, serialization, `gc_free_repr_data`. A REPR-data dump then gates stage 2 by itself.
  - **Lifecycle alone first (zoom-out).** `initialize`, `copy_to`, `gc_mark` and `gc_free` (73-148), about 75 lines. This is the code that stays hot when spesh is on, so it is the smallest step that carries real workload.

**M2. The allocator mixes two lifetimes, and one of them must stay on `MVM_malloc`.** All seven reviewers raised this; checked.
- **`replaced` stays on `mvm_allocator`.**
  - The safepoint list frees every entry with `MVM_free` (alloc.h:80-115; moar.zig:324-342, "queues an MVM_malloc'ed block for MVM_free").
  - `replaced` is allocated with `MVM_calloc` (1311) and freed at a safepoint (1320) or by `gc_free` (146).
  - A mixin moves the object to another STable, so the body cannot live in a per-STable arena (inferred).
  - Any other allocator for `replaced` needs a second, typed safepoint list, which is a change to the collector.
  - mimalloc is on by default (build/zig/options.zig:178), so a foreign pointer must never reach `MVM_free`.
- **REPR data is the real candidate.**
  - It holds 10 fixed blocks plus 2 per name-map entry (codebase-details; checked).
  - It is written once, never resized, and freed only with the STable.
- **Shapes proposed:**
  - **(i) An arena per REPR data,** `std.heap.ArenaAllocator` over `mvm_allocator`. `gc_free_repr_data` becomes `deinit`, and the hand-written error cleanups collapse into one.
    - Risk: the per-node overhead, multiplied by Rakudo's STable count, is unmeasured.
  - **(ii) One block sized by compose's first pass,** which already knows `total_attrs` and `mro_count` (753-774).
    - Deserialize learns its sizes as it reads (1216, 1224), and a malformed blob can make the counts disagree. So it reads into a per-thread scratch arena and copies into the block on success.
    - This also fixes the P6opaque form of OB36, by ordering the work.
  - **(iii) A deferred-free `std.mem.Allocator` value** whose `free` calls `moar.freeAtSafepoint`. This expresses the safepoint policy inside the interface, with mimalloc still underneath.
  - **(iv) A counting and poisoning allocator behind a build option.** It counts live blocks and bytes per STable. That makes a check like "a truncated blob leaves the live count unchanged" possible, which is the OB36 test the P6 family lacked (`cfix-open-bugs.md` 1704-1705).
- **What it buys.** Clearer ownership and error paths, not speed. Design estimates about 10 mallocs per STable at startup, probably under a millisecond in total (inferred, unmeasured).
- **A limit (inventive-catalyst; inferred).** C exceptions longjmp, so a Zig `errdefer` does not run when a C callee throws. No allocator fixes OB36-type leaks by itself; only the order of work does.
- **It reverses a recorded decision.** Spec 2026-11-16 line 34 made "any allocator other than the MVM_malloc-backed one" a separate later spike (design; checked).
- **It blocks the hybrid table.** C's `gc_free_repr_data` would free Zig-allocated blocks with `MVM_free` (zoom-out).

**M3. The speed reasoning leaves out the paths that stay hot when spesh is on.** Raised by design, zoom-out and implementation-readiness.
- The collector calls `gc_mark` for every live object and `gc_free` for every dead one, whatever the spesh setting (collect.zig:632-633, 714, 849, 886; checked).
- P6opaque's `gc_free` walks `gc_cleanup_slots` and checks `replaced` (131-147). `initialize` runs whenever `initialize_slots` is non-empty.
- The Zig mark must add to the worklist inline, as VMArray does (mark.zig:64), not through an exported call.
- Reading the evidence by spesh setting:
  - **Spesh off** is where the Zig REPR functions are measured.
  - **Spesh on**, the hook's code is unchanged, so any difference points at the layout assumptions or at mark and free.

**M4. The port also has to provide the exported C API.** Raised by structural, codebase-details and design; checked.
- **Seven non-static functions, not four:**
  - `MVMP6opaque_initialize`;
  - `MVM_P6opaque_at_pos`;
  - `MVM_p6opaque_attr_offset`;
  - `_attr_offset_and_arg_type`;
  - `_get_bigint_offset`, used by optimize.c:1889 and 1931;
  - `_offset_to_attr_idx`, used by pea.c:394;
  - `MVM_dump_p6opaque`, under `DEBUG_HELPERS`.
- **Callers.** They sit in about 11 files besides P6opaque.c.
- **How Zig provides them.** P6int's `shared.exportSymbols` pattern applies (P6int.zig:58-69).
- **The header inlines** (P6opaque.h:109-135) stay C. That is safe only because the body layout is fixed; the JIT hard-codes `body.replaced` (emit.dasc:790, 840, 985; macro.expr:57).
- **The dump helper.** No build under `build/` defines `DEBUG_HELPERS`. Porting the dump means porting code that no build compiles unless a flag such as `-Ddebug-helpers` is added. Zoom-out would port it last or leave it in C.

**M5. Upstream rebases and fixes upstream rejects need a rule.** Raised by comprehension, structural and design.
- **Open questions with no answer yet:**
  - Does the Zig follow the branch's fix or upstream's?
  - Is a rejected fix reverted, which would break the rule, or kept as a permanent divergence? OB11's precedent is "a design question for the maintainers".
- **Expected rebase load.** Upstream changed P6opaque.c five times since 2024, so expect about 2 to 3 hand ports to Zig a year (inferred). Under hook option (a), changes to the hook add to that.
- **Proposals:**
  - a rebase procedure that diffs upstream P6opaque.c against the last synced commit;
  - a `cfix-open-bugs.md` column per entry: "fixed in <sha> / upstream PR / Zig follows" (structural).

**M6. Three things the concept leaves undefined.** Raised by comprehension, zoom-out and implementation-readiness.
- **"Bounded hunt."** Bounded by hours, runs or hypotheses? The report it ends with needs a defined shape: the failing file, the reproduction rate and the suspects.
- **"Dive into why".** It has no deliverable and no exit. The P6 hunt ended with "which difference matters was not found" (plan:260-262).
- **"Unclear ones by the author".** There is no queue for these, no default while a ruling is pending, and no named place to record the ruling.

**M7. What the evidence cannot see, and programs that would reach it.** Raised by implementation-readiness; programs proposed, existence of the roast and nqp files checked.
- **The mark of a flattened str or bigint.**
  - Programs: `class S { has str $.a; has str $.b }` held across forced collections on the `-strs` prefix. `class MyInt is Int {}` with 1e5 bigints, plus cleanup runs.
  - The oracle needs a cell for these, because crc-sequential has no flattened str.
- **Mixins and `replaced`.**
  - Programs: `$o does R1; $o does R2; $o does R3`, where the second `does` frees at a safepoint. Run it under concurrent readers. Also `42 but role { has $.x = 5 }`.
  - Roast: S14-roles/mixin-6e.t and attributes-6e.t.
- **Serialization of mixed-in objects.**
  - Program: `constant X = Foo.new but R;` precompiled by one build and loaded by the other.
  - Extend nqp's t/serialization/04-repossession.t to cover this; it is the path to defect 6.
- **Auto-viv.**
  - Program: `C.CREATE.x` looped 1e5 times on a small nursery.
  - Roast: S12-attributes/defaults.t and instance.t.
- **Atomics.**
  - `nqp::casattr` and `nqp::atomicbindattr` under racing threads.
  - The int64 path of `attribute_as_atomic` is unreachable from bytecode (reprconv.c:862, 872 pass `MVM_reg_obj`; checked), so only a unit test can reach it.
- **Error paths.** One differential case per message:
  - `invalid_access_kind`, `no_such_attribute`, and the mismatch at 406;
  - each compose duplicate or delegate message;
  - "must compose before";
  - each rejection in `change_type`.
- **Multiple inheritance.** `class C is A is B` with get and bind through each class handle, and hints under MI, which are ignored there (265). Also `change_type`'s MRO-prefix check with an empty middle class (1404-1414).
- **The C readers of the REPR data.**
  - Deopt materialisation (deopt.c:172): run the differential under `MVM_SPESH_BLOCKING=1` and `MVM_SPESH_NODELAY=1`.
  - The debugserver has no test in the tree. That is a stated gap.
- **A REPR-data dump oracle (design).** Dump every field, sentinel, and NULL-vs-empty choice after compose and after deserialize, over a corpus of types, and compare C with Zig. Today's differential sees this layer only through spesh rewrites.
- **A shadow comparison in debug builds (inventive-catalyst).** Run C and Zig `deserialize_repr_data` on the same reader position and deep-compare the results. This finds the first divergent STable directly, instead of through program output.

**M8. OB13 needs a counting rule in this plan.** Raised by zoom-out; inferred.
- A wrong `gc_mark` would show mainly in stress and oracle runs. Those runs also see OB13 at its background rate of about 1 in 600 to 1 in 1,500.
- Carry over the P6 family's rule (plan:192): classify from the core and count OB13 signatures; do not chase them.
- Add a direct test that marks a P6opaque with every attribute kind under `-Dgc-debug=1` and a small nursery.

### Nits

- **Corrections to the controller's numbers** (codebase-details; checked; the synthesizer confirmed the first two starting lines):
  - `invalid_access_kind` is 6 lines (246-251), not 216. The 216 is probably `get_attribute` plus `bind_attribute`, 254-462.
  - `MVMP6opaque_initialize` is 3 lines (2248-2250), not 112.
  - `gc_free_repr_data` is 185-212. 215-236 is the separate `free_repr_data`, which the error paths use.
  - The collector has 46 `MVM_malloc`/`MVM_free` sites outside tests (65 with tests), not about 55.
  - The table list omits `type_object_for`, `copy_to`, `get_storage_spec` and `serialize_repr_data`.
  - Four `pos_funcs` slots use the `MVM_REPR_DEFAULT_*_NO_MULTIDIM` variants (2285-2288), which differ from repr.zig's defaults (88-91). The Zig code must name them explicitly.
  - The 58 calls into flattened REPRs could not be reproduced. The count is plausible but unverified.
  - The 17 files that read the body could not be confirmed; codebase-details counts 12 files outside P6opaque.c/.h and types.h.
- The comment at P6int.zig:55-57 says P6opaque.c calls `MVMP6int_set_int` and `MVMP6int_get_int`. It does not. Their callers are serialization.c:1934 and P6int.c itself; P6opaque reads P6int's REPR data at 2346 (checked).
- A file layout for the Zig code (structural): a thin `P6opaque.zig` root plus `p6opaque/{data, layout, compose, body, attrs, boxing, delegate, mark, serial, errors, api, dump}.zig`. Merge any file that ends up under about 80 lines.
- Before a fourth user copies them, move `typeObjectFor`, `exportSymbols`, `valueAt` and `reprDataOf` from `p6/shared.zig` into a common module (`p6-final-review.md:152-154`; zoom-out).
- Expect more test effort than the P6 family's 2,882 lines. Per-REPR builds will be needed to tell whether a difference comes from a P6 REPR or from P6opaque (design; inferred).

### What holds up (merit, after critique)

- Fixing the C first, then writing the Zig to the fixed behaviour, keeps head and control comparable without carrying bugs into Zig. All reviewers kept this.
- Keeping the hook in C limits risk where P6opaque meets the JIT and the specialiser (comprehension, zoom-out). Design's alternative (d) is the only dissent.
- Freezing the layout is forced in any case by about 12 C readers.
- The same-commit `-Dzig-reprs` control is documented, and its error messages say what to fix (docs/zig-build.md:783-794).

## Goals vs. Non-Goals

**Goals, as the reviews reshape them:**
- Before any port code, fix in C every defect detected in P6opaque, P6int, P6num and P6str, one commit per root cause, each with:
  - a reproducer;
  - a C-before/C-after differential with an exact list of the expected differences;
  - an OB entry.
- Port P6opaque's table, exported helpers and lifecycle to Zig. The layouts of the body, the REPR data and the name map stay as they are.
- Keep the spesh hook working on Zig-built REPR data, through one exported name-to-slot lookup.
- Stage the port so that each step can be selected on its own and has its own gate.
- Gain evidence for the paths the P6 family did not exercise: attribute functions, delegation, mark into other REPRs, `change_type`, and REPR data with many blocks.

**Non-goals, as the reviews recommend:**
- A new allocator inside the port campaign. It becomes a separate measured step afterwards (M2).
- Changing the allocation or freeing of `replaced`.
- Touching interp.c, the JIT, pea.c, deopt.c or the debugserver in port commits. Fix commits in the interlude may touch them; see Key Decisions item 2.
- Retrofitting the VMArray bugs that are already merged (OB2, 6-8, 11, 12, 16-19). They form a separate later batch, unless the author rules otherwise.
- A speed bar.

## Alternatives Weighed

1. **Hybrid per-slot table, staged in about nine tasks.** Zoom-out, inventive-catalyst, implementation-readiness and design proposed it.
   - Pro: a regression can be bisected in about 4 builds. The scaffolding is temporary.
   - Con: hybrid builds are configurations that never ship. The prefixed C exports are a C change that upstream will not take.
2. **Cut by data contract, consumers then producers.** Design and inventive-catalyst.
   - Pro: there are two halves, each with an obvious gate. The REPR-data dump oracle gates the second half.
   - Con: the first half is larger, so it locates a cause less precisely than option 1.
3. **Lifecycle only, as its own campaign.** Zoom-out: `initialize`, `copy_to`, `gc_mark`, `gc_free`, about 75 lines.
   - Pro: it tests the hybrid table and the collector side cheaply.
   - Con: it delays the parts that carry the most risk, namely compose and serialization.
4. **Port the hook too, as the last task.** Design.
   - Pro: no C split, no duplicated lookup, no rebase mirroring.
   - Con: about 633 more lines, and 27 specialised ops whose correctness only the census and the spectest see.
5. **Three builds: upstream C, fixed C and Zig.** Inventive-catalyst. diff(fixed C, Zig) must be empty, and diff(upstream C, fixed C) must equal the manifest of fixed bugs exactly.
   - Pro: rule 7's attribution falls out, since a spectest change between upstream and fixed C is the fixes' doing.
   - Con: one more LTO build under the 10 GB cap. A manifest entry can hide a real regression on the same output line, so entries must match whole lines.
6. **Mid-campaign bugs go into the Zig fixed at once,** with a temporary entry in an expected-differences manifest, and their C fixes land in batches. Inventive-catalyst. The gate is an empty manifest at the end.
   - Pro: a newly found bug does not stall the port.
   - Con: until its batch lands, the fix is checked only by the manifest.
7. **Allocator choices, as a separate step on a comptime switch** (VMArray.zig:39-47 pattern). The candidates are the arena per REPR data, the single block with a scratch arena, the deferred-free allocator value, and the counting/poisoning allocator. Measure them with three builds at one commit: C, Zig on `mvm_allocator`, and Zig on the new allocator. The measures are deterministic malloc and byte counts per STable at `raku -e ''`, then wall time, RSS and the spectest. Shipping the allocator to C first was considered and rejected; inventive-catalyst sees no gain in it.
8. **MVMCode first, with the ownership of `state_vars` settled.** Zoom-out. That boundary question, memory owned outside the REPR, will come up for every remaining REPR. MVMCode has now been deferred twice.
9. **A shared Zig REPR module first.** Zoom-out. It would hold `typeObjectFor`, `exportSymbols`, `valueAt` and `reprDataOf`, before P6opaque copies them as their fourth user.

## Key Decisions & Staging for Next Steps

**Decisions the reviews would reverse or reword:**
1. **Take the allocator out of the port.** Six of seven reviewers said so. Port on `mvm_allocator`, with a single owner per REPR-data value. Then do the allocator as its own step behind a comptime switch, measured Zig against Zig with counted mallocs. `replaced` stays on `MVM_malloc` in any case. Under this change, the author's amendment holds as "this campaign is followed by an allocator attempt".
2. **Scope the interlude's rule to a list with a cap.**
   - Take the OB and C/D entries for P6opaque, P6int, P6num and P6str (B3), plus the defects above.
   - Sort the list once, into bug, relied-on behaviour or ruling needed, before any code.
   - Allow one commit per root cause.
   - Set a cap on new findings past which the plan is redone.
   - Say whether the no-touch constraint binds fix commits. OB29, OB31, OB32, OB23 and D9 live in spesh, disp, the JIT and interp.c.
   - Say whether the VMArray batch is in scope.
3. **Reword "header and body layout unchanged".** Make it "the struct definitions of the body, the REPR data and the name map are unchanged; type sizes may change only through the OB28 fix". Pull the three layout computations into one C function in the OB28 commit.
4. **Replace "one small change to the C file"** with an explicit choice among hook options (a) to (d) in B2:
   - the build mechanism it needs;
   - a single exported `MVM_p6opaque_try_get_slot`;
   - the hook's own new export, recorded as fork debt;
   - a rebase procedure.
5. **Replace "one campaign, one switch" with one campaign in slices** behind a temporary hybrid table (alternative 1 or 2).

**Decisions to keep:** fixing the C first, then writing the Zig to the fixed behaviour; keeping the hook in C (unless option (d) is chosen); the fixed layouts; no speed bar; a bounded hunt that ends in a report to the author.

**Definitions the plan needs:**
- The numeric bound on a hunt, and the shape of its report.
- What a speed dive must produce, and that it does not gate.
- A queue for rulings, with a default while a ruling is pending and a named place to record it.
- The rebase rule when upstream rejects a fix or fixes it differently.
- Evidence for each fix, and which control pairs are built (including `-Dzig-reprs=VMArray` for the P6 fixes).
- The build condition for the dump helper.
- The OB13 counting rule.

**Speed measures with no bar** (implementation-readiness, design, zoom-out, inventive-catalyst):
- **Primary:** user-space instruction counts under `perf stat`, one process per kind, with spesh off and on. Kinds:
  - get and bind for each native width and for objects;
  - auto-viv;
  - an allocation-heavy loop of short-lived objects on a small nursery, which covers the mark and free paths with spesh on;
  - `does` and `but`;
  - `raku -e ''` startup, which is where STable deserialization happens.
- **Wall time:** with layout randomisation, eight layouts a side as in `p6-bench-layouts.md`, from the start. Report an interval.
- **Recorded only:** spectest wall and RSS, crc-getter, and the time for Rakudo startup and `use Test`.
- **Reading the results:** a difference with spesh on means mark/free or the layout assumptions changed, and should be investigated first.

**Next steps:**
1. **Interlude records task.**
   - Read P6opaque.c end to end.
   - Enter each defect from B3 in `cfix-open-bugs.md` with a fixed/PR/Zig-follows column.
   - Sort C1-C9 and D1-D15 into bug, keep or ruling, and get the author's rulings on C9, D2, D3, D5, D9, D12 and C2.
2. **Interlude fixes,** one per root cause.
   - OB28 together with the shared layout function.
   - C1, D4, D13, D7, C6 and OB30 as one compose fix, applied to C and to `p6/int.zig`.
   - OB36 and its P6opaque form fixed by ordering the reads.
   - The unbox-padding fix guarded by version.
   - Each with a C-before/C-after differential and its list of expected differences. Remove the `hide()` workarounds from the P6 differential programs.
3. **The author chooses:** the hook option (B2); the slicing scheme (alternatives 1 to 3); whether the dump helper is ported; whether MVMCode or a shared Zig module goes first instead.
4. **Port prerequisites:**
   - the REPR-data layout probes;
   - the hybrid shim;
   - the vtable TSV of the C table;
   - the REPR-data dump oracle;
   - P6opaque differential programs for every category in M7, recorded on the fixed C.
5. **Port in slices,** each with its own gate.
6. **After the merge, the allocator step,** on its own comptime switch with its own measurements.

## Author's decisions after the review (2026-12-06)

Taken by the author in chat after reading the review above. Where a decision answers a blocker, the blocker
is named. Quoted words are the author's.

**Order of work.**

1. **Interlude:** fix the detected bugs that the P6 family and VMArray ports reproduce. "These bugs never
   should have been ported, it was a misunderstanding."
2. **Next campaign:** "finishing the other known bugs". That is the rest of the register
   (`bench/cfix-open-bugs.md`), the defects of `P6opaque.c` in the B3 table, and the two entries below ruled
   "bug, but later". The controller reads this as coming before the P6opaque port; the author has not
   contradicted that reading.
3. **The P6opaque port.**
4. **The Zig-specific allocator attempt,** after the port ("it can come after"), measured Zig against Zig.
5. MVMCode waits until after these.

**The port.**

- The specialiser hook stays in C: "keep the file compiled behind guards for now" (B2, option b).
- The per-slot table of the review is built. "We will start out treating it as all-or-nothing but it will be
  useful for debugging if that turns out to not be granular enough": the gate is taken on the whole port;
  the slices are for finding a regression's cause.
- Allocation during the port goes through the one declared `MVM_malloc`-backed allocator.
- No pass/fail speed bar: "it can be slower, we will just have to dive into why and whether it can be fixed".
- A spectest regression that a hunt does not pin down: "report it and we will discuss then".
- Standing rule: "no detected bug should ever by ported to Zig intentionally."
- Consequences the author has not been asked to rule on and that follow from the above: the layouts of the
  REPR data and the name map are frozen as well as the body's (B1); each fix gets its own before/after
  comparison with a list of expected differences (B5).

**Rulings on the P6 family's kept differences** (`bench/p6-differences.md`).

| Entries | Ruling |
|---|---|
| C1, D4, D13, D7, D14, D15 (OB30), C3, C6, C8, D11 | Bugs with one root cause: compose and the deserializer narrow the width to 16 bits and store it before the check. One fix: check a 64-bit value, store only after every read and check has passed. C6 and C8 become unreachable; D11's message then prints the value given. |
| D1 at 1, 2 and 4 bits (OB28) | Bug. Fix: such an attribute gets one byte in a P6opaque object. Object sizes change (B4). Refusing the widths is not possible: Rakudo defines `int1`, `int2`, `int4`. |
| C4 | Bug. P6num's deserializer accepts 32 and 64 only and says "num size". |
| OB36 | Bug. Read first, then allocate. |
| C9 | Bug. P6str gets a `describe_refs`. |
| D5 | Bug. A second compose that changes width or signedness is refused, as #2081 does for VMArray. |
| D3 | Bug. (Closed by D5's refusal where no recompose is left; `unsigned` must not be sticky where one is.) |
| C2 | Keep. |
| D2 | Keep. |
| D9 | Bug, but later: it is in `interp.c`'s `box_u`; the next campaign. |
| D12 | Bug, but later: `nativesizeof` in `nativecall.c`; the next campaign, with OB31, OB32, OB34. |
| C5, C7, D6, D8, D10 | Keep. |

**Rulings on VMArray.** The review's statement that the merged Zig array keeps OB2, 6, 7, 8, 11, 12 and 16
to 19 is out of date: the open-bugs campaign of 2026-11-23/24 fixed them in C and Zig alike, except OB11
(`plans/2026-11-23-open-bugs-port-fixes.md`, Outcome; the register's "in the Zig port?" column was not
rewritten). Three candidates remained, not re-checked against the tip by the controller; the author ruled
all three bugs:

| Entry | What it does |
|---|---|
| OB11 | A first compose of a type that already has instances reinterprets their slots. Fix: refuse it. |
| `va-kind-differences.md` row 22c | Copying between arrays of different kinds reinterprets bits without converting; a source that is not a VMArray crashes on a null. |
| `va-kind-differences.md` row 31b | Recomposing a native array with an object element type leaves it native while the element type changes. |

**OB13,** found while this brief was discussed: reproduced on upstream #2074 built by gcc with no Zig, 3 in
6,752 stress runs, with the entry's core signature (`bench/cfix-open-bugs.md`, status 2026-12-06). It is an
upstream defect of global destruction. The stress gate counts crashes of that signature against the
control's rate.

## Refresh against the code at `0db6c385c` (2026-12-11)

The author asked for a fresh Goldfish pass before drafting: "Nothing has changed except the code". The
concept sent to the reviewers was the 2026-12-06 decisions above, unchanged, with OB79, OB80 and OB116 to
be fixed in C first. Seven reviewers on Opus (design, codebase-details, zoom-out, comprehension,
implementation-readiness, structural, inventive-catalyst) read the code at `0db6c385c`; none saw this brief.
Their full synthesis is `refresh-2026-12-11-synthesis.md` in this directory; it supersedes the analysis
above wherever the two differ (line numbers above are pre-campaign).

**Blockers it raises against the decisions above:**

- **B1. "Keep the file compiled behind guards" has no build mechanism.** A selected `[zig-reprs]` line drops
  its C file in both builds; there is no per-REPR C define; the Perl build applies every line. Five lenses
  recommend instead moving the hook and its two helpers (P6opaque.c 1966-2629, about 660 lines) into an
  always-compiled `P6opaque_spesh.c` exporting one `MVM_P6opaque_spesh`. That rewords decision "the hook
  stays in C" from option (b) to option (a) of the first brief.
- **B2. The per-slot table contradicts the guard cut,** since every C slot function is static, and a naive
  table has three traps: C `type_object_for` hard-codes the C table; six exports call the static functions
  directly; a slot drags its static callees. Recommended: defer the table; build it only if the whole-port
  gate fails and a bounded hunt does not find the cause; then compile-time, by slot group, with
  `type_object_for` and `initialize` always Zig.
- **B3. Rule 6's list is incomplete:** candidates X1-X11, none in the register. X1 (`mk_storage_spec` adds
  `CAN_BOX_INT` twice, so int+uint box slots report `CAN_BOX_NUM`; 721-724) was confirmed by the
  controller. Others: atomic object stores into native slots (X2), delegate functions on an unbound
  delegate (X3), OB116's `unbox_u` sibling (X4) and its reach from a crafted file (X5), `bind_attribute`
  copying from a type object's body (X6), num32 box/unbox lowerings (X7), the atomic int check passing a
  P6bigint (X8), `serialize`'s two throws without the gen2 clear (X9, OB74's P6opaque instances), the
  inlineability check missing in the reader's first pass (X10), unchecked REPR-data reads (X11).
  OB67 and OB81 need an in/out ruling.
- **B4. OB79/OB80 reach eight walkers, not five,** three outside P6opaque.c. Refusing a NULL class key and a
  NULL name in the reader's first pass fixes all of them without a layout change.

**Rulings the synthesis needs** (its "Rulings needed from the author", items 1-10): the cut; the per-slot
table; one owner for the name lookup; where each export lives and the `DEBUG_HELPERS` dump; OB79/OB80
refuse or skip, with texts; OB116/X4/X5 delete, make unsigned, or refuse in the reader; X1-X11 bug or
not, and OB67/OB81 in scope; the NULL-REPR-data invariant per hook; the NULL-versus-allocated table per
field and path; M10 (specialised fixed-offset reads with a replaced body).

**Correction carried:** the latest campaign's P6opaque.c changes are OB193, m1, P9, OB52 and OB78; OB141,
OB197 and OB198 were in sc.c and MVMHash. CStruct.c and CPPStruct.c do not read P6opaque's REPR data; the
missing readers are serialization.c 2704-2732, interp.c's `sp_p6o*` ops, containers.c, disp/program.c,
optimize.c and reprconv.c.

**Author's rulings on the refresh:** (recorded below as they are given)

1. **The cut (2026-12-11): "C"** — port the hook too, as the campaign's last task. This replaces the
   2026-12-06 decision "keep the file compiled behind guards" (B1). P6opaque.c is then dropped whole by the
   existing `[zig-reprs]` line, as for VMArray and the P6 family; the name lookup has one owner (Zig), so
   ruling 3 is moot, and every export moves to Zig (ruling 4 reduces to the `DEBUG_HELPERS` dump).
2. **The per-slot table (2026-12-11): "B"** — built only if the whole-port gate fails and a bounded hunt
   does not find the cause; then a compile-time diagnostic switch by slot group (REPR data, body,
   attributes, boxing, delegates, `change_type`, the hook), `type_object_for` and `initialize` always Zig,
   each export moving with its group, and one "every group C dumps as the C table" unit test.
3. **OB79 and OB80 (2026-12-11): "A"** — the reader's first pass refuses a NULL class key and a NULL
   attribute name, as compose does, with new texts in the style of the campaign's refusals ("... has a
   class key that is not an object at index N", "... an attribute name that is not a string at index N";
   final wording at the fix). All eight walkers, C and Zig, stay as they are.
4. **OB116, X4, X5 (2026-12-11): "B"** — the reader refuses a box slot that does not hold what compose
   would put there (the uint slot only an unsigned 64-bit native, the int slot an int or a P6bigint, and so
   on), and the two P6bigint-uint hook arms are kept, made unsigned, and throw on a negative value as
   P6bigint's `get_uint` does; reached by a unit test.
5. **X1-X3, X6-X10 (2026-12-11): "A"** — bugs pending a reproduction: the records task writes a probe for
   each; each that reproduces is registered and fixed in C before the port; any that does not reproduce,
   or turns out to be relied on, and any fix whose shape is a real choice, comes back to the author.
6. **OB67 and OB81 (2026-12-11): "A"** — in the interlude: OB67's container reads through
   `MVM_p6opaque_real_data`, OB81's exchange refuses, each with a probe.
7. **NULL REPR data, X11 (2026-12-11): "B"** — the records task probes each unchecked site; a site that
   reproduces gets a check in C first (program-facing functions refuse with the existing "P6opaque: must
   compose %s before using <function>" text, collector functions return, specialiser exports answer
   "not optimisable"); the rest are copied as they are, the Zig unwrapping where C dereferences.
8. **NULL versus allocated, per field and path (M2), and `gc_free_repr_data` (M5): decided by the
   controller as mechanical, not asked.** The Zig has NULL exactly where the C has NULL on each path
   (compose, the reader, the exchange), recorded in a table in the spec; unifying the paths would change
   precompiled bytes (the `auto_viv_values` flag) and is not part of a port. `gc_free_repr_data` keeps C's
   behaviour (it does not clear `st->REPR_data`): its only caller is `MVM_6model_stable_gc_free`, which frees
   the STable's other blocks next, so clearing has no reader. The author may overrule either.
9. **M10, fixed-offset reads with a replaced body (2026-12-11): "A"** — a bug, expected closed by OB81's
   refusal: the records task probes for a non-mixin object with a replaced body; if none can be built after
   OB81's fix, M10 is recorded as closed by it; if one can, the specialised reads (`sp_add_I`, `sp_bool_I`,
   the hook's non-mixin arms, `get_bigint_offset`) follow the replaced body, in C first.
10. **The `DEBUG_HELPERS` dump (2026-12-11): "A"** — ported to Zig, compiled under a new zig build option
    `-Ddebug-helpers` that defines `DEBUG_HELPERS` for the C files that use it (`bytecodedump.c`,
    `spesh/dump.c`, `strings/utf8.c`) with the same meaning as Perl's `--debug`; one test calls it.

**Consequences of the rulings, not separately asked:**
- With the hook ported (ruling 1), M11 (the departure from precedent) is moot, and the docs need no
  "split REPR" subsection; the spesh hook is the campaign's last port task, with the census and the
  specialiser-off/blocking runs of M7 as its evidence.
- The allocator decision of 2026-12-06 stands with M5's wording: the raw length-ignoring calls of
  `moar.mvm_allocator` as VMArray uses them, plus two named helpers beside it, calloc and the safepoint free
  (`moar.freeAtSafepoint`). The later Zig-allocator step can cover only blocks that never leave Zig;
  replaced bodies and exchanged REPR data stay `MVM_malloc`-backed. The per-slot table, if ever built
  (ruling 2), is valid only under the `MVM_malloc` allocator and is retired before that step.
- The interlude before the port therefore holds: OB79/OB80 (reader refusals), OB116/X4/X5 (reader check,
  unsigned arms), X1-X3 and X6-X10 (probe, register, fix), OB67, OB81, the X11 sites that reproduce, and
  M10's probe; each one commit per root cause with a test that fails first, in C (and in the merged Zig
  REPRs where they share the code).
- The synthesis's Stage 1 (the C baseline: `p6opaque_vtable_c.tsv`, a `--programs=p6opaque` set in
  `diff.sh`, a P6opaque spesh census, layout probes) needs no ruling.
