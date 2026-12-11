# P6opaque port: concept refresh (multi-lens brainstorm)

- Author: ab5tract
- Date: 2026-12-11
- Mode: BRAINSTORM
- Code judged: MoarVM 0db6c385c (branch zig-known-bugs; the concept names zig-hash-engine at the same commit)
- Scope: the author's seven decisions for porting `src/6model/reprs/P6opaque.c` and `P6opaque.h` to Zig, checked against the code as it stands.

## Labels and paths

Each claim carries one of two labels:

- **"checked"**: at least one reviewer read the cited lines.
- **"inferred"**: reasoned from code, not run.

Nothing was built or run. Paths are relative to the MoarVM checkout root. Bare line numbers refer to `src/6model/reprs/P6opaque.c`.

## Reviewer status

| Reviewer | Model | Status |
| --- | --- | --- |
| egm-design (Skeptical Architect Brainstormer) | opus | completed |
| egm-codebase-details | opus | completed |
| egm-zoom-out | opus | completed |
| egm-comprehension | opus | completed |
| egm-implementation-readiness | opus | completed |
| egm-structural | opus | completed |
| egm-inventive-catalyst | opus | completed |

---

## Overview

The concept holds up in its main lines:

- One campaign is the right size.
- The layouts stay frozen.
- Allocation goes through MVM_malloc only.
- C bugs are fixed in C first.
- There is no speed bar.

All seven reviewers, working independently, reached the same three conclusions against the current code:

1. **The build cannot express decisions 1 and 2 as written, and the two decisions contradict each other.**
   - Today a selected `[zig-reprs]` line drops its C file. No C define tells P6opaque.c that it has been ported. Every C slot function is `static`.
   - So "P6opaque.c stays compiled with guards" needs new build machinery.
   - "Everything except the hook behind guards" also leaves the per-slot table with no C functions to point at.
   - Five reviewers independently propose the same simpler cut. Move the hook into its own always-compiled C file, and let the existing switch drop P6opaque.c as it does for every other REPR.
2. **The rule-6 list (OB79, OB80, OB116) is incomplete.**
   - Several reviewers found the same likely C bugs, none of them in the register. Among them:
     - `mk_storage_spec` counts the int box flag twice;
     - an object atomic store can land in a native attribute;
     - delegate functions crash when the delegate was never bound;
     - OB116 has a sibling `unbox_u` arm.
   - OB79 reaches three walkers outside the five the register names.
   - Each needs the author's ruling before any port code is written.
3. **The list of C readers of the frozen layouts is wrong in both directions.**
   - CStruct.c and CPPStruct.c do not read P6opaque at all.
   - The main readers are missing: the repossession layout comparison in serialization.c, the interpreter's `sp_p6o*` ops, containers.c, disp/program.c, optimize.c and reprconv.c.

The evidence plan also overstates ASan. ASan does not instrument Zig, and object bodies live in the collector's heap, which ASan does not watch.

**Severity count after merging duplicates:** 4 blockers, 11 majors, 10 nits.

---

## Analysis

### Blockers

#### B1. The build has no way to keep P6opaque.c compiled "with guards" (decision 1)

Raised by all seven reviewers.

**What the build does today:**
- A selected `[zig-reprs]` line drops every C file it names, in both builds:
  - zig build: `build/zig/sources.zig:171-182, 279-294` (checked);
  - Perl build: `Configure.pl:1134-1184` (checked).
- A line must name at least one C file. Otherwise it is `BadZigLine` (`build/zig/sources.zig:109-117`, checked) or a hardfail in Perl (`Configure.pl:1156-1168`, checked).
- The only C-side define is `MVM_ZIG_IMPL` (`build/config.h.in:35-37`, checked). There is no per-REPR define. All core C files share one flag set (`build/zig/moar.zig:143-145`, checked), and the defines that translate-c sees are kept as a separate list (`build/zig/moar.zig:93-94`, checked).
- The Perl build applies every `[zig-reprs]` line, with no per-REPR selection (`Configure.pl:1139-1141`, checked).

**What the concept leaves open:**
- "Guards" is undefined. It could mean an `#if` on a new macro, a new line form, or a file split (comprehension B1).
- The hook is `static void spesh` (1999, checked). The Zig table cannot point at it until it gets external linkage and a header declaration. Adding that export must happen in every selection, or the documented rule that the exported symbol set is the same for every switch value breaks (`docs/zig-build.md:780-781`, checked).

**Recommended resolution: split the file.** Five lenses propose this (zoom-out M1, readiness B1(a), structural M1, inventive B1, comprehension B1).
- Move `add_slot_name_comment`, `spesh_attr_name` and `spesh` (1966-2629, about 660 lines, checked) into a new always-compiled file, for example `src/6model/reprs/P6opaque_spesh.c`.
- That file exports one symbol, for example `MVM_P6opaque_spesh`, declared in P6opaque.h.
- The Zig declaration names it, for example `pub const spesh = &c.MVM_P6opaque_spesh;`. `repr.zig` already accepts a C function pointer in a slot (`src/zig/6model/repr.zig:18-23, 332-336`, checked).
- The line `src/zig/6model/reprs/P6opaque.zig: src/6model/reprs/P6opaque.c` then works unchanged in both builds.
- Porting the hook later is a one-line change, because a line may list several C files (`build/zig/sources.zig:113-117`, checked).

This changes the wording of decision 1, so it needs the author's agreement. Its costs:
- a large C code move, which makes upstream merges harder;
- one new export in every selection, which moves the 3,037 exports count (`docs/zig-build.md:781`, checked);
- the `DEBUG_HELPERS` dump (2846-2980) must go into the C file that stays, or be dropped.

