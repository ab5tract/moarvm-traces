# The last wave: OB182, OB183 (and its siblings), OB188

Campaign "the other known bugs", branch `zig-known-bugs`, start `c27b02cdc`. Owner's ruling of 2026-12-09
("yes; yes") for OB182 and OB183; OB188 a check (its row: "checked in the OB182/OB183 wave"). Zig 0.17.1,
gcc and perl of the host. Outputs in `kb-last-wave-raw/` (home replaced by `<home>`); prefixes under
`<MoarVM>/.superpowers/pb/kbw2-*` (and the Perl build export `kbw2-perl/`).

| Item | Commit | Test that failed before | After |
|---|---|---|---|
| OB182 | `0602263cd` coerce_us prints its value as unsigned (OB182) | repr-test "coerce_u_s gives the unsigned decimal form" (181 pass, 1 fail: "-1" for 2**64-1) [ran]; `probes/ob182-coerce-us.nqp`: 200,000 of 200,000 rounds wrong, all four settings, three prefixes [ran] | the unit test passes in three selections; 0 wrong rounds everywhere [ran] |
| OB183 | `ee7efb9a4` VMArray's spesh hook rewrites elems only on a concrete object (OB183) | the review's `elems-typeobj-hot.nqp`: 949 refusals then 199,051 zeros under blocking, nojit and expr [ran] | 200,000 refusals in every setting on every prefix; a concrete array keeps `sp_get_i64` [ran] |
| OB183's siblings | `1d24998c6` The P6 family lowers an unbox only of a concrete object (OB183's siblings) | `probes/unbox-typeobj-hot.nqp`, 8 ops: 896 or 948 refusals, then 0, 4.2439915884e-314, or a null string (exit 1) [ran] | 200,000 refusals for every op, setting and prefix; a boxed value keeps its `sp_get_*` [ran] |
| OB188 | `619ec4a51` An inlined member's bind refuses a value that is no struct (OB188) | `ob188/run-ob188.sh` bind: SIGSEGV (exit 139) on C and Zig, AddressSanitizer "unknown-crash" READ at nativecall.c:1588 [ran]; gcc: 17 unique warnings [ran] | "bind refused: Internal error: an inlined member of a P6str" on all three; gcc: 8, the list of upstream's merge base [ran] |

Prefixes (built by `pb-base-raw/build.sh` at `619ec4a51`, `PB_BUILD_MAX_LOAD=12`, rows in
`.superpowers/pb/builds/builds.tsv`): `kbw2-c4` (`-Dzig-reprs=false`, 55 s), `kbw2-zz` (default, 45 s),
`kbw2-a4` (`-Dzig-reprs=false -Dasan=true`, 139 s). The before prefixes are earlier builds of the code of
`c27b02cdc`: `kbo-c4` and `kbo-a4` (`b40c6b0e6`; the two commits after it change only build files) and
`kb7-zz` (`14690dead`).

## OB182. `MVM_coerce_u_s` printed unsigned values as signed

`src/core/coerce.c` converted with `i64toa_jeaiii`, which writes a '-' and the magnitude for a value whose top
bit is set. `u64toa_jeaiii` (the same file, line 108) is the unsigned function that the signed one calls after
its sign; it writes the digits only and no terminator. The buffer was already sized for it: `mag[]` of the
value's top bit (65 entries, 20 for bit 64, the length of 2**64-1) plus one. The refusal (never reached: the
length is never negative) now prints with `PRIu64`.

Every unsigned-to-string path calls this function [read]: the interpreter's `coerce_us` (interp.c:5242), the
lego JIT's (graph.c:132, `op_to_func`), the expression JIT's template (core_templates.expr:2967), the
specialiser's translation of a uint dispatch value outcome into a str register (OB32's, disp.c:1166, emits
`coerce_us`) and an exception's line annotation (exceptions.c:614). No Zig twin.

The unit test is in `src/zig/6model/test/reprconv_test.zig` (repr-test, a booted VM): 2**64-1, 2**63,
2**63-1, 0, 5, 12345678 and 123456789, twice (the second round of the small values reads the int cache).
Before the change (coerce.c line 199 set back, the test added): `unit-ob182-before/test-default.log`,
"repr-test 181 pass, 1 fail (182 total)", expected `18446744073709551615`, found `-1`.

