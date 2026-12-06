# Ported-bugs interlude: the two surveys (Task 1, Steps 3 and 4)

Plan `traces/llm/plans/2026-12-06-ported-bugs-interlude.md`, spec
`traces/llm/specs/2026-12-06-ported-bugs-interlude-design.md`. Line numbers are of MoarVM
`ba905bb5a` (the branch's start), nqp `0a9a097f8`, Rakudo `96e42c25eb`, roast `8a08413a1`. Section 1 is
reading, except where a run is named; section 2.2 is a run. The mechanism that follows from both is in
`pb-mechanism.md`.

Corrected 2026-12-06 (Task 2 Step 0, after the review of Task 1): the native-call rows of 1.1 (the lines
first listed are not boxes), the sentence about the `allocate` slot's pointer in section 1 (test code does
compare it), and U3's label for `P6opaque.c:1064` (it is `deserialize_stable_size`, not compose). Each
corrected place says so. The amendments of the spec (section "Amendments after task 1") closed U1, U2 and
U3 by moving the flag into `MVMSTable`; the text of 1.3 is kept as what Task 1 found.

## Summary

- **Step 3.** The flag "in `allocate`, plus where the specialiser emits the fast form" covers every
  allocation of a P6int, P6num or VMArray object that the code makes itself, with two additions the proposal
  did not name (one line in `src/spesh/args.c`; the REPRs' `allocate` slot is `MVM_gc_allocate_object`
  itself today, so each REPR needs a function of its own). **It does not cover three things, and this is the
  plan's stop condition for Step 3:** (U1) an object allocated while its STable is still a stub without REPR
  data (VMArray: in 4,286 of the run's 4,289 processes); (U2) objects a precompiled file holds that the
  process has not asked for yet; (U3) attribute slots of a class laid out from a type that was never
  composed (no object of the REPR is allocated at all). U1 and U2 are closed by one rule ("a type read from
  a precompiled file counts as composed and as having instances"); U3 needs a ruling.
- **Step 4.** In the nqp build, nqp's `make test`, the Rakudo build, Rakudo's `make test` and one spectest
  (4,289 processes, 19,829 composes of the three REPRs) there is **no second compose with the REPR's key,
  no compose after an instance, after a read from a precompiled file or after a class used the type**: no
  caller that area D or area G would refuse. The stop condition of Step 4 is not met. One caller asks a
  native type for its spec before the type's first compose (a hand-built RakuAST declaration): harmless
  under the proposal, refused if a spec query sealed the type.

## 1. Step 3: every way an object of the three REPRs comes to exist

"Slot" is the REPR's `allocate` entry. Today it is `MVM_gc_allocate_object` itself in all three REPRs, C and
Zig: `P6int.c` (REPR table, "serialization.c relies on this and the next line": a comment; no code of the
library compares the pointer, but **six unit tests do** and require the slot to be that function:
`src/zig/6model/test/repr_ops_test.zig` 391-399 (for P6int, P6num and P6str) and 503, `p6int_test.zig` 198,
`p6num_test.zig` 222; corrected 2026-12-06, the first text said "no code compares the pointer"), `P6num.c`,
`VMArray.c`; `src/zig/6model/reprs/p6/int.zig:495`, `p6/num.zig:441`,
`VMArray.zig:77`. A flag set "in `allocate`" therefore needs an own function in each of the six places.

### 1.1 Through the slot (covered by a flag set in `allocate`)

| where | what | REPRs it can reach |
|---|---|---|
| `src/6model/reprconv.c:13`, `:17` | `MVM_repr_alloc`, `MVM_repr_alloc_init`: every C caller that makes an object of a type (boxing helpers `MVM_repr_box_int/num/str`, `nqp::list*`, the decoders, ...) | all three |
| `src/6model/reprconv.c:32` | `MVM_repr_clone` | all three |
| `src/core/interp.c:1716` | the `create` op | all three |
| `src/core/interp.c:1727` | the `clone` op | all three |
| `src/jit/core_templates.expr:844`, `:2853` | the JIT's `create` and `slice` templates call the slot | all three (`slice`: VMArray) |
| `src/core/args.c:426`, `:443`, `:463`, `:1023`, `:1040`, `:1118`, `:1134` | boxing of native arguments | P6int, P6num |
| `src/core/args.c:1061`, `:1156` | the slurpy positional array | VMArray |
| `src/core/frame.c:1577`, `:1589`, `:1601`, `:1613` | boxing of a native return value | P6int, P6num |
| `src/core/nativecall.c:240`, `:244`, `:248` (`MVM_nativecall_make_int`, `_make_uint`, `_make_num`, through `MVM_repr_box_int` and `MVM_repr_box_num`, so through `reprconv.c`'s `MVM_repr_alloc`) | boxing of a native call's result | P6int, P6num |
| `src/core/nativecall.c:289`, `:305`, `:320`, `:335`, `:348` | the CStruct, CUnion, CPPStruct, CPointer and CArray object a native call returns (each after a test of the type's REPR ID). Corrected 2026-12-06: the first text listed these five lines as the boxing of a native call's result | none of the three |
| `src/core/intcache.c:20` (`MVM_repr_alloc_init`) | the int cache, from `bootstrap.c:750` (BOOTInt, at VM start) and `hll.c:193` (an HLL's `int_box`) | P6int |
| `src/6model/reprs/P6opaque.c:274`, `:324` | auto-vivified and cloned attribute values | all three |
| `src/6model/bootstrap.c:183`, `:187`, `:195`, `:221` | BOOTArray objects at VM start | VMArray |
| `src/6model/reprs/SCRef.c:35`, `:41`, `:44`, `:47`, `KnowHOWREPR.c:32` | BOOTIntArray, BOOTArray | VMArray |
| `src/6model/serialization.c:930` | the buffer `nqp::serializetobuffer` returns, of the caller's type | VMArray |
| `src/6model/serialization.c:2287` | `stub_object`: every object of a precompiled file, when first asked for. **The STable may be a stub: see U1** | all three |
| `src/6model/serialization.c:2795` | the backup of a repossessed object | all three |

### 1.2 Not through the slot

| where | what | REPR | covered? |
|---|---|---|---|
| `src/6model/reprs/P6int.c:223-224`, `:249-250` (`spesh`, `box_i` and `box_u`); Zig `p6/int.zig:549-550` (`boxRewrite`) | emits `sp_fastbox_i`, `sp_fastbox_i_ic`, `sp_fastbox_u`, `sp_fastbox_u_ic` | P6int | yes, by a flag set at these emission sites |
| `src/6model/reprs/P6num.c:161` (`spesh`, `box_n`); Zig `p6/shared.zig:400` (called from `p6/num.zig:383`) | emits `sp_fastcreate` | P6num | yes, the same |
| `src/6model/reprs/VMArray.c:1701` (`spesh`, `create`); Zig `vmarray/spesh.zig:41` | emits `sp_fastcreate` | VMArray | yes, the same |
| **`src/spesh/args.c:1129`** | emits `sp_fastcreate` for the HLL's slurpy array type when it is a VMArray without `initialize` | VMArray | **only with a line here**: the site is outside the REPR. (In practice the frame ran in the interpreter first and made the array through `args.c:1061`/`:1156`; the line makes it certain.) |
| `src/core/interp.c:93` (`fastcreate`), `:6059`, `:6350-6413`; `src/jit/core_templates.expr:2932`, `src/jit/x64/emit.dasc:421` | execute the instructions above: `MVM_gc_allocate_nursery` and the header written by hand | all three | yes: they only run what an emission site above emitted. A flag set here instead would cost on every fast allocation and is in files the spec closes |
| **`src/6model/serialization.c:1806`, `:1860`, `:1879`** | `MVM_gc_allocate_object` on BOOTArray, BOOTIntArray, BOOTStrArray (arrays read from a precompiled file) | VMArray | not by the flag; **not needed**: BOOTIntArray and BOOTStrArray are composed with a type at VM start (`bootstrap.c:479`), so #2081's rule already refuses any change of kind; BOOTArray has instances through the slot from VM start (`bootstrap.c:183`). Shown by a run on the scratch build (`pb-survey-raw/boot-flags.nqp`, `boot-flags.txt`: BOOTArray flags 34, BOOTIntArray 39, BOOTStrArray 35 before a compose in a plain nqp process) |
| **`src/6model/serialization.c:1933`** | `MVM_gc_allocate_object` on BOOTInt (an int outside the cache read from a precompiled file) | P6int | not by the flag; **not needed**: BOOTInt has instances through the slot from VM start (the int cache, `bootstrap.c:750`). Same run: BOOTInt flags 46 |
| `src/6model/serialization.c:1943` | BOOTStr | P6str | not one of the three |
| `src/spesh/deopt.c:174` | materialisation on deoptimisation | P6opaque only (`MVMP6opaqueREPRData` is read on the next line; `pea.c` tracks P6opaque allocations) | not an object of the three; its attribute slots are U3 |
| `src/6model/reprs/P6opaque.c:1935-1936`, `:1970-1971`, `:2001`, `:2035` | fast boxes of a P6opaque box type | P6opaque | the same |
| `src/6model/reprs/MultiDimArray.c:61`, `ConditionVariable.c:110`, `NativeRef.c:209-457`, `P6opaque.c:67` | other REPRs' own allocations | none of the three | - |

No Zig file allocates an object of the three REPRs except through the table entries above (searched
`src/zig` for `gc_allocate`, `allocate_nursery`: only the three table entries and the collector).

### 1.3 What the flag cannot cover in the proposed way

**U1. Objects allocated on a stub STable.** `stub_object` (`serialization.c:2287`) calls the slot with an
STable that `stub_stable` (`:2194`) made and `deserialize_stable` has not filled yet: `REPR_data` is NULL.
A flag kept in the REPR data cannot be set there (a write through NULL if unguarded). The run of section
2.2 logged every such allocation (first 50 per process): **VMArray in 4,286 of 4,289 processes** (nqp build
84 lines in 25 of 25 processes, nqp test 480 in 152 of 152, Rakudo build 177 in 66 of 66, Rakudo test 7,322
in 1,425 of 1,428, spectest 13,594 in 2,618 of 2,618), P6int and P6num none.

**U2. Objects that exist only in a precompiled file.** Deserialization is lazy: an object is allocated when
it is first asked for. Before that it exists in the file and in no flag.

**U3. Attribute slots.** The spec's area D says "boxes and attribute slots that exist would be read through
the new width. The type knows it has instances by decision 1's flag." A slot is laid out by P6opaque from
the type's storage spec (`P6opaque.c` compose 1021, `deserialize_stable_size` 1064, `deserialize_repr_data`
1290; corrected 2026-12-06: the first text called 1064 compose); no P6int or
P6num object is allocated and the flag never hears of it. For a type that was composed before, the
"composed" marker refuses the change (the differential's `opaque.retyped.*`). For a type that was **never
composed**, used as an attribute type and then composed for the first time to another width, nothing does:
`PB-D-recompose.nqp`'s "open" line (the attribute then reads `-17` for the pattern). The same holds for the
other consumers of a spec: a VMArray or MultiDimArray element type (the array keeps its own kind: no memory
is misread), CStruct and its relatives (their own layout), a native lexical's register kind in the
compiler.

Related, found on the way (not one of the spec's areas, recorded for the controller): P6opaque asks
**stub** P6int STables for their spec while it reads a class (`deserialize_stable_size` 1051-1066,
`deserialize_repr_data` 1268-1290), and `get_storage_spec` answers a stub with its default, 64 bits. The run
logged it in the same 4,286 processes (first 20 per process and function: nqp build 82 lines, nqp test 304, Rakudo
build 140, Rakudo test 8,550, spectest 15,672). So a class read from a file together with a narrower int
attribute type is laid out with 64-bit slots, unlike the same class composed in the process. Reads and
binds agree with that layout, so nothing is misread; but (a) `get_storage_spec`'s default arm is reached
this way and cannot be removed as dead (area A's last bullet), and (b) it hides OB28 for such a class
(`PB-E` check 4 had to put the attribute types in an earlier file to show the bug after a round trip).

## 2. Step 4: who composes a type of the three REPRs

### 2.1 By reading

C entry points: `MVM_repr_compose` (`reprconv.c:42`), the `composetype` op (`interp.c:2472`, JIT template
`core_templates.expr:1636`), and two calls at VM start: `bootstrap.c:233` (KnowHOWAttribute, P6opaque) and
`bootstrap.c:479` (BOOTIntArray, BOOTNumArray, BOOTStrArray, once each, before any instance).

| caller | REPR reached | how often per type |
|---|---|---|
| nqp `src/how/NQPNativeHOW.nqp:41` | P6int and P6num (both keys in one hash) | once: guarded by `$!composed`, and only when a size or `unsigned` was given |
| nqp `src/how/NQPClassHOW.nqp:374` | VMArray (a class with an array REPR) | once per `compose_repr`, which the HOW's own guard runs once |
| nqp `src/how/NQPClassHOW.nqp:440` (428 in the frames of the built file) | whatever REPR a class names, with the key `attribute` only: P6opaque, and in nqp's tests classes `is repr('P6int')`, `('P6num')`, `('VMArray')` (`T1`, `T2`, `TestNum`, `BoxxyNum`, `Direct`, `VMArrayClass`), and `NQPArray` in the build | once; for the three REPRs it is a compose without their key |
| nqp `src/core/IO.nqp:9` (NQPBuf, uint8), `src/core/testing.nqp:80` | VMArray, a new type each | once |
| Rakudo `src/Raku/Metamodel/NativeHOW.nqp:52` | P6int and P6num | once: guarded by `is_composed`, and only when `nativesize` or `unsigned` was given (so `integer` without `bits`, the case C2 is kept for, reaches a type that was not composed before) |
| Rakudo `src/Raku/Metamodel/REPRComposeProtocol.nqp:163` | VMArray with the key `array` (a class with an array type), P6opaque, and VMArray **without** the key: `IterationBuffer` and `array` in the bootstrap, and the mixins of native array types (`array[int]+{array::shaped1intarray}`, ...) | once: `$!composed_repr` |
| Rakudo `src/Raku/Metamodel/NativeRefHOW.nqp:42` | NativeRef | - |
| Rakudo `src/Raku/ast/base.rakumod:5067`, `:5069` | P6int (uint8) and VMArray, new types each time `note` runs | once each |
| Rakudo `src/core.c/Rakudo/Internals.rakumod:525` | MultiDimArray | - |
| Rakudo `src/core.c/Metamodel/Primitives.rakumod:64` | any: `Metamodel::Primitives.compose_type` is public | whatever the caller does; roast uses it in `S12-meta/primitives.t` (line 99, 101) on types of a HOW of its own with `attribute => []` (P6opaque) |
| nqp tests: `t/nqp/059-nqpop.t:562`, `t/serialization/01-basic.t:714`, `t/nqp/019-file-ops.t`, `082-decode.t`, `110-normalization.t`, `111-spawnprocasync.t`, `116-streaming-decoder.t`, `t/moar/11-decode.t` | VMArray, a new type per buffer | once |
| nqp tests: `t/nqp/102-multidim.t`, `104-refs.t`, `t/moar/02-qast-references.t`, `t/moar/14-serialization-types.t:497` | MultiDimArray, P6opaque, Uninstantiable | - |
| nqp tests: `t/nqp/060-bigint.t:10` (`TestNum`) and the classes named above | P6int, P6num, VMArray through `NQPClassHOW`, without the REPR's key | once |
| Rakudo's own tests (`t/` without roast) | none calls `composetype` or `compose_type` directly; native types are declared (`my native ... is nativesize`) in `t/12-rakuast/class.rakutest`, `doc-declarator.rakutest` and by precompiling `lib/NativeCall/Types.rakumod` and `lib/experimental.rakumod` | once each |
| MoarVM `tools/bench/repr/*.nqp` | the differential programs: second composes and composes after instances on purpose | the lines in `pb-expected/` |
| MoarVM `src/zig/6model/test/p6int_test.zig:534`, `:560`, `:696`; `p6num_test.zig:339`, `:510`, `:548`, `:702`; `vmarray_elements_test.zig:110`, `:127` | unit tests: several composes of one type (`:534`, `:510`, `:548`), a compose **after a box of the type exists** (`p6int_test.zig:690-696`: a box of -5, then a compose to 16 bits unsigned), and widths written into the REPR data by hand (`:560`, `p6num_test.zig:339`, `:548`, `:702`) | these pin today's behaviour; Task 2 changes them |

No caller in nqp or Rakudo composes a type of the three REPRs twice by reading, as the spec's stop rule
expected of the two HOWs.

### 2.2 By a run

The instrumentation (`pb-survey-raw/apply-instrumentation.py`, the patch it makes in
`pb-survey-raw/instrumentation.patch`: 9 files, 180 insertions, 3 deletions; working tree only, put back
with `git apply -R`, `git status --short` clean afterwards) adds a byte of flags to `MVMSTable` and logs,
to the file `MVM_PB_COMPOSE_LOG` names, every compose of a P6int, P6num or VMArray type with the flags the
type had before: 1 composed with the REPR's key before (in this process), 2 allocated through the slot, 4
fast form emitted, 8 spec asked, 16 REPR data read from a file, 32 allocated by `serialization.c` directly,
64 used by a P6opaque layout; the state before and after; whether the key was present; five frames of the
caller. It also logs allocations on a stub STable, spec queries of a stub by P6opaque, and the two copies
of area H that are allowed today or would change (string array into object array; a source that is not a
VMArray, with elements).

Scratch build `pbt-in` (`-Dzig-reprs=false`, 47 s, load 1.15, 15:57:17). `pb-survey-raw/run-survey.sh` ran
the stages in plain copies of the nqp and Rakudo checkouts outside every repository (nothing installed;
every process mapped the instrumented libmoar, checked per build stage):

| stage | time | load before | result | processes that logged | log lines | composes |
|---|---|---|---|---|---|---|
| nqp build | 15:58:02-15:58:21 | 0.85 | exit 0 | 25 | 458 | 146 |
| nqp `make test` | 15:58:21-15:58:39 | 0.97 | Files=150, Tests=13746, PASS | 152 | 2,076 | 646 |
| Rakudo build | 15:58:40-16:02:25 | 1.11 | exit 0 | 66 | 907 | 295 |
| Rakudo `make test` | 16:02:25-16:04:54 | 1.63 | Files=600, Tests=11182; FAIL only in `t/04-nativecall/02-simple-args.t` 17-18, as the base (`pb-base.md` 2.3) | 1,428 | 28,889 | 6,509 |
| spectest (added to the plan's three stages) | 16:07:23-16:13:09 | 1.14 | Files=1365, Tests=138712, PASS | 2,618 | 53,732 | 12,233 |

Composes by REPR and by the flags before them (`pb-survey-raw/run/events.tsv`; the analysis with call
sites in `run/analysis.txt`; the logs in `run/*.tsv.gz`):

| stage | P6int | P6num | VMArray |
|---|---|---|---|
| nqp build | 18, all flags 0, key | 4, all flags 0, key | 122 flags 0 key; 2 flags 0 without the key |
| nqp test | 8, flags 0, without the key | 5, flags 0, without the key | 632 flags 0 key; 1 without the key |
| Rakudo build | 11, all flags 0, key | 2, all flags 0, key | 280 flags 0 key; 2 without the key |
| Rakudo test | 30 flags 0 key (one threw); **2 flags 8 key, same result** | none | 6,453 flags 0 key; 24 without the key |
| spectest | none | none | 12,203 flags 0 key; 30 without the key |

Reading of the table:

- **Second compose with the key (flag 1): none**, of any of the three REPRs, in any stage.
- **Compose after an instance (flags 2, 4, 32): none.**
- **Compose of a type read from a precompiled file (flag 16): none.**
- **Compose after a class used the type as an attribute type (flag 64): none.**
- **Compose after a spec query (flag 8): 2**, both `myint` at `src/Raku/Metamodel/NativeHOW.nqp:52`, from
  `t/12-rakuast/class.rakutest` (line 820: a native type declared by a hand-built RakuAST and by the
  `.raku` of it; the declaration from source text has flags 0). Both compose to what the type is (64 bits,
  signed). A probe of the same shape with `nativesize(8)` (`pb-survey-raw/ast-native.raku`, output
  `ast-native.txt`, on `pbt-in`): flags 8, `bits=64` to `bits=8`, and the program prints 44 for 300 on
  `pbt-in` and `pb0-zz`. So a spec
  query cannot seal a type: this caller would be refused.
- The compose that threw: `DocumentedNative`, `nativesize(13)`, `t/12-rakuast/doc-declarator.rakutest`
  line 2365: the test asks for `Unsupported int size` in the message (area A keeps that text).
- Composes without the key (nqp test: 8 P6int, 5 P6num, 1 VMArray; VMArray in the other stages: 2, 2, 24, 30)
  come from the class HOWs, which pass `attribute` only (`NQPClassHOW.nqp:440`,
  `REPRComposeProtocol.nqp:163`; see 2.1). They change nothing today and under areas D and G, and they do
  not make a type "composed": the marker is set by a compose that had the REPR's key.
- Area H's two logged copies (string into object with elements; a source that is not a VMArray, with
  elements): **none in any stage.** (The check that the logging works: the same build on `PB-G`, `PB-D` and
  `PB-H` logs 2 and 1 of them and classifies PB-D's composes as second, after an instance and after a
  layout: `pb-survey-raw/run/sanity-analysis.txt`.)

What the run cannot see: a type composed in one process and composed again in another after a round trip
through a precompiled file would show as flag 16 (none); a compose in a process that did not run in these
five stages (other modules, other programs).

## 3. What rests on what

Section 1 is reading (searches of `src` for the slot's callers, `MVM_gc_allocate_object`,
`MVM_gc_allocate_nursery`, the fast instructions' emission sites), except: U1's and the stub query's counts
and the boot types' flags, which are the run. Section 2.1 is reading (searches of nqp `src` and `t`, Rakudo
`src`, `lib` and `t`, roast, MoarVM `tools` and `src/zig`). Section 2.2 is the run.