#### B2. Decisions 1 and 2 contradict each other, and a naive per-slot table has traps

Raised by all seven reviewers.

**The contradiction:**
- Every C table function is `static`, and so is the table `P6opaque_this_repr` (12, 2636-2705, checked).
- Decision 1 compiles them out. A per-slot table then has nothing on the C side to point at.

**What a per-slot table would really need:** a third, diagnostic build mode in which:
- the C bodies are compiled under external names;
- they are declared to translate-c;
- the C table and `MVMP6opaque_initialize` are left out, so they do not clash with the Zig exports.

**Trap 1: `type_object_for`.**
- C `type_object_for` hard-codes `&P6opaque_this_repr` (80, checked).
- If that slot comes from C, every type created at run time gets the all-C table, while types read from files get the registered table. A bisection would then measure a mix nobody chose (design B1, inventive B2, readiness B2; inferred).
- That slot must always be Zig, as VMArray does it (`docs/zig-build.md:900`, checked), or the C version must take the table as a parameter.

**Trap 2: exports that bypass the table.** These call the static functions directly, not through the table (checked):
- `MVM_P6opaque_at_pos` (1821-1823), called from `reprconv.c:185`;
- `MVM_p6opaque_attr_offset`, called from `containers.c:202-204`;
- `MVM_p6opaque_attr_offset_and_arg_type`, called from `disp/program.c:1072`;
- `box_keeps_value` and `get_bigint_offset`, called from `spesh/optimize.c:1903, 1945, 2622`;
- `offset_to_attr_idx`, called from `spesh/pea.c:396`.

If a slot is C while its export is Zig, one operation has two live implementations, and a bisection could point at the wrong half.

**Trap 3: a slot does not swap alone.** A slot brings its static callees with it (structural B1, checked):
- `get_attribute` brings `try_get_slot`;
- `deserialize_repr_data` brings `free_repr_data` (1500);
- `change_type` brings `allocate_replaced_body` (1784).

**Recommended resolution:**
- Defer the per-slot table, and build it only if the whole-port gate fails and a bounded hunt does not find the cause (zoom-out M2).
- If it is built:
  - make it a compile-time option of a diagnostic build only;
  - choose by groups of slots that share invariants, not by single slots;
  - keep `type_object_for` and `initialize` in Zig at all times;
  - move each export together with its group;
  - add one unit test: the Zig table with every group set to C must dump as the C table (`dumpOps`, `docs/zig-build.md:970-975`, checked).
- Suggested groups (design A1, inventive B2):
  - **REPR data:** compose, deserialize_stable_size, deserialize_repr_data, serialize_repr_data, gc_mark_repr_data, gc_free_repr_data;
  - **body:** allocate, initialize, copy_to, gc_mark, gc_free, serialize, deserialize;
  - **attributes:** the attribute functions plus the offset exports;
  - **boxing:** the box functions;
  - **delegates:** the delegate functions plus `MVM_P6opaque_at_pos`;
  - **change_type** on its own.
- One more argument for grouping: a fault in the REPR data that Zig compose builds shows up in whichever slot reads it. Swapping that reading slot to C does not move the fault (structural M6, inferred).

#### B3. Rule 6 is incomplete: likely C bugs in P6opaque.c that are not in the register

Reviewers grepped the register for each candidate below and found no entry (checked). Under decision 6, each needs an entry and the author's ruling before port code is written. Otherwise the port either reproduces the bug or quietly differs from the control.