`probes/ob182-coerce-us.nqp`: the four values through `nqp::coerce_us` in a routine called 200,000 times,
under nospesh, blocking, nojit and expr (`run-probe.sh`). Before (`probes-before.txt`): `[-1
-9223372036854775808 0 5]`, every round wrong, on `kbo-c4`, `kb7-zz`, `kbo-a4`. After
(`probes-after.txt`): `[18446744073709551615 9223372036854775808 0 5]`, 0 wrong, on `kbw2-c4`, `kbw2-zz`,
`kbw2-a4`.

The review's `ob32-contexts.nqp` (OB32's uint outcome into five register kinds) prints `-1` for every kind,
before and after, num included: under these settings it does not deliver a uint into a str register, so the
specialiser's `coerce_us` translation is covered only by reading, not by a run.

## OB183. VMArray's `elems` rewrite, and the same omission in the P6 family

### VMArray

The hook (VMArray.c `spesh`, case `MVM_OP_elems`) rewrote `elems` on any object of a known VMArray type into
`sp_get_i64 target, obj, 24`. The specialiser reaches it with only `MVM_SPESH_FACT_KNOWN_TYPE`
(`optimize_repr_op`), and a type object logged by the specialiser gets a type guard with the facts `KnTyp
TyObj` (`probes-before.txt`, "spesh log: elems_of on a type object"), so the rewrite read past the type
object. It now asks `MVM_spesh_get_and_use_facts(...)->flags & MVM_SPESH_FACT_CONCRETE` first, as CPointer's
`unbox_i` and P6opaque's attribute rewrites do, and leaves `elems` alone otherwise; the JIT then calls
`MVM_repr_elems` ("JIT: not devirtualized (type unknown)"), which refuses with the interpreter's text since
OB23. The Zig twin (`vmarray/spesh.zig`) does the same; its line references into VMArray.c follow the six
new lines.

Results (`run-probe.sh`, four settings, 200,000 calls):

