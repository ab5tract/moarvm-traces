# The native-call REPRs and nativecall.c: a proposal (Step 0 of Task 4), second revision, after the re-review

This is the proposal for the known defects of the five native-call REPRs
(CStruct, CPPStruct, CUnion, CArray, MultiDimArray), of NativeRef and the
NativeCall REPR, and of `src/core/nativecall.c`, at the tip of
`zig-known-bugs` (code at 240095695). Nothing under `src/` is changed in
this step; the code is the owner's to rule on. The form is that of
`kb-p6opaque-proposal.md`.

It is the third version. The first (traces `2bb6db7`) was reviewed on
2026-12-09 (`kb-reviews.md`, "Task 4, the proposal before the owner's
rulings": two Critical, six Important, eight Minor); the second (traces
`4ebdb49`) was reviewed again the same day ("Task 4, the revised proposal,
re-reviewed 2026-12-09": one Critical, four Important, eight Minor).
Section 0 says what became of each finding of the first review, section 0.1
of the second. A section that changed in the first revision is marked
**(revised after the review)** or **(new)**; one that changed in this one
**(revised after the re-review)** or **(new in the second revision)**.
Section 5, the owner's questions, is in its final form.

Every statement is marked **[run]** (a run showed it) or **[read]** (the code
says it). Line numbers are those of 240095695. The runs are on the kb5
prefixes, the specialiser on (`spesh`) and off (`nospesh`): the ordinary C
control `kb5-c4` (`-Dzig-reprs=false`), the default build `kb5-zz`, and the
AddressSanitizer builds `kb5-a4` and `kb5-az` (with `kba-zz`'s runners). All
are dyncall builds; nothing here was run on a libffi build. The programs are
under `ob-repro/KB4-nativecall/` with `run.sh` (nqp) and `run-raku.sh`
(Raku); the kept outputs are under `kb-nativecall-raw/`: `repro/`,
`repro-asan/`, `repro-raku/`, `repro-raku-asan/` (the first version's, left
as they were) and `repro-raku-revised/` (`kb5-zz`, `kb5-c4`, both settings),
`repro-raku-asan-revised/` (`kb5-a4`, `kb5-az`, `spesh` only) for the first
revision. A run named below without a directory is in the two `-revised`
directories. The programs of this revision are named `second-*`; their
outputs are in `repro-raku-second/` (`kb5-zz`, `kb5-c4`, both settings),
`repro-raku-asan-second/` (`kb5-a4`, `kb5-az`, one program) and
`repro-second-nqp/` (one nqp program). The reviewer's probes are
`ob-repro/KB4-nativecall/review/rr-*.raku`; where one is cited the run is
the reviewer's.
`kb5-zz` and `kb5-c4` agree on every row but for addresses [run].

One thing about the AddressSanitizer evidence: on `kb5-az` the P6int
functions are the Zig ones, which that build does not instrument, so an
element read or written through them is not checked there. OB91 shows it:
`kb5-az` reports nothing, `kb5-a4` reports the read [run]. Where a row
matters for memory safety I name the prefix that showed it.

## 0. What became of each finding of the review (new)

| # | Finding | Taken or refuted | Where, and the evidence |
|---|---|---|---|
| C1 | CStruct's `bind_attribute` has an inlined arm for CStruct members only; CPPStruct and CUnion have none | **taken**, and found wider | 2.11, P7. All twelve combinations of outer REPR and inlined kind were run (`inline-members.raku`): the member's bytes are in the member in one of the twelve. The free and the realloc of the interior pointer, which the review read, were run: `has-array-collect.raku` and `has-array-grow.raku` abort ordinary builds (exit 134) |
| C2 | P7 as proposed does not close OB84: the bound value is re-pointed | **taken** | P7 is now copy semantics: the bytes are copied, the value is never re-pointed, the member answers a view. The old Q5 is replaced (now Q1a) |
| I1 | OB39 is reachable from Raku by a stubbed native type; P1 then refuses the declaration | **taken** | 2.1, P1, Q5. The same order of declarations with an ordinary class is already refused since Task 1, with the text P1 would give (`stub-native-p6opaque.raku` [run]) |
| I2 | `nativesizeof` and `nativecast` dereference the REPR data of a struct type that is not composed | **taken**, and found wider | 2.12, P9. Two more sites by run: making an object of such a type (CStruct.c 426) and composing a struct that inlines an array of one (CStruct.c 244) |
| I3 | An inlined array's width is 32-bit arithmetic on an unchecked dimension | **taken** | 2.13, P8, Q3 (now Q3a and Q3b). Dimension 0 run too; "what holds a struct's size" answered (2.13), which found OB92 |
| I4 | Free-and-rebuild of a built native-call body is neither safe nor without a behaviour change | **taken**; one fact added | 2.8, P6, Q4. Added by run: Rakudo does build over a body that was read from a precompiled module (`precomp-native.raku`), so "the only rebuild known is nqp's test" needed that state told apart |
| I5 | The census does not count what section 7 says | **taken** | Section 7. Written again (ten files, every event the fixes rest on, per process, appended, with the command line), built once and checked against what test files visibly do |
| I6 | P4 does not make the readers sound | **taken**, each of (a) to (e) | 2.9, P4. Two passes on P6opaque's model; every number of each row; the NativeCall reader added; 2.9's MultiDimArray corrected |
| m1 | P5 changes a signed box and P6bigint too | **taken** | P5: `_ulong` and `_ulonglong` only, the getter chosen by the box's signedness |
| m2 | Marks on inlined struct types change nothing; marks survive a failed compose | **taken** | P1: no mark on a struct-kind member; marks are made after the last check of the compose |
| m3 | Testing `slots.any` first still leaks in the race | **taken** | P6: the free on the failed compare-and-set; no early test |
| m4 | "Identical" is not defined | **taken** | P2: the comparison of `repossessed_layout_differs`, as one function that both call |
| m5 | Both arms of the cast; `nativesizeof` belongs with the cast | **taken** | 2.10 (the P6int arm run), P3, Q2 |
| m6 | A throwing native call leaks its call VM (OB90) | **taken as a finding, reproduced**; proposed out of Task 4 | 2.14: `variadic-throw.raku` under LeakSanitizer. No one-line fix exists (now Q7b) |
| m7 | A negative index into a managed CArray (OB91) | **taken**; proposed into Task 4 | 2.14: the read is reported on `kb5-a4`. One line in each of two functions (now Q7a) |
| m8 | The OB84 reproduction was not kept | **taken** | `raku/inline-bind-wider.raku`; its output on `kb5-az`, `kb5-a4`: WRITE of size 40 at CStruct.c:640 |

Nothing of the review is refuted. Two statements of it are made more exact:
"the only rebuild known is nqp's `01-basic.t`" (I4; Rakudo builds over a
*read* body, which is not a built one), and "kb5-az reported nothing" for
OB91 (m7; that build cannot see the read).

### 0.1 What became of each finding of the re-review (new in the second revision)

| # | Finding | Taken or refuted | Where, and the evidence |
|---|---|---|---|
| C1 | OB101 is a use after free, and P7's rule 5 rests on it | **taken**, and found wider | 2.15, P7 rule 5 (the design of the refresh), the fact before Q1. The reviewer's two probes stand (20,000 of 20,000). Added by run: the member read after the refresh is another object and has lost its length (`second-member-after-refresh.raku`); a CUnion is never refreshed (`second-refresh-union.raku`); the function overflows the stack on an array that holds itself, exit 139 (`second-refresh-cycle.raku`, OB104), which the corrected comparison would bring to every ring or long list of structs, so the corrected function is a loop. Checked, as asked: the JIT's native-call path runs no refresh and takes no argument that needs one (`second-refresh-jit-carray.raku`: 0 stale of 200,000, with and without the JIT); the libffi file has the same two calls [read]; callbacks run none [read] |
| I1 | A view of an inlined array has no length; P7 turns an abort into silent corruption | **taken** | Q1g, with the three options, where the dimension would live, what the row gains and the two ways to write it (format 25, or a tail no old reader reaches). Added by run: in a struct made by Raku index 3 of an array of three already writes the next member today (`second-inline-array-index-three.raku`) |
| I2 | A copy of an array of pointers keeps nothing of the owner | **taken**, and found wider | Q1h. The same hole exists for a struct *value* whose pointer members hold Raku objects, which the first rule 3 copied and forgot; that case can be run today and is the row asked for: `second-inline-struct-pointer-owner.raku`, 20,000 of 20,000 wrong after the refresh, 0 without, READ in `at_pos` CArray.c 276 on `kb5-a4`. It is rule 7 and Q1i |
| I3 | The slot number of the name map is used unchecked | **taken**, and found wider | 2.15, P4. The bound goes into `try_get_slot`, on the 64-bit value. Wider [read]: the six attribute functions take a non-negative hint as the slot with no check at all, where P6opaque bounds it (P6opaque.c 269); both are bounded |
| I4 | The census counts P7's refusals, not its other changes; the zero list misses two refusals | **taken**; written, not built | Section 7. Seven events added and one field; the two recorded refusals are in the zero list. Applied to a copy of `src/` and compiled with `cc -fsyntax-only` (ten files, no warning), removed again (`diff -r` with the tree: identical). Not built and not run: no new event has fired. One event cannot be had as asked: a write through a bound value cannot be told from a write through the member (they are one object today), so the event is an upper bound |
| m1 | Five faults in the texts of section 4 | **taken**, each | Section 4: (a) the child slot has its own two texts; (b) "is an attribute without a storage type"; (c) seven texts added; (d) the size text takes the REPR's name; (e) `PRIu64` |
| m2 | The NativeCall reader bounds `num_args` only; an abort in the string branch | **taken** for `ret_type`, the argument types and the `variadic` flag; **refuted in part** for `convention`; the abort is another defect | 2.15, P4. `convention` cannot be bounded to "what this build's function produces": the number is the backend's, a build overwrites it and Rakudo always builds over a read body, so that bound would refuse files that load today; an unknown value is not unsafe at the call [read]. It is bounded to its field. The `MVM_oops` is not reached by a bad code in a file alone: it is a string argument at a parameter of another type, [run] from nqp (`second/str-arg-at-int-parameter.nqp`, exit 1 through a `try`): OB108, Q7h |
| m3 | P6 does not name `ffi_arg_types` | **taken** | P6, Q4. And the build allocates it straight into the body before the loop that can throw (nativecall.c 624), which P6's "nothing installed before the last throw" covers |
| m4 | The tail of the room when a shorter array is bound | **taken** | P7 rule 3; Q1d has the three options as the re-review words them |
| m5 | Two "decided" items that code can notice | **taken** | Q1a, "what changes", items 3 and 4 |
| m6 | OB99's note: a view must be known not to own its memory | **taken** | 2.15 ("a view and an owner"): the struct REPRs cannot tell one from the other today, CArray can (`managed`). Section 6, OB99 |
| m7 | `.clone` of a `CArray[Str]` (OB102) | **taken**; proposed into Task 4 | Q7e, with the fix in a line |
| m8 | `25-embedded.t`'s C output changes | **taken** | P7, "what changes"; the stronger assertion is a note for a Rakudo change, not made |

Refuted: one half of m2 (the bound on `convention`), by the code. Everything
else is taken. What the reviewer listed as not checked and this revision
did check: the JIT's path (read and run), callbacks (read), the refresh's
arm for a CArray of structs (read: it compares what the element holds with
the child's pointer, which is right). Still not run: the libffi file.

Found by this revision and not asked for: OB104 to OB109 (section 6); Q1i;
the `[1]` idiom and dimension 0 under Q1g (Q1g, Q3a).

## 1. In short (revised after the re-review)

Reproduced by a run: OB39, now from plain Raku; OB58 and OB85; OB48; OB34;
D12; OB57's three leaks; OB83 in both arms of the cast; OB84, OB86, OB87
(the inlined members); OB88 at four sites; OB89; OB90; OB91; row 8; and six
things the revision found (OB92 on, section 6).

Confirmed by reading, with the reason no run shows it: OB55 and OB59 (the
readers; a run needs a hand-built serialization context whose object is in
the nursery of the loading process), and the NativeCall REPR's reader.

The centre of the revision is what an inlined (`HAS`) member is. Today it is
three different things in the three struct REPRs and for the four kinds, and
in one combination of twelve do the member's bytes hold the member [run].
Constructing a struct with an inlined array in Raku and dropping it aborts
an ordinary build when the collector runs [run]. The proposal is one rule
(P7): the member's room holds the member's bytes; a get answers a view of
the room; a bind copies bytes into the room and leaves the value alone.

Struck as registered: OB41's "a member of 1, 2 or 4 bits gets no room", in
those words only (2.5). What is real of it for the struct REPRs is OB89.

**The second revision** changes three things in P7 and adds what they need.
The refresh after a native call drops, today, the only owner of what a
struct's pointer members were bound to in Raku: a use after free from plain
Raku (OB101), which the first revision called a cost [run]. The refresh is
now designed (P7 rule 5, 2.15) and is in Task 4 whatever is ruled. A view of
an inlined array gets a length (Q1g); pointers that travel with a copy keep
an owner (Q1h, and Q1i for a struct value, which can be shown on today's
code [run]); the slot number a struct REPR takes from its name map or from
a hint is bounded where it is used (P4). Six more defects were found on the
way (OB104 to OB109, four of them by a run). Section 5 has every question
standing alone, and a table at its end.

## 2. Each entry at the tip

| Entry | REPR / file | At the tip | Raku reach |
|---|---|---|---|
| OB39 | CStruct, CPPStruct, CUnion, CArray, MultiDimArray compose and readers; NativeRef compose | **reproduced** [run]: a type composed to 8 bits after a struct or array laid storage out from it at 64 is accepted; the values are then wrong | **yes** (revised): a native type stubbed with `{...}`, used as a member, then declared (`stub-native-member.raku`) |
| OB58, OB85 | the six composes | **reproduced** [run]: a second compose with another layout is accepted by all six; a second compose CArray refuses nulls the REPR data and the existing array segfaults | yes, CArray: `Metamodel::Primitives.compose_type` [run] |
| OB48 | CStruct, CPPStruct, CUnion `deserialize_repr_data` | **reproduced** [run]: an unchecked count asks for ~2^64 bytes; a read that throws leaks the blocks | a damaged `.moarvm` |
| OB34 | nativecall.c unmarshal | **reproduced** [run]: a uint8 box of 255 passed variadically as `%lu` prints 18446744073709551615 | yes [run] |
| OB41 (member) | the three struct composes | a member of 1, 2 or 4 bits is **refused** [run]; a member can still get no room through an inlined array's dimension (OB89) | n/a |
| D12 | `MVM_nativecall_sizeof` | **reproduced** [run]: 0 for a type of 1, 2 or 4 bits | yes [run] |
| row 8 | CStruct, CPPStruct compose | **reproduced** [run]: the `dimensions` object's REPR data is read as P6opaque's | only through a hand-built attribute hash |
| OB57 | MultiDimArray, nativecall.c | **reproduced** [run]: three leaks; the third also on every load of a precompiled module whose native sub was called while it was compiled [run] | yes [run] |
| OB55, OB59 | the readers of CArray, MultiDimArray and the structs | **read** | a damaged `.moarvm` |
| OB83 | `nativecall_cast`, both arms | **reproduced** [run]: READ of size 8 past a one-byte source at 696 and at 755 | yes [run] |
| OB84, OB86, OB87 | `bind_attribute` and `get_attribute` of the three struct REPRs | **reproduced** [run]: 2.11 | yes: every struct with a `HAS` array made by `.new` [run] |
| OB88 | nativecall.c, the structs' `initialize`, CStruct compose | **reproduced** [run]: NULL dereference at four sites | yes: a struct stubbed with `{...}` and a `BEGIN` block [run] |
| OB89 | the struct composes | **reproduced** [run]: negative and wrapping dimensions | yes [run] |
| OB90 | nativecall_dyncall.c | **reproduced** [run] under LeakSanitizer | yes [run] |
| OB91 | CArray `at_pos`, `bind_pos` | **reproduced** [run]: READ of size 8 before the block on `kb5-a4` | yes [run] |
| OB101 | `MVM_nativecall_refresh` | **reproduced** [run] (the reviewer's probes; 2.15): the cached child of every pointer member is dropped after each call, and what was bound in Raku is freed while the struct points at it | yes [run] |
| OB102 | CArray `copy_to` | reproduced by the reviewer [run]: the clone of an array of strings frees the same strings | yes [run] |
| OB103 | `try_get_slot` and the hint, the three structs | **read** | a damaged name map; bytecode with a hint |
| OB104 | `MVM_nativecall_refresh` | **reproduced** [run]: stack overflow on an array of arrays that holds itself | yes [run] |
| OB105 | CArray `at_pos` | **reproduced** [run]: an array of CUnion or CPPStruct elements cannot be read | yes [run] |
| OB106 | CUnion `bind_attribute` | **reproduced** [run]: an overlapping member's cached child survives a write | yes [run] |
| OB107 | CUnion compose | **read**: stores without the write barrier | n/a |
| OB108 | `MVM_nativecall_dispatch`, the string branch | **reproduced** [run] from nqp: `MVM_oops` | from Raku not tried |
| OB109 | a `Str` member's C string | **read**: never freed | yes, by reading |

### 2.1 OB39: storage laid out from a type whose composition is not fixed (revised after the review)

[run] `layout/late-compose.nqp` (`repro/`): a P6int type left uncomposed,
used as the element of a CArray or a flattened member of a struct (which
lays out 8 bytes from its default spec), then composed to 8 bits, is
accepted; the member then reads `a=8` where it held 72623859790382856.

[run] From Raku, `stub-native-member.raku` (the review's): `my native byte8
is repr('P6int') is Int {...}`, a CStruct `{ has byte8 $.m; has int8 $.after
}`, then `my native byte8 is nativesize(8) { }`: `nativesizeof` is 16 where C
gives 2, and 300 stored reads back 44. `NativeHOW.compose` composes the REPR
only at the full declaration (`src/Raku/Metamodel/NativeHOW.nqp` 27-54
[read]). The first version's "Raku reach: none" was wrong.

[run] The same order with an ordinary class in place of the CStruct
(`stub-native-p6opaque.raku`) is refused at compile time since Task 1:
"MVMP6int: Type byte8 is already in use and cannot be composed with another
width or signedness", at the line of the full declaration. That is the
refusal P1 brings to the struct, word for word.

[read] The sites that take a width from another type's spec:
- the three struct composes, a flattened int or num member
  (`flattened_stables[i] = STABLE(type)`, CStruct.c 184-204 and the twins);
- CArray compose, the element type when its kind is numeric (CArray.c
  33-52);
- MultiDimArray compose and reader, the element type when the slot kind is
  taken from its spec (`spec_to_repr_data`, MultiDimArray.c 72, 457-459);
- NativeRef compose, the referent type (NativeRef.c 96-143).
An inlined array's room is the array type's `elem_size` times the dimension:
the array type took the width, and its compose is the one that marks. An
inlined struct member takes `struct_size` from a struct type, whose compose
never reads the mark (m2).

### 2.2 OB58 and OB85: a second compose

As the first version, by the kept runs (`recompose/recompose.nqp`,
`repro/`): `KB4_SECOND=other` is accepted by all six; `same` is accepted;
`fails` on CArray exits 139, because CArray's compose stores the new REPR
data pointer at 31 before its checks and, refusing, frees it and stores NULL
(37-38). The other five leak the old block when they overwrite the pointer.
From Raku: `raku/carray-recompose.raku` [run].

[read] No HOW of nqp or Rakudo composes a REPR twice (the review checked the
guards: `$!composed_repr`, `is_composed`, `$!repr_composed`, `$!composed`).
A second compose is reachable through `Metamodel::Primitives.compose_type`
and `nqp::composetype` only.

[read] (m4) `serialization.c`'s `repossessed_layout_differs` (2632-2700) has
the comparison for every one of these REPRs: CArray `elem_kind`,
`elem_size`, `elem_type` by identity; MultiDimArray `num_dimensions`,
`slot_type`, `elem_size`; NativeRef `primitive_type`, `ref_kind`,
`is_unsigned`; the structs through `cstruct_layout_differs` and its twins.
It is `static` and takes two STables; a compose has one STable and a new
block.

### 2.3 OB48: the struct readers trust three counts and leak on a throw

As the first version (`rows/struct-row.py`, `repro/`, `repro-asan/`):
`count-negative` is "MoarVM panic: Memory allocation failed; could not
allocate 18446744073709551612 bytes"; `member-ref-throw` leaks the REPR data
and its four arrays under LeakSanitizer. The class count and the slot count
are read only (the script does not reach them).

### 2.4 OB34: a variadic unsigned argument read with the signed getter

As the first version (`raku/variadic-unsigned.raku`). [read] (m1) The five
unsigned unmarshal functions (nativecall.c 374-392) all read with
`MVM_repr_get_int`. The three narrow ones truncate to 8, 16 or 32 bits, so
the sign extension is cut off again; only `_ulong` and `_ulonglong` hand the
sign-extended 64 bits on. Only an object argument reaches them: Rakudo
passes native integers in registers (nativecall_dyncall.c 1055-1085), so its
fixed-arity calls do not; the variadic path and nqp's `nativecall` do.

### 2.5 OB41, the member half (revised after the review)

[run] `subbyte/subbyte-members.nqp` (`repro/`): a member of 1, 2 or 4 bits
is refused at compose by all three ("CStruct only supports native types that
are a multiple of 8 bits wide (was passed: 4)"; CStruct.c 334-339, CPPStruct.c
325-330, CUnion.c 256-261). The review confirmed the guard is on every
compose path. So "a member of 1, 2 or 4 bits gets no room" does not happen,
and that sentence is what is struck. The first version's wider sentence, "no
member reaches zero room", was wrong: an inlined array's dimension gives a
member no room or negative room (2.13, OB89).

### 2.6 D12: nativesizeof of a sub-byte type is 0

As the first version (`raku/nativesizeof.raku`): 0 for a 4-bit type;
`Pointer[nibble].add(2)` moves 0 bytes (nativecall.c 874, 876: `bits / 8`).

### 2.7 Row 8: the dimensions object read as P6opaque REPR data

As the first version (`dimensions/dimensions-objects.nqp`, `repro/`; the
cast is CStruct.c 165-169 and CPPStruct's twin). [run] (census, section 7)
In seven files of Rakudo's `t/04-nativecall` the object under the key was a
type object of a P6opaque type 81 times (no dimension; Rakudo hands `Mu`
over [read]), a concrete VMArray once (`HAS int32 @.b[3] is CArray`), and
for the 9 attributes of CUnions, whose compose does not ask for the key,
nothing.

### 2.8 OB57: three leaks (revised after the review)

[run] (`repro-asan/`, as the first version) `leaks/setdimensions-twice.nqp`:
32 bytes from MultiDimArray.c:700, `MVM_calloc`'d before the
compare-and-set and not freed when it fails. `leaks/clone-multidim.nqp`: 16
bytes from MultiDimArray.c:62; `copy_to` (244-256) overwrites the
`dimensions` block `allocate` made.

The third, the native-call body, with the first version's line numbers
corrected. [read] `MVM_nativecall_build` (nativecall.c 569-657) encodes the
library name (571) and the symbol name (572), stores the library name over
the body's (590), keeps the symbol name only when the body has no entry
point yet or the caller hands an entry point in (599-608; else it frees the
new one, 612-614), makes the argument type array (621) and the argument info array (622), stores both over the
body's (640-641), and calls `MVM_nativecall_setup` (652), which loads the
library again (539) and looks the symbol up only when the body has no entry
point (550). So a build over a body that was built leaks the old library
name and both old arrays, **keeps the old function** whatever symbol was
asked for (unless an entry point is handed in, when the old symbol name
leaks too), and takes a second reference on the library.

[read] (I4) `MVM_nativecall_dispatch` copies `body->arg_info` and
`body->arg_types` into locals (nativecall_dyncall.c 905, 930) and uses them
until the call returns, with no lock on the body: freeing them in a rebuild
is a use-after-free for a thread that is inside the call. A thread blocked
in the C function does not hold the collector off, so freeing at a safepoint
is no safer. The JIT bakes the entry point and the argument kinds into
specialised code (the review, `graph.c` 3915-3980).

[run] Who builds twice. nqp's `t/nativecall/01-basic.t` makes three builds:
`$printf`, `$strdup`, and at 86 `$printf` again with a `cpointer` argument;
`$ptrprint`, created at 80 for that, is never built (the census: "BUILD
built differs sym=printf previous_sym=printf"). Rakudo builds a body once
per process (`!setup`, `lib/NativeCall.rakumod` from 338, returns when
`nqp::unbox_i($!call)`, which is "has a library handle") **but** it builds
over a body that was *read*: a native sub called while its module was
compiled is written with its names and arrays, the loading process reads
them (NativeCall.c 110-136) and `!setup` builds again, because a body that
was read has no handle. `precomp-native.raku`: the census shows "BUILD
unset-with-data identical sym=abs" in every process that loads the module,
and LeakSanitizer on `kb5-az` and `kb5-a4` reports the reader's blocks from
NativeCall.c 114, 118 and 119. So the body has three states on entry to a
build: empty; with data and no handle (read, or a build whose setup threw);
built.

### 2.9 OB55, OB59 and the readers (revised after the review)

[read] The rows, as their writers write them:

- **CStruct, CPPStruct, CUnion** (CStruct.c 841-878 and twins): `struct_size`,
  `struct_align`, `num_attributes`, `num_child_objs`; per attribute its
  location, its offset, a flag, an STable reference when the flag is set,
  the member type; `num_classes`; per class the class key and the name map;
  `num_slots`; the initialize slots. The reader (881-926) allocates the REPR
  data first (882), stores the four counts into `MVMint32` fields straight
  from the 64-bit reads (885-888), sizes four arrays from `num_attributes`
  (890-893), stores `flattened_stables[i]` with a barrier (900) and
  `member_types[i]`, the class keys and the name maps without one (906,
  911-912), and checks no offset, slot or kind. The location holds the kind
  in its low three bits, "inlined" in bit 3 and, from bit 4, the
  child-object slot, or for a flattened number its width in bits (CStruct.c
  196). A string member has an STable in `flattened_stables` too (210), and
  can be an initialize slot.
- **CArray** (485-502): `elem_size`, the element type, `elem_kind`. The
  reader allocates first, checks nothing, and stores the element type
  without a barrier.
- **MultiDimArray** (432-468): `num_dimensions` and the element type, or a
  single 0 for a type without REPR data. The first version described this
  reader wrongly. It reads **no slot type** (it computes the slot type from
  the element type's spec, 457-459) and it **already** stores the element
  type with `MVM_ASSIGN_REF` (455). What is wrong with it: a negative count
  is taken as "no REPR data" (`if (num_dims > 0)`); and the block is
  allocated (450) before three calls that can throw (the reference read
  454, `MVM_serialization_force_stable` 458, `spec_to_repr_data` 459, which
  throws for a width it does not support).
- **NativeRef** (31-52): `primitive_type`, `ref_kind`, `is_unsigned`, or
  three zeros for a type without REPR data. The reader allocates first,
  checks nothing and installs REPR data even for the three zeros; `gc_mark`
  switches on `ref_kind` (58).
- **the NativeCall REPR**, an object's body, not REPR data (NativeCall.c
  82-136): the library name, the symbol name, the convention, `num_args`,
  the return type, `num_args` argument types, `num_args` argument infos, two
  references, `variadic`. The reader writes straight into the body:
  `num_args` into an `MVMint16` unchecked, which then sizes two `MVM_malloc`s
  (a negative count asks for ~2^64 bytes); the argument infos and the two
  references by plain assignment.

[run] (census) A struct row is read before the row of a struct it inlines:
loading a precompiled module, the row of `Outer` (which has `HAS Inner`) was
read before `Inner`'s. A struct reader cannot take an inlined member's size
from that member's REPR data without forcing its STable.

OB59's barrier by run would need an object from the nursery reaching a
reader; deserialization allocates in the second generation, so it was not
built (as the first version said).

### 2.10 OB83: the cast, both arms (revised after the review)

[run] `raku/nativecast-subbyte.raku` (a 4-bit type that is an `Int`; Rakudo's
`nativecast` hands such a type on with `Int` as the target, `NativeCall.rakumod`
530-533, so it takes the P6opaque arm): READ of size 8 at nativecall.c:696,
"0 bytes after 4-byte region". `nativecast-subbyte-p6int.raku` (a 4-bit type
that is not an `Int`; the P6int arm): READ of size 8 at nativecall.c:755.
Both on `kb5-az` and `kb5-a4`. The `switch (ss->bits)` of each arm has cases
8, 16, 32 and a `case 64: default:` that reads 8 bytes, for the unsigned and the
signed half (679-681, 694-696; 738-740, 753-755).

### 2.11 What an inlined member is today (new)

The facts for C1 and C2, for the three struct REPRs and the four kinds that
can be inlined (CStruct, CPPStruct, CUnion, CArray). `inline-members.raku`
runs each of the twelve: it shows the outer's memory as 64-bit words after
each step, with `VALUE` standing for the address of the bound value's own
memory and `OUTER+8` for the address of the member's room.

**compose** [read], [run] `inline-layout.raku`:

| | inlined CStruct, CPPStruct, CUnion | inlined CArray |
|---|---|---|
| CStruct (219-311) | room of the member type's `struct_size`, its alignment; "can't inline ... before its type's definition" when the type has no REPR data | room of `elem_size` times the dimension, the element's alignment for a numeric element; with no dimension one element's room at a pointer's alignment (`HAS int32 @.a` between two `int8`: size 16); an array of structs gets `struct_size` times the dimension |
| CPPStruct (219-300) | the same | the same room, but always a pointer's alignment (`char x; char a[3]`: 16 where C++ gives 4) |
| CUnion (183-231) | the same | **no arm**: an `HAS` array is a pointer (`char x; char a[3]`: 8 where C gives 3) |

**initialize** [read]: `calloc` of `struct_size` and of the child-object
table (CStruct.c 421-442 and twins); nothing is done for an inlined member.
**copy_to** [read]: the three throw "cloning a CStruct is NYI" (445-447).
**gc_free** [read]: frees the child-object table; the C block is never freed
(a commented-out `free`, "XXX ... causes crashes", CStruct.c 794-802).
**child_objs** [read]: one slot per member that is not a flattened number;
`gc_mark` marks them (734-740).

**get_attribute** before any bind, and **bind_attribute** of a concrete
value [run], with the lines [read]:

| outer × inlined | get before a bind | the room after binding a value holding 5, 6 | later writes through the value | through `outer.inner` |
|---|---|---|---|---|
| CStruct × CStruct | a view of the room | `5 6`: bytes copied, and the value re-pointed at the room (640-643) | reach the room (alias) | reach the room |
| CStruct × CPPStruct, CUnion | a view of the room | `VALUE`: the value's pointer, 8 bytes (653, 659, 672) | go to the value's own memory | go to the value's own memory |
| CStruct × CArray | (construction already bound an array) | `OUTER+8`: the room's own address (629-631, 672); the value's elements are not copied, the value is re-pointed and reads `[<the address>,42]` | reach the room | reach the room |
| CPPStruct × any struct kind | **the type object** (483-484: the room's first 8 bytes are read as a pointer and are zero) | `VALUE` (no inlined arm, 606-641) | value's own memory | value's own memory |
| CPPStruct × CArray | an array whose storage pointer is the room's content (486-488) | `VALUE` | value's own memory | value's own memory |
| CUnion × CStruct | a view of the room (430-433) | `VALUE` (562-567, 579) | value's own memory | value's own memory |
| CUnion × CPPStruct, CUnion | a view of the room | `0`: 8 NULL bytes; CUnion's bind has no arm for these two kinds at all (556-577) | value's own memory | value's own memory |
| CUnion × CArray | a pointer member in every respect | `VALUE` | value's own memory | value's own memory |

In every row the get after a bind answers the bound value itself
(`child_objs`, stored at CStruct.c 622, CPPStruct.c 603, CUnion.c 553), so
Raku code that only talks to itself sees what it wrote, whatever is in the
room. C sees the room.

More of the same function:
- The child is stored **before** the value's REPR is tested: a refused bind
  leaves the refused value as what the member answers.
  `inline-bind-refused.raku` [run]: after "Can only store CStruct attribute
  in CStruct slot in CStruct" the member is the refused value and reads a =
  5 while the room holds 0.
- A type object writes 8 NULL bytes into the room and clears the child
  (675-676), for a room of any size.
- A value of another type with the same REPR is accepted: a wider subclass
  copies its own size (`inline-bind-wider.raku` [run], `kb5-az`, `kb5-a4`:
  WRITE of size 40 at CStruct.c:640, "0 bytes after 16-byte region"; on
  `kb5-zz` the next member goes from 7 to 0) and then writes through it land
  in the next members (`inline-bind-alias.raku` [run]); one value bound into
  two structs makes the first struct's member read the second's room.
- The 8-byte store at 672 overflows a room smaller than a pointer:
  `inline-small-array-new.raku`, `inline-union-bind.raku`,
  `inline-array-zero.raku` [run] on `kb5-az` and `kb5-a4`: WRITE of size 8
  at CStruct.c:375 from 672, "0 bytes after" a 4-byte, a 1-byte and an
  8-byte region.

**What Rakudo binds, and when** [read], [run]:
- A `$`-sigil `HAS` member gets no bind at construction. `Outer.new(inner =>
  $v)` dies with "Cannot assign to an immutable value" [run]; the only way
  to bind one is `$!inner := $value` in a method. So after `.new` such a
  member is a view of zeroed room in CStruct and CUnion.
- An `@`-sigil `HAS` member **is** bound at every construction: the
  attribute gets a container initializer `CArray[T].new(:shape(N))`
  (`src/Raku/ast/simple-declaration.rakumod` 611-614; BUILDPLAN step 900,
  `src/core.c/Mu.rakumod` 363-364), and `CArray.new` ignores the named
  argument (`lib/NativeCall/Types.rakumod` 446), so what is bound is a fresh
  **managed** array of 4 allocated elements and 0 counted (CArray.c
  105-125). The census counts exactly one such bind in
  `t/04-nativecall/06-struct.t`, for its one `InlinedArrayInStruct.new`.
- CStruct re-points that managed array at the room. From then on:
  `has-array-grow.raku` [run] (`HAS int32 @.b[8]`, a write at index 4):
  "realloc(): invalid pointer", exit 134, on `kb5-zz` and `kb5-c4`;
  AddressSanitizer: "attempting free on address which was not malloc()-ed
  ... in expand CArray.c:228 ... 8 bytes inside of 48-byte region".
  `has-array-collect.raku` [run] (20,000 structs with `HAS int32 @.b[3]`
  made and dropped): "free(): invalid pointer", exit 134, on both;
  AddressSanitizer: bad-free in `gc_cleanup` CArray.c:159, "4 bytes inside
  of 20-byte region". And the array's own first block is lost
  (`inline-carray-bind.raku` under LeakSanitizer: 32 bytes from CArray.c:114).

**A native call drops the bound value** [read], [run].
`MVM_nativecall_refresh` (nativecall.c 892-1054), run on every struct
argument after a call, compares for a CStruct the *address of the member*
with the child's pointer (965-996), which are equal only for an inlined
array; every other cached child is dropped. `embedded-after-call.raku` (the
shape of `t/04-nativecall/25-embedded.t`: an inlined CUnion bound in
`TWEAK`, `$out.nested.integer = 17`): before a call the member reads 17
while the struct's bytes hold a pointer; after one call that takes the
struct the member is another object and does not read 17. The test passes
today because it only asks that the call lives; its C function prints "Have" and a pointer's value where 11, hexadecimal
for 17, is meant [run] (by hand; that output is not among the kept ones).
(Second revision: the drop is not only a cost. The dropped child is the
owner of what was bound, so this is a use after free: 2.15.)

**What the tests ask** [read]: `06-struct.t` reads an inlined struct that C
filled, checks `nativesizeof` of a struct of two inlined structs, writes
`$iais.b[0..2]` of a Raku-made struct and passes it to C, reads `b[0..2]` of
a C-made one; `12-sizeof.t` sizes; `13-union.t` reads an inlined union and a
union of inlined structs after C wrote them; `23-incomplete-types.t` the
refusal of inlining a stub; `25-embedded.t` as above; `28-inline-array-shape.t`
sizes, and one write and read of `a[3]`. No test binds a struct-kind value
to an inlined member and then reads it from C and asserts what was read
(`25-embedded.t` binds one and its C function prints it; the test asks only
that the call lives: the re-review's m8). nqp's `t/nativecall` (one file) has no
struct. Roast (9d4a9873c) has a CUnion in `S02-types/int-uint.t` and a
CStruct in `S12-attributes/native.t`, neither with a `HAS` member [read].

An inlined array of structs is laid out as the structs and read as pointers:
`inline-struct-array.raku` [run]: with 0x4141 written where C has the first
struct's first member, `$view.e[0].p` is a SEGV at that address (CArray's
`at_pos` takes the element as a pointer to a struct).

### 2.12 OB88: a struct type that is not composed (new)

[run] A class stubbed with `{...}` has no REPR data until its definition;
a `BEGIN` block runs in between. All of these exit 139 on `kb5-zz` and
`kb5-c4` and are a SEGV at address 0 under AddressSanitizer:
- `stub-struct-sizeof.raku`: `nativesizeof(S)`, in `MVM_nativecall_sizeof`
  (868; the CPPStruct and CUnion lines are 870, 872);
- the same with `KB4R_CASE=cast`: `nativecast(S, ...)`, in
  `MVM_nativecall_make_cstruct` (285-291; `make_cunion` 298-311,
  `make_cppstruct` 313-326 read alike);
- `stub-struct-new.raku`: `Stubbed.new`, in `initialize` (CStruct.c:426);
- `stub-struct-array-member.raku`: a struct that inlines `HAS Elem @.e[2]`
  of a stubbed `Elem`, in compose (CStruct.c:244).

The files' own functions already refuse: "CStruct: must compose before using
get_attribute" (473), "... bind_attribute" (602), "CArray type must be
composed before use" (CArray.c 112).

### 2.13 OB89: an inlined array's dimension, and what holds a struct's size (new)

[run] `inline-array-negative.raku` (`HAS int64 @.a[-4]`): `nativesizeof` 0,
and at `.new` on `kb5-az` a WRITE of size 8 "7 bytes after 1-byte region".
`inline-array-overflow.raku` (`@.a[536870912]` of int8): size 8 where C has
536870920; the member after it reads garbage. `inline-array-zero.raku`
(`@.items[0]` last): size 8, the array has no room, and `.new` overflows by
the 8-byte store of 2.11.

[read] The width is `MVMint32 bits` (CStruct.c 170) computed as `elem_size *
8 * dim_one` or `struct_size * 8 * dim_one` (243-253) from `dim_one`, an
`MVMint64` nothing checks; the "multiple of 8" guard passes for both.

[read] What holds the size. `st->size` is `sizeof(MVMCStruct)`, the object
header and two pointers (CStruct.c 928-930); the 16-bit object size limit of
P6opaque does not apply. The C struct's size is `struct_size`, an `MVMint32`
of the REPR data, and each offset is an `MVMint32`; `initialize` gives it to
`calloc`. So the largest sound struct is 2147483647 bytes. One thing below
that is 16 bits wide: CStruct's spesh hook stores a member's offset into the
`lit_i16` operand of `sp_get_i64` and its kin (1015, 1053). [run]
`big-offset.raku`: with the far member at offset 70008, between 299,545 and
299,610 of 300,000 values written to it are not what the member then holds,
with the JIT on and off (the interpreter reads the operand with `GET_UI16`, interp.c 6070); at
40008 the same with the JIT on and none wrong with `MVM_JIT_DISABLE=1` (the
JIT's signed read of that operand is OB63, Task 5's); at 30008 none; with
the specialiser off none at any size. With the JIT the write lands before
the struct's block.

### 2.14 The other new findings (new)

- [run] OB90: `variadic-throw.raku`, five variadic calls that throw
  "Incompatible high level Raku object seen when processing argument 3":
  LeakSanitizer reports five blocks of 8352 bytes from `dcNewCallVM`
  (nativecall_dyncall.c:912) and five of 8 bytes, the variadic type lists
  (922). Every throw
  between 912 and the frees at 1331-1342 leaks them; there are throw sites
  in `handle_arg` and inside the unmarshal functions it calls.
- [run] OB91: `carray-negative-index.raku`: `CArray[int64].new(1,2,3)[-2]`
  reads a value that is no element; on `kb5-a4` READ of size 8 from
  `at_pos` CArray.c:276. `at_pos` (267-356) and `bind_pos` (367-433) test a
  managed array's index from above only.
- [run] CUnion's `bind_attribute` writes NULL for a CUnion or CPPStruct
  value bound to an ordinary pointer member (`union-pointer-bind.raku`): the
  missing arms of 2.11, not inlined.
- [read] `MVM_nativecall_build` narrows the argument count to `MVMint16`
  (620) unchecked; a count over 32767 gives a negative or wrapped count that
  sizes the two arrays. It also leaks its fresh blocks when a later step
  throws ("resolve_lib_name must be a code handle" 593; an unknown type name
  in the loop 628).
- [read] CStruct's spesh hook, in the `bindattr_i`/`bindattrs_i` case
  (1027-1031), decides whether the name is a register by `opcode ==
  MVM_OP_getattrs_i`, which is never true there: a `bindattrs_i` has its
  name operand read as a string index. Not run.

### 2.15 The refresh, the owners, and what else the second revision found (new in the second revision)

The facts for the re-review's findings. The runs are the reviewer's probes
(`ob-repro/KB4-nativecall/review/rr-*.raku`, run by the reviewer and for C1
by the controller) and the revision's own (`raku/second-*.raku`, outputs in
`kb-nativecall-raw/repro-raku-second/` for `kb5-zz` and `kb5-c4`, both
settings, and `repro-raku-asan-second/` for `kb5-a4` and `kb5-az`). `kb5-zz`
and `kb5-c4` agree on every row but for the garbage values.

**The refresh today** (C1, OB101) [read]. `MVM_nativecall_refresh`
(nativecall.c 892-1054) has three arms.
- *CArray* (895-949): for an array of pointer elements it compares what each
  element holds, `storage[i]`, with the pointer of the cached child
  (`storage`, `ptr`, `cstruct`, `cppstruct`, `cunion`), keeps and refreshes
  an equal child and drops another. That is the right comparison. A string
  child has no pointer and is dropped whenever the element is not NULL.
- *CStruct* (950-1001) and *CPPStruct* (1002-1053): `cptr` is the address of
  the member's slot (965, 1017) and is never dereferenced. For a pointer
  member of kind CArray or CPointer it is compared with the child's pointer,
  which is equal only when the child's memory is the slot itself (an
  inlined array that was re-pointed); for the three struct kinds it is
  compared with the child's *object body* (975-981, 1027-1033), which is
  never equal. So every cached child of a pointer member is dropped, and
  every view of an inlined struct member.
- *CUnion*: no arm. `second-refresh-union.raku` [run]: after C cleared the
  8 bytes of a struct and of a union of the same shape, the struct's member
  is the type object and the union's is still the array bound before the
  call, reading 11, while C's pointer is 0.

[run] The cached child is the only owner. `rr-refresh-pointer-member.raku`
(a `CArray[int32]` bound in `TWEAK`, the shape of `06-struct.t`'s
`MyStruct`): 20,000 of 20,000 structs read garbage after `refresh`, 0 of
20,000 without it, on `kb5-zz` and `kb5-c4` (the reviewer's run, and the
controller's on `kb5-c4`); `kb5-a4`: READ of size 4 in `at_pos`, CArray.c
276. `rr-view-refresh-owner.raku` (the array bound through `$outer.inner`):
the same. `second-member-after-refresh.raku`, one struct: after the refresh
`$struct.arr` is not the array that was bound and `.elems` on it dies
("Don't know how many elements a C array returned from a library"), while
`arr[0]`, `arr[1]` still read 1, 2 (the storage is not yet freed). The
suites do not see it: `06-struct.t` reads `$obj.arr` before `TakeAStruct`
and binds a type object after.

[run] The function has no guard against a cycle. `second-refresh-cycle.raku`:
a `CArray[CArray]` whose element 0 is the array itself, then `refresh`:
exit 139 on `kb5-zz` and `kb5-c4`, both settings; without the refresh it
survives. Any native call that takes such an array does the same. The
struct arms cannot recurse into a struct child today (they always drop it);
compared correctly, they do.

**Who runs the refresh** [read].
- The interpreter: `MVM_nativecall_invoke` and `MVM_nativecall_dispatch`
  call it on every object argument after the call returns
  (nativecall_dyncall.c 800, 875). The libffi file has the same two calls
  at the same two places (nativecall_libffi.c 786, 858); read only, the
  prefixes are dyncall builds.
- The `nativecallrefresh` op (NativeCall's `refresh`): interp.c 3875, and
  the JIT compiles it as a call of the same function
  (`src/jit/core_templates.expr` 2378-2379).
- **The JIT's native-call path calls no refresh.** `sp_runnativecall_*` is
  compiled to a direct call (`MVM_jit_emit_runnativecall`, emit.dasc 3487),
  and nothing follows the call but the move of the return value. It needs
  none: `graph.c` 3932-3958 takes an argument only when it is an integer, a
  double, an `rw` scalar, a VMArray, or a CArray whose argument type is
  *exactly* `MVM_NATIVECALL_ARG_CARRAY`, which is a CArray type of numeric
  elements (`get_refresh_flag`, nativecall.c 36-54, sets bit 0 for any other
  element kind); a struct, a union or an array of pointers makes it bail,
  and the call runs in the interpreter. [run]
  `second-refresh-jit-carray.raku` (`posix_memalign` writing into element 0
  of a `CArray[Pointer]`, 200,000 calls): 0 calls answered the child from
  before the call, with the JIT, with `MVM_JIT_DISABLE=1`, and with the
  specialiser off; the specialiser's log of that run, not kept (436 MB),
  has the line `sp_runnativecall_i ... BAIL: op <sp_runnativecall_i> (type
  of arg 1 (1, function's 25) NYI)`.
- Callbacks: `callback_handler` (nativecall_dyncall.c 217-423) makes a new
  wrapper for each struct, union or array argument (271-295) and runs no
  refresh, neither on entry nor when the Raku code returns. A struct the
  program holds, changed by C before C calls back, is read stale inside the
  callback and is refreshed only when the outer call returns. A value bound
  into a callback's struct argument is owned by a wrapper that dies with the
  callback. Both are as today and stay so.

**A CUnion's members overlap, and its cached children do not know** [run].
The second part of `second-refresh-union.raku`: after Raku wrote 0 to the
`int64` member that overlaps the pointer member, `$union.arr` is still the
array bound before. The refresh arm corrects it at the next call; until
then the member answers an object C does not see (OB106).

**Who owns what a copied pointer points at** (I2) [run].
`second-inline-struct-pointer-owner.raku`: an `Inner` whose `CArray` member
is bound in its `TWEAK`, bound to `HAS Inner $.inner` in the outer's
`TWEAK`. CStruct in CStruct copies the bytes (640-643), and the bytes are a
pointer to an array that the *bound value* owns through its own
`child_objs`. While the value is the member's cached child the array lives;
after the refresh dropped it: 20,000 of 20,000 structs read garbage through
`$outer.inner.arr` on `kb5-zz` and `kb5-c4`, both settings, 0 of 20,000
without the refresh; `kb5-a4`: READ of size 4 in `at_pos`, CArray.c 276
("20 bytes after 12-byte region"); `kb5-az` reads the later arrays'
99, 98, 97, 96. P7's rule 3 as first written ("copies the bytes and does not
store the value") has that state at once. For an inlined *array* of
pointers no program on today's code shows it: today's bind copies no
element (629-631 re-point the value at the room), and
`rr-inline-pointer-array.raku` shows only that the three declarations
compose.

**A view and an owner** (m6) [read]. The three struct REPRs do not tell them
apart: the body is a pointer and the child table (`MVMCStructBody`), and an
object made by `initialize` (which owns its `calloc`'d block) looks the same
as one made by `MVM_nativecall_make_cstruct` (a view of an inlined member, a
wrapper of a pointer member, of a return value, of `nativecast`, of a
callback's argument, which own nothing). That is the likely reason the
`free` in `gc_cleanup` crashed and was commented out (CStruct.c 798-801):
it would free memory the object does not own, the outer's interior for a
view; `unmanaged_size` has the same "TODO ... when structs properly track
ownership" (825-826). CArray does tell: `managed` is 1 from `initialize`
and 0 from `MVM_nativecall_make_carray`. Under P7 nothing frees a struct's
block, so a view cannot dangle while its outer's block is never freed
(OB99). Whoever fixes OB99 needs both: a mark set by `initialize` alone
("owns its memory"; every other maker leaves the zeroed body's 0), so that
a view is never freed, and a reference from a view to its outer, so that
the outer's block outlives the view.

**The length of an array's view** (I1) [read], [run]. `dim_one` is a local
of the compose (CStruct.c 236-254): the REPR data keeps offsets only, and
the room is not the dimension (`HAS int8 @.a[3]` before an `int32` has 4
bytes). In a struct made by Raku the array Rakudo binds believes it has 4
elements whatever was declared: `second-inline-array-index-three.raku`:
`$struct.b[3] = 99` on `HAS int32 @.b[3]` makes the next member 99 and
`.elems` 4 [run]. The format: `CURRENT_VERSION` 24, `MIN_VERSION` 23
(serialization.c 13-14); upstream moved 23 to 24 in `b34604a62` by writing
one more number in P6opaque's row and reading it `if (reader->root.version
>= 24)`; a struct's REPR data is the last thing `serialize_stable` writes
for an STable (1165-1170) and the rows follow one another in index order
(1352-1354), each row's start in the STables table (1043), which is what an
optional tail would rest on; a reader has no "end of my row" today (it
checks against the end of the whole data).

**The slot number at use** (I3, OB103) [read]. `try_get_slot` (CStruct.c
379-393, CPPStruct.c 370, CUnion.c 316) narrows the boxed integer of the
name map to 32 bits and returns it unchecked; `get_attribute`,
`bind_attribute` and CStruct's spesh hook (995, 1034) index
`flattened_stables`, `attribute_locations` and `struct_offsets` with it. And
wider than the re-review said: the six attribute functions take a
non-negative **hint** as the slot without any check (`slot = hint >= 0 ?
hint : try_get_slot(...)`, CStruct.c 475, 604 and the twins), where P6opaque
bounds it (`hint >= 0 && hint < repr_data->num_attributes`, P6opaque.c 269).
The struct REPRs' `hint_for` answers "no hint", so a hint comes only from
bytecode that carries one.

**The NativeCall reader's other numbers** (m2) [read]. `ret_type` and each
`arg_types[i]` are a type code in bits 1 to 5 (0 to 44, void only for the
return), bit 0 (free the string; refresh the array) and bit 8 (`rw`),
nativecall.h 2-37. A code outside that reaches a `default` that throws, in
every branch but one: a *string* argument at a parameter that is no string
type is `MVM_oops` (nativecall_dyncall.c 1135, libffi 1145), which ends the
process and cannot be caught. That branch does not need a damaged file: it
is the callsite's flag against the parameter's type. [run]
`second/str-arg-at-int-parameter.nqp` (`labs(long)` called through
`boot-foreign-code` with a `str` register): "MoarVM oops: Internal error:
unhandled dyncall argument type for str 8", exit 1, the `try` around it not
entered, on `kb5-c4` and `kb5-zz`, both settings (OB108; from nqp; whether
Rakudo's own dispatcher can be brought to pass a string there was not
tried). On a libffi build the reader also asks `MVM_nativecall_get_ffi_type`
for each code, which answers `ffi_type_void` for one it does not know
(nativecall_libffi.c 45-46). `convention` is another matter: the number is the
backend's (dyncall's `DC_CALL_C_DEFAULT` is 0, libffi's `FFI_DEFAULT_ABI`
is not), a build overwrites it (nativecall.c 617) and Rakudo always builds
over a read body, so a file written on one backend loads on the other
today; and an unknown value is not unsafe at the call (dyncall's `dcMode`
sets an error flag and keeps the default, dyncall_callvm_x64.c 262-264;
libffi's `ffi_prep_cif` answers `FFI_BAD_ABI` and both sites throw, 507-509,
918-920). Bounding it to what this build's backend produces would refuse
files that work.

**Found in passing** (section 6, OB105, OB107, OB109).
- [run] A CArray of CUnion or CPPStruct elements can be written and not
  read: compose and `bind_pos` take both kinds (CArray.c 78-85, 418-429),
  `at_pos` and `make_wrapper` have no case (267-356, 249-266).
  `second-carray-union-elements.raku`: "Unknown element type in CArray" at
  the read, for both.
- [read] CUnion's compose stores its member types and a string member's
  STable by plain assignment (CUnion.c 165, 166, 178, 184, 202, 220, 238)
  where CStruct and CPPStruct use `MVM_ASSIGN_REF` (CStruct.c 209-316).
- [read] The C string of a `Str` member is encoded at the bind (CStruct.c
  669 and the twins) and never freed, not at the next bind and not with the
  struct; the same for a string set through an unmanaged CArray (CArray.c
  393-397; `gc_cleanup` frees the strings of a managed array only).

## 3. The proposal

Each fix gives the behaviour as a testable definition, where it goes,
alternatives, callers, the messages, and the effect on a written file.
"Decided by me" marks what has one defensible answer; the choices are in
section 5.

### P1. OB39: mark a type used where its width is taken (revised after the review)

**Behaviour.** When a native-call REPR takes a width from another type's
storage spec it calls `MVM_6model_note_type_used` on that type, as P6opaque
and VMArray do since Task 1. A later compose of that type to another width
or signedness is then refused by P6int and P6num with the texts they have.

Testable: the stub order of `stub-native-member.raku` is refused at the full
declaration with "MVMP6int: Type byte8 is already in use and cannot be
composed with another width or signedness"; composing the type to the width
already laid out is accepted; a type no layout was taken from composes as
before.

**Where.** The sites of 2.1: a flattened int or num member in the three
struct composes; the element type in CArray's compose when its kind is
numeric; the element type in MultiDimArray's compose and reader when the
slot kind comes from its spec; the referent in NativeRef's compose. In the
struct, CArray and MultiDimArray readers too (P4), so a loaded type marks
what it uses. **No mark on a struct-kind member or element** (m2: nothing
reads it; P2's guard is what protects a struct type). **The marks are made
after the last check** (m2): in a struct compose after
`compute_allocation_strategy` has returned, by a loop over the attributes of
kind "in struct" (a string member has a flattened STable too and gets no
mark); in the others after the new REPR data is installed. A
compose that throws marks nothing.

**Alternatives.** Refuse earlier, at the struct's compose, a member whose
type is not composed: Q5.

**Callers.** [run] The stub order is the one thing found that works today
and is refused then; today it "works" with a wrong layout. [read] The review
found no other path in Rakudo (`CArray[T]` is composed once with `T`
composed; shaped native arrays once per key; a precompiled type is read, not
composed). The census counts it: a `MEMBER ... flattened composed=0` line is
a member laid out from an uncomposed type, a `P6COMPOSE ... would-refuse`
line is a refusal P1 would add. In the seven test files run by hand: none; in the stub
program itself both lines appear.

**Messages.** None new.

**Format.** None; the mark is not written.

### P2. OB58, OB85: a second compose (revised after the review)

**Behaviour.** From the first successful compose, or from a reader's
install:
- CStruct, CPPStruct, CUnion refuse any second compose.
- CArray, MultiDimArray, NativeRef accept a second compose that asks for the
  same layout and refuse one that differs. **The same layout is what
  `repossessed_layout_differs` compares** (2.2). The switch of that function
  becomes a function of its own over a REPR, the held REPR data and the new
  one, that the repossession and these three composes call; the compose
  builds its new block, compares, and on "same" frees the new block and
  keeps the old.
- Every one of the six installs its REPR data only after its last check.
  CArray's store at 31 moves below the checks, and its two refusals stop
  storing NULL: a refused compose leaves what was there (OB85).
  MultiDimArray's compose frees its block when `spec_to_repr_data` throws
  (the review's point 3).

Testable: `recompose/recompose.nqp` with `other`: refused by all six, and
the object made before still reads its values; with `same`: accepted by the
three array and reference REPRs, refused by the three structs; with `fails`
on CArray: refused, the existing array still reads `1,2,3`.

**Where.** A guard at the top of each `compose` on `st->REPR_data`, which is
non-NULL exactly when a compose succeeded or a reader installed it (the
review checked all six; for NativeRef this needs P4's "three zeros install
nothing").

**Alternatives.** All six refuse any second compose (simpler; VMArray and
P6int accept the same layout again, and these three are their neighbours).
Structs accept the same layout too: a comparison exists
(`cstruct_layout_differs`), so cost is not the reason to refuse; the reason
is P6opaque's ruling, that a struct's layout is its identity and no caller
composes one twice. Decided by me: as written.

**Callers.** [read] None composes twice. The census counts every second
compose of the six with "identical" or "differs"; in the seven test files run by
hand there were none, and `recompose.nqp` shows the event fires for all six.

**Messages.** Section 4.

**Format.** None.

### P3. D12, OB83: a type of 1, 2 or 4 bits in nativesizeof and nativecast (revised after the review)

One decision for both (m5), put to the owner as Q2. The two options, each
complete:

**(a) One byte.** `MVM_nativecall_sizeof` answers `(bits + 7) / 8`: 1 for a
type of 1, 2 or 4 bits. `nativecall_cast` reads one byte for such a target,
in both arms and both signednesses: cases 1, 2 and 4 beside case 8 (the switches at 669-682, 684-697, 728-741, 743-756). The value is the whole byte; it is
not masked to the type's width. Testable: `nativesizeof(nibble)` is 1;
`Pointer[nibble].add(2)` moves 2 bytes; both `nativecast-subbyte` programs
read one byte and AddressSanitizer is silent.

**(b) Refuse both.** `MVM_nativecall_sizeof` and both arms of the cast throw
for a target of 1, 2 or 4 bits, with the struct REPRs' wording (section 4).
Testable: both programs and `nativesizeof(nibble)` die with those texts;
`Pointer[nibble]` cannot be moved or dereferenced.

In both, the `default` arm of each `switch` stops being "anything else is 8
bytes": 64 is a case and the default is the existing "Internal error:
unhandled target type".

**What each changes for today's callers.** Today `nativesizeof` of such a
type is 0 and a cast reads 8 bytes, so nothing correct depends on either.
With (a) code that does Pointer arithmetic over such a type starts moving;
with (b) it starts dying. [read] Rakudo's own uses are `bool`, `size_t`,
`ssize_t` and `Pointer[T]` arithmetic and `deref` (`Types.rakumod` 147,
159), all on types of 8 bits or more unless the user's `T` is narrower. The
census counts `nativesizeof` and `nativecast` by width; in the seven test
files run by hand (23 and 9 of them) none was below 8 bits.

**Format.** None.

### P4. OB48, OB55, OB59, OB103: the readers, on P6opaque's model, and the slot at use (revised after the re-review)

**The model** (P6opaque.c 1258-1368, the owner's ruling in Task 3). The
reader notes the row's start (`*(reader->cur_read_offset)`). A **first
pass** allocates nothing: it makes every read, compares every number as the
64-bit value read, and makes every call that can throw (a reference read, a
forced STable, a storage spec). Then the read position is put back and a
**second pass** allocates, reads the same bytes again into the blocks, with
barriers, and installs. Nothing the second pass calls can throw, so nothing
is ever allocated and not installed, and a refused row leaves the STable as
it was. For the three readers whose row is three numbers the first pass is
"read into locals, check, then allocate"; it is the same rule.

**CStruct, CPPStruct, CUnion.** First pass, in the row's order:

| Number | A sound writer writes | Refused |
|---|---|---|
| `struct_size` | 0 to 2147483647 | outside that |
| `struct_align` | 1 or more; 0 only with no attribute | below 0; 0 with attributes; above 2147483647 |
| `num_attributes` | 0 or more (0 with `num_classes` 0 is a compose with an empty MRO) | below 0; above 134217727 (the child slot has 27 bits) |
| `num_child_objs` | the number of attributes that are not flattened numbers | below 0 or above `num_attributes` |
| location, kind bits | 0 to 6 | 7 |
| location, inlined bit | only with a struct or array kind | with kind 0, pointer or string |
| location, from bit 4 | for a flattened number its width in bits: 8, 16, 32 or 64. For the n-th attribute that is not a flattened number: n (the compose numbers them in order, `cur_obj_attr++`) | another width; any other number; at the end, a count that is not `num_child_objs` |
| offset | 0 to `struct_size`; with the member's width, within `struct_size`; in CStruct and CPPStruct not below the attribute before it | otherwise. An offset equal to `struct_size` is sound for a member of no width (an array of dimension 0, last) |
| flag and STable | set for a flattened number and for a string member | kind 0 without an STable |
| member type | a reference | (a read that throws) |
| `num_classes` | 0 or more | below 0; above what is left of the row |
| class key, name map | two references each | (a read that throws) |
| `num_slots` | 0 to `num_attributes` | outside that |
| initialize slot | the index of an attribute that has an STable | below 0, `num_attributes` or more, or an attribute without one |

Each refusal of the table has its own text in section 4 (the re-review's
m1): the child slot's says the slot expected, not the number of attributes;
the initialize slot's says "an attribute without a storage type", because a
string member is accepted there and is not flattened.

The member's width, for the offset check: a flattened number, the width the
location holds, which must be the width its STable's spec gives (the spec is
asked in the first pass, as P6opaque's reader asks it, 1292); a pointer or string
member, a pointer; an inlined struct-kind member, the member type's
`struct_size`, taken after `MVM_serialization_force_stable` on its STable as
MultiDimArray's reader does for its element type, and refused when that type
has no REPR data; an inlined array, no width (its room is bounded by the
next offset, P7). The largest counts are bounded by the reads themselves: a
count larger than the row runs the first pass off the row's end, where the
read throws with nothing allocated.

Second pass: `MVM_calloc` the REPR data and the arrays (one element at least
each), read again, every reference stored with `MVM_ASSIGN_REF` on
`&(st->header)` (the member types, class keys and name maps join
`flattened_stables`: OB59), P1's marks, install.

**CArray.** Read the three into locals. `elem_kind` 1 to 7. `elem_size`: 1,
2, 4 or 8 for a numeric kind (what compose accepts, CArray.c 33-52), a
pointer's size for every other kind. The element type not NULL. Then
allocate, store the type with `MVM_ASSIGN_REF`, mark it when numeric (P1),
install.

**MultiDimArray.** `num_dimensions` below 0 is refused (a sound writer
writes 0 or the composed count, which compose keeps at 1 or more). For a
positive count: read the element type, force its STable and take the spec
into a REPR data **on the stack**; only then allocate, copy, store the type
with the barrier it has, mark (P1), install. Compose has no upper limit on
the count and the reader adds none.

**NativeRef.** Read the three into locals. Three zeros: install nothing
(what the writer wrote for a type without REPR data; `MVM_nativeref_ensure`
already says "not yet composed" for such a type, NativeRef.c 192-193). Else
`primitive_type` one of 1, 2, 3, 10 (int, num, str, uint64), `ref_kind` 1 to
4, `is_unsigned` 0 or 1; then allocate and install. [run] Every NativeRef
row the census saw is in that set (kinds 1 to 4, primitive types 1, 2, 3,
10); none was three zeros.

**The NativeCall REPR's `deserialize`** (revised: m2). Two passes too. The
first reads both names and frees each at once (`MVM_serialization_read_cstr`
returns a block), reads the numbers, makes every reference read, and
refuses:
- `num_args` outside 0 to 32767;
- `ret_type` and each argument type that `MVM_nativecall_get_arg_type`
  cannot produce: bits 1 to 5 hold a type code from 0 to 44 (0, void, for
  the return type only), bit 0 the "free the string" or "refresh the array"
  flag, bit 8 `rw`, and no other bit is set;
- `variadic` other than 0 or 1 (the build stores the answer of an "exists"
  test, nativecall.c 584);
- `convention` outside 0 to 32767, which is its field on a dyncall build,
  and no narrower: the number is the backend's, a build replaces it, and an
  unknown one is not unsafe at the call (2.15). The re-review asked for the
  bound "what `MVM_nativecall_get_calling_convention` produces"; that would
  refuse files that load today.
The second pass reads into the body: the arrays `MVM_calloc`'d (on a libffi
build `ffi_arg_types` with them), `num_args` stored after the arrays are in
place (as the build does, 642-643), the argument infos and the two
references with `MVM_ASSIGN_REF` on `&(root->header)`.

**The slot at use** (new in the second revision; the re-review's I3,
OB103). The row's reader cannot check the name maps: each is a hash object
the row only refers to, read later, and a hand-built type has one too. So
the number is bounded where it is used.
- `try_get_slot` of the three REPRs compares the integer it finds, as the
  64-bit value `MVM_repr_get_int` answers and before it is narrowed to 32
  bits, with 0 and `num_attributes`. For a number outside,
  `get_attribute` and `bind_attribute` throw the text of section 4.
  CStruct's spesh hook (995, 1034) takes such a number as "no slot" and
  leaves the access unspecialised, as it does for a name that is not in the
  map; the interpreter's own op then throws when the access runs. The hook
  does not throw because it runs while a frame is being specialised, not
  in the program's own code.
- The hint: `slot = hint >= 0 && hint < repr_data->num_attributes ? hint :
  try_get_slot(...)` at the six sites, P6opaque's words (P6opaque.c 269). A
  hint outside the attributes is then looked up by name. Today any
  non-negative hint is the slot.
- CUnion's compose stores its member types and a string member's STable
  with `MVM_ASSIGN_REF` on `&(st->header)`, as the other two do (OB107).
Testable: by a unit test in the form of Task 3's (`e8c4fe554`): a name map
that answers 2^32 and one that answers `num_attributes` are refused with the
text; a hint of `num_attributes` reads the attribute the name says.

Testable: the damaged rows of `rows/struct-row.py` (and twins for the other
readers, written with the fix) are refused with the texts of section 4 and
leave nothing under LeakSanitizer; every `.moarvm` of the nqp and Rakudo
builds and suites loads as before.

**Callers.** A reader runs at every load. The census records every struct
row read with its counts and its largest offset, child slot and initialize
slot, and the rows of the other four readers by value; the bounds above are
to be checked against that record before the fix is written. By hand: the
four struct rows of a small precompiled module (40 bytes, 5 attributes, 3
child objects, 2 inlined members at the largest) and the `Outer`-before-
`Inner` order of 2.9. [run] The census of `c18b024`: 6 CStruct rows (the
largest: 168 bytes, 21 attributes, 8 child objects, 3 classes, 3 initialize
slots; largest child slot 7, largest initialize slot 17), no CPPStruct or
CUnion row; 39,972 NativeRef rows, all of primitive types 1, 2, 3, 10 and
kinds 1 to 4; 60 CArray rows, element size 8, kinds 2, 3 and 5; 1,112
NativeCall rows, `num_args` 0 or 1, `variadic` 0; 2 MultiDimArray rows, 0
and 2 dimensions. All inside the bounds. The census did not record a
NativeCall row's `convention`, `ret_type` or argument types.

**Messages.** Section 4: P6opaque's texts with the REPR's name.

**Format.** None; no byte written changes. (Q1g (i) adds the dimensions of
inlined arrays to the rows of CStruct and CPPStruct; it is P7's.)

### P5. OB34: the getter by the box's signedness (revised after the review)

**Behaviour.** `MVM_nativecall_unmarshal_ulong` and `_ulonglong` read a
value whose storage spec says unsigned with `MVM_repr_get_uint`, and any
other value with `MVM_repr_get_int`, as today. The three narrow functions do
not change: their cast already cuts the sign extension off.

Testable: a uint8 box of 255 passed variadically as `%lu` prints 255; an
int8 box of -1 at an `unsigned long` parameter still arrives as 2^64-1 (C's
conversion); a negative big integer still arrives wrapped, it does not
throw.

**Where.** nativecall.c 386-392. **Callers.** [read] m1 of the review. The
census counts every object argument that reaches the five functions by the
box's REPR, width, signedness and sign; by hand one, the uint8 box of
`variadic-unsigned.raku` ("to=ulong repr=P6int bits=8 box_unsigned=1
negative=1"). **Messages, format.** None.

### P6. OB57: the three leaks (revised after the re-review)

**MultiDimArray.** `set_dimensions` frees the block it made when the
compare-and-set fails, before the "can only set dimensions once" throw; the
block was never published, so the free is safe (m3). No early test.
`copy_to` frees the destination's `dimensions` block before it stores the
new one; the clone is not visible to another thread yet. Testable: the two
`leaks/` programs report nothing under `--full-cleanup`.

**The native-call body.** By the state of the body on entry (2.8):
- *built* (it has a library handle): the build is **refused**. Nothing of
  the body changes, nothing is freed.
- *with data and no handle* (a body that was read, or a build whose setup
  threw): the body's names and arrays are freed (the count set to 0 first)
  and the build proceeds: `lib_name`, `sym_name`, `arg_types`, `arg_info`,
  and on a libffi build `ffi_arg_types`, which the reader allocates
  (NativeCall.c 130-135) and the build allocates again (the re-review's
  m3). This is the state Rakudo builds in when it loads a precompiled
  native sub; it must keep working and stops leaking.
- *empty*: as today.
In every state the build first makes everything that can throw (the
encodings, the convention, the argument count, refused above 32767, the
argument types) into locals, and installs into the body only then, so a
throw leaves the body as it was and frees the locals. That holds for
`ffi_arg_types` too: today the build allocates it straight into the body
before the loop that can throw (nativecall.c 624).

**Where.** `MVM_nativecall_build`, nativecall.c 569-660 (the frees, the
locals, 624 for `ffi_arg_types`); MultiDimArray.c for the two frees.

Testable: `leaks/build-twice.nqp` dies at the second build with the text of
section 4; `precomp-native.raku` reports no block from NativeCall.c under
LeakSanitizer; nqp's `t/nativecall/01-basic.t`, **changed to build
`$ptrprint` at 86**, passes.

**Alternatives** (Q4): accept a build that asks for what the body has and
refuse one that differs; or free and rebuild, which the review showed to be
a use-after-free under a concurrent call and to leave specialised code on
the old function.

**Callers.** [run] Rakudo: a body is built once per process, and over a read
body "identical" each time. [read] `!setup` holds a lock and tests the
handle inside it (`NativeCall.rakumod` 337-341), so two threads making a
sub's first call do not both build. nqp: the one test. The census records every
build with the state and with "identical" or "differs".

### P7. OB84, OB86, OB87, OB101: an inlined member is bytes in the outer's memory (revised after the re-review)

The re-review found the rule right for the bytes and not yet for three
things: the lifetime of what lives behind a view (C1), the length of an
array's view (I1), and pointers that travel with a copy (I2). Rules 3, 5 and
6 below are new or rewritten for them; rule 7 is the revision's own (Q1i).

**The definition**, for an inlined member of kind CStruct, CPPStruct, CUnion
or CArray in an outer CStruct, CPPStruct or CUnion:

1. **The room.** The member's room is the bytes of the outer's C memory from
   the member's offset: for a struct-kind member, the member type's
   `struct_size`; for an array, up to the next member's offset, or to the
   outer's `struct_size` for the last member (and in a CUnion). The room
   holds the member's bytes. A pointer is never written into it.
2. **get.** `get_attribute` answers a *view*: an object of the member's
   declared type whose C pointer is the room's address and which owns no
   memory (what `MVM_nativecall_make_cstruct` and its kin make; for an array
   an unmanaged CArray, with the length Q1g rules). It is made at the first
   get, or by a bind (rule 7), and cached in `child_objs`. It is never the
   type object, in any of the three REPRs, whatever the room holds.
3. **bind of a concrete value.** `bind_attribute` copies bytes from the
   value's C memory into the room: for a struct kind `struct_size` bytes;
   for an array of numeric elements the value's counted elements
   (`elems * elem_size`), never more than the room, and the rest of the room
   is zeroed or left as Q1d rules (m4). The value object is not changed and
   is not what the member answers afterwards: `$outer.inner === $value` is
   false, `$outer.inner` is the view. The copy tolerates a value whose
   memory is the room itself or overlaps it. An array of pointer elements:
   Q1h (as recommended, only an array with no counted element is accepted
   and nothing is copied).
4. **Refused**, before anything is stored: a value of another REPR (the
   existing texts); a value whose type is not the member's declared type,
   by STable (Q1b); a type object (Q1c); for an array, a value whose length
   is not known (Q1d); for an array of pointer elements, a value with a
   counted element (Q1h).
5. **The refresh** (C1; replaces "the refresh may drop a cached view").
   `MVM_nativecall_refresh` keeps every cached child whose pointer C did not
   replace, and every view; it drops a child only when the memory says the
   child is no longer what the member is. Per member, with `slot_address`
   the member's address in the outer's C memory:

   | Member | Compared | Equal | Not equal |
   |---|---|---|---|
   | a pointer member of kind CArray, CPointer, CStruct, CPPStruct, CUnion; the child is concrete | what the slot holds, `*(void **)slot_address`, with the pointer the child has (`storage`, `ptr`, `cstruct`, `cppstruct`, `cunion`) | keep the child, and refresh it in turn | C replaced the pointer: drop the child; the next get wraps the new pointer |
   | the same; the cached child is the type object (the slot was NULL) | what the slot holds, with NULL | keep | drop; the next get wraps the pointer |
   | a string member | nothing: a concrete child is a decoded copy and owns nothing | | a concrete child is always dropped, as today, so the next get decodes what C left; a cached type object is kept while the slot is NULL |
   | an inlined member of a struct kind or an inlined array | the room's address, `slot_address` itself, with the pointer the child has | keep the view, and refresh it in turn | cannot happen once rule 3 holds (nothing but a view of the room is cached there); the child is dropped, the safe arm |
   | an element of a CArray of pointer elements (the arm as it is today, 905-948) | what the element holds, `storage[i]`, with the pointer the child has | keep, refresh in turn | drop |
   | a string element of a CArray (today: kept when the element is NULL, 931-933 "TODO") | nothing | | as a string member |

   The three struct REPRs get the same arm: CStruct's and CPPStruct's are
   corrected (today 965 and 1017 take `slot_address` and never dereference
   it; 975-981 and 1027-1033 compare with the child's object body), and
   CUnion gets the arm the function lacks (every member at offset 0). What
   is dropped is the cached child of one member and nothing else; the
   function frees nothing. A dropped child that owned memory (a managed
   array) is freed by the collector once no Raku code holds it, and by then
   the struct no longer points at it, because that is the condition of the
   drop.

   **What owns a bound value's memory.** For a pointer member: the bound
   value object, kept in the outer's `child_objs` from the bind (stored
   after the bind's checks, OB93) and marked by the outer's `gc_mark`, for
   as long as the slot holds the value's pointer as seen at each refresh.
   For what is bound through a view (`$outer.inner.arr := ...`): the view,
   which the outer keeps by the same table and the refresh no longer drops.
   For a struct that wraps C memory and is cached nowhere (`nativecast`, a
   return value, a callback's argument): the wrapper object alone, as
   today; a value bound through such a wrapper lives as long as the program
   keeps the wrapper.

   **No recursion.** Today the function calls itself on every kept child.
   The struct arms keep no struct today, so only arrays nest; with the
   comparison corrected, a ring of structs (`A.next` is `B`, `B.next` is
   `A`) is kept all the way round and a list of structs linked by pointer
   members is as deep as it is long. Today an array of arrays that holds
   itself already overflows the stack (`second-refresh-cycle.raku`, exit 139
   [run], OB104). The corrected function is a loop over a work list, with
   the set of objects already entered, and enters none twice. Both are
   allocated outside the collector's heap, and only when the first child is
   kept; the function allocates nothing from the collector's heap (as today
   [read]), so no object moves while it runs. Every `MVM_exception_throw_adhoc`
   of the function ("bad kind", "bad elem_kind") frees them first.

   **Who runs it** [read], [run]: 2.15. The interpreter's two call paths
   after every native call, on every object argument, in the dyncall and
   the libffi file alike; the `nativecallrefresh` op, interpreted and
   JIT-compiled (a call of the same function); the JIT's own native-call
   path calls no refresh and takes no argument that needs one; no refresh
   runs around a callback.
6. **The length of an array's view**: Q1g. As recommended: the declared
   dimension, kept in the REPR data and in the row's tail; `elems` answers
   it; `at_pos` and `bind_pos` of a view refuse an index below 0 or at or
   past it. A view never grows and never frees. A dimension of 0 (C's
   flexible array member, Q3a) has no length: its view is unchecked, as
   memory that came from C.
7. **What a copied pointer points at keeps its owner** (new; Q1i, as
   recommended). After a struct-kind value is copied into the room, the
   room's view (made now if it is not cached) gets the value's cached
   children, member by member of the member type: for a pointer member the
   view's child is set to the value's child, by `MVM_ASSIGN_REF` on the
   view, and cleared where the value has none cached (the bytes of the room
   are no longer what the view's old child wrapped); for an inlined member
   the same is done between the value's cached view of it, if it has one,
   and the view of the corresponding part of the new room, element children
   of an inlined array of pointers included. A view of the value's own
   memory is never taken. The view is cached in the outer's `child_objs`. So
   `$outer.inner.arr` is the object `$value.arr` is, and the array lives
   while either struct does. A string member's bytes are a C string nobody
   owns (OB109), so both structs may point at it; whoever makes a struct
   free its strings must duplicate them here.
8. **Nothing else of the member's lifetime changes**: `initialize` zeroes
   the room with the rest; `gc_mark` marks the cached view; a view holds no
   reference to its outer (2.15, "a view and an owner").

The same code in the three `bind_attribute`s and the three `get_attribute`s,
which today differ per REPR (2.11). With it, and decided by the author
because each has one answer (the last two are Raku-visible and named in
Q1a):
- the child is stored only after the checks, for every member kind (OB93);
- CUnion's `bind_attribute` gets the two arms it lacks for a pointer member
  of kind CPPStruct or CUnion (OB96);
- CPPStruct's `get_attribute` stops reading an inlined member's room as a
  pointer.

Testable:
- the twelve cases of `inline-members.raku` (eleven, and a refusal at
  compose for an array in a CUnion, if Q1e is ruled as recommended) each
  give: step 4, the room holds `5 6` (for a CUnion value `5`); step 5, the
  get is not the value and reads 5, 6; step 6, writes through the value
  leave the room; step 7, writes through `outer.inner` reach the room and
  not the value;
- `has-array-grow.raku`, `has-array-collect.raku`, the three small-room
  programs, `inline-bind-wider.raku`, `inline-bind-alias.raku`,
  `rr-inline-array-view-bounds.raku` and
  `second-inline-array-index-three.raku` run clean under AddressSanitizer or
  die with a refusal of section 4 (under Q1g (iii) the last two are not
  clean: that is what Q1g decides);
- **the refresh.** `rr-refresh-pointer-member.raku`,
  `rr-view-refresh-owner.raku` and
  `second-inline-struct-pointer-owner.raku`: 0 of 20,000 wrong with the
  refresh as without it, and AddressSanitizer silent on `kb5-a4`'s
  successor. `second-member-after-refresh.raku` (the shape of
  `06-struct.t`'s `MyStruct`, the member read after the call): after the
  refresh `$struct.arr === $before` is True and `$struct.arr.elems` is 2,
  where today the first is False and the second dies with "Don't know how
  many elements a C array returned from a library" [run]; in `06-struct.t`'s
  own terms, after `TakeAStruct($obj)`: `$obj.arr[0] == 1`,
  `$obj.arr[1] == 2`, `$obj.arr.elems == 2`. `second-refresh-union.raku`:
  after C cleared the union, `$union.arr` is the type object, as the
  struct's is. `second-refresh-cycle.raku`: "survived: refresh"; a list of
  200,000 structs linked by a pointer member, made in Raku and refreshed,
  survives too and every node is the object it was. A pointer
  that C did replace: the member answers an object of the new pointer (a
  test with a C function, as `06-struct.t`'s `ReturnAStruct` family);
- `embedded-after-call.raku`: 17 before and after the call, the struct's
  bytes are 17, and `$out.nested` is the object it was before the call.
  `t/04-nativecall/25-embedded.t`'s C function prints "Have 11".

**What changes for code that works today.**
- *CStruct in CStruct, the one combination that copies today.* After
  `$!inner := $value`, writes through `$value` no longer reach the struct,
  and `$outer.inner` is no longer `$value`. Code that keeps the bound object
  and writes through it must write through `$outer.inner`. It is what OB87
  is, it exists in this one combination, and no test of Rakudo relies on it
  [read].
- *The other struct-kind combinations.* Today the room holds a pointer or
  NULL and Raku reads its own value back until the next native call drops
  it (2.11). With the rule, values written before the bind are in the
  struct, C sees them, and they survive a call.
- *An inlined array of a struct made in Raku.* Rakudo's construction keeps
  working with no change to Rakudo: the fresh empty array it binds copies 0
  bytes and is then an ordinary object the collector frees with its own
  block; `$s.b` is a view of the zeroed room. `.elems`, iteration and an
  index past the member: Q1g. Today such a struct aborts the process when
  the collector frees the array, or at a write at index 4 or above; index 3
  of three writes the next member [run].
- *A member read after a native call* is the object it was before the call,
  unless C replaced its pointer. Today it is a new object each time: `===`
  with the earlier one is False, and a bound array has lost its length
  (`.elems` dies) [run].
- *CPPStruct's get of an inlined member* answers a view where today it
  answers the type object for a room whose first 8 bytes are zero (m5):
  `.defined` and `with` on it change. *CUnion's bind* of a CUnion or
  CPPStruct value to a pointer member stores the pointer where today it
  stores NULL (m5).
- *In a CPPStruct,* an `HAS` array is today in effect a pointer to an array
  of its own that grows; with the rule it is the room. In a CUnion it is a
  pointer today, and Q1e recommends refusing the declaration.
- *`t/04-nativecall/25-embedded.t`* (m8): its C function prints "Have 11"
  where today it prints a pointer ("Have 2a67fdb0" in the re-review's run).
  The test passes before and after only because it asserts `lives-ok`. It
  is the one test of Rakudo whose C side changes. A note for a Rakudo
  change, not made here: the test can then assert the value, by a C
  function that returns `out->x` (or by capturing the output), `is
  get-x($out), 17`.
- A subclass instance or a type object bound to an inlined member is refused
  where today it overflows or writes 8 NULL bytes.

**Where.** `get_attribute` and `bind_attribute` of CStruct.c (465-592,
594-722), CPPStruct.c (456-573, 575-691), CUnion.c (402-523, 525-629);
`MVM_nativecall_refresh`, nativecall.c 892-1054; for Q1g (i) the composes
and readers of CStruct and CPPStruct, `MVM_nativecall_make_carray`'s new
sibling for a view with a length, and `at_pos`, `bind_pos` and `elems` of
CArray.c; for (i-b) `deserialize_stable` in serialization.c.

**Alternatives.** Keep and complete the aliasing: re-point the bound value
at the room in all twelve combinations. It needs an "I do not own my memory
any more" state in every value object (a managed CArray must stop freeing
and growing; the block the value had must be freed at the bind), it keeps a
wider value writing over the next members, and one value bound into two
structs still aliases them. It exists today in one combination of twelve.
Rejected; the owner can overrule in Q1a.

**Callers.** The census counts every bind and get of an object member by
outer REPR, kind, inlined or not, concrete or type object, the value's type
against the member's, its size against the member's, and whether the
value's memory is its own or the room of an inlined member. In the suites
(census of `c18b024`): 3 binds to an inlined member, all concrete, all of
the member's exact type, all with memory of their own. What P7 changes
without refusing was not counted; the events for it are written and not
built (section 7).

**Messages.** Section 4. **Format.** None for the rule itself; Q1g (i) adds
the dimensions to the struct rows (Q1g says how).

### P8. OB89 and row 8: an inlined array's dimension (new; the references revised after the re-review)

**Behaviour.** In the struct composes: a negative dimension is refused; the
width is computed in 64 bits and refused when the struct would pass
2147483647 bytes (Q3b), the same limit for every member's running offset; the
dimension count is taken from the `dimensions` object as from any
positional (`MVM_repr_elems` of a concrete object; a type object or a null
is "no dimension"), not from P6opaque REPR data it may not have (row 8). A
dimension of 0 stays accepted (Q3a). An inlined array whose elements are
structs or unions: Q1f. And CStruct's spesh hook leaves an access unspecialised when
the member's offset does not fit the 16-bit operand (OB92): above 65535, or
above 32767 until Task 5 has made the JIT read it unsigned.

Testable: `inline-array-negative.raku` and `inline-array-overflow.raku` die
at compose with the texts of section 4; `dimensions/dimensions-objects.nqp`:
every case as today (`absent` and `hash` no dimension, `list_i` three
elements, the others refused with the texts they have) but `opaque`, a
concrete object that is no positional, which is refused by its own REPR
("This type (%s) does not support elems") where today it is silently no
dimension;
`big-offset.raku`: none wrong at any size.

**Callers.** [read] Rakudo passes an `nqp::list_i` or the `Mu` type object
(`simple-declaration.rakumod` 726-735, `REPRComposeProtocol.nqp` 107-108).
[run] The census records the `dimensions` object's REPR and concreteness and
the first dimension of every inlined array: by hand, 81 type objects, one
VMArray of dimension 3. The census of `c18b024`: 150 CStruct and 16
CPPStruct attributes with a P6opaque type object under the key, 9 CUnion
attributes with none, 7 CStruct attributes with a concrete VMArray
(dimensions 3 and 4); no other concrete object.

**Messages.** Section 4. **Format.** None.

### P9. OB88: a struct type that is not composed (new)

**Behaviour.** The four sites of 2.12, and their twins in the other two
REPRs, refuse a type without REPR data: `MVM_nativecall_sizeof`; the three
`MVM_nativecall_make_*` (so `nativecast`, a native call's return value and
`cglobal`); the three `initialize`; and the compose of an inlined array of a
struct kind (not needed if Q1f is ruled as (i), which refuses such an array
altogether).
`MVM_nativecall_make_carray` gets CArray's existing refusal.

Testable: the four programs die with the texts of section 4, at compile
time, with no signal.

**Messages.** Section 4. **Format.** None.

## 4. Every message, word for word (revised after the re-review)

`%s` for a type is `MVM_6model_get_stable_debug_name` (`<anon>` without a
name). `CStruct` in a text stands for the REPR of the file it is in; where a
site serves more than one REPR the name is a `%s` and the row says so. A
number from a row is printed as the 64-bit value read, before it is narrowed;
a count from `MVM_repr_elems` is unsigned and printed with `PRIu64` (m1 e).
Rows changed or added by the second revision are marked with the finding.

| Fix | Site | Text | Neighbour |
|---|---|---|---|
| P1 | P6int, P6num compose | none new | "MVMP6int: Type %s is already in use and cannot be composed with another width or signedness" |
| P2 | struct composes | `CStruct: Type %s is already composed` | P6opaque.c 753 "Type %s is already composed" |
| P2 | CArray compose | `CArray: Type %s is already composed with another element type` | VMArray.c 1537 "MVMArray: Type %s is already composed with another element kind" |
| P2 | MultiDimArray compose | `MultiDimArray: Type %s is already composed with another element type or number of dimensions` | the same |
| P2 | NativeRef compose | `NativeRef: Type %s is already composed with another referent type or reference kind` | the same |
| P3 (b) | `MVM_nativecall_sizeof` | `NativeCall op sizeof only supports native types that are a multiple of 8 bits wide (was passed: %d)` | CStruct.c 338; nativecall.c 884 "NativeCall op sizeof expected ..." |
| P3 (b) | `nativecall_cast` | `Native call cast only supports native types that are a multiple of 8 bits wide (was passed: %d)` | CStruct.c 338; nativecall.c 862 "Native call cast expected ..." |
| P4 | struct readers | `Serialization error: CStruct's number of attributes out of range (%"PRId64").` | P6opaque.c 1287, the same words |
| P4 | struct readers | `Serialization error: CStruct's number of classes out of range (%"PRId64").` | P6opaque.c 1349 |
| P4 | struct readers | `Serialization error: CStruct's struct size out of range (%"PRId64" bytes).` | P6opaque.c 1307 "... object size out of range (%"PRIu64" bytes)." |
| P4 | struct readers | `Serialization error: CStruct's struct alignment out of range (%"PRId64").` | the same form |
| P4 (m1 c) | struct readers, `num_child_objs` below 0 or above the number of attributes | `Serialization error: CStruct's number of child objects out of range (%"PRId64").` | the same form |
| P4 (m1 a) | struct readers, a child slot that is not the next one (the n-th attribute that is no flattened number has slot n) | `Serialization error: CStruct's attribute %"PRId64" has child object slot %"PRId64" where slot %"PRId64" is expected.` | new, in that form; replaces "... %s slot out of range (slot, attributes)" for the child slot, whose bound is not the number of attributes |
| P4 (m1 a) | struct readers, at the end of the attributes | `Serialization error: CStruct's number of child objects (%"PRId64") is not the number its attributes need (%"PRId64").` | new, in that form |
| P4 (m1 c) | struct readers, `num_slots` outside 0 to the number of attributes | `Serialization error: CStruct's number of initialize slots out of range (%"PRId64").` | the same form as the counts |
| P4 | struct readers, an initialize slot below 0 or not below the number of attributes | `Serialization error: CStruct's initialize slot out of range (slot %"PRId64", %"PRId64" attributes).` | P6opaque.c 1254, the same words |
| P4 (m1 b) | struct readers, an initialize slot that names an attribute without an STable | `Serialization error: CStruct's initialize slot %"PRId64" is an attribute without a storage type.` | replaces "... is not a flattened attribute", which is false for a string member (it has an STable and is not flattened) |
| P4 | struct readers | `Serialization error: CStruct's attribute %"PRId64" has an unknown kind (%"PRId64").` | new, in that form |
| P4 (m1 c) | struct readers, the inlined bit with kind 0, pointer or string | `Serialization error: CStruct's attribute %"PRId64" is marked inlined with a kind that cannot be (%"PRId64").` | new, in that form |
| P4 (m1 c) | struct readers, a flattened number whose width is not 8, 16, 32 or 64, or not the width its STable's spec gives | `Serialization error: CStruct's attribute %"PRId64" has a width that is not its type's (%"PRId64" bits).` | new, in that form |
| P4 (m1 c) | struct readers, kind 0 without an STable | `Serialization error: CStruct's attribute %"PRId64" is a flattened number without a storage type.` | new, in that form |
| P4 | struct readers | `Serialization error: CStruct's attribute %"PRId64" lies outside the struct (offset %"PRId64", struct size %"PRId64").` | new, in that form |
| P4 (m1 c) | CStruct's and CPPStruct's readers, an offset below the one before | `Serialization error: CStruct's attribute %"PRId64" lies before the attribute before it (offset %"PRId64" after %"PRId64").` | new, in that form |
| P4 | struct readers | `Serialization error: CStruct's attribute %"PRId64" inlines a type that is not composed.` | new, in that form |
| P4 (Q1g i) | CStruct's and CPPStruct's readers, a dimension below 0 or whose elements pass the room | `Serialization error: CStruct's attribute %"PRId64" has an inlined array dimension out of range (%"PRId64").` | new, in that form |
| P4 (I3) | `try_get_slot` of the three structs, a name map's slot below 0 or not below the number of attributes | `CStruct: attribute slot out of range (slot %"PRId64", %"PRId32" attributes)` | new; the map is an object, hand-built or from a file, so no "Serialization error" |
| P4 | CArray reader | `Serialization error: CArray's element kind out of range (%"PRId64").`, `Serialization error: CArray's element size out of range (%"PRId64" bytes).`, `Serialization error: CArray has no element type.` | the same form |
| P4 | MultiDimArray reader | `Serialization error: MultiDimArray's number of dimensions out of range (%"PRId64").` | P6opaque.c 1287 |
| P4 | NativeRef reader | `Serialization error: NativeRef's primitive type out of range (%"PRId64").`, `Serialization error: NativeRef's reference kind out of range (%"PRId64").` | the same form |
| P4 (m1 c) | NativeRef reader, `is_unsigned` not 0 or 1 | `Serialization error: NativeRef's unsigned flag out of range (%"PRId64").` | the same form |
| P4 | NativeCall reader | `Serialization error: NativeCall's number of arguments out of range (%"PRId64").` | the same form |
| P4 (m2) | NativeCall reader, `ret_type` | `Serialization error: NativeCall's return type out of range (%"PRId64").` | the same form |
| P4 (m2) | NativeCall reader, an argument type (void among them) | `Serialization error: NativeCall's argument %"PRId64" has a type out of range (%"PRId64").` | the same form |
| P4 (m2) | NativeCall reader, `convention` outside 0 to 32767, `variadic` not 0 or 1 | `Serialization error: NativeCall's calling convention out of range (%"PRId64").`, `Serialization error: NativeCall's variadic flag out of range (%"PRId64").` | the same form |
| P6 | `MVM_nativecall_build`, a built body | `Native call site for symbol '%s' is already built and cannot be built again` | nativecall.c 558 "Cannot locate symbol '%s' in native library '%s'"; P6int's "... and cannot be composed ..." |
| P6 (m1 e) | `MVM_nativecall_build` | `Native call cannot have more than 32767 arguments (got %"PRIu64")` | nativecall.c 66 "Cannot use 'void' type except for on native call return values" |
| P7 | bind, another type | `Can only store an object of the attribute's own type in an inlined CStruct slot in CStruct` (the first REPR is the member's, the second the outer's) | CStruct.c 637 "Can only store CStruct attribute in CStruct slot in CStruct" |
| P7 | bind, a type object | `Cannot store a type object in an inlined CStruct slot in CStruct` | the same |
| P7 | bind, an array of unknown length | `Cannot store a CArray of unknown length in an inlined CArray slot in CStruct` | the same; CArray.c 462 "Don't know how many elements a C array returned from a library" |
| P7 (Q1h i) | bind, an array of pointer elements that holds elements | `Cannot store a CArray that holds elements in an inlined CArray slot of pointers in CStruct` | the same |
| P7 (Q1h iii) | struct composes | `CStruct: can't inline a CArray attribute whose elements are pointers` | CStruct.c 230 |
| P7 (Q1i iii) | bind, a struct value with a concrete child | `Cannot store a CStruct whose pointer members hold objects in an inlined CStruct slot in CStruct` | CStruct.c 637 |
| P7 (Q1g i, ii) | CArray `at_pos`, `bind_pos` of a view with a length | `CArray: Index out of bounds` | VMArray.c 162 "MVMArray: Index out of bounds" |
| P7 (Q1e) | CUnion compose | `CUnion: can't inline a CArray attribute` | CUnion.c 191 "CUnion: can't inline a CStruct attribute before its type's definition" |
| P7 (Q1f ii) | `get_attribute`, `bind_attribute` | `CStruct can't perform get on an inlined CArray attribute of struct elements yet`, `CStruct can't perform bind on an inlined CArray attribute of struct elements yet` | CStruct.c 485 "CStruct can't perform boxed get on flattened attributes yet", 614 |
| P7 (Q1f i) | struct composes | `CStruct: can't inline a CArray attribute whose elements are structs or unions` | CStruct.c 230 |
| P8 | struct composes | `CStruct: an inlined CArray attribute cannot have a negative dimension (%"PRId64")` | CStruct.c 177 "Only one dimensions supported in CStruct attribute" |
| P8 | struct composes | `While composing %s: struct too large (%"PRIu64" bytes); a CStruct can have %d at most` with 2147483647 | P6opaque.c 928 "While composing %s: Object too large (%"PRIu64" bytes); an object can have %d at most" |
| P9 (m1 d) | `MVM_nativecall_sizeof`, one site for the three struct REPRs | `%s: must compose %s before asking for its size` (the first `%s` is the type's REPR name: CStruct, CPPStruct or CUnion) | P6opaque.c 2697 "P6opaque: must compose %s before asking for the offset of an attribute" |
| P9 | the three `initialize`, the three `MVM_nativecall_make_*` (one REPR each) | `CStruct: must compose %s before allocating` | P6opaque.c 96, the same words |
| P9 | `MVM_nativecall_make_carray` | `CArray type must be composed before use` | CArray.c 112, the same text |
| P9 | struct composes, an inlined array of a stubbed struct | `CStruct: can't inline a CArray attribute before its element type's definition` (not needed under Q1f (i)) | CStruct.c 230 |
| Q5 (b) | struct composes | `CStruct: can't lay out an attribute of type %s before its type's definition` | CStruct.c 269 |
| Q7a | CArray `at_pos`, `bind_pos`, a negative index into a managed array | `CArray: Index out of bounds` | VMArray.c 162 "MVMArray: Index out of bounds" |
| Q7h | the string branch of the two `MVM_nativecall_dispatch` | `Internal error: unhandled dyncall argument type %d processing str argument %d in MVM_nativecall_dispatch` (`libffi` in the libffi file) | nativecall_dyncall.c 1093-1095, the integer branch's words |

## 5. Questions for the owner (revised after the re-review)

Each question stands alone: the choice, the facts needed to choose (with the
census figures that bear on it), the recommendation, the texts word for
word. A line per question answers it ("Q1a: copy", "Q1g: (i-b)"). The census
is that of `c18b024` (`kb-nativecall-raw/census/summary.txt`: 1,435
processes, the nqp build and `make test`, the Rakudo build and `make test`);
it has none of the events added in this revision (section 7), which are not
built. In every text `CStruct` stands for the REPR of the file the text is
in, and `%s` for a type is its debug name. There is no Q6: it is under
"Decided by the author" at the end. Q1i is new in this revision and was not
in the re-review.

**A fact before Q1, not a choice (the re-review's C1, OB101).** Today, on
every native call that takes a struct, the refresh that follows the call
drops the cached child of every pointer member and of every view of an
inlined struct member, whether or not C changed anything. The cached child
is the only owner of what was bound in Raku, so a `CArray` bound to a struct
member is collected after the call and the struct keeps pointing at freed
storage: a use after free from plain Raku [run: 20,000 of 20,000 structs
read garbage after `refresh`, 0 of 20,000 without it, on `kb5-zz` and
`kb5-c4`; AddressSanitizer on `kb5-a4`: READ in `at_pos`, CArray.c 276]. The
fix is in `MVM_nativecall_refresh` (P7 rule 5), it is in Task 4 whatever is
ruled below, and P7 cannot stand without it: P7 makes every inlined member a
view, and a view is such an owner. With the fix a member read after a call
is the object that was bound (`===` holds, `.elems` of a bound array works
where today it dies), unless C replaced the pointer. The same function
overflows the stack on an array of arrays that holds itself [run, OB104]; the
corrected function is a loop with a set of the objects it has entered.

**Q1a. What an inlined (`HAS`) member is: copy, or alias.**
- *copy* (P7): the member's room in the outer's memory holds the member's
  bytes; a get answers a view of the room; a bind copies the value's bytes
  into the room and leaves the value object as it was.
- *alias*: the bound value object becomes the member (it is re-pointed at
  the room, in all twelve combinations of outer and member kind).

Facts. Today the bytes are in the room in one combination of twelve
(CStruct in CStruct), and that one aliases [run, 2.11]; the alias is what
makes OB84, OB86 and OB87 memory-unsafe (a wider value writes over the next
members; a managed array is freed and reallocated inside the struct's
block: `has-array-collect.raku` and `has-array-grow.raku` abort ordinary
builds). C copies. Rakudo's construction needs no change under copy and its
six test files with `HAS` keep passing by reading (the new behaviour was run
nowhere: there is no code). Census: 17 inlined members are declared in the
suites (7 arrays, 6 structs and 2 unions in a CStruct, 2 structs in a
CUnion); 3 binds to an inlined member (2 arrays at construction, the union
of `25-embedded.t`).

What changes for code that works today, under copy:
1. *CStruct in CStruct.* After `$!inner := $value`, a write through `$value`
   no longer reaches the struct and `$outer.inner` is no longer `$value`.
   No test relies on it [read]. The census cannot count it: the value and
   the member are one object today; its upper bound is the new event
   `ACCESS_AFTER_BIND` (not built).
2. *An inlined array of a struct made by Raku* is a view of the room, not
   the array Rakudo bound at construction. Its length is Q1g. Today such a
   struct aborts the process when the collector frees the array, or at a
   write at index 4 or above; index 3 of an array of three writes the next
   member [run, `second-inline-array-index-three.raku`].
3. *CPPStruct's get of an inlined member* no longer answers the type object
   when the room's first 8 bytes are zero: it answers a view, always. Code
   that asks `.defined` or `with` of such a member changes (the re-review's
   m5).
4. *CUnion's bind of a CUnion or CPPStruct value to a pointer member* stores
   the value's pointer where today it stores NULL (OB96): C sees the pointer
   (m5).
5. *`t/04-nativecall/25-embedded.t`*: its C function prints "Have 11"
   (hexadecimal for the 17 the test stored) where today it prints a
   pointer's value. The test passes before and after because it asserts
   only `lives-ok` (m8).
6. A subclass instance, a type object or an array of unknown length bound to
   an inlined member is refused (Q1b, Q1c, Q1d) where today it overflows or
   writes 8 NULL bytes.

*Recommend: copy.* Texts: none of its own; the refusals are Q1b to Q1i.

**Q1b. A value that is not of the member's own type, bound to an inlined
member.** (i) Refuse, by STable. (ii) Accept any value of the member's REPR
and copy the smaller of the two sizes.

Facts. Under copy both are memory-safe. (ii) slices a subclass as C++ does
and lets the bytes of a narrower or unrelated struct in. Under (i)
`CArray[long]` and `CArray[int64]` are different types, though one layout,
and a value of one is refused at a member of the other. `CArray[T]` is one
type across files and across a precompiled module [run,
`rr-carray-type-identity.raku`], so what Rakudo's construction binds is of
the exact type. Census: binds to an inlined member of a value not of the
member's own type: 0 of 3. (One such bind to a *pointer* member, `06-struct.t`'s
`CArray[long]` at `has CArray $.arr`: not inlined, not touched by this.)

*Recommend: (i), refuse.* Text:
`Can only store an object of the attribute's own type in an inlined CStruct slot in CStruct`
(the first REPR name is the member's, the second the outer's).

**Q1c. A type object bound to an inlined member.** (i) Refuse. (ii) Zero
the room.

Facts. Today it writes 8 NULL bytes into a room of any size (an overflow for
a room under 8 bytes) and clears the cached child. An inlined member cannot
be absent. Census: binds of a type object to an inlined member: 0 of 3.
(One type object bound to a pointer member, `06-struct.t`'s `clear-array`:
not inlined, keeps working.)

*Recommend: (i), refuse.* Text:
`Cannot store a type object in an inlined CStruct slot in CStruct`

**Q1d. An array bound to an inlined array.** In all three the copy never
passes the room.
- (i) Refuse a value of unknown length (an array that came from C); copy the
  value's counted elements; leave the rest of the room as it was.
- (ii) The same, and zero the rest of the room.
- (iii) Copy the room's size from any value, of known length or not.

Facts. (iii) reads past a source shorter than the room. Under (i), binding
`CArray[int32].new(1, 2)` to a member of four after `a[3] = 7` keeps the 7.
Under (ii) the member then reads 1, 2, 0, 0, which is what the bound array
itself answers for the indexes past its two elements (a managed array
answers 0 there, CArray.c 274). What Rakudo's construction binds is an empty
array into a zeroed room: (i) and (ii) do the same there. In (i) and (ii) a
value with more counted elements than the member has is cut to the member,
silently; say so if that should be a refusal instead. Census: binds to an
inlined array of an array of unknown length: 0 (both binds are of a managed
array).

*Recommend: (ii).* Text of the refusal in (i) and (ii):
`Cannot store a CArray of unknown length in an inlined CArray slot in CStruct`

**Q1e. A `HAS` array declared in a CUnion.** (i) Refuse the declaration at
compose. (ii) Lay it out inline as CStruct does, with P8's checks. (iii)
Leave it a pointer, as today, and keep it registered (OB95).

Facts. Today it is silently a pointer: `char a[3]` gives the union size 8
where C gives 3 [run]. A union whose array is no larger than a pointer and
is not its widest member has C's size by accident, and code that never
touches the member from Raku is right with it: (i) breaks that declaration,
(ii) keeps it and gives every other such union C's size, another size than
it has today. A refusal can be lifted later; a layout cannot be changed
twice. Census: `HAS` arrays declared in a CUnion: 0.

*Recommend: (i), refuse*; a close call. Text:
`CUnion: can't inline a CArray attribute`

**Q1f. An inlined array whose elements are structs or unions.** (i) Refuse
the declaration at compose. (ii) Keep the layout; refuse the access:
`get_attribute` of the member throws, `bind_attribute` accepts only an array
with no counted element (what Rakudo's construction binds) and copies
nothing. (iii) Leave it and keep it registered (OB94).

Facts. It is laid out as the structs, which is C's layout, and read as
pointers: a SEGV from Raku at an address taken from the struct's bytes [run,
`inline-struct-array.raku`]. What works today: a struct that came from C
whose such member Raku never touches; (i) breaks that, (ii) keeps it. Making
CArray read struct elements in place is a feature in either case. Census:
inlined arrays by element: 7, all of a P6int element; none of a struct.

*Recommend: (ii).* Texts:
`CStruct can't perform get on an inlined CArray attribute of struct elements yet`,
`CStruct can't perform bind on an inlined CArray attribute of struct elements yet`;
under (i): `CStruct: can't inline a CArray attribute whose elements are structs or unions`

**Q1g. The length of a view of an inlined array** (the re-review's I1).
Under copy the inlined array of every struct is a view, and a view has no
length today.
- (i) The declared dimension, kept in the REPR data: `.elems` and iteration
  answer it; an index below 0 or at or past it is refused. It has to be in
  the written row, and there are two ways:
  - (i-a) the serialization format moves from version 24 to 25;
  - (i-b) the row gains a tail that an old reader never reaches, and the
    version stays.
- (ii) The room's length in elements (from the offsets the row already has):
  no change to the row; the padding counts.
- (iii) None: unchecked, `.elems` dies ("Don't know how many elements a C
  array returned from a library"), as for a struct that came from C today.

Facts.
- *What an index past the member does today.* Struct made by Raku: index 3
  of `HAS int32 @.b[3]` writes the next member, silently, and `.elems` then
  says 4 [run]; index 4 and above is `realloc()` of a pointer into the
  struct's block, exit 134 [run]. Struct from C: any index is written
  unchecked, `a[4]` of `a[3]` changes the next member, `a[16]` is a WRITE
  past a 16-byte block on `kb5-a4`, `.elems` dies [run,
  `rr-inline-array-view-bounds.raku`].
- *Under each option.* (i): refused at the dimension. (ii): `HAS int8 @.a[3]`
  before an `int32` has a room of 4, so index 3 is accepted and writes the
  padding, `.elems` is 4; past the room is refused. (iii): the next member,
  then past the block, silently; and P7 then turns today's abort into silent
  corruption.
- *What (i) and (ii) change for a struct that came from C.* `.elems` and
  iteration of its inlined array answer where today they die. And an index
  past the length is refused where today it is written: a declaration that
  says `[1]` for a longer trailing array (the old C idiom) stops working
  past index 0 under (i). A dimension of 0 is the way to say that, and its
  view stays unchecked (Q3a).
- *Where the dimension would be kept.* A new array `inlined_array_dimensions`
  in `MVMCStructREPRData` and `MVMCPPStructREPRData`, one `MVMint32` per
  attribute beside `struct_offsets`: the dimension for an inlined array, 1
  for one declared without a shape (the room it gets today), -1 for every
  other attribute. CUnion needs none if Q1e is ruled (i). The view itself
  needs one new `MVMint32` in `MVMCArrayBody` ("the length is known"), which
  fits the body's padding on a 64-bit build: `sizeof(MVMCArray)` does not
  change there.
- *What the row gains.* After the initialize slots, one integer per inlined
  array, in attribute order.
- *(i-a), the version.* There is no `MVM_SERIALIZATION_VERSION`; the format
  version is `CURRENT_VERSION` 24 and `MIN_VERSION` 23 in serialization.c
  13-14. Upstream's own way to add a number to a row is this one:
  `b34604a62` moved 23 to 24 for P6opaque's unsigned box slot, written always
  and read `if (reader->root.version >= 24)` (P6opaque.c 1202, 1328, 1409).
  So: 25, `MIN_VERSION` stays 23, a row of version 23 or 24 has no dimension
  and its views take the room's length. What it costs: every `.moarvm` file
  a fixed build writes says 25, with or without a struct in it, and every
  MoarVM that knows 24 refuses it ("Unsupported serialization format version
  25 (current version is 24)", serialization.c 2035-2038). For this
  campaign: the C control and the port both get the fix and read each
  other's files; but once nqp and Rakudo are rebuilt by a fixed build, no
  earlier prefix (`kb1` to `kb5`, `base`) can run them, so a comparison
  against an earlier prefix needs stage files built by an earlier MoarVM
  (which a fixed one reads). And the number 25 is upstream's to give: with no
  upstream PR open for it, the next upstream change of the format takes 25
  for something else.
- *(i-b), the tail.* It can avoid the version: a struct's REPR data is the
  last thing written for its STable (serialization.c 1165-1170), the rows
  are written one after another in index order (1352-1354), and each row's
  start is in the STables table; so the bytes between the end of the
  initialize slots and the start of the next row are a tail that a reader of
  today never reads (it reads by offset and stops). The new reader needs to
  know where its row ends, which it does not today: one new field of the
  reader, set in `deserialize_stable` from the next table entry (or the end
  of the data for the last row). A file written by a fixed build loads in an
  unfixed one and the other way round; no prefix is retired. What it costs:
  it rests on two properties of the writer that the format does not state
  (REPR data last; rows contiguous and in order), and a damaged file can make
  a tail appear; each dimension read is therefore bounded by the room
  (dimension times element size within the room), so a wrong tail cannot
  pass the room.
- Census: 7 inlined arrays are declared in the suites, dimensions 3 and 4,
  all of a numeric element; `.elems` on one, and indexes past the dimension
  or the room, are the new events `ARRAY_ROOM` (not built).

*Recommend: (i-b).* The dimension is the only length that is the
declaration's; the tail costs no file and no prefix, and its two
assumptions are checked by a test that reads a file written by an unfixed
build and one written by a fixed build. (i-a) is the cleaner mechanism and
the right one the day the fix goes upstream. Texts: an index refused,
`CArray: Index out of bounds`; a damaged row,
`Serialization error: CStruct's attribute %"PRId64" has an inlined array dimension out of range (%"PRId64").`

**Q1h. An inlined array whose elements are pointers** (Str, CArray,
CPointer; the re-review's I2). Copying such an array's elements into the
room copies pointers whose owner is the bound value: a managed `CArray[Str]`
frees its strings when it is collected, the elements of a managed
`CArray[CArray[T]]` free their storage.
- (i) A bind accepts only an array with no counted element, which is what
  Rakudo's construction binds; elements are then set through the view
  (`$s.p[0] = $pointer`), which keeps each element's object as its own
  child.
- (ii) Copy the pointers and keep the owners: the view takes over the
  value's element objects; strings are duplicated.
- (iii) Refuse such declarations at compose.

Facts. The three declarations compose today, a pointer per element
(`nativesizeof` 32 for two elements between two `int64`) [run,
`rr-inline-pointer-array.raku`]. No program on today's code shows the
problem for arrays: today's bind copies no element (it re-points the array
at the room). The nearest case that copies today is Q1i's. Under (i) a
string set through a view is encoded into memory nobody frees, as a `Str`
member's is today (OB109). (iii) breaks a declaration over C memory that
Raku only reads. Census: the 7 inlined arrays of the suites all have numeric
elements; binds of such an array with counted elements are the new event
`BIND_INLINED_ARRAY` (not built).

*Recommend: (i).* Text:
`Cannot store a CArray that holds elements in an inlined CArray slot of pointers in CStruct`;
under (iii): `CStruct: can't inline a CArray attribute whose elements are pointers`

**Q1i. A struct value whose pointer members hold Raku objects, bound to an
inlined member** (new in this revision; the same ownership as Q1h, for a
struct). The copied bytes include the value's pointers; what they point at
is owned by the value object alone (its cached children).
- (i) The view of the room takes over the value's cached children of its
  pointer members (and, member by member, those of the value's own inlined
  members). `$outer.inner.arr` is then the same object as `$value.arr`: two
  structs that point at one array, as after a struct assignment in C, the
  array alive while either is.
- (ii) The outer keeps the value object itself alive beside the view, as a
  hidden owner, until the member is bound again.
- (iii) Refuse a value that holds a concrete child.

Facts. On today's code, in the one combination that copies:
`second-inline-struct-pointer-owner.raku` (an `Inner` with a `CArray` bound
in `TWEAK`, bound to `HAS Inner` in the outer's `TWEAK`): once the value is
no longer the member's cached child (today: after the refresh, OB101),
20,000 of 20,000 structs read garbage through `$outer.inner.arr`, 0 of
20,000 without the refresh, on `kb5-zz` and `kb5-c4`, both settings;
`kb5-a4`: READ of size 4 in `at_pos`, CArray.c 276. A rule that copies the
bytes and keeps nothing of the value has that state at once, without any
refresh. (ii) keeps an owner alive after C or Raku replaced the pointer in
the room (a block held too long, no fault). (iii) refuses a bind that works
today until the next native call. Census: the one struct-kind bind to an
inlined member in the suites is `25-embedded.t`'s union of one `int64`, no
child; the count of children per bound value is the new event
`BIND_INLINED_STRUCT` (not built).

*Recommend: (i).* Text, under (iii) only:
`Cannot store a CStruct whose pointer members hold objects in an inlined CStruct slot in CStruct`

**Q2. A type of 1, 2 or 4 bits in `nativesizeof` and `nativecast`** (D12,
OB83; one answer for both). (a) One byte: `nativesizeof` answers 1, a cast
reads one byte. (b) Refuse both.

Facts. Today `nativesizeof` of such a type is 0 and a cast reads 8 bytes
from the source (READ of size 8 past a one-byte source at nativecall.c 696
and 755 on `kb5-az` and `kb5-a4`) [run]. For (a): the spec's "on the model
of OB28: one byte", and P6opaque gives such an attribute a byte. For (b):
every storage REPR of this layer refuses such a type (the three structs,
CArray), so (a) sizes a type nothing here can hold. And under (a) the byte
read is not masked to the type's width: a 4-bit unsigned type read through a
cast can answer 255. Either closes OB83. Census: 57 `nativesizeof` and 41
`nativecast`, none of a type under 8 bits.

*Recommend: (a), as the spec says.* Texts, under (b) only:
`NativeCall op sizeof only supports native types that are a multiple of 8 bits wide (was passed: %d)`,
`Native call cast only supports native types that are a multiple of 8 bits wide (was passed: %d)`

**Q3a. An inlined array of dimension 0.** (i) Accept. (ii) Refuse. A
negative dimension is refused in both.

Facts. Dimension 0 is C's flexible array member; today its construction
overflows by the 8-byte pointer store [run], which P7 removes. Its view has
no length under any answer to Q1g: the elements are past the struct, in
memory that belongs to whoever allocated it, so an index is unchecked and
`.elems` dies, as for an array that came from C. For a struct made by Raku
that is a write past the block at any index; the REPRs cannot tell such a
struct from one over C's memory today (OB99's note), so it cannot be
refused there yet. Census: inlined arrays with a dimension: 7, smallest 3,
largest 4; of 0: 0; below 0: 0.

*Recommend: (i), accept.* Text of the negative refusal:
`CStruct: an inlined CArray attribute cannot have a negative dimension (%"PRId64")`

**Q3b. The largest struct.** (i) 2,147,483,647 bytes, what the size and
offset fields hold; CStruct's specialiser then leaves an access alone when
the member's offset does not fit its 16-bit operand (OB92). (ii) 65,535
bytes, so that every offset fits the operand.

Facts. Today a width is 32-bit arithmetic on an unchecked dimension
(`@.a[536870912]` of `int8` gives size 8) [run], and a member at offset
70,008 is read and written at another offset by specialised code [run,
OB92]. The precedent: in Task 3 the owner capped P6opaque at 65,528 bytes.
The difference: a P6opaque object's size is a 16-bit field of the object
header; a struct's size is a 32-bit field of its REPR data and a C struct
over 64 KiB is ordinary. Census: largest struct read from a file 168 bytes;
largest member 320 bits.

*Recommend: (i).* Text:
`While composing %s: struct too large (%"PRIu64" bytes); a CStruct can have %d at most`
(with 2147483647, or 65535 under (ii)).

**Q4. A second build of a native-call body.** (a) Refuse a second build of
a *built* body (one with a library handle); a body with data and no handle
(read from a file, or a build whose setup threw) has its names and arrays
freed, the libffi argument type array `ffi_arg_types` among them, and is
built. (b) Accept a second build that asks for what the body has; refuse
one that differs. (c) Free and rebuild.

Facts. Today a build over a built body leaks the old library name and both
arrays, keeps the old function whatever symbol is asked for, and takes a
second reference on the library [read]; a build over a read body leaks the
reader's blocks on every load of a precompiled module whose native sub was
called while it was compiled [run, LeakSanitizer]. (c) is a use after free
for a thread inside the call, and specialised code stays on the old
function [read]. Rakudo builds a body once per process, under a lock, and
over a read body. Census: 235 builds: 233 of an empty body, 1 of a read body
(identical to what it held), 1 of a built body, nqp's
`t/nativecall/01-basic.t` line 86, which builds `$printf` a second time
where it means `$ptrprint`. (a) and (b) both need that test changed to build
`$ptrprint`, a change in the nqp repository.

*Recommend: (a).* Texts:
`Native call site for symbol '%s' is already built and cannot be built again`,
`Native call cannot have more than 32767 arguments (got %"PRIu64")`

**Q5. A native type stubbed, used in a struct or CArray, then declared**
(OB39 from Raku). (a) P1 as it is: the declaration is refused with P6int's
text, as it already is for an ordinary class since Task 1. (b) Refuse
earlier, at the struct's compose, a flattened member whose type is not
composed.

Facts. Today the order is accepted and the layout is wrong (`nativesizeof`
16 where C gives 2; 300 stored reads back 44) [run]. Under (b) the error
names the struct, where the mistake is; but it is a second rule beside
P6opaque's, and it refuses a struct made over a P6int type that is never
composed and means 64 bits (hand-built nqp types do that). Census: composes
P1 would refuse: 0; flattened members laid out from a type that was not
composed: 0 of 130.

*Recommend: (a).* Texts: (a) none new, P6int's
`MVMP6int: Type %s is already in use and cannot be composed with another width or signedness`;
(b): `CStruct: can't lay out an attribute of type %s before its type's definition`

**Q7. In Task 4 or not.** One answer each.
- **Q7a. OB91**, a negative index into a managed CArray (READ of size 8
  before the block on `kb5-a4`) [run]: one line in `at_pos` and one in
  `bind_pos`, for a managed array only (a negative index into memory that
  came from C is C's to allow; a view with a length is Q1g). *Recommend: in.*
  Text: `CArray: Index out of bounds`
- **Q7b. OB90**, a native call that throws leaks its call VM (8,352 bytes
  per call) [run]: no one-line fix, the throws are inside macros and inside
  functions the marshalling calls. *Recommend: out, its own entry.*
- **Q7c. OB92**, the specialiser's 16-bit offset: one condition at two
  places. *Recommend: in*, with Q3b.
- **Q7d. OB95**, the layouts of an inlined array that are not C's
  (CPPStruct's alignment; an array with no shape): they change the size of
  declarations that exist. *Recommend: out, registered.*
- **Q7e. OB102**, `.clone` of a `CArray[Str]` is a double free, and reading
  the clone a SEGV [run]: `copy_to` gives the clone a child table and, for
  strings, its own copies. One function, the same rule as Q1h for what a
  copy of pointers owns. *Recommend: in.*
- **Q7f. OB106**, a write from Raku to one member of a CUnion leaves the
  cached child of an overlapping pointer member (`$union.arr` still answers
  the array after 0 was written over the pointer) [run]: CUnion's
  `bind_attribute` drops the cached children of the other pointer members.
  One loop. *Recommend: in*, with the refresh's CUnion arm.
- **Q7g. OB105**, a CArray of CUnion or CPPStruct elements can be written
  and not read ("Unknown element type in CArray") [run]: two cases in
  `at_pos` and `make_wrapper`. A clean refusal today, and a feature to add.
  *Recommend: out, registered.*
- **Q7h. OB108**, a string argument at a parameter that is no string type
  ends the process (`MVM_oops`, nativecall_dyncall.c 1135, libffi 1145:
  exit 1, nothing a `try` catches) where the integer and number branches
  throw [run, from nqp]. *Recommend: in*, a throw with the neighbours'
  words:
  `Internal error: unhandled dyncall argument type %d processing str argument %d in MVM_nativecall_dispatch`
- **Q7i. OB109**, the C string of a `Str` member or of a string set through
  an unmanaged CArray is never freed [read]. It belongs with OB99 (the
  struct's block is never freed either). *Recommend: out, registered.*

**Decided by the author**, each with one defensible answer; the owner can
strike any:
- the refresh (P7 rule 5, OB101, OB104): what is compared, the CUnion arm,
  the loop in place of the recursion;
- the child of a member is stored only after the bind's checks (OB93);
  CUnion's two missing pointer arms (OB96); CPPStruct's get of an inlined
  member (the last two are Raku-visible and are named in Q1a);
- P1's sites and the place of the marks;
- P2 whole (the old Q6): the three structs refuse any second compose;
  CArray, MultiDimArray and NativeRef accept the same layout and refuse
  another, "the same" being what `repossessed_layout_differs` compares;
  nothing is installed before the last check. Census: 197 composes, no
  second one;
- P4 whole (the model is the owner's from Task 3): two passes, every number
  of each row bounded, the bound on the slot number at use (OB103, with the
  hint), the NativeCall reader's bounds on `num_args`, `ret_type`, each
  argument type and the `variadic` flag (`convention` is bounded to its
  field only: 2.15), the write barriers in the readers and in CUnion's
  compose (OB107);
- P5 (a variadic `%lu` of a uint8 box of 255 prints 255);
- P6's two MultiDimArray frees, and the build installing nothing before its
  last throw;
- P8's reading of the dimensions object (a concrete object that is no
  positional is refused by its own REPR; reachable only through a hand-built
  attribute hash);
- P9;
- every text that repeats a neighbour's words. The new texts of section 4
  are the owner's to change.

| | Question | Options in a few words | Recommended |
|---|---|---|---|
| Q1a | an inlined member | copy; alias | copy |
| Q1b | a value of another type | (i) refuse; (ii) copy the smaller size | (i) |
| Q1c | a type object | (i) refuse; (ii) zero the room | (i) |
| Q1d | an array bound to an inlined array | (i) known length only, rest left; (ii) the same, rest zeroed; (iii) the room's size from anything | (ii) |
| Q1e | a `HAS` array in a CUnion | (i) refuse; (ii) lay out inline; (iii) leave a pointer | (i) |
| Q1f | an inlined array of structs or unions | (i) refuse the declaration; (ii) refuse the access; (iii) leave | (ii) |
| Q1g | the length of an inlined array's view | (i-a) dimension, format 25; (i-b) dimension, a tail on the row; (ii) the room; (iii) none | (i-b) |
| Q1h | an inlined array of pointers | (i) bind an empty array only; (ii) copy and keep the owners; (iii) refuse the declaration | (i) |
| Q1i | a struct value that holds Raku objects | (i) the view takes its children; (ii) keep the value; (iii) refuse | (i) |
| Q2 | 1, 2 or 4 bits in `nativesizeof`, `nativecast` | (a) one byte; (b) refuse | (a) |
| Q3a | dimension 0 | (i) accept; (ii) refuse | (i) |
| Q3b | the largest struct | (i) 2,147,483,647 bytes; (ii) 65,535 | (i) |
| Q4 | a second build | (a) refuse a built body; (b) accept the same; (c) rebuild | (a) |
| Q5 | a stubbed native type | (a) P6int's refusal at the declaration; (b) refuse at the struct | (a) |
| Q7a | OB91, negative index | in; out | in |
| Q7b | OB90, the call VM leak | in; out | out |
| Q7c | OB92, the 16-bit offset | in; out | in |
| Q7d | OB95, layouts not C's | in; out | out |
| Q7e | OB102, clone of a `CArray[Str]` | in; out | in |
| Q7f | OB106, a union's stale child | in; out | in |
| Q7g | OB105, arrays of unions | in; out | out |
| Q7h | OB108, `MVM_oops` on a string argument | in; out | in |
| Q7i | OB109, strings never freed | in; out | out |

### 5.1 The owner's answers (2026-12-09)

Verbatim: "Q1a-Q7i: your recommendation; T: yes; E1-E4: yes". So:

| | Ruled |
|---|---|
| Q1a | copy |
| Q1b | (i) refuse a value not of the member's own type |
| Q1c | (i) refuse a type object |
| Q1d | (ii) a value of known length only, its counted elements copied, the rest of the room zeroed; and, as the controller recommended to the owner beside the table ("a value with more elements than the member is cut silently under all three options; I would refuse it instead"), a value with more counted elements than the member has is **refused**, text below |
| Q1e | (i) refuse a `HAS` array in a CUnion at compose |
| Q1f | (ii) keep the layout of an inlined array of structs or unions; refuse get, bind accepts only an array with no counted element |
| Q1g | (i-b) the declared dimension, kept as a tail of the row, the format version unchanged; **on the condition** the controller put to the owner: the fix first proves the two writer properties it rests on (REPR data written last; rows contiguous, in index order; repossessed rows and rows read through `MVM_serialization_force_stable` included) with a test; if they do not hold, the question goes back to the owner rather than falling back on its own |
| Q1h | (i) an inlined array of pointer elements accepts only a bind of an array with no counted element |
| Q1i | (i) the view takes over the bound struct value's cached children |
| Q2 | (a) one byte for both `nativesizeof` and `nativecast` |
| Q3a | (i) accept a dimension of 0; a negative one is refused |
| Q3b | (i) 2,147,483,647 bytes; the specialiser leaves an access alone whose offset does not fit its 16-bit operand |
| Q4 | (a) refuse a second build of a built body; a read body (no handle) is freed and built; nqp's `t/nativecall/01-basic.t` line 86 is changed to build `$ptrprint` (an nqp commit on `zig-hash-strategies`) |
| Q5 | (a) P1 as it is: P6int's existing refusal at the declaration |
| Q7a | OB91 in |
| Q7b | OB90 out |
| Q7c | OB92 in |
| Q7d | OB95 out |
| Q7e | OB102 in |
| Q7f | OB106 in |
| Q7g | OB105 out |
| Q7h | OB108 in |
| Q7i | OB109 out |
| T | the texts of section 4 as proposed |

The text for Q1d's refusal of a longer value, not in section 4 and so not covered by T (the controller's,
in the form of its neighbours; the owner can change it):
`Cannot store a CArray of %"PRIu64" elements in an inlined CArray slot of %"PRId64" elements in CStruct`

Approved by the owner, 2026-12-09 (verbatim): "the Q1d text is fine".

Everything under "Decided by the author" stands.

## 6. For the register (revised after the re-review)

Notes per entry (the register is not edited here):
- **OB39**: reachable from Raku by a stubbed native type [run]. Fix P1; the
  refusal it brings is the one an ordinary class has since Task 1.
- **OB41**: strike "a member of 1, 2 or 4 bits gets no room" in those words;
  the rest is OB89.
- **D12**, **OB83**: one decision (Q2). OB83 reproduced in both arms (696,
  755).
- **OB34**: fix narrowed to `_ulong` and `_ulonglong` by the box's
  signedness (P5).
- **OB48**, **OB55**, **OB59**: fix P4, two passes; the MultiDimArray reader
  reads no slot type and has its barrier; its defects are the negative count
  and the block allocated before three calls that throw.
- **OB57**: the third leak's lines are 571 (library name), 621, 622; the
  symbol name is leaked by a rebuild only when an entry point is handed in.
  The same leak happens on every
  load of a precompiled module whose native sub was called at compile time
  [run]. A rebuild keeps the old function whatever symbol is asked for
  [read]. On a libffi build `ffi_arg_types` is among the blocks (m3).
- **OB58**, **OB85**: fix P2.
- **OB84**: reproduction kept (`inline-bind-wider.raku`), size 40 at 640.
- **OB86**: wider than registered. CPPStruct's `get_attribute` answers the
  type object for an inlined struct-kind member whose first 8 bytes are zero
  and takes the room's content as an inlined array's pointer; the interior
  pointer is freed and reallocated on ordinary builds [run]; the bound
  array's own block is leaked [run]. And short of the abort: index 3 of an
  array declared `[3]` writes the next member, because the bound array
  believes it has 4 elements [run, `second-inline-array-index-three.raku`].
- **OB87**: fix P7; the aliasing goes.
- **OB88**: four sites by run, not two: also `initialize` (CStruct.c 426)
  and the compose of an inlined array of a stubbed struct (244).
  `MVM_nativecall_make_carray` makes an object of a stubbed CArray type
  [run]; what its `at_pos` then does was not run.
- **OB89**: fix P8; dimension 0 overflows at construction today for the
  reason of OB86, not its own.
- **OB90**: reproduced [run] under LeakSanitizer: 8352 bytes per throwing
  call, and 8 per variadic argument list. The line of the list is 922.
- **OB91**: reproduced [run] on `kb5-a4`: READ of size 8 before the block.
  `kb5-az` cannot show it (the element is read by the Zig P6int, which that
  build does not instrument).
- **row 8**: fix in P8.
- **OB92** to **OB98**, **OB100**: as registered from the first revision
  (OB92 fix P8; OB93 and OB96 fix P7; OB94 Q1f; OB95 Q1e and Q7d; OB97 fix
  P4, now with the bounds of m2; OB98 fix P6; OB100 not Task 4's unless the
  owner says so).
- **OB99** (m6): add to the note. The three struct REPRs cannot tell an
  object that owns its block from one that does not: `initialize` and
  `MVM_nativecall_make_cstruct` (a view, a wrapper of a pointer member, of a
  return value, of `nativecast`, of a callback's argument) leave the same
  body. A `free` in `gc_cleanup` frees the outer's interior from a view,
  which is the likely reason it was commented out. Whoever frees the block
  needs a mark set by `initialize` alone, and a reference from a view to its
  outer. CArray has the mark (`managed`) and lacks the reference. Not Task
  4's.
- **OB101**: as the register now has it (a use after free). To add: the
  function has no CUnion arm, so a CUnion argument's children are never
  refreshed [run, `second-refresh-union.raku`]; after the drop a bound array
  is answered as another object without a length [run,
  `second-member-after-refresh.raku`]; the JIT's native-call path needs no
  refresh and runs none [read, run]. Fix P7 rule 5; in Task 4.
- **OB102**: proposed into Task 4 (Q7e): `copy_to` gives the clone a child
  table and, for strings, its own copies.
- **OB103**: wider than registered [read]: `get_attribute` and
  `bind_attribute` of the three struct REPRs take a non-negative hint as
  the slot unchecked (CStruct.c 475, 604; CPPStruct.c 466, 585; CUnion.c
  412, 535), and CStruct's spesh hook uses what `try_get_slot` answers
  (995, 1034). Reach of the hint: bytecode that carries one (the REPRs'
  `hint_for` gives none). Fix P4.

New entries, from OB104 (for the controller to register):
- **OB104**: `MVM_nativecall_refresh` calls itself on every kept child and
  has no guard (nativecall.c 944-947): a `CArray[CArray]` that holds itself
  overflows the stack at the next `refresh`, or at any native call that
  takes it. Reproduced from plain Raku (`second-refresh-cycle.raku`): exit
  139 on `kb5-zz` and `kb5-c4`, both settings; the control without the
  refresh survives. Kind: a crash. Fix P7 rule 5 (the function becomes a
  loop), in Task 4.
- **OB105**: a CArray of CUnion or CPPStruct elements composes and can be
  written (`bind_pos`, CArray.c 418-429) and cannot be read: `at_pos`
  (267-356) and `make_wrapper` (249-266) have no case and throw "Unknown
  element type in CArray". Reproduced (`second-carray-union-elements.raku`,
  both element kinds, exit 1). Kind: a missing arm, a clean refusal. Q7g,
  proposed out.
- **OB106**: a CUnion's members overlap and its cached children do not know:
  after Raku writes one member, `get_attribute` of an overlapping pointer
  member still answers the child cached before
  (`second-refresh-union.raku`, third line: the pointer in C is 0, the
  member still answers the array and reads 11). Kind: a wrong answer; C and
  Raku disagree until the next refresh, and today never (OB101's missing
  arm). Q7f, proposed in.
- **OB107**: CUnion's compose stores its member types and a string member's
  STable into the REPR data by plain assignment (CUnion.c 165, 166, 178,
  184, 202, 220, 238), and its reader the member types (796), where
  CStruct's and CPPStruct's composes use `MVM_ASSIGN_REF`. Read. Kind: a
  missing write barrier (an old STable pointing at a young type the
  collector moves). The reader's half is P4's (OB59); the compose's half is
  proposed into P4 with it.
- **OB108**: the string branch of `MVM_nativecall_dispatch` ends the process
  with `MVM_oops` when the parameter is no string type
  (nativecall_dyncall.c 1135, nativecall_libffi.c 1145); the integer and
  number branches throw. Reproduced from nqp
  (`second/str-arg-at-int-parameter.nqp`): "MoarVM oops: Internal error:
  unhandled dyncall argument type for str 8", exit 1, not caught by `try`,
  on `kb5-c4` and `kb5-zz`, both settings. Whether Rakudo's dispatcher can
  pass a string there was not tried. Q7h, proposed in.
- **OB109**: the C string a `Str` member is encoded into at a bind
  (CStruct.c 669 and the twins in CPPStruct and CUnion) is never freed, at
  the next bind or with the struct; the same for a string set through a
  CArray that is not managed (CArray.c 393-397; `gc_cleanup` frees the
  strings of a managed array only). Read, not run under LeakSanitizer.
  Kind: a leak per bind. With OB99; Q7i, proposed out.

Not a register entry but a finding for the design: a struct value copied
into an inlined member carries pointers its own children own (2.15, Q1i).
Today it shows only through OB101.

## 7. Runs for the evidence job (revised after the re-review)

**The census.** `kb-nativecall-raw/census-instrumentation.py apply|remove`
instruments ten files (nativecall.c, the six REPRs of this task, the
NativeCall REPR, and the C P6int and P6num, which are the code in a
`-Dzig-reprs=false` build) and changes no behaviour. Every process appends
to the one file `MVM_KB4_CENSUS` names (`O_APPEND`, one `write` per line),
each line starting with the process's tag, the process's first line being
its command line. Rare events are written as they happen; frequent ones are
counted per process, with a line the first time each is seen and the counts
at exit. The head of the script lists every event and field. What it
counts, by fix:

| Fix | Event |
|---|---|
| P1 | `MEMBER`: every attribute of every struct compose, with the member type's "composed" and "used"; `ELEMENT`: every element or referent type the other three take a width from; `P6COMPOSE`: every compose of a type a layout was taken from earlier in the process, "would-refuse" or "same" |
| P2 | `COMPOSE`: first or second, and for a second "identical" or "differs", for all six |
| P3, P9 | `SIZEOF` and `CAST` by REPR, width, signedness, and whether a struct type has REPR data |
| P5 | `UNSIGNED_ARG`: every object argument at the five unsigned functions, by REPR, width, the box's signedness, the value's sign; `VARIADIC` |
| P6 | `SETDIM ok` and `cas-failed`; `MDCLONE`; `BUILD` with the body's state and "identical" or "differs"; `SETUP_FAILED` |
| P7 | `BIND` and `GET` of object members by outer REPR, kind, inlined, concrete, the value's type and size against the member's, and whose memory the value has |
| P8 | in `MEMBER`: the `dimensions` object's REPR and concreteness, the dimension, the width |
| P4 | `READ`: every struct row with its counts and largest offset, child slot and initialize slot; the rows of the other four readers by value |

**The census that was run** is that of traces `c18b024`
(`kb-nativecall-raw/census/summary.txt`, 1,435 processes: the nqp build and
`make test`, the Rakudo build and `make test`), with the events above. Its
figures are the ones quoted in section 5.

**Added by the second revision** (the re-review's I4): what P7 changes
without refusing. The events rest on a table of addresses the census keeps
per process: the room of every inlined member that was bound or got, with
the room's bytes and, where the process composed the struct, the declared
dimension; and the slot of every member whose child a refresh dropped.

| For | Event (counted per process) | What it says |
|---|---|---|
| Q1g, Q1a | `ARRAY_ROOM op=<at_pos\|bind_pos\|elems> managed= elem_kind= dimension= room_elems= index= <inside\|in-padding\|past-room\|negative>` | every `elems`, read and write of a CArray whose storage is a room: `managed=1` is the array of a struct made by Raku, `managed=0` a view; the index against the declared dimension and the room |
| Q1a | `ACCESS_AFTER_BIND owner= op=<get\|bind>` | an access through a struct object whose memory is a room a struct value was bound into (CStruct in CStruct). **An upper bound**, not the count asked for: the bound value and what the member answers are one object today, so a write through the kept value cannot be told from a write through `$outer.member`, which P7 keeps |
| Q1a (m5) | `GET_TYPEOBJECT owner= kind= inlined=1` | a get of an inlined member that answers a type object (CPPStruct today; a view under P7) |
| Q1d, Q1h | `BIND_INLINED_ARRAY owner= element_kind= managed= counted_elements= room_elems= dimension=` | every bind of a concrete array to an inlined array: the element kind (pointers: Q1h), the counted elements (unknown for an array from C: Q1d) against the room |
| Q1i | `BIND_INLINED_STRUCT owner= kind= value_children=` | every bind of a concrete struct or union to an inlined member, with the number of concrete children the value holds |
| C1 | `REFRESH_DROP owner= child_repr= inlined= child_managed= <unchanged\|changed\|room-same\|room-other\|typeobject>` | every child the refresh drops: "unchanged" and "room-same" are the drops the fix ends, "changed" the ones it keeps |
| C1 | `GET_AFTER_DROP owner= kind= inlined= dropped=` | the first get of a member after a refresh dropped its child: where code reads a member after a call, which the fix changes from a new object to the old one |
| P8 | in `MEMBER`: `dimensions_positional=<1\|0\|->` | a concrete `dimensions` object that is no positional (the `opaque` case, P8's new refusal) |

and `ADDRESSES_FULL`, once per process, when the table (32,768 addresses) is
full and the events above undercount from then on.

**How far that is checked.** Not on the working tree, which the evidence job
reads. The script was applied to a copy of `src/` in a temporary directory;
the ten instrumented files compile there with
`cc -fsyntax-only -std=gnu11 -Wall -Wextra` against `kb5-c4`'s installed
headers (exit 0, no warning; the untouched files give none either); `remove`
on the copy and `diff -r` with the tree: identical; `git status --short`
showed no `src/` line before or after. `summarise-census.py` has a new
section for the events and was tried on two hand-made logs, one with the new
events and one of the old form. **Not built, not linked, not run**: none of
the new events has fired, and a figure of theirs is unverified until one
program whose answer is known has been run on the census build (the
`second-*` programs and the reviewer's `rr-*` are such programs:
`second-inline-array-index-three.raku` must give one `ARRAY_ROOM
op=bind_pos managed=1 ... dimension=3 room_elems=3 index=3 past-room`,
`second-member-after-refresh.raku` one `REFRESH_DROP owner=CStruct
child_repr=CArray inlined=0 child_managed=1 unchanged` and one
`GET_AFTER_DROP`).
Known limits: an address is never taken out of the table, so C memory freed
and given out again can make an event fire for another object; a struct
type read from a file has no dimension in the table (`dimension=?`).

**Commands** (the build first; `<work>` is an absolute directory outside
every repository):
```
cd /home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
python3 traces/llm/bench/kb-nativecall-raw/census-instrumentation.py apply
PB_BUILD_MAX_LOAD=12 sh traces/llm/bench/pb-base-raw/build.sh "kbt-census -Dzig-reprs=false"
python3 traces/llm/bench/kb-nativecall-raw/census-instrumentation.py remove
git status --short        # no src/ line
sh traces/llm/bench/kb-nativecall-raw/run-census.sh \
    "$PWD/.superpowers/pb/kbt-census/lib" <work>
python3 traces/llm/bench/kb-nativecall-raw/summarise-census.py <work>/log/*.tsv
```
`run-census.sh` runs the nqp build, nqp's `make test`, the Rakudo build and
Rakudo's `make test` (which has `t/04-nativecall`, 31 files), one log per
stage. Before the suites, two known programs on the census build say whether
the new events fire as written (by hand: `run-raku.sh` removes the caller's
`MVM_*` variables, and I did not change it):
```
moarvm=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
for program in second-inline-array-index-three second-member-after-refresh; do
  ( cd <work> && MVM_KB4_CENSUS=<work>/known.tsv \
      LD_LIBRARY_PATH=$moarvm/.superpowers/pb/kbt-census/lib \
      $moarvm/../../rakudo-m \
      $moarvm/traces/llm/bench/ob-repro/KB4-nativecall/raku/$program.raku )
done
python3 $moarvm/traces/llm/bench/kb-nativecall-raw/summarise-census.py <work>/known.tsv
```
These lines were not run. Roast
is not in the census; three roast files name `is native`
(`S12-attributes/native.t`, `S29-os/system.t`,
`S17-procasync/windows-print-raw-args.raku`) and two declare a struct REPR
(`S02-types/int-uint.t`, `S12-attributes/native.t`); they could be run
against the build by hand, on the latest upstream roast with its commit
recorded. Then remove the `kbt-census` prefix.

**The figures that must be zero** for the fixes to change nothing that works
today (the summariser prints them as one block at the end):
- P1: composes P1 would refuse; flattened members laid out from a type that
  was not composed.
- P2: second composes.
- P3, P9: `nativesizeof` and `nativecast` below 8 bits; of a struct type
  without REPR data.
- P6: builds of a body that was built (but for nqp's `01-basic.t`).
- P8: inlined arrays with a dimension below 0; **a concrete `dimensions`
  object that is no positional** (recorded since the first census; added to
  the list by the re-review).
- Q1b, Q1c: binds to an inlined member of a value not of the member's own
  type; of a type object; of a value whose memory is another room.
- Q1d: **binds to an inlined array of an array of unknown length** (recorded
  as `size=managed=0`; added by the re-review); binds of more counted
  elements than the room has.
- Q1e: `HAS` arrays declared in a CUnion.
- Q1g: `ARRAY_ROOM` with `elems` on a view, `in-padding`, `past-room`.
  OB91: `negative`.
- Q1a: `ACCESS_AFTER_BIND` (an upper bound: not zero does not say the
  aliasing is used); `GET_TYPEOBJECT`.
- Q1h: `BIND_INLINED_ARRAY` of a pointer element kind with counted elements.
- Q1i needs no zero: under (i) nothing is refused; `value_children` above 0
  says how many binds the rule matters for.
- C1 needs no zero: `REFRESH_DROP ... unchanged` followed by
  `GET_AFTER_DROP` is where the fix changes what a program sees, for the
  better.
Inlined arrays of a struct element (Q1f) need not be zero under (ii); their
number says how many declarations (i) would refuse.

**Zero in these suites is weak evidence for P7.** The nqp and Rakudo trees
declare `HAS` in six test files, bind to an inlined member three times and
never read a member after a call that could have changed it. The suites can
say that P7 breaks none of *them*; what modules do with `HAS` members is
not in them.

**The reproductions** take minutes and can be run again at any time:
```
sh traces/llm/bench/ob-repro/KB4-nativecall/run-raku.sh <out> kb5-zz kb5-c4
ASAN_OPTIONS=detect_leaks=0 KB4_SETTINGS=spesh \
  KB4_RAKUDO_BIN=$PWD/.superpowers/pb/kba-zz/bin/rakudo-m \
  sh traces/llm/bench/ob-repro/KB4-nativecall/run-raku.sh <out-asan> kb5-a4 kb5-az
```
`KB4_ONLY=second-` runs the seven programs of this revision alone (that is
how `repro-raku-second/` was made; `repro-raku-asan-second/` has the one
program `KB4_ONLY=second-inline-struct`). The nqp program of this revision
was run by hand (`kb-nativecall-raw/repro-second-nqp/README.txt`). Nothing
else of this step is long. No suite was run and none is needed before the
rulings.

## 8. Not run, and unsure (revised after the re-review)

- **The proposed behaviour was run nowhere**: there is no code. Every
  "testable" above is a claim about code to be written. In particular that
  Rakudo's tests keep passing under P7 is argued from what the tests do
  (2.11, and the re-review's reading of the same files), not shown.
- **The new census events were never executed.** They compile; nothing
  more. `ACCESS_AFTER_BIND` is an upper bound by construction. Of the first
  census, `BIND ... another-room` and `UNCOUNTED` have still not been seen
  to fire (both are 0 in the census of `c18b024`).
- **The refresh.** The design (rule 5) is by reading. That every kept child
  is safe to keep rests on one statement: a child whose pointer the slot
  still holds wraps the memory the slot points at. C can free a block and
  put another at the same address; the wrapper then describes the new block
  with the old length (a managed array would still free it). Today's code
  has the mirror fault (it drops always); I know no way to tell the two
  apart from the bytes, and say so rather than claim the rule is complete.
- **A long list of structs** under the corrected refresh is the reason for
  the loop; that today's recursion would overflow on it is by reading (the
  struct arms keep nothing today, so it cannot be run), the array ring was
  run.
- **Q1g (i-b)** rests on two properties of the writer I read and did not
  test (a struct's REPR data is the last thing written for its STable; the
  rows follow one another in index order), and on no other writer of this
  format existing. I did not check a repossessed STable's row or a row read
  through `MVM_serialization_force_stable` for where its end is. If either
  fails, (i-a) is the fallback.
- **Q1g (i-a)**: that no earlier prefix can run stage files built by a fixed
  build follows from the version test (serialization.c 2035-2038); I did not
  try it.
- **Rule 7 and Q1h** are designs; the ownership problem is shown on today's
  code for a struct value only. For an inlined array of pointers there is
  no program: today's bind copies nothing.
- **I3** is by reading: a run needs a damaged name map or bytecode with a
  hint. The test would be a unit test in the form of Task 3's (`e8c4fe554`).
- **m2**: the cross-backend claim (a file written on a dyncall build loads
  on a libffi build today, because the build overwrites the convention) is
  by reading; no libffi build exists here. What a read body does when it is
  called without a build (through `MVM_nativecall_restore_library`) with an
  unknown convention is by reading dyncall's `dcMode`.
- **OB108** was run from nqp. Whether Rakudo's dispatcher can be brought to
  pass a `str` register at a parameter of another type I did not try.
- **OB107, OB109, OB103's hint**: read only.
- **The JIT**: read for the native-call path (graph.c 3902-3990, emit.dasc
  3487) and shown by one run that bails. The specialiser's log of that run
  was not kept (436 MB); the line quoted is from it. "The JIT reads the
  16-bit operand signed" is OB63's finding and the re-review's check.
- **Callbacks**: read, not run. That a struct a program holds is stale
  inside a callback is as today.
- **The libffi file**: read at the sites named, not run.
- P4's use of `MVM_serialization_force_stable` in a struct reader and its
  two passes over an object's row: the re-review read both and found them
  sound; I did not run them.
- A second thread in any window (P6's build, P7's copy, the refresh, which
  writes the child table without a lock as today) is by reading.
- **The ecosystem**: whether modules keep a bound value and write through
  it after binding it to a CStruct-in-CStruct member, call `.elems` on an
  inlined array, index past a `[1]` array, bind arrays of pointers, read
  `.defined` of an inlined member of a CPPStruct, stub native types before
  use, or build a native-call body twice. The census covers the nqp and
  Rakudo trees only.
- In 2.11 the CPPStruct and CUnion line numbers are from one reading each;
  the behaviour in the table is from the runs.
- Which rows are bugs, and every question of section 5, are the owner's.

## 9. Files (revised after the re-review)

- `ob-repro/KB4-nativecall/`: `run.sh` and the nqp reproductions, unchanged;
  `run-raku.sh`, as the first revision left it; `raku/`, 38 programs with
  their `.cases` files and `modlib/`: the 31 of the first revision and seven
  of this one, all named `second-*`; `second/`, the one nqp program of this
  revision; `review/`, the reviewer's, untouched.
- `kb-nativecall-raw/`: `repro-raku-second/` (`kb5-zz`, `kb5-c4`, both
  settings), `repro-raku-asan-second/` (`kb5-a4`, `kb5-az`, one program) and
  `repro-second-nqp/` (the nqp program, by hand), the outputs of this
  revision with their `summary.tsv`; the directories of the earlier
  versions and `census/`, untouched; `census-instrumentation.py` and
  `summarise-census.py`, revised (compile-checked, not built);
  `run-census.sh`, unchanged.
- `kb-nativecall-proposal.md`: this file.