| # | Defect | Evidence | Reach | Lenses |
| --- | --- | --- | --- | --- |
| X1 | `mk_storage_spec` adds `CAN_BOX_INT` for both the int and the uint box slot. A type with both reports `can_box == 2`, which is `CAN_BOX_NUM`, with the INT bit clear. Adding a num slot as well gives 4, which reads as `CAN_BOX_STR`. | 721-724 (checked, and re-read by the synthesizer); flags at `6model.h:98-100` (checked); compose allows both kinds of target (863-874, checked). Bit readers: `coerce.c:457-461`, `disp/syscall.c:879-913`, `spesh/args.c:113-122`, `nativecall.c:1098-1155` (checked). | A hand-made nqp type (inferred) | design, codebase, zoom-out, readiness, structural, inventive |
| X2 | `attribute_as_atomic` with `MVM_reg_obj` returns the address of a flattened native or str slot without checking. `MVM_repr_atomic_bind_attr_o` and `MVM_repr_casattr_o` then store an 8-byte object pointer there. That overruns narrow attributes, and the collector never marks the pointer, because the slot is not in `gc_obj_mark_offsets`. | 539-541 (checked); `reprconv.c:915-934` (checked); mark offsets 1099-1105 (checked) | `nqp::atomicbindattr` or `casattr` on a native attribute (inferred) | all seven |
| X3 | The delegate functions read the raw delegate slot and call `REPR(del)` with no NULL or concreteness check. They do not auto-vivify, unlike `get_attribute` (332-358). Only `oslice` was fixed (OB22). | 1812-1964, for example 1818, 1831, 1954 (checked); `interp.c:2225-2229` checks only that the outer object is concrete (checked) | `nqp::push(nqp::create(Foo), 1)` with a delegate attribute that was never bound (inferred, not run) | codebase, zoom-out, readiness, structural, inventive |
| X4 | OB116's sibling: the `unbox_u`/`decont_u` hook arm. It is dead under compose for the same reason as OB116. If it ever ran, it would fold a negative big integer to its magnitude (`mp_get_mag_u64`), where P6bigint's `get_uint` throws. It also rewrites to `sp_p6oget_bi`, which reads the value as signed. | 2510-2565, 2530-2536 (checked); `P6bigint.c:144-145` (checked); `interp.c:6249-6251` (checked) | Same as OB116 | all seven |
| X5 | OB116 (and X4) are dead only for types made by compose. The REPR-data reader checks only that a box slot is flattened, not its REPR or boxed primitive. So a crafted file can put a P6bigint in the uint box slot and reach `box_u` (2342-2376). The register's lines 2320-2350 are stale. | 1505-1519 (checked); compose sets the slot only for `BP_UINT64`, 869-873 (checked); `P6bigint.c:167` (checked) | Crafted precomp file (inferred) | design, codebase, comprehension, readiness |
| X6 | `bind_attribute` on a flattened attribute checks only `attr_st == STABLE(value)` before `copy_to` from `OBJECT_BODY(value)`. A type object of the attribute's own type passes that check, but it is only `sizeof(MVMObject)`, so the copy reads past it. | 413-417 (checked, and re-read by the synthesizer); `gc/allocation.c:74-76` (checked) | `nqp::bindattr($o, C, '$!x', int)` on `has int $!x` (inferred, not run) | codebase only |
| X7 | The `box_n` and `unbox_n` hook lowerings ignore the P6num width. `box_n` emits an 8-byte `sp_bind_n`, and `unbox_n`/`decont_n` emit an 8-byte `sp_p6oget_n`. The `getattr_n`/`bindattr_n` arms do require `bits == 64`. With a num32 box target, specialised code gives a wrong value and may read the next attribute's bytes. | 2377-2408, 2566-2593 vs 2143, 2271 (checked) | Type with a num32 `box_target` (inferred) | codebase only |
| X8 | The atomic int check `ss->bits / 8 == sizeof(AO_t)` with `BP_INT` also passes for a P6bigint attribute. Its body is a tagged union, so a raw integer written there can make the body read as a pointer. | 532-534 (checked); `P6bigint.c:163-167`, `P6bigint.h:4, 17-21` (checked) | Inferred | inventive only |
| X9 | `serialize` throws twice without `MVM_gc_allocate_gen2_default_clear`, while `serialize_repr_data` clears it first. These are P6opaque's own instances of open OB74. | 1663-1665, 1678 vs 1192-1195 (checked) | Serialization error paths | readiness |
| X10 | `deserialize_stable_size` checks `ss->inlineable` (1160), but the first pass of `deserialize_repr_data` does not (1307-1314). For the read-aside STable of a repossession (`st->size == 0`), the size check at 1332 is skipped, so a row with a 0-byte "flattened" slot is accepted. | 1160, 1307-1314, 1332 (checked) | Crafted file (inferred) | codebase only |
| X11 | Missing REPR-data checks. OB193 added the NULL check only to `gc_mark` and `gc_free` (142-146, 169-177). These still dereference REPR data unchecked: `copy_to` (118-123), the box functions (554-695), the delegates, `deserialize` (1640-1641), `change_type` on the current type (1764), `get_boxed_ref` (687), `MVM_p6opaque_get_bigint_offset` (2826-2834) and `offset_to_attr_idx` (2837-2840). The specialiser calls `get_bigint_offset` for any type it knows to be P6opaque (`optimize.c:1902-1903, 1944-1945`, checked). A Zig optional forces a choice at every site: copying the C exactly means `.?` panics, and adding checks changes behaviour. | Lines as cited (checked); stubs without REPR data exist (`kb-final-fixes.md:560-571`, checked); OB194-196 are still open (register 188-190, checked) | Probably closed by OB78, but a specialiser crash on an uncomposed type looks reachable (inferred) | all seven |

**OB80 is worse than the register says.** The hook calls `try_get_slot` on the specialiser thread (2035 and later, checked). A throw there probably ends the process with an oops rather than raising a catchable exception (readiness M1.7, inferred).

**Open entries elsewhere that touch the P6opaque body** (comprehension M4, codebase B1, checked). The author should rule them in or out of the rule-6 scope:
- OB67: `containers.c:208-216` reads the body without `MVM_p6opaque_real_data` (register 108, 315).
- OB81: one type has objects of two sizes after a repossession (register 122, 329).

#### B4. OB79 and OB80 reach beyond the register's text, and where they are fixed is a design decision

Raised by all seven reviewers.

**Walkers that stop at the first NULL class key.** The register names five in P6opaque.c (`cfix-open-bugs.md:120`, checked). There are more:

| Walker | Location | In register? |
| --- | --- | --- |
| `try_get_slot` | 62 | yes |
| `gc_mark_repr_data` | 209 | yes |
| `free_repr_data` | 224 | yes |
| `serialize_repr_data` | 1243 | yes |
| `change_type` | 1766-1770 | yes |
| `p6opaque_layout_differs` | `serialization.c:2715` | no |
| debug server | `debugserver.c:2325, 2340` | no |
| `dump_p6opaque` | 2867 | no |

All checked.

**Where OB80's NULL name also lands** (codebase M6, comprehension X3; checked):
- `check_shared_class_layout`: 1711, 1714-1715;
- `debugserver.c:2349`.

**Neither struct stores a class count** (`P6opaque.h:23-99`, checked). So a walk that uses a count instead of the NULL sentinel would change the frozen layout, which decision 4 forbids.

**Recommended resolution:**
- Refuse a NULL class key (1369) and a NULL name (1376) in the first pass of `deserialize_repr_data`, mirroring the check compose already makes (835-841).
- That fixes every walker, C and Zig, at once, and changes none of them.
- It also makes the sentinel unambiguous, which a Zig slice view over the name map needs.
- Fixing the walkers one by one instead would leave C walkers outside P6opaque.c broken.
- Counterpoint: `p6opaque_layout_differs` already tolerates NULL names (`serialization.c:2725`, checked), which argues for skipping them instead (comprehension M2). The author decides which behaviour is correct.