| Probe | Before (`kbo-c4`, `kb7-zz`, `kbo-a4`) | After (`kbw2-c4`, `kbw2-zz`, `kbw2-a4`) |
|---|---|---|
| `elems-typeobj-hot.nqp` (the review's) | nospesh: 200,000 refusals; blocking, nojit, expr: 949 refusals, 199,051 returns of 0 | 200,000 refusals in all four |
| `elems-concrete-hot.nqp` | total 600000 of 600000 | the same |
| spesh log, `elems_of` on a concrete array (`spesh-check.sh`) | `sp_get_i64 r1(1), r0(2), litui16(24)  # [000] specialized from elems on VMArray`, facts `KnTyp Concr` | the same line |
| spesh log, `elems_of` on a type object | the same `sp_get_i64`, facts `KnTyp TyObj` | `elems r1(1), r0(2)  # [000] JIT: not devirtualized (type unknown)` |

### Siblings

Every REPR spesh hook was read for a rewrite that reads an object's body without the concreteness fact:

| Hook | Rewrites | Concreteness checked | Finding |
|---|---|---|---|
| VMArray | `create`, `elems` | `elems`: no | OB183, fixed |
| P6int | `box_i`, `box_u`; `unbox_i`, `decont_i`, `unbox_u`, `decont_u` into `sp_get_{i,u}{64,32,16,8}` | unbox and decont: no | same omission, fixed |
| P6num | `box_n`; `unbox_n`, `decont_n` into `sp_get_n` (64 bits) | no | same omission, fixed |
| P6str | `box_s`; `unbox_s`, `decont_s` into `sp_get_s` | no | same omission, fixed |
| CPointer | `unbox_i` into `sp_get_i64` | yes | none |
| P6opaque | `create`, the attribute ops, `box_*`, `unbox_*`/`decont_*` of a P6bigint slot | yes (`obj_facts`, `facts`) | none |
| CStruct | `getattr_i`, `getattrs_i`, `bindattr_i`, `bindattrs_i` | yes | none |
| MVMHash | `create` | (allocates) | none |
| NativeRef | nothing (returns early) | - | none |
| MultiDimArray, CArray, CPPStruct, CUnion, others | no spesh hook | - | none |

The JIT's devirtualisation (graph.c, `consume_reprop`) asks for `MVM_SPESH_FACT_CONCRETE` itself. The P6
family's C hooks now ask for the fact after their own conditions (the width); the Zig twins share one rewrite,
`shared.lowerToDirectRead` (P6int, P6num and P6str call it after their own conditions), which asks the same
before it changes the instruction.

`probes/unbox-typeobj-hot.nqp` (`KBW_OP` names the op; a 64-bit P6int type, unsigned for the `_u` ops, a
64-bit P6num type, a P6str type), 200,000 calls on the type object, four settings:

| Op | Before, blocking/nojit/expr (all three prefixes) | After (all three prefixes, all settings) |
|---|---|---|
| `unbox_i`, `unbox_u` | 896 refusals, 199,104 returns of 0 | 200,000 refusals |
| `decont_i`, `decont_u` | 948 refusals, 199,052 returns of 0 | 200,000 refusals |
| `unbox_n` | 896 refusals, 199,104 returns of 4.2439915884e-314 | 200,000 refusals |
| `decont_n` | 948 refusals, 199,052 returns of 4.2439915884e-314 | 200,000 refusals |
| `unbox_s`, `decont_s` | exit 1: "concatenate requires a concrete string, but got null" | 200,000 refusals |

Under nospesh every op refused 200,000 times before and after. AddressSanitizer reported nothing before: the
read stays inside the nursery. With `KBW_CONCRETE=1` (a boxed value) all 96 runs before and all 96 after
returned 7 every time, and the spesh log of each op's routine shows the same `sp_get_*` line before and
after ("<op> from a"; facts `KnTyp Concr`); on the type object the op stays (`unbox_i r2(1), r1(2)`;
the decont ops "JIT: not devirtualized (type unknown)").

## OB188. `native_struct_parts`'s return

Read: `MVM_nativecall_inlined_get` and `MVM_nativecall_inlined_bind` are called only from `get_attribute`
and `bind_attribute` of CStruct (591, 703), CPPStruct (578, 690) and CUnion (473, 604), each with its own
STable after refusing one without REPR data ("<REPR>: must compose before using get_attribute"). No JIT,
specialiser or other path calls them (`grep` of src/jit, src/spesh, src/zig). So for the outer object the 0
return is unreachable; both calls now check it and `MVM_oops` ("Internal error: an inlined get on a %s
without its REPR data", "... bind ...").

The third call, on the value in the bind's struct branch, is reachable from a damaged row. The reader
(`MVM_nativecall_deserialize_struct_repr_data`) takes an inlined member of kind CArray (2) whose member type
is of another REPR: it counts it as an inlined array whose type has no element size and reads no tail, and
does not compare the kind with the type's REPR. The bind then checks only that the value has the member
type's REPR, is concrete and has its STable, and a member type that is not a CArray goes to the struct
branch. Reproduction (`ob188/`): `struct-row.py` (a copy of KB4's with one mode, `inlined-array-string`)
turns KB4's `KBStructA` string member `$!c` (location 4, kind string) into 10 (kind CArray, inlined), its
type staying `str` (a P6str); `use-inlined.nqp` binds `nqp::box_s('x', str)` to it (`KBW_WHAT=bind`) or reads
it (`get`). Before: the get refuses with "Internal error: an inlined member of a P6str" (the default case of
`make_inlined_view`); the bind dies, SIGSEGV on `kbo-c4` and `kb7-zz` (no core: `ulimit -c 0`), and on
`kbo-a4` "AddressSanitizer: unknown-crash ... READ of size 18446744071568237608" in `__asan_memmove` from
`MVM_nativecall_inlined_bind` nativecall.c:1588 (an uninitialised size and pointer; the size differs between
runs: 18446744073185141800, 2**64-524409816, in a first run by hand, which the commit message quotes). After: the bind refuses
with the get's text, "Internal error: an inlined member of a P6str", on all three prefixes. Nothing else
changes; whether the reader should refuse such a row (the kind against the member type's REPR) is a
question for the owner.

gcc, the Perl build path (`perl-build.sh`, a copy of Task 7's with its own root `kbw2-perl`; `git archive`
of `619ec4a51`, plain `Configure.pl`, `make -j12`): exit 0, 13 s (`perl/builds.tsv`). Unique warnings (file
and message, Task 7's method): 8 (`perl/c-wave.warnings`), identical to upstream's merge base
(`kb-task7-raw/perl/builds/upstream-c.warnings`); against Task 7's `c-fixed` the 8 `-Wmaybe-uninitialized`
of nativecall.c and the `-Wsign-compare` of serialization.c are gone (`perl/c-fixed-vs-c-wave.diff`).

The two `-Wsign-compare` (serialization.c, `stub_stable` and `deserialize_stable`): `(MVMuint32)(i + 1) <
reader->root.num_stables` compared an unsigned with the `MVMint32` count, which the comparison converted to
unsigned; the count is now cast to `MVMuint32` explicitly, the same comparison (as line 3708 writes it).

## Runs at `619ec4a51`

| Run | Result |
|---|---|
| Unit tests (`kb-task7-raw/unit.sh`, `unit/`; three selections, load limit 6) | exit 0 in each: "93/93 steps succeeded; 360/372 tests passed (12 skipped)"; repr-test 182 pass (182 total), gc-test 62 pass 5 skip, shim-test 13, hash-str-test 103 pass 7 skip [ran] |
| KB5 rows (`kb-spesh-raw/fix/rows.sh`, `rows/`) | nqp 200 rows (`kbw2-c4`, `kbw2-zz`), Raku 36, AddressSanitizer nqp 100 and Raku 18 (`kbw2-a4`): each identical, prefix aside, to `kb-spesh-raw/fix/after/` [ran] |
| KB3 rows (the same script) | nqp 258 rows, Raku 26: identical, prefix aside, to `kb-spesh-raw/fix/after/kb3/` [ran] |
| KB4 rows (`KB4_ONLY=rows`, `kb4/`) | 28 rows on `kbw2-c4` and 28 on `kbw2-a4` (kba-zz's nqp, `detect_leaks=0:allocator_may_return_null=1`): identical, prefix aside, to `kb-small-raw/followup/kb4/` [ran] |
| nqp suite (`maketest-driver.sh`, a copy of `pb-maketest-driver.sh` with the load limit `KBW_MAX_LOAD`=6; `suites/`) | `kbw2-zz`: Files=150, Tests=13746, Result: PASS; the verdict list equals `kb-spesh-raw/fix/suites/nqp-kbj-zz.list` [ran] |
| Rakudo `make test` | `kbw2-zz`: Files=600, Tests=11182, FAIL: only `t/04-nativecall/02-simple-args.t` 17-18 (OB15a); the verdict list equals `kb-spesh-raw/fix/suites/rakudo-kbj-zz.list`; TODO passed in `xx-fixed-in-rakuast.rakutest` 71-72, as before [ran] |

The probe runner (`probes/run-probe.sh`) and `spesh-check.sh` run without a systemd scope, with `ulimit -c 0`
and `ulimit -v 8000000` (not for an AddressSanitizer prefix); `after.sh` ran every step, one at a time.

## Unsure

- OB32's translation of a uint value outcome into a str register is not exercised by a run (see OB182).
- The P6 family's lowering now needs the concreteness fact. Where the specialiser knows a P6int, P6num or P6str
  type without knowing the object concrete, the op stays an interpreter op: the suites and rows show no change,
  and the probes' boxed values keep the rewrite, but no benchmark was run.
- OB188: the refusal's text says "Internal error" for what is a damaged file; the reader's acceptance of the
  row is not changed.

## OB188, the reader

Owner's ruling of 2026-12-10: "yes on OB188" (the reader refuses the row). Outputs in
`kb-last-wave-raw/ob188-reader/` (home replaced by `<home>`, the checkout by `<MoarVM>`); `after.sh` there ran
every step, one at a time, with `ulimit -c 0`.

| Item | Commit | Test that failed before | After |
|---|---|---|---|
| OB188, the reader | `a99a98ddc` The struct readers refuse an inlined member of another REPR (OB188) | repr-test "an inlined member whose type is not of its kind's REPR is refused (OB188)": 182 pass, 1 fail (183 total); its first case, kind CArray with a P6str type, was read ("state: 4 attributes, size 28") (`unit-before/`) [ran]; `ob188/run-ob188.sh`: the damaged file loads, the get and the bind refuse with "Internal error: an inlined member of a P6str" (`probes-after.txt`, `kbw2-*`) [ran] | repr-test 183 pass in three selections; the damaged file is refused at load on all three prefixes (`ob188-after.txt`) [ran] |
| K23 | `518e404b5` zig: the P6 family's and VMArray's C line references follow the C (K23) | - (comments) | every C line reference of `p6/*.zig` and `vmarray/*.zig` names the lines at `518e404b5` [read] |

### The check

`MVM_nativecall_deserialize_struct_repr_data`'s first pass, for a member that is no flattened number and is
inlined, compares the member type's REPR with the kind's (`inlined_kind_repr_id`: CArray 2 to `MVMCArray`,
CStruct 1, CPPStruct 6 and CUnion 5 to their REPRs; kinds 0, 3 and 4 inlined and kind 7 are refused before).
A member type of another REPR, or none (a null reference), is refused:

    Serialization error: %s's attribute %"PRId64" is an inlined %s with a member type of REPR %s.
    Serialization error: %s's attribute %"PRId64" is an inlined %s without a member type.

The first `%s` is the reader's REPR (CStruct, CPPStruct or CUnion), the second the kind's REPR name, the third
the member type's REPR name; the form is section 4's P4 texts' ("Serialization error: CStruct's attribute
%"PRId64" ..."), with names where those have a number in parentheses. OB188's file now gives
"Serialization error: CStruct's attribute 2 is an inlined CArray with a member type of REPR P6str.".

What the get and the bind rely on, and what the reader checked before [read]:

| Pairing | Before | Now |
|---|---|---|
| kind CArray, type not a CArray (P6str, P6int, P6opaque, ...) | read; the get refused ("Internal error: an inlined member of a %s"), the bind refused since `619ec4a51` (SIGSEGV before) | refused |
| kind CArray, type a CStruct, CPPStruct or CUnion | read with no width (an inlined array's room ends at the next offset); the get made a struct view over a room the reader never compared with the struct's size, the bind copied `struct_size` bytes into it [read, not run] | refused |
| kind CArray, no type | read; the get asks `REPR(NULL)` [read, not run] | refused ("without a member type") |
| kind CStruct, CPPStruct or CUnion, type of another struct REPR | read: the width is the type's struct size and the get and the bind go by the type's REPR, so consistent, but no compose writes it | refused |
| kind CStruct, CPPStruct or CUnion, type of a REPR that is no struct (P6int, CArray, ...) | "inlines a type that is not composed." | refused with the new text; the unit test's case of an int32 type changed with it |
| kind CStruct, CPPStruct or CUnion, no type | "inlines a type that is not composed." | "without a member type" |
| kind and type of one REPR, the type not composed | "inlines a type that is not composed." | the same (the check comes first, this one after it) |

The REPR is known at read time: `MVM_serialization_read_ref` returns an object with its STable (an object of
this file is stubbed with its STable, `stub_object`, `read_object_table_entry`), and an STable is stubbed with
its REPR (`stub_stable`, `MVM_gc_allocate_stable(tc, repr, ...)`), before its row is read. What may not be
known is the REPR data (the CArray case of m3: "no element size, no tail"); the REPR check does not use it.
The non-inlined members were not changed: their get goes through `MVM_nativecall_make_carray` and its
siblings, which refuse a type of another REPR ("Native call expected return type with CStruct
representation, but got a ..."), and their bind checks the value's REPR by kind [read].

The refusal is thrown in the first pass, like `refusal`'s (the offset checks are skipped for it, as for
`refusal`), before the second pass allocates: nothing is allocated, installed or marked (the unit test checks
"state: no REPR data" and, where the allocator is measured, "blocks left: about 0 KiB").

The bind's refusal of a value without struct parts (`619ec4a51`, "Internal error: an inlined member of a %s")
stays: neither a row the reader accepts nor a compose reaches it now, and the get's default case, of the
same text, stays too. Its comment says so.

### Tests

`src/zig/6model/test/nativecall_rows_test.zig`, test "an inlined member whose type is not of its kind's REPR is
refused (OB188)": attribute 3 of the sound row (an inlined CArray of int8 at offset 24, child slot 2) replaced
by sixteen damages, in each of CStruct, CPPStruct and CUnion (CUnion without the tail): kind CArray with a
P6str, P6int, CStruct and P6opaque type and with none; kind CStruct with a CArray, P6int and CUnion type and
with none; kind CPPStruct with a CStruct and P6str type; kind CUnion with a CPPStruct and CArray type; and
the three struct kinds with an uncomposed type of their own REPR ("inlines a type that is not composed.").
Each is refused with its text and leaves the STable without REPR data; then the sound row is read. The case
of "each refusal of a struct row" with kind CStruct and an int32 type now expects "attribute 2 is an inlined
CStruct with a member type of REPR P6int.".

Before (`unit-before/unit-default.log`, the test added to `a8f96a10f`, default selection): "repr-test 182
pass, 1 fail (183 total)"; the first case returned. Only the first failing case is reported (a test stops at
its first failure), so the before state of the other fifteen was not run; by reading, the CArray-kind cases
were read and the struct-kind cases were refused with "inlines a type that is not composed.". The p6
comment edits of K23 were made while that build ran (comments only).

The damaged file: `ob188/run-ob188.sh kbz-c4 kbz-zz kbz-a4` (`ob188-after.txt`): for get and for bind, exit 1,
"Serialization error: CStruct's attribute 2 is an inlined CArray with a member type of REPR P6str.", on all
three prefixes; before (`probes-after.txt`, `kbw2-*`, at `619ec4a51`) the file loaded and both refused at use
with exit 0. No other damage of `struct-row.py` reaches the new check.

### K23

The review (n1) named four references of `p6/int.zig` and one of `p6/num.zig`; all C line references of
`src/zig/6model/reprs/p6/*.zig` and `vmarray/*.zig` were checked against the C at `518e404b5` (each range's
first and last line read). Stale and corrected: `int.zig` 7 (the compose's type codes 179-192, `deserialize`
280-282, `serialize` 284-286, the box rewrites 291-318 and 320-346, the width choice 351-354 and 376-379, the
unbox rewrites 348-371 and 373-396, `spesh` 288-399); `num.zig` 4 (`serialize_repr_data` 166-169,
`deserialize` 220-223, `serialize` 225-227, `spesh` 229-287); `str.zig` 1 (`describe_refs` 128-131);
`shared.zig` 3 (P6int's and P6num's `deserialize` and `serialize`, P6num's box rewrite 234-262); in
`vmarray/`: `elements.zig` 36, `mark.zig` 5, `storage.zig` 2 (every function from `copy_to` on, and the single
lines inside them). Right already: the rest of `int.zig`, `num.zig`, `str.zig` and `shared.zig`, `serial.zig`
and `spesh.zig` (updated by the last wave), the single-user check (7-19).

### Prefixes and runs

Prefixes built by `pb-base-raw/build.sh` at `518e404b5` (`PB_BUILD_MAX_LOAD=12`, rows in
`.superpowers/pb/builds/builds.tsv`): `kbz-c4` (`-Dzig-reprs=false`, 45 s), `kbz-zz` (default, 37 s), `kbz-a4`
(`-Dzig-reprs=false -Dasan=true`, 107 s). Left in place.

| Run | Result |
|---|---|
| Unit tests (`kb-task7-raw/unit.sh`, `unit/`; three selections, load limit 6) | exit 0 in each: "93/93 steps succeeded; 361/373 tests passed (12 skipped)"; repr-test 183 pass (183 total), gc-test 62 pass 5 skip, shim-test 13, hash-str-test 103 pass 7 skip [ran] |
| KB4 rows (`KB4_ONLY=rows`, `kb4/`) | 28 rows on `kbz-c4` and 28 on `kbz-a4` (kba-zz's nqp, `detect_leaks=0:allocator_may_return_null=1`): identical, prefix aside, to `kb-small-raw/followup/kb4/` and to `kb4/` of the last wave; no sanitizer report [ran] |
| KB4 Raku rows (`fix/run-fix.sh`, `raku/`, `raku-asan/`) | 170 rows on `kbz-c4` (spesh, nospesh), 85 on `kbz-a4` (spesh, kba-zz's rakudo-m, `detect_leaks=0`): against `kb-nativecall-raw/fix-wave/raku/` (`kbm-c4`) and `raku-asan/` (`kbm-a4`) only addresses, work directory paths and, in `variadic-throw` with `detect_leaks=1`, the split of the same 41800 bytes in 10 allocations into direct and indirect leaks differ [ran] |
| Rakudo `t/04-nativecall` (`kb-nativecall-raw/fix-wave/suite.sh`, `suites/`) | `kbz-zz` and `kbz-a4` (kba-zz's rakudo-m, `detect_leaks=0`): Files=31, Tests=518, only `02-simple-args.t` 17-18 fail (OB15a); no sanitizer report [ran] |
| nqp `t/nativecall` (`suites/nqp-nativecall.txt`) | `kbz-zz`, `kbz-a4`: 01-basic.t ok, Tests=3, PASS [ran] |

### Unsure

- The get and the bind of an inlined CArray read the type's REPR data (`elem_kind`, `elem_size`) without a
  check; the reader accepts a CArray type without REPR data at read time (m3). A CArray type cannot be written
  without REPR data (its `serialize_repr_data` reads it) and gets it when its own row is read, so I take it to
  be set by the time of a get [read, not run].
- The two struct-kind pairings that were consistent before (a struct kind with a type of another struct REPR)
  are now refused; no compose writes them, so only a damaged file changes.
- The pairing of kind CArray with a struct type was found by reading; no run of it before the change.