**Stale line numbers:**
- The register's OB116 lines say 2320-2350; the arm is now at 2342-2376.
- `kb-p6opaque.md` 5.2 gives 200, 215, 1194 and 1694; the walkers are now at 209, 224, 1243 and 1766-1777 (checked).

### Major

#### M1. The list of C readers of the frozen layouts is wrong (decision 4)

Raised by all seven reviewers.

**Listed but not readers:** CStruct.c and CPPStruct.c have their own name maps and never name P6opaque (grep, checked; `serialization.c:2699-2700`).

**Readers the list misses** (checked):
- `serialization.c:2704-2732`, `p6opaque_layout_differs` (the OB50 repossession check). It reads offsets, flattened STables and the name map.
- `serialization.c:2822-2905`, the exchange, which swaps REPR data between STables.
- `interp.c:6185-6315`, the `sp_p6o*` ops. Also `interp.c:6590` (`sp_add_I`) and `interp.c:6683` (`sp_bool_I`), which read a P6bigint at a fixed offset.
- `containers.c:202-216`.
- `disp/program.c:1061-1088, 3461-3475`.
- `reprconv.c:184-186`.
- `spesh/optimize.c:1902-1945, 2621-2622`.
- Through `&repr_data->storage_spec` (711): `nativecall.c`, `coerce.c`, `syscall.c` and `spesh/args.c`.
- The Zig tests `p6int_test.zig:1310/1325, 1457/1477` and `p6opaque_test.zig`.

**Correctly listed** (checked):
- `pea.c:147-429`;
- `deopt.c:172-204`;
- `debugserver.c:2318-2360, 2589-2615`;
- the JIT (`macro.expr:56-60`; `emit.dasc:96-97, 780-840, 985`);
- the header inlines (`P6opaque.h:104-135`).

**Dead declaration:** `types.h:148` declares `MVMP6opaqueBoxedTypeMap`, which has no definition (codebase, checked).

**Recommendation:** pin the layouts against all of these readers with `layout_probe.c` (`docs/zig-build.md:1350-1358`). No P6opaque probe exists yet (inventive, checked).

#### M2. "Frozen layout" has to include conventions, not only field order and sizes

Raised by comprehension, readiness, codebase and structural.

**Conventions the code relies on but the header does not document** (checked):
- the name map ends at a NULL `class_key` (`P6opaque.h:81-83`);
- `initialize_slots`, `gc_mark_slots` and `gc_cleanup_slots` end in -1 (1135-1137);
- the unbox and delegate slots use -1 for "none";
- `unbox_slots` has `MVM_REPR_MAX_COUNT` entries, and "no slot" is 0xFFFF, defined only in the .c (9, 732-737);
- `storage_spec` lives inside the REPR data and is handed out by pointer (708-713);
- P6opaque reads `MVMP6intREPRData` and `MVMP6numREPRData` itself (2762-2769, 2816, 2819).

**NULL versus allocated differs by path, and the difference is visible:**
- Compose leaves the arrays NULL when there are no attributes (950-955), leaves names NULL for a class with no attributes (1018-1021), and allocates `unbox_slots` only when needed (1083-1084).
- The reader always allocates at least one entry (`P6OMAX(...,1)`, 1391, 1404, 1474-1475, 1532-1536).
- `serialize_repr_data` writes a flag that depends on whether `auto_viv_values` is NULL (1208-1215).
- The hook and `get_attribute` branch on that NULL (2039, 332).

A Zig compose that always allocates would change the bytes of precompiled files (inferred). Zig's zero-length `Allocator.alloc` returns a pointer that did not come from MVM_malloc, which C `free_repr_data` would then free (inferred; VMArray avoids this, `docs/zig-build.md:1121-1134`, checked).

**Rule to state:** NULL exactly where the C has NULL, on each path, recorded in a table.

**Related:** the layout step is written five times (compose pass 1 at 897-898, compose pass 2 at 1093/1112, 1165-1175, 1312-1317, 1544-1573; only `attribute_storage_bytes` at 41-43 is shared). The Zig port should have one function for it (structural M3, checked).

#### M3. One name lookup, owned by one side

Raised by design, codebase, comprehension, readiness, structural, zoom-out and inventive.

**Who uses `try_get_slot` (59-75)** (checked):
- the hook, ten times (2035-2291);
- `get_attribute`, `bind_attribute`, `is_attribute_initialized`, `hint_for` and `attribute_as_atomic` (279, 407, 493, 511, 526);
- both offset exports (2729, 2753).

**The risk:** with the hook kept in C, the lookup exists twice, once in C and once in Zig. OB79 and OB80 change exactly this function, so their fixes would land twice. If the two copies ever disagree, specialised code uses a different offset from the interpreter: a silent wrong read (inferred).

**Recommendation:** export one lookup, for example `MVM_p6opaque_try_get_slot`. The other side calls it. Zig provides it in Zig builds, and C provides it in the control.

**Simpler fallback:** if the B4 reader refusal is taken, the walk stays trivial, so two copies become a smaller risk. The inventive lens accepts a copy on those terms.

#### M4. Where each exported function lives is not stated

Raised by design, structural, comprehension, zoom-out and readiness.

**The exports** (`P6opaque.h:102, 137-144`, checked):
- `MVMP6opaque_initialize`;
- `MVM_p6opaque_attr_offset` and `MVM_p6opaque_attr_offset_and_arg_type`;
- `MVM_p6opaque_box_keeps_value`;
- `MVM_p6opaque_get_bigint_offset`;
- `MVM_p6opaque_offset_to_attr_idx`;
- `MVM_P6opaque_at_pos`.

**Used only by the specialiser, and read only frozen fields:** `box_keeps_value`, `get_bigint_offset` and `offset_to_attr_idx`. These could stay in C with the hook.

**Run-time paths:** `attr_offset`, `attr_offset_and_arg_type` and `at_pos`.

**Requirements:** each export is defined in exactly one language per build. The brief needs one table, with one row per function in P6opaque.c, saying "stays C", "ported" or "both" (comprehension B3). Zoom-out alternative B keeps all five layout queries in the C file with the hook.

#### M5. The allocator decision needs two helpers named, and binds the later Zig-allocator step

Raised by all seven reviewers.

**What `moar.mvm_allocator` covers:** alloc, remap and free only (`src/zig/moar.zig:344-382`, checked).

**What P6opaque also needs** (checked):
- `MVM_calloc`: 947, 952-953, 956, 1387, 1605;
- `MVM_free_at_safepoint`: 1631. Its Zig port `moar.freeAtSafepoint` (`src/zig/moar.zig:324-342`) sits outside the allocator.

**Memory crosses the language and slot boundary** (checked):
- compose allocates the tables, and `gc_free_repr_data` frees them (221-249);
- the serialization exchange swaps REPR-data blocks between STables;
- the replaced body is allocated in one place and freed by C `MVM_free` (182) or at a safepoint (1631).

**Recommendation:**
- Use the raw calls that ignore length, as VMArray does.
- Name calloc and the safepoint free as two helpers beside the allocator.
- Record that the per-slot table is valid only under the MVM_malloc allocator, and is retired before the Zig-allocator step.
- The Zig-allocator step can cover only blocks that never leave Zig. Replaced bodies and exchanged REPR data must stay MVM_malloc-backed.

**Open ruling:** `gc_free_repr_data` does not clear `st->REPR_data` (245-249), while P6int and P6num do (`docs/zig-build.md:1176-1179`, checked). The author rules which behaviour the Zig keeps (inventive M6).

#### M6. ASan is nearly blind to this port, and the evidence plan needs other instruments

Raised by design, zoom-out, readiness and inventive.

**Why ASan misses it:**
- The Zig object is not instrumented (`docs/zig-build.md:1411-1416`, checked).
- Object bodies live in the nursery and generation-2 pages, which ASan does not watch (`docs/zig-build.md:1421-1430`, checked).
- The main risk of this port, a wrong offset inside a body, is therefore invisible to ASan. Valgrind sees it only in malloc'd blocks.

**Recommendation: one instrument per side.**
- ASan with LeakSanitizer on the same-commit C control, where the C fixes are.
- A `-Doptimize=safe -Dstrip=false` Zig build for the unit tests, the differential programs and the suites.
- Valgrind in the container on a bounded set: the KB rows, the nqp suite and the P6opaque differential programs.
- Optionally, one Zig body accessor that bounds every access by `st->size` (zoom-out M5).
- A safe build panics where the C reads silently, so it is for detection only, never for the byte comparison.

#### M7. Hot paths bypass the Zig slots, so the evidence needs specialiser-off and blocking runs

Raised by inventive, codebase and design.

**Why:**
- With the specialiser on, hot attribute access never calls the REPR. The hook rewrites accesses into `sp_p6o*` ops (2028-2306), which read the body directly (`interp.c:6185-6315`). Both checked.
- In both the control and the Zig build the hook is C. So the C-to-Zig seam is exercised only inside the Zig build.

**Recommended runs:**
- the differential and the spectest with `MVM_SPESH_DISABLE=1`;
- the same with `MVM_SPESH_BLOCKING=1 MVM_SPESH_NODELAY=1`, because the docs record a spesh timing race (`docs/zig-build.md:295-296`, checked);
- the JIT both off and on.

**Free control:** the spesh census becomes a direct test of the Zig compose and reader, because the same C hook reads the REPR data Zig built. Any wrong offset shows up as a different rewrite (inventive M5, structural M6). Keep it in the plan.

**Debuggability:** record in every evidence run which slots are C, for example a `dumpOps` tsv per build (codebase M8).

#### M8. The serialization and repossession contracts the Zig reader must copy read for read

Raised by design, readiness, structural, inventive and codebase.

**Behaviour to match** (all checked):
- The reader reads every row twice and rewinds to the row start (1385). The first pass allocates nothing and throws first (1299-1382).
- Temporary roots are pushed for auto-viv values and class keys, and popped after the last read (1402-1418, 1465-1471, 1493).
- Refusals free through `free_repr_data` before throwing (1499-1528).
- Types are marked as used only after the last refusal (1582-1587).
- `st->size == 0` means the read-aside STable of a repossession: the size is compared only when non-zero (1332-1336) and set only when zero (1589-1590). `serialization.c:2884-2893, 2962-2966` relies on this.
- `serialize_repr_data` clears the gen2 default before its throw (1193).
- The writer pads the box-target list with (0,0) pairs (1233-1236), and the reader skips them (1431-1455). Both are part of the format.
- `gc_mark` and `gc_free` return early on NULL REPR data (OB193), but `gc_free` still frees the replaced body (142-146, 169-182).
- `change_type`'s initialize rule (1795-1802).
- Compose ends the process with `MVM_oops` if the protocol changes between its passes (1036-1038, 1124-1127).

**Why "read for read":** a port that reads in a different order, or only once, changes what it demands, roots and leaks. The byte-identical gate may not show it.

**The GC oracle adds an ordering rule:** the Zig `gc_mark` and `gc_mark_repr_data` must add to the worklist in the C's exact order (150-160, 193-217, checked).

**Correction to the concept:** "the serialization/repossession paths changed by the latest bug fixes" does not describe the latest commits. OB141 (`4be770a1f`) and OB198 (`a8fae9b6d`) are in sc.c, and OB197 is MVMHash's reader (register 371, 398-399, checked). The recent P6opaque.c changes are:
- OB193 (`091b13ef5`);
- m1 (`abb82e56f`, 1582-1587);
- P9;
- OB52 (1599-1626);
- OB78's emptied slots.

#### M9. Some evidence items are undefined or have no tool yet

Raised by comprehension, readiness, zoom-out, codebase and structural.

**Exists** (checked):
- The control is `-Dzig-reprs=VMArray,P6int,P6num,P6str` (`docs/zig-build.md:805-810, 1359-1361`).
- `p6opaque_test.zig` (about 2,000 lines, about 30 tests) reaches the REPR through `MVM_repr_get_by_id` (32-34), so it runs unchanged against either language. Its header saying "C in every selection" (1-5) needs rewording, as does `docs/zig-build.md:1207`.
- Other ready tools:
  - `ob-repro/KB3-p6opaque`;
  - the KB2 `layout` rows;
  - `tools/bench/gc/oracle.sh` and `ab.sh`;
  - `spesh-census.py`;
  - `p6-serial.nqp`;
  - `p6-box-bench.nqp`, whose `attr_*` kinds go through P6opaque.

**Missing** (checked):
- a `--programs=p6opaque` set in `tools/bench/repr/diff.sh` (only `vmarray` and `p6`, 221-232);
- a `p6opaque_vtable_c.tsv`;
- a P6opaque layout probe.

**Undefined in the concept:**
- Which "oracle" is meant: the `-Dgc-debug=1` collector oracle (`p6-oracle.md:8-10`), the KB rows, or the unit tests.
- The length of a "bounded hunt".
- Whether the Perl build is part of the gate.

**Worth adding:**
- **Serialization cross-read:** files written by the C build and read by the Zig build, and the reverse.
- **Whole-system check:** nqp's `.moarvm` files byte-identical, as in the P6 plan's Outcome.
- **REPR-data differential unit test:** feed one protocol and one row to both C and Zig compose and readers, and compare `MVMP6opaqueREPRData` field by field (structural M6, design A2).
- **Cost:** lead with instruction counts. The P6 campaign measured 2-11% wall-time differences from code placement alone, with equal instruction counts (zoom-out M5).
- **Collector phase:** measure it on its own, because P6opaque's `gc_mark` runs for most objects in every collection (design A5).

#### M10. Specialised code reads at fixed offsets even when an object's body was replaced

Open question, low to medium confidence, inferred. Raised by codebase M7 and design.

- `get_bigint_offset` (2826-2834) ignores `is_mixin_type`.
- `sp_add_I` and `sp_bool_I` read `obj + offset` without following `body.replaced` (`interp.c:6590-6593, 6683-6685`, checked).
- The hook's arms for types that are not mixins (2069-2071, 2196-2197) assume there is no replaced body.
- But `deserialize` gives a replaced body to any object whose `header.size != st->size` (1643-1645, checked). That is OB81's state.
- It may be harmless for an immutable Int. It needs a ruling, not an assumption.

#### M11. The departure from precedent has no stated reason

Raised by comprehension M7 and design.

- VMArray and the P6 family both ported their spesh hooks (`vmarray/spesh.zig:1-6, 40`; `P6int.zig:18-20`, checked).
- P6opaque would be the first REPR split across two languages.
- The brief should say why the hook stays in C. The "Adding the next REPR" section of the docs (`docs/zig-build.md:1318-1362`) needs a subsection for a split REPR.

### Nits

- **N1. Line counts.** P6opaque.c has 2,980 lines and P6opaque.h has 144 (checked). Without the hook (about 664 lines) and the `DEBUG_HELPERS` dump (135), the port proper is about 2,180 lines (codebase N6).
- **N2. Unused macros.** `MAX` and `REFVAR_VM_HASH_STR_VAR` (3-8) are unused; `P6OMAX` is used. Leave the unused two out of the port (checked).
- **N3. Format strings in the hook.** `%ld` is used for an `MVMint64` (2490, 2546), which is wrong on LLP64 platforms. 2604 passes an argument with no matching format directive (checked). The hook stays C, but rule 6 applies.
- **N4. Debug server count.** `debugserver.c:2322-2326` counts attributes in an `MVMint16`, while a type may have 32,768 (55) (checked; the effect is inferred).
- **N5. Deopt.** `deopt.c:185-200` has no `BP_UINT64` case and panics (structural, checked; not run).
- **N6. Multidim slots.** Four slots are `MVM_REPR_DEFAULT_*_NO_MULTIDIM` (2669-2672), and `ass_funcs.get_value_storage_spec` is NULL (2684). The Zig declaration must name both. Note that `dumpOps` prints "own" for any non-default function, so the recorded table test cannot tell a right one from a wrong one (`repr.zig:383-391`, checked).
- **N7. Last box target wins.** With two box targets of one REPR, `unbox_slots[P6int]` keeps the one compose writes last (1085), and `get_boxed_ref` (688) does not check the id (checked).
- **N8. Zig mechanics.**
  - The 16-bit narrowings in the reader (1389, 1458, 1480, 1489-1490) should be `@truncate`, not `@intCast`.
  - `get_uint` stores into `->i64` (303).
  - translate-c turns header inlines into out-of-line calls (`docs/zig-build.md:511-518`), so write `realData` as a Zig inline.
  - compose sizes `MVMint16` lists with `sizeof(MVMuint16)` (957-959).
- **N9. Repetition.** The box functions and the twelve delegate functions repeat one pattern, so the house rule of generating them with comptime applies (zoom-out N6). `kb-p6opaque.md` 5.1 also lists two read-only candidates to re-check now that the OB50 fix is in (zoom-out N3).
- **N10. Scope and wording.**
  - "MVMCode is ported after that" lies outside this campaign's success criteria.
  - Pin the roast commit used at campaign start in the record. This is consistent with the always-latest-roast rule; earlier evidence used `9d4a9873c`.
  - The earlier brief's claim that the int64 path of `attribute_as_atomic` is unreachable is wrong. It is reachable through `MVM_nativeref_as_atomic_attribute_i` (`NativeRef.c:764-769`, zoom-out N5, checked).

### What holds up

- **One campaign is the right size.** VMArray.c (1,960 lines, checked) was ported in one campaign, hook included.
- **The hook is a clean cut in terms of calls.** `spesh` reads REPR data fields, `st->size`, `mode_flags` and `is_mixin_type`, and writes nothing back. There is no file-static data. The only helper it shares with the rest is `try_get_slot` (1999-2629, checked).
- **Freezing the layouts is required.** The JIT hard-codes `body.replaced` ("set into stone", `P6opaque.h:104-112`), and PEA, deopt, the interpreter and the repossession comparison read the structs directly (checked).
- **One MVM_malloc-backed allocator is correct.** Every allocation in the C uses the MVM_malloc family (checked). C frees what P6opaque allocates, and the serialization exchange moves blocks between STables. Decisions 3 and 4 together are what make a C hook reading Zig-built data sound, and what would make mixed slots sound.
- **The table builder already fits.** `repr.Ops` accepts C function pointers per slot and checks their signatures. It already provides for P6opaque's NULL `get_value_storage_spec` (`repr.zig:18-38`, checked).
- **The reader ports cleanly.** The two-pass `deserialize_repr_data` maps directly onto Zig error unions (1275-1287, checked).
- **The concept's descriptions of OB79, OB80 and OB116 match the code**, apart from B4 and X5. OB79: 1463-1471, 62. OB80: 1476-1478, 66; compose now refuses a NULL name at 835-841. OB116: "would read signed" is confirmed at `interp.c:6365`. All three are open (register 327, 328, 367, checked).
- **Rule 6 and the same-commit control are established practice.** OB22, OB43 and OB62-OB71 were fixed in shared C first (register 270-319), and the P6 family did the same (`docs/zig-build.md:1149-1155`, checked). Earlier P6opaque fixes are closed: OB82, OB110 and OB193 (register 330, 361, 394, checked).
- **The selection switch and the control convention work unchanged for a fifth REPR** (`zigimpl.zig:114-151`; `root.zig:47-52`, checked).
- **No speed bar, plus a dive into any slowdown,** fits the P6 precedent, where a benchmark miss was explained and then accepted.

---

## Goals vs. Non-Goals

**Goals (as the concept and the review leave them):**
- Port P6opaque's table functions, the REPR-data serializer and reader, the GC hooks, compose, `change_type` and the run-time exports to Zig, behind the existing `-Dzig-reprs` switch.
- Keep the specialiser hook in C behind one exported symbol.
- Keep `MVMP6opaqueREPRData`, `MVMP6opaqueNameMap` and the body layout frozen, including:
  - the sentinels;
  - which fields are NULL on which path;
  - the -1 terminators;
  - the storage spec handed out by pointer.
- Before any port code, fix in C, and then mirror in Zig, every bug the author rules a bug: OB79, OB80, OB116 and the new candidates X1-X11.
- Gate on the whole port against the same-commit control (`VMArray,P6int,P6num,P6str`). The evidence is:
  - byte-identical differential and oracle outputs, with spesh both on and off;
  - the spectest with the latest roast;
  - full cleanup;
  - ASan on the control;
  - a safe build and valgrind on the head.

**Non-goals:**
- Porting the specialiser hook in this campaign.
- Changing any layout, or adding a class count to the name map.
- A Zig-specific allocator. That is the next step, measured Zig against Zig, and only for blocks that never leave Zig.
- MVMCode.
- A speed bar.
- New upstream PRs. The user's 2026-12-07 hold stands; C fixes stay on the branch.
- Building the per-slot table up front (recommended; the author's ruling).

---

## Alternatives Weighed

| Alternative | For | Against | Lenses |
| --- | --- | --- | --- |
| **A. Split the hook into `P6opaque_spesh.c`** (always compiled), and use the existing drop-the-C-file switch | No guards, no new build grammar, no per-REPR define. Porting the hook later is a one-line change. | Large C code move. One new export. The `DEBUG_HELPERS` dump has to move or be dropped. | zoom-out, readiness, structural, inventive, comprehension |
| **B. The author's form:** guards inside P6opaque.c | Keeps the file whole | Needs a new line form, a per-REPR define in `config.h.in`, `build/zig/config.zig` and `Configure.pl`, both parsers changed, tests in `sources.zig`, and consistency with `-Dconfig-h` | readiness (route b), codebase M1 |
| **C. Keep the five layout queries in the C file with the hook** (`attr_offset`, `attr_offset_and_arg_type`, `box_keeps_value`, `get_bigint_offset`, `offset_to_attr_idx`) | Zig owns only the REPR table, `initialize` and `at_pos`. Fewer cross-language exports. | `attr_offset*` are run-time paths, so they would stay C on a hot path | zoom-out B |
| **D. Per-slot table now, one slot at a time** | Finest granularity | Slots share state and callees, and `type_object_for` and the exports corrupt the measurement. About 45 C functions would need unstatic-ing. | (rejected by all lenses that discuss it) |
| **E. Per-slot table, deferred, by slot group, compile-time, diagnostic only** | Costs nothing until a hunt needs it. About 4-6 groups means about 2 builds per bisection. | A rename block in C to maintain. Drifts unless one test exercises it. | design A1, zoom-out C, inventive B2 |
| **F. A per-slot table filled at run time from the C table** | Quick to bisect | Needs a mutable table, and has the same `type_object_for` and export problems | inventive |
| **G. An in-process REPR-data differential before, or instead of, the per-slot table** | Catches layout drift without a spectest run. Links export-free Zig beside libmoar (`docs/zig-build.md:733, 1331-1334`). | A new test harness | design A2, structural M6 |
| **H. OB79/OB80 fixed by a refusal in the reader** (vs fixing every walker) | One fix covers all eight walkers in C and Zig, keeps the layout, and makes the Zig slice view sound | A refusal instead of tolerance, which is an author ruling (`serialization.c:2725` tolerates NULL names) | design, codebase, comprehension, readiness, structural, inventive |
| **I. OB116 and X4 fixed by refusing the uint box slot in the reader** unless the type boxes `UINT64` (vs deleting the arms, or making them unsigned) | Makes the arms truly dead for both compose and files | It is a reader behaviour change | design, comprehension, readiness |

---

## Key Decisions & Staging for Next Steps

### Rulings needed from the author before any code

1. **The cut:** split the file (alternative A), or keep the guard form (B)? If B, name the macro and who defines it in each of the three builds (zig with a selection, zig with `-Dzig-reprs=false` or `-Dzig-impl=false`, and Perl).
2. **The per-slot table:** deferred and grouped (E), or built now? If built now: its option name, the C symbol names, `type_object_for` always Zig, and exports moving with their groups.
3. **The name lookup:** one owner, exported (M3), or two copies accepted once the B4 refusal is in?
4. **Exports:** which stay C with the hook, and which go to Zig (M4). Also whether the `DEBUG_HELPERS` dump stays C, moves or is dropped.
5. **OB79/OB80:** refuse at read time or skip, and the message texts (B4).
6. **OB116 and X4:** delete the arms, make them unsigned, or refuse the slot in the reader (alternative I).
7. **New candidates X1-X11** (B3): is each a bug? Add them to the register with OB numbers. Rule OB67 and OB81 in or out of scope.
8. **NULL REPR data:** the invariant for each hook. Copy the C site by site, or check everywhere, which changes behaviour and needs a ruling (X11).
9. **The NULL-versus-allocated table per field and path** (M2), and whether `gc_free_repr_data` clears `st->REPR_data` (M5).
10. **M10** (fixed-offset reads with a replaced body): a bug, or harmless?

### Suggested staging (readiness, refined by the other lenses)

- **Stage 0: author rulings.** Items 1-10 above. Nothing else blocks on them, except Stage 1 can start without them.
- **Stage 1: C baseline before any change.**
  - `p6opaque_vtable_c.tsv`;
  - a `--programs=p6opaque` set in `diff.sh`, with differential and serial programs;
  - a P6opaque spesh census;
  - layout probes for the body, `MVMP6opaqueREPRData` and `MVMP6opaqueNameMap`.

  Show each is repeatable on the C build. This needs no ruling and can start now.
- **Stage 2: C fixes under rule 6.** One commit per root cause. Each gets a unit test in `p6opaque_test.zig` that fails before its fix, plus a KB3 row. Then re-run the KB2 and KB3 rows and the suites on C. Bump the control to that commit.
- **Stage 3: the cut.**
  - The hook made extern, and the file split if A is chosen (exports +1 in every selection; update the docs count).
  - Then the `[zig-reprs]` line and the `root.zig` import.
  - Reword `p6opaque_test.zig:1-5` and `docs/zig-build.md:1207`.
- **Stage 4: the Zig port.**
  - `src/zig/6model/reprs/P6opaque.zig` holds the allocator line, the table, `initialize`, the exports, and the interface contracts of M8 in its header comment.
  - An export-free `p6opaque/` directory, along the structural map: `layout`, `namemap`, `mark`, `attrs`, `box`, `compose`, `serial`, `mixin`, `delegate`.
  - One layout-step function (M2).
  - Unit tests in all three selections, plus `-Doptimize=safe`.
  - Add the REPR-data differential unit test (alternative G).
- **Stage 5: evidence against the control.**
  - `diff.sh`, with spesh on, off and blocking, and the JIT on and off;
  - the serialization cross-read in both directions, the KB2 `layout` rows and the whole-system `.moarvm` comparison;
  - the GC oracle;
  - exports;
  - the suites and the spectest with the latest roast, the commit recorded;
  - full cleanup and stress;
  - ASan with LSan on the control, and the safe build plus valgrind on the head;
  - cost, by instruction counts first, and the collector phase on its own.
- **Stage 6, only if Stage 5's gate fails and a bounded hunt does not find the cause:** the grouped, compile-time per-slot table (alternative E), with its "all groups C equals the C table" test.
- **After the campaign:** retire the per-slot table, if built, before the Zig-allocator step. That step excludes replaced bodies and exchanged REPR data. MVMCode comes after it.

### Corrections the next version of the brief should carry

- Remove CStruct.c and CPPStruct.c from the C readers, and add the readers listed in M1.
- Restate "the serialization/repossession paths changed by the latest bug fixes" as OB193, m1, P9, OB52 and OB78. OB141, OB197 and OB198 are in sc.c and MVMHash.
- Update OB116's lines to 2342-2376, and OB79's walker list to eight walkers (B4).
- Restate the ASan evidence item as the M6 split: ASan on the control, the safe build and valgrind on the head.
