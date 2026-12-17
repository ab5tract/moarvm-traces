# MoarVM bugs seen and not fixed by the cfix campaign

```
Date:            2026-11-19
Upstream:        MoarVM origin/main f112c3998 ("Merge pull request #2067 ...")
Port:            branch zig-vmarray-c-fixes, tip 0d4149a90 (traces pointer commit), merged into zig-hash-engine
                 by fast-forward on 2026-11-19; last commit touching src/zig
                 0d759048a. The checked-out C carries the eleven cherry-picked fixes (#2076-#2086); upstream
                 C below is always read with `git show origin/main:<path> | sed -n <a>,<b>p`.
Campaign:        traces/llm/plans/2026-11-19-vmarray-c-fixes.md (Outcome, "Seen and not fixed")
Written by:      a read-only pass; nothing was built, nothing changed except this file.
```

What this file is for. The cfix campaign fixed eleven areas (PRs #2076-#2086). On the way it saw more defects
and did not fix them. This file lists them so that they can be fixed later: first in the Zig port of MoarVM,
then as C fixes upstream. Each item says where the code is, what goes wrong, how it was found, whether the Zig
port has it, and what a fix would have to decide.

Evidence levels:
- **reproduced**: a program and its output are known (from a record, or run in this pass, said which).
- **read**: found by reading code; the reasoning is given.
- **observed, undiagnosed**: a failure was seen, its cause is not known.

Marks used in the sections:
- "[checked]" means I checked it in this pass against the source, with the command or file:line given.
- "[record]" means it is taken from the named record and was not re-checked in this pass.
- "[ran]" means I ran it in this pass on an existing build (`ulimit -c 0`, `systemd-run --user --scope -q
  -p MemoryMax=4G` or 2G, the runner of /tmp/claude-1000/cfix-base with `LD_LIBRARY_PATH` set to the prefix's
  lib). Nothing was run on the port in this pass. (The pass did not find the port's builds vf-c-base and
  vf-n-base; they do exist under /tmp/claude-1000, checked afterwards by the controller.)

Line numbers: "VMArray.c" means src/6model/reprs/VMArray.c at origin/main unless the text says "port".
Zig paths are relative to src/zig/6model/reprs/ at the port tip.

## Summary

| id | description | where (origin/main) | evidence | consequence | reachable from | in the Zig port? |
|---|---|---|---|---|---|---|
| OB1 | `~0xfffUL` is 32 bits on Win64, the rounded size is truncated below n | VMArray.c:set_size_internal 447 | read | memory unsafety (upstream); spurious throw after #2077 | platform (Win64), nqp setelems | no: storage.zig:167 masks with `~@as(u64, 0xfff)` |
| OB2 | a VMArray type object as splice source is not refused; elems read past the type object | VMArray.c:asplice 1045 | reproduced | memory unsafety (out-of-bounds read), huge allocation or panic | Raku (`Buf.new(array[int])`), nqp | yes: vmarray/elements.zig:asplice 695 |
| OB3 | buffer op size checks missing: JIT readuint, JIT writeint/writeuint, writenum | jit/graph.c 2384-2476; core/interp.c:writenum 5313-5354 | reproduced (readuint JIT, writenum); read (writeint JIT) | memory unsafety (stack over-read/over-write) | nqp (flags are an operand) | yes: the JIT and interp.c are shared C; read_buf/write_buf are Zig (elements.zig readBuf 878, writeBuf 851) with the same copies |
| OB4 | adopted buffers leave room past elems unwritten; setelems exposes it | strings/normalize.c 86-90, 199-203; io/procops.c 684-687; io/asyncsocket.c 48-51; io/asyncsocketudp.c 111-114 | reproduced | wrong result, information leak (uninitialized heap) | nqp; Raku plausibly (Buf.reallocate on a received Buf), not run | yes: the sites are shared C; storage.zig:setSize 130-131 does not zero within ssize |
| OB5 | MVMHash deserialize holds `key` in a C local across read_ref | 6model/reprs/MVMHash.c:deserialize 194-200 | read | memory unsafety (stale pointer), if a collection can run there | serialization (any deserialize of a hash) | yes: the same C (port MVMHash.c 196-202); the Zig collector's behaviour there not checked |
| OB6 | at_pos default arm names a slot type with the register-kind name table | VMArray.c:MVM_VMArray_at_pos 355-356 | reproduced | cosmetic (wrong word in a message) | nqp (only with a storage-less kind that has elements) | yes: elements.zig:unhandledAtPos 338-344 |
| OB7 | rejected push / bind_pos (wrong register kind) has already grown the array | VMArray.c:MVM_VMArray_push 580, MVM_VMArray_bind_pos 490-491 | reproduced | wrong result (elems) | nqp | yes: elements.zig push 526, bindIndex 167 |
| OB8 | write_buf grows to `offset + count` elements with count in bytes | VMArray.c:write_buf 1006-1007 | reproduced | wrong result (elems too large) and over-allocation | Raku (`buf16.write-uint64`), nqp | yes: elements.zig:writeBuf 844-845 |
| OB9 | normalizecodes of empty input leaves the output untouched | strings/normalize.c:MVM_unicode_normalize_codepoints 52-53 | reproduced | wrong result | nqp (Rakudo passes fresh outputs) | yes: the same C (port normalize.c 52-53) |
| OB10 | nqp::encode leaks its buffer when the resize throws | strings/ops.c:MVM_string_encode_to_buf_config 1909-1911 | read | leak | nqp, only near the size limit | yes: the same C (port ops.c 1912-1919) |
| OB11 | first compose of a VMArray type that already has instances changes their kind (PR #2081 refuses only a second compose) | VMArray.c:compose 1320-1333 (port: 1377-1405) | reproduced; fixed in the port 2026-12-07 (ported-bugs interlude, area G: MoarVM d437a4618 (C), ad11f6d74 (Zig), on the "used" byte set by 74d00ce0b (C), 012df1b62 (Zig)) | type confusion (str: an object read as a string; native: pointers read as integers); memory unsafety for storage-less kinds without #2079/#2080 | nqp (`nqp::newtype` + `nqp::create` before `nqp::composetype`) | it was (vmarray/serial.zig:compose); fixed in C and Zig alike 2026-12-07 |
| OB12 | #2081's message has a double space for a type without a debug name | port VMArray.c:compose 1397-1399 (not in origin/main) | reproduced | cosmetic | nqp | yes: serial.zig:287 |
| OB13 | `blocked.nqp --stress` runs segfault in `--full-cleanup`: ~2 % on 2026-11-17, 1 in 600 on 2026-12-04; reproduced on upstream #2074 built by gcc, no Zig, 3 in 6,752 on 2026-12-06 | unknown; a thread still running while global destruction frees (the wait in MVM_gc_global_destruction gives up after ~2 s, silently) | observed, undiagnosed; the Zig collector is not needed for it (stage C) | crash at exit | moar --full-cleanup, stress prefixes | seen with the Zig collector and with the port's C collector; upstream's 300 clean runs with the same C cannot exclude this rate |
| OB14 | under `-Doptimize=ReleaseSafe` (and Debug) every VM-booting unit test aborts ("cast causes pointer to be null") | src/zig/gc/allocation.zig:167, `allocateStableExport`: a NULL `how` from bootstrap.c into a non-null parameter | fixed 2026-12-04 on branch zig-safe-build (5c4630829), not merged | build (safety-checked builds unusable) | port build | port only (Zig code) |
| OB15a | t/04-nativecall/02-simple-args.t 17-18 fail on the port's stack, pass on upstream | the known clang + dyncall failure (rakudo#2124); the test's skip looks for "clang" in `cc`, the port reports `zig cc` | explained 2026-12-04 (control on upstream clang) | test failure | Raku | any clang build with dyncall; shows on the port because the skip misses it |
| OB15b | the Perl (Configure.pl) build path of the port's change was never exercised | Configure.pl | observed (not run) | build | build | port only |
| OB15c | the port has no AddressSanitizer build | build | observed | test coverage | - | port only |
| OB15d | storage-less kinds keep NULL slots in Zig where C stores malloc(0) | storage.zig:grow 188-199 | read | none observed (pointer value differs) | nqp, nativecall | port only (deliberate) |
| OB16 | write_buf/read_buf accept the num kinds; the message says "integer type" | VMArray.c:write_buf 995-997, read_buf 1022-1024 | reproduced | cosmetic / undefined intent | nqp | yes: elements.zig:writeBuf 840-841, readBuf 871 |
| OB17 | storage-less kinds misreported: get_elem_storage_spec says reference, the debugger says int | VMArray.c:get_elem_storage_spec 1185-1189; debug/debugserver.c 2535-2559 | read | wrong result (reflection) | nqp, debugger | yes for the spec: elements.zig:referenceSpec 436; the debugger is shared C |
| OB18 | deserialize allocates `elems * elem_size` with no limit (the product can wrap); storage-less kinds can never be deserialized | VMArray.c:deserialize 1369-1372, 1423-1424 | read | memory unsafety on crafted data; wrong result | nqp::deserialize of a crafted blob; serialization | yes: serial.zig:deserialize 222-228, storage.zig:alloc 57 |
| OB19 | OBJ holes come back as NULL from pop/shift but VMNull from at_pos; copy_elements turns holes into VMNull only for a gen2 target | VMArray.c:pop 663, copy_elements 933-967 | read (record: differential) | wrong result (inconsistent) | nqp | yes, by design (va-kind-differences.md rows 18b, 22b) |
| OB20 | growth of a storage-less kind stores `realloc(slots, 0)`'s result in slots, then throws before ssize | VMArray.c:set_size_internal 464-471 | read | stale state (no known memory unsafety after #2079/#2080) | nqp | no: storage.zig:grow 190 skips the allocator for 0 bytes (OB15d) |
| OB21 | a splice at offset 0 removing every element resets start and elems without clearing the slots; later growth brings the removed elements back | VMArray.c:asplice 1070-1075 with set_size_internal 431-434 | reproduced (Task 7, also on cfix-base) | memory unsafety (unmarked object pointers come back), wrong result | nqp | yes before area Z (elements.zig asplice, storage.zig setSize); fixed in the port |
| OB22 | P6opaque's oslice passes its own P6opaque `dest` to the delegate's slice, which treats it as an array | P6opaque.c:oslice 1502-1510; VMArray.c:aslice 969-974; interp.c OP(slice) 5196 | reproduced (Task 7: an allocation panic; ASAN allocation-size-too-big in aslice) | type confusion, memory unsafety | nqp (`is positional_delegate` + `nqp::slice`); no known caller | yes: shared C; Zig aslice the same |
| OB23 | the JIT's generic repr-op calls (op_to_func's MVM_repr_*) skip the interpreter's concreteness check | jit/graph.c consume_reprop, op_to_func; 6model/reprconv.c (e.g. MVM_repr_bind_pos_i 288-293) | reproduced (bindpos_i; ASAN wild write on cfix-asan) | memory unsafety | nqp, JIT-compiled code given a type object | yes: shared C |
| OB24 | deserialization holds the object being read (and body pointers) in unrooted C locals across calls that can allocate | serialization.c:deserialize_object 2671-; MVMHash.c:deserialize 194-200; every REPR's deserialize | read | memory unsafety, if the object could move there | serialization | yes: shared C; Zig VMArray deserialize the same shape |
| OB25 | strtocodes of an empty string calls MVM_malloc(0), which panics where malloc(0) returns NULL | strings/normalize.c:MVM_unicode_string_to_codepoints 162 | read | crash (panic) on such a C library | nqp (`nqp::strtocodes`); Rakudo callers not searched | yes: shared C |
| OB26 | `zig build unit-test -Doptimize=debug` does not link gc-test: `undefined symbol: __assert_single_arg` | the gc-test root's link | fixed 2026-12-04 on branch zig-safe-build (c8132145a), not merged | build (the collector's tests cannot run in Debug) | port build | port only |
| OB27 | in Debug two gc-test tests that spawn a thread segfault writing the C thread-local `MVM_running_threads_context` | translated `MVM_set_running_threads_context`, called at allocation_test.zig:182 and orchestrate_test.zig:192 | observed 2026-12-04, not investigated | test failure in Debug only (safe and default builds pass) | port build | port only (test binary) |
| OB28 | P6opaque gives an integer attribute of 1, 2 or 4 bits no room, and P6int stores it as one byte: the byte is the next attribute's first byte, or the first byte after the object | P6opaque.c: the three layout computations (compose, deserialize_stable_size, deserialize_repr_data; `bits / 8`), since 2026-12-07 one function, attribute_storage_bytes; P6int.c `default:` arms 55, 65, 85 | reproduced 2026-12-04 (ob-repro/OB28-subbyte-attribute.nqp); fixed 2026-12-07 (ported-bugs interlude, area E: MoarVM 3431d45ce) | wrong result (attributes overlap); memory unsafety (a write of one byte past the object) | nqp (`nqp::composetype` with `bits` 1, 2 or 4); Rakudo not found to reach it | it was (shared C: P6opaque); fixed 2026-12-07 in P6opaque.c, which every build compiles; the Zig P6int keeps the one-byte store, as the C P6int does |
| OB29 | the specialiser's box/unbox pair elimination replaces an unbox of a box made in the same graph by the value boxed, whatever the width of the box type | spesh/optimize.c:try_eliminate_one_box_unbox 2545-2559, callers 2573-2596 and 2651-2660 | reproduced 2026-12-04 (ob-repro/OB29-box-unbox-pair-width.nqp) | wrong result (specialised and interpreted code disagree for a box type narrower than 64 bits) | nqp; Rakudo not searched | yes: shared C |
| OB30 | for a native int attribute P6opaque's spesh hook takes the width from the type's storage spec and P6int's functions take it from the REPR data; a compose that throws leaves the two apart, and the attribute is then read and written at one width interpreted and another specialised | P6opaque.c:spesh 1706-1707, 1733-1734, 1831-1832, 1859-1860 (`flat_ss->bits`); P6int.c set_int/get_int and the uint forms 59-97 (`repr_data->bits`); P6int.c:compose 137, 154-156, 165-166 | reproduced 2026-12-05 (ob-repro/OB30-attribute-width-spec-against-repr-data.nqp); fixed in the port 2026-12-07 (ported-bugs interlude, area A: MoarVM 06da51ea0 (C), 0f59bb09c (Zig)) | wrong result (specialised and interpreted code disagree) | nqp (`nqp::composetype` twice, the second rejected); Rakudo not found to reach it | it was (shared C, and the Zig P6int kept the C's compose); fixed in C and Zig alike 2026-12-07 |
| OB31 | a dispatcher that tracks a native attribute reads 64 bits at the attribute's offset whatever its width | disp/program.c 1076-1082, 3456-3462; P6opaque.h 121-130 | reproduced 2026-12-05 (ob-repro/OB31-track-attr-reads-64-bits.nqp) | wrong result (the neighbouring attributes' bytes in the value); a read past the object for a narrow last attribute | a dispatcher written to track a native attribute narrower than 64 bits; none in nqp or Rakudo does | yes: shared C |
| OB32 | a dispatch whose outcome is an unsigned integer value ends the process: "Unknown result kind in dispatch value outcome" | disp/program.c 2985-3000 and 3137-3152 (no `MVM_reg_uint64` case; 1886 and 1906 set it) | reproduced 2026-12-05 (ob-repro/OB32-uint-value-outcome.nqp) | VM abort (`MVM_oops`) | a dispatcher that delegates to boot-value with a uint argument (a tracked attribute of an unsigned P6int type); none in nqp or Rakudo found | yes: shared C |
| OB33 | `captureposarg_u` refuses a uint argument and accepts an int one | 6model/reprs/MVMCapture.c:MVM_capture_arg_pos_u 249-250 (`& MVM_CALLSITE_ARG_INT`) | reproduced 2026-12-05 (ob-repro/OB33-captureposarg-u-refuses-uint.nqp) | spurious throw | nqp (a dispatcher reading a uint argument) | yes: shared C |
| OB34 | a native call reads an `unsigned long` / `unsigned long long` argument with the signed getter, so a narrow unsigned box with its top bit set is passed sign-extended; `MVMP6int_is_unsigned`'s answer changes nothing passed where long has 64 bits | core/nativecall.c:MVM_nativecall_unmarshal_ulong 386-388, _ulonglong 390-392; determine_type_from_arg 134-141 | reproduced 2026-12-05 (ob-repro/OB34-variadic-unsigned-read-signed.raku) | wrong result (255 arrives as 18446744073709551615) | Raku: a variadic native argument whose type has the P6int REPR, is unsigned and narrower than 64 bits, and is not an Int | yes: shared C |
| OB35 | `ALIGNOF` is arithmetic on a null pointer on every compiler but MSVC: `HAVE_ALIGNOF`, which selects `__alignof__`, is defined nowhere | moar.h 107-117 (36 uses in 14 files of src/ beside the three definitions, among them `mk_storage_spec` of P6int.c and P6num.c) | read; trapped once by the sanitizer of a safe test build, in test-only C (2026-12-05) | undefined behaviour by the letter; compilers fold it to the alignment, so nothing observed in a build without a sanitizer | every build; visible only where the C is compiled with `-fsanitize=undefined` | yes: shared C (the Zig REPRs use `@alignOf`) |
| OB36 | `deserialize_repr_data` of P6int and P6num allocates the REPR data before it reads, and a read that throws leaves the block unreferenced | P6int.c:deserialize_repr_data 183-187; P6num.c:deserialize_repr_data 127-130 | read; run and fixed in the port 2026-12-07 (ported-bugs interlude, area C in the commits of area A: MoarVM 06da51ea0 (C), 0f59bb09c (Zig)) | leak (16 or 14 bytes rounded up, once per failed deserialization) | a serialized blob whose STable data ends short | it was (reprs/p6/int.zig and num.zig kept the order); fixed in C and Zig alike 2026-12-07 |
| OB37 | the refusal of a compose that would change a P6int or P6num type in use is not airtight between threads: the "used" byte of the STable and the compose that reads it are not synchronized (a known limit, by the owner's ruling of 2026-12-06; not a bug of the C before the interlude, which had no refusal at all) | 6model/6model.h:MVM_6model_note_type_used; P6int.c and P6num.c: allocate, spesh, compose (and the Zig twins) | read | a compose that should be refused is accepted, with the consequences the refusal exists to prevent (boxes, slots and specialised code read through another width) | a program that composes a native type on one thread while another thread makes the type's first object, or while the specialiser's thread rewrites its first box | yes: the Zig REPRs make the same unsynchronized store and read |
| OB38 | when an STable is repossessed its REPR data is freed before anything else of it is read and the pointer is left in place; any throw between the free and the store at the end of `deserialize_repr_data` leaves the STable pointing at freed memory (window widened 2026-12-07) | 6model/serialization.c:deserialize_stable 2535-2537 (the free), 2545-2661 (the reads that can throw), 2665-2666 (the call) | read | use after free and a second free (`get_storage_spec`, the box functions, `gc_free_repr_data` at the STable's end) | a repossessed STable whose serialized data is refused or ends early anywhere in its row (P6int, P6num: also a width no type can have; any REPR whose deserializer throws) | not in a port: shared C (the Zig deserializers throw at the same places the C ones do) |
| OB39 | only P6opaque marks a type as used when it lays storage out from the type's storage spec; CStruct, CPPStruct, CUnion (members) and CArray (elements) lay storage out from it too and then read and write through the type's box functions at its present width; VMArray and MultiDimArray take the element kind from it (corrected 2026-12-07: CArray added, the consequence said per REPR and direction) | 6model/reprs/CStruct.c:compose 182-197 (and its like in CUnion.c, CPPStruct.c); CArray.c:compose 27-64, at_pos 270-287, bind_pos 377-389; VMArray.c and MultiDimArray.c: spec_to_repr_data | read | a P6int or P6num type that was never composed and has no object, used as a member or element type, can still be composed to another width for the first time. Narrowed (all a first compose can do: the type starts at 64 bits): wrong values at the C side for the four native-call REPRs; for the two arrays wrong values after a serialization round trip of the array type. Widened (needs OB40 or OB37): a bind past the member's or element's room, past the block for the last one | a native type created, used as a member or element type and only then composed (none found in nqp or Rakudo: both native HOWs compose in the compilation that declares the type, and a composed type is covered) | VMArray is Zig; its row is closed since 2026-12-07 (Task 4 of the interlude: MoarVM de0fa8faa (C), 784eddebf (Zig)); the others are shared C, open for the next campaign |
| OB40 | a repossession frees the REPR data of a P6int or P6num type and stores the width and signedness the blob holds, without comparing them with what the type had, though the type stays marked as used and boxes and slots of the old width exist | 6model/serialization.c:deserialize_stable 2535-2537, 2665-2666; P6int.c:deserialize_repr_data 223-244; P6num.c:deserialize_repr_data 164-182 | read | boxes and slots read and written through another width (past them for a wider one): what area D refuses of a compose | a crafted file, or one written by a build before the interlude's fixes, that repossesses a native type with another width | yes: the Zig deserializers do the same; the comparison cannot be made inside the REPR's function |
| OB41 | CStruct, CPPStruct and CUnion give an integer member of 1, 2 or 4 bits no room (`bits / 8` is 0) while P6int reads and writes one byte there; `nativecallsizeof` answers 0 for such a type | 6model/reprs/CStruct.c:compose 353, 355; CPPStruct.c:compose 344, 346; CUnion.c:compose 267-268; core/nativecall.c:MVM_nativecall_sizeof 874 (CArray refuses those widths: CArray.c 34-41) | read 2026-12-07; the P6opaque form of it is OB28, fixed | wrong result (the member shares its byte with the next one); memory unsafety (for the last member the byte after the struct's block) | nqp (`nqp::composetype` of a P6int with `bits` 1, 2 or 4 as a member type); Rakudo has no such native type | not in a port: shared C (the Zig P6int keeps the one-byte store) |
| OB42 | MVMSpeshCandidate has a `describe_refs` function that its table does not name: the slot is NULL, the function is dead, and a heap snapshot takes a candidate's references from `gc_mark`, without the descriptions the function would give | 6model/reprs/MVMSpeshCandidate.c 25-37 (the function), 171 (`NULL /* describe_refs */`) | read | missing information in a heap snapshot (references of kind unknown); an unused static function | every heap snapshot of a process with specialised code | not in a port: shared C |
| OB43 | P6opaque's compose names the positional slot in the message for a second associative delegate | 6model/reprs/P6opaque.c:compose 1014-1017 (`pos_del_slot` read and printed where `ass_del_slot` is meant) | read | wrong message only (prints -1 or the positional delegate's slot as the first of the two) | nqp, Rakudo: a class with two `associative_delegate` attributes | not in a port: shared C |
| OB44 | a class read from a precompiled file while its native attribute types are still stubs of the same file is laid out with eight bytes per such attribute; a mixin type made from it in the process is laid out from the real widths; the rebless checks the classes only and copies the larger old body into the smaller new block, and the attributes are then read at other offsets | 6model/reprs/P6opaque.c: deserialize_stable_size 1067-1097 and deserialize_repr_data 1290-1310 (the layout from a stub's spec), change_type 1394-1442 (the check), allocate_replaced_body 1322-1344 (`memcpy(new, old, old_size)` into `new_size` bytes); P6int.c and P6num.c get_storage_spec (the 64-bit default for a stub) | reproduced 2026-12-07 on the start builds of the ported-bugs interlude, from nqp and from Rakudo (ob-repro/OB44-mixin-stub-layout/); a second form, by a repossession of the class and without a mixin, reproduced 2026-12-07 (`run-repossess.sh`); fixed in the port 2026-12-07 ("the other known bugs", Task 1: MoarVM 5284efcb0 (C), 8e0013c8c (Zig): a stubbed P6int or P6num type answers its own width; kb-ob44.md) | memory unsafety (a write past a heap block; an integer read as an object pointer); wrong attribute values; a segfault in the runs | nqp and Rakudo: a native type narrower than 64 bits and a class with attributes of it declared in one compilation unit, the unit precompiled, and a role mixed into an object of the class in a process that loaded it | not in a port: shared C (P6opaque); the Zig P6int and P6num answered a stub as the C ones did; fixed in the stub's answer, in C and Zig alike, 2026-12-07 |
| OB45 | a repossession frees the REPR data of a VMArray type and stores the element type the blob names and the kind worked out from it, without comparing them with what the type had, though arrays of the old kind may exist (OB40 for the array) | 6model/serialization.c:deserialize_stable 2535-2537, 2665-2666; VMArray.c:deserialize_repr_data 1574-1595 | read | arrays laid out for one kind read and written as another: what #2081's rule and OB11's refuse of a compose | a crafted file, or one written by a build before the fixes, that repossesses an array type with an element type of another kind | yes: vmarray/serial.zig deserializeReprData does the same; the comparison cannot be made inside the REPR's function |
| OB46 | the specialiser folds `objprimspec` of a type it knows into a constant and does not mark the type as used, so a first compose that changes the answer is still accepted and the specialised code keeps the old one | spesh/optimize.c:optimize_objprimspec 560-567; read only, not run: spesh/args.c:prim_spec 79-89 reads a parameter type's spec at specialisation time in the same way | run | a wrong introspection value only: the specialised `objprimspec` answers 1 (int) where the type now answers 10 (unsigned int); no memory is read or written at a wrong width | a P6int type created, asked for its primitive spec in a routine that runs hot, and only then composed for the first time as unsigned (none found in nqp or Rakudo: both native HOWs compose in the compilation that declares the type) | not in a port: shared C (the specialiser); the class of OB39 |
| OB47 | a repossessed STable is reachable and in use between the free of its REPR data at the top of `deserialize_stable` and the store of the new one at its end, with no throw involved: a collection that runs in between marks through the freed block, and an STable stubbed in between is sized from the repossessed type's storage spec | 6model/serialization.c:deserialize_stable 2535-2537 (the free), 2545-2661 (the reads, which demand objects and can let a collection run), 2665-2666 (the call); P6opaque.c gc_mark_repr_data and gc_mark 125-135, 164-197 (readers of the block) | read | use after free in the collector (the freed block's content taken for pointers and offsets); for a class stubbed in the window with an inline attribute of a repossessed P6int or P6num type, the two layouts of OB44 (the type answers the 64-bit default there since OB44's fix; it read the freed block before) | 1: more than one thread, one reading a repossessed STable while another starts a collection that traces it; not observed. 2: a crafted file; no file nqp or Rakudo writes is known to have the shape | not in a port: shared C (`serialization.c`); the Zig P6int and P6num clear the pointer as the C ones do |
| OB48 | `deserialize_repr_data` of CStruct, CPPStruct and CUnion sizes its arrays from three counts of the blob without a check (a count of -1 leaves no room and the end marker is written past the block) and leaves its blocks unreferenced when a later read throws | 6model/reprs/CStruct.c 881-926, CPPStruct.c 833-878, CUnion.c 771-816 | read | memory unsafety (a write past a heap block); a huge allocation; a leak | a damaged or crafted precompiled file with a type of one of these REPRs | not in a port: shared C |
| OB49 | `deserialize_stable` frees the type check cache of a repossessed STable and clears the pointer, and leaves `type_check_cache_length` at the old length until the new cache is read; a throw or a collection before that meets a null array with a length | 6model/serialization.c:deserialize_stable 2538 (the free), 2553-2554 (the length set to 0, after the reads of the HOW, WHAT, WHO and the old method cache); readers: gc/collect.c 371-372, src/zig/gc/collect.zig 592, 6model/6model.c 31-32 | run | a collection reads through a null pointer (exit 139); `nqp::istype` answers 0 for an object and its own class | a damaged file whose row throws at one of those reads, then a caught exception; or a collection by another thread there | not in a port: shared C (the Zig collector reads the pair as the C one does) |
| OB50 | a repossession stores another layout in a P6opaque type that has objects (OB40 for P6opaque): the offsets, flattened types and name map come from the blob, `st->size` stays; read only: the same hole for MultiDimArray, NativeRef, CArray, CStruct, CPPStruct and CUnion | 6model/serialization.c:deserialize_stable 2535-2537, 2665-2666; reprs/P6opaque.c:deserialize_repr_data 1175-1320 (no look at the STable's own data or size but an assert) | run (P6opaque); read (the others) | attributes of live objects vanish or are read at other offsets; with more attributes in the blob, reads and writes past the object (exit 139) | a later unit loaded over an earlier unit with the same handle and another layout (same text, another build), or a damaged file | not in a port: shared C (P6opaque is not ported) |
| OB51 | `repossess` does not check an STable repossession's slot against the unit's STables table, nor that the row there names the REPR the STable has; the row's REPR data is then read by the STable's own REPR's functions | 6model/serialization.c:repossess 3081-3104 (the object branch checks its slot at 3048; `stub_stable` 2530 is the only reader of the row's REPR name) | read | REPR data of one REPR read by another's functions; a row outside the table read as a row | a damaged or crafted file; a later unit over an earlier one with the same handle and other indices | not in a port: shared C |
| OB52 | P6opaque's `allocate_replaced_body` takes the size of the bytes to copy from the object's type; when the object has no replaced body and was allocated smaller than its type (an object repossessed again after it became a mixin), the copy reads past the object's own body | 6model/reprs/P6opaque.c:allocate_replaced_body 1325, 1329, 1334; deserialize 1351-1352; 6model/serialization.c:repossess 3065-3069 (the free of the replaced body) | run (the arithmetic, by an instrumented build's note) | a read of up to the size difference past the object (32 bytes in the case run); what is read is overwritten by the attributes that follow; no visible effect seen | an object that one unit made a mixin and a second unit repossesses again: three files that nqp writes | not in a port: shared C |
| OB53 | a throw inside the reader that is not `fail_deserialize`'s (a REPR's own, as P6int's "Unsupported int size") leaves the reader's `working` count raised and the thread's `allocate_in_gen2` raised, and where it came through a demand, the context's mutex held | 6model/serialization.c: MVM_serialization_deserialize (the `working` and gen2 brackets around `work_loop`), the demand functions (lock, count, loop, unlock); `fail_deserialize` 1500-1518 clears only the gen2 default | read | after a caught exception: every allocation of the thread goes to the old generation; later demands on that context stub and never read (the count never returns to 1); other threads that demand from it wait for the mutex | a damaged file, a caught exception, and the process going on | not in a port: shared C |
| OB54 | reading the row of a repossessed container type calls `set_container_spec` again: `value_desc_cont` frees the container data and puts a zeroed block in its place, which `deserialize` and `post_deserialize` fill later; `code_pair` allocates a new block without freeing the old | 6model/serialization.c:deserialize_stable 2590-2600, 2669-2670; 6model/containers.c:value_desc_cont_set_container_spec 405-411, code_pair_set_container_spec 140-146 | read | between the two, a fetch or store through the container reads its attribute offsets as 0; a leak for `code_pair` | a second thread that uses a `Scalar` while another loads a unit that repossesses `Scalar` (Rakudo's `CORE.c` does at every start, with one thread); not reachable with one thread: nothing in the reader fetches | not in a port: shared C |
| OB55 | smaller things in the REPRs' `deserialize_repr_data`: CArray stores its element type without the write barrier; MultiDimArray stores nothing when the count of dimensions is 0, so a repossessed type keeps the freed pointer without any throw; P6opaque sizes its arrays from the count of attributes as read (16 bits, unchecked) and leaves them unreferenced when a read throws | reprs/CArray.c deserialize_repr_data (`repr_data->elem_type = MVM_serialization_read_ref`); reprs/MultiDimArray.c deserialize_repr_data (`if (num_dims > 0)`); reprs/P6opaque.c 1175-1320 | read; the P6opaque throw run | a missing barrier; a dangling pointer; a leak | damaged or crafted files (the barrier: a nursery element type of a repossessed CArray type) | not in a port: shared C |
| OB56 | a frame's `extra` is written by the frame's own thread without a lock and read and written by `run_handler` from another thread, when an exception object that was thrown on one thread is thrown again on another: `MVM_frame_extra` returns NULL and the store of `caller_info_needed` faults | core/exceptions.c:run_handler 397-403 (the walk from `origin` up `caller`), MVM_exception_throwobj 807-812; core/frame.c:MVM_frame_extra 1750-1754; core/callstack.c 607-616 (`returner->extra = NULL`) | reproduced on the AddressSanitizer builds (19 of 20 runs); the cause read | a segmentation fault on the AddressSanitizer builds; on the ordinary builds no symptom in 20 runs, what the race does there not looked at | Raku: several threads `receive` from one failed `Channel` (Rakudo's `t/02-rakudo/26-channel-closed-promise-race.t`) | not in a port: shared C |
| OB57 | with LeakSanitizer on, two of nqp's test files end with blocks reported lost: a MultiDimArray's storage and dimensions; the argument arrays and a symbol name of `MVM_nativecall_build` | reprs/MultiDimArray.c 62, 700; core/nativecall.c 571, 621-622 | reproduced on the AddressSanitizer build (one run); not triaged | a leak, if the reports are true | nqp (`t/nqp/102-multidim.t`, `t/nativecall/01-basic.t`) | not in a port: shared C |
| OB58 | CArray, MultiDimArray, NativeRef, CStruct, CPPStruct and CUnion accept a second compose with another layout while objects of the type exist, and store the new REPR data over the old without freeing it | reprs/CArray.c compose 25-31; MultiDimArray.c compose 235; NativeRef.c compose 125-129; CStruct.c compose 413-417 (CPPStruct.c, CUnion.c alike) | run for the first four (`ob-repro/OB58-recompose/`); CPPStruct, CUnion and the leak read | objects laid out for one layout read by another; the old REPR data leaks | `nqp::composetype` twice on one type; nqp's and Rakudo's meta-objects compose a REPR once | not in a port: shared C (the port refuses it for P6int, P6num and VMArray) |
| OB59 | CStruct's, CPPStruct's and CUnion's `deserialize_repr_data` store the member types and the name map's class keys and maps without the write barrier | reprs/CStruct.c 906, 912-913; CPPStruct.c 858, 864-865; CUnion.c 796, 802-803 | read | a second-generation STable referring to a nursery object the collector was not told of | a struct type read while one of those objects is in the nursery; deserialization allocates in the second generation, so the objects it makes are not | not in a port: shared C |
| OB60 | the specialiser's `merge_graph` grows the inliner's `local_types` and `lexical_types` with a `realloc` of 0 bytes when neither frame has locals (lexicals) | spesh/inline.c 996, 1007 | reproduced (valgrind, 71 of 72 specialiser-on rows of `KB2-repossession`) | none with glibc or mimalloc (the pointer alternates between a 0-byte block and NULL; nothing reads while the count is 0); implementation-defined in C17, undefined in C23 | any program the specialiser inlines in | not in a port: shared C |
| OB61 | under AddressSanitizer on the default build, Rakudo's `t/12-rakuast/sub.rakutest` ends in a segmentation fault in the collector's `processWorklist` (a worklist entry that names no slot), once in a "Heap corruption detected: pointer to past fromspace" panic | zig/gc/collect.zig:processWorklist 406, in a nursery collection entered from `MVM_frame_move_to_heap` (core/frame.c 674); what puts the entry on the worklist is not known | reproduced: 5 of 25 runs on `kba-zz`, 1 of 25 on `kb3-az`, 1 of 1 suite run on `kb3-az`; passes on record on every ordinary build | the collector follows a pointer that is not a slot's address: a crash, or a panic; whether an ordinary build can corrupt its heap silently is not known | from Raku: the test file as it is | the C collector with the C REPRs has it too (1 in 25 under AddressSanitizer): not the port's collector |
| OB62 | `MVM_p6opaque_attr_offset` reads the REPR data of any type as a composed P6opaque's: a type that is not composed gives a NULL dereference, a type of another REPR has its data read as `MVMP6opaqueREPRData`, a missing name indexes with slot -1 | 6model/reprs/P6opaque.c:MVM_p6opaque_attr_offset 2347-2352 | reproduced: `container` rows, exit 139; AddressSanitizer: heap-buffer-overflow READ at 2350 and 2351 | a crash, or a container that reads at a wrong offset | `nqp::setcontspec(type, 'value_desc_cont', ...)` on such a type, or a serialized STable whose spec names a missing attribute; not from Raku without `nqp::` | shared C |
| OB63 | the JIT reads the 16-bit offset operand of a specialised attribute access as a signed number, the interpreter as unsigned: an attribute at an object offset of 32,768 or more (slot 4,092 and later of a class of object attributes) is read and written 65,536 bytes lower by JIT-compiled code | jit/x64/emit.dasc (`MVMint16 offset = ...lit_i16`: 781, 890, 918, 927, 941, 980 and others), jit/expr.c 234-236 | reproduced: `big` row of 4,200 attributes, wrong reads and exit 139; right with `MVM_JIT_DISABLE=1` | silent wrong reads and writes outside the object | from Raku: a class of more than 4,092 attributes in hot code | shared C (`src/jit` is not changed by the port); whether upstream has it was not checked |
| OB64 | slot numbers of a P6opaque row are used unchecked: the four box slots, every slot of the name map and the two delegate slots index `attribute_offsets` and `flattened_stables` later without a comparison with the number of attributes | 6model/reprs/P6opaque.c:deserialize_repr_data 1206-1212, 1250, 1259-1260 | reproduced: `slots` rows, each damaged file loads and gives exit 139 at first use | a crash or a wild read at first use | a damaged or hostile precompiled file | shared C |
| OB65 | a P6opaque type can be composed larger than an object can be: `compose` and the reader check neither the size against the 16 bits of `MVMCollectable.size` nor the number of attributes against the signed 16 bits of the slot lists or the 16 bits of `attribute_offsets` (row 10 of the P6opaque table) | 6model/reprs/P6opaque.c:compose, deserialize_repr_data | reproduced: `big` rows: 8,188 object attributes, the header says size 0 and the collection does not end or crashes; 8,200, an offset wraps and exit 139; 32,769, the last is not marked | a crash, a hang, or an unmarked attribute | from Raku: a class with that many attributes (run: 8,200, exit 139) | shared C; the header's width is upstream's |
| OB66 | the four "Duplicate box_target" messages name the second attribute by its index within its class where the first number is a slot | 6model/reprs/P6opaque.c:compose 910-950 | read only | a misleading message | a hand-made type with two box targets of one kind | shared C |
| OB67 | a `value_desc_cont` container is read at its own body even when the body was replaced (`(char *)cont + data->value_offset`, without `MVM_p6opaque_real_data`) | 6model/containers.c 208-216, 366 | read only, not run | a stale value read, or a write the object's real body does not see | a type with that container spec whose objects got a replaced body; Rakudo's mixin of a `Scalar` has no container spec | shared C |
| OB68 | a load that throws leaves the reader's work lists behind: one or two blocks of 512 bytes per failed load | 6model/serialization.c:worklist_add_index 3013, from `MVM_serialization_demand_object` and `MVM_serialization_demand_stable` | reproduced: LeakSanitizer in the `leak throw` rows | a small leak per failed load | a file whose load throws | shared C |
| OB69 | `change_type` to a mixin type that adds a flattened attribute never initializes the new slot: the zeroed bytes of a P6bigint attribute read as a big integer with a NULL pointer (a fresh object of the mixin type reads 0) | 6model/reprs/P6opaque.c:change_type, allocate_replaced_body (no `initialize` of the flattened slots beyond the copied bytes) | reproduced by the review's probe: exit 139 on `kb3-c4`, `kb3-zz`; AddressSanitizer: SEGV in `mp_count_bits` from P6bigint `get_int` from `get_attribute` 299. The probe is not kept | a crash at the first read of the added attribute | from nqp: a role with a flattened big-integer attribute mixed into an object; from Raku not established (two attempts did not build the role) | shared C |
| OB70 | `change_type` to a type that was never composed dereferences its NULL REPR data | 6model/reprs/P6opaque.c:change_type 1425 | reproduced by the review's probe: exit 139 on `kb3-c4`, `kb3-zz`; SEGV in `change_type` on `kb3-a4`. The probe is not kept | a crash | `Metamodel::Primitives.create_type(:mixin)` without `compose_type`, then `rebless`: from Raku without `nqp::` ops by reading, not run from Raku | shared C |
| OB71 | `compose` accepts a flattened attribute as a positional or associative delegate: it tests the attribute type's boxed primitive where it means "not flattened", so a flattened NativeCall attribute passes and its bytes are used as an object pointer | 6model/reprs/P6opaque.c:compose 1003-1005, 1026-1028 | reproduced by the review's probe: `nqp::elems` exits 139 on `kb3-c4`, `kb3-zz`. The probe is not kept | a crash at the first delegated operation | a hand-made type; not from Raku without `nqp::` | shared C |
| OB72 | a lookup of an empty slot of a serialization context that has no reader dereferences the null reader | 6model/serialization.c: MVM_serialization_demand_object, _stable, _code (since `76fdc99f5` in `enter_reader`); 6model/sc.c 216-222, 289-292, 348-357 send every empty slot to the demand | reproduced: exit 139 in three rows of `ob-repro/KB2-repossession/run-part2.sh`, SEGV under AddressSanitizer | a crash | after any refused load (a `wval` of the unit, `nqp::scgetobj`), and for a hole in a context made with `nqp::createsc`; from Raku: a caught failed load of a damaged precompiled file, then a use of the unit (read, not run) | shared C |
| OB73 | `MVM_cu_obtain_string` raises `allocate_in_gen2` around `MVM_string_utf8_decode`, which can throw: the count stays raised and the thread allocates in the old generation from then on | core/compunit.c about 249-256 | read | every allocation of the thread goes to the old generation | a compilation unit with a string that does not decode | shared C; since `76fdc99f5` healed when the throw comes inside a reader entry |
| OB74 | the serialization writer raises `allocate_in_gen2` and lowers it before each of its own throws; a throw of a function it calls leaves it raised | 6model/serialization.c 1388, 1450 | read | as OB73 | a serialization that throws in a REPR's `serialize` and is caught | shared C |
| OB75 | `MVM_serialization_deserialize` sets `is_static` on every entry of the list of static code it is given without checking that the entry is code | 6model/serialization.c 3515-3519 | read | a write into an object of another REPR | `nqp::deserialize` with a hand-made list | shared C |
| OB76 | a second `MVM_serialization_deserialize` on a context that has a reader stores the new reader over the old, which leaks with its blocks | 6model/serialization.c 3505 | read | a leak; the old reader's unread rows are lost | `nqp::deserialize` twice on one context | shared C |
| OB77 | a repossession that gives a type another kind of container spec than it has is not refused: containers that exist are then read by the new kind's functions | 6model/serialization.c: deserialize_stable, the exchange | read | wrong reads through existing containers | a crafted or mismatched precompiled file | shared C |
| OB78 | after a throw that is not the reader's own, inside `MVM_serialization_force_stable` or the work loop, the index being read is off the work list: its STable or object stays half read and is never read again | 6model/serialization.c: work_loop, MVM_serialization_force_stable | read; **reproduced 2026-12-10** by the final review (`ob-repro/KB-final-review/`, `FR_SECOND=1`, `out4-report-row-start.txt`, `gdb.txt`; see the state table) | a half-read object in use after a caught failed load; a refused type object used by the interpreter, and a segmentation fault in the specialiser (`spesh/facts.c:96`, a null WHAT) | a damaged file, a caught exception, the process going on | shared C; moot if every throw removes the reader (the owner's question Q2 of `kb-repossession-part2.md`) |
| OB79 | a class key read as NULL in the middle of a P6opaque row ends the name map early: the later classes are hidden from lookups, their `names` are not marked, and their `names` and `slots` blocks leak when the REPR data is freed (`try_get_slot`, `gc_mark_repr_data`, `free_repr_data`, `serialize_repr_data` and `change_type` all stop at the first NULL key) | 6model/reprs/P6opaque.c:deserialize_repr_data and the five walkers | read | attributes that cannot be found; unmarked strings; a leak | a damaged or crafted precompiled file | shared C |
| OB80 | an attribute name read as NULL (string heap index 0) makes every lookup that reaches that entry throw "requires a concrete string", so the names behind it in the class cannot be found | 6model/reprs/P6opaque.c:deserialize_repr_data, try_get_slot | read (a throw, not the crash Step 0 of Task 3 said) | attributes that cannot be found | a damaged or crafted precompiled file | shared C |
| OB81 | an STable that was stubbed with a size, whose row then threw outside the reader's own refusal (so it has no REPR data, and stub objects of the old size may exist), and that a later row of another size repossesses, takes the row's size in the exchange (since `e60e9d5f9`; before, it kept the old size with the new layout, wrong the other way) | 6model/serialization.c:exchange_with_read_aside_stable | read, not run | objects of two sizes under one type | hand-made contexts, a caught failed load, then a repossession | shared C; closed if every throw removes the reader (Q2 of `kb-repossession-part2.md`) or by a refusal in the exchange |
| OB82 | `compose` divides by an alignment of 0 from a flattened type's storage spec (`align_to` in both passes) where both readers refuse it | 6model/reprs/P6opaque.c:compose | read; no REPR of the VM reports such a spec | a division by zero | a dynamically registered REPR | shared C; waits for a text (the owner) |
| OB83 | `nativecast` to a type of 1, 2 or 4 bits reads 8 bytes (the default arm of the switch on the width) from a source that may be one byte long | core/nativecall.c 696 | reproduced from Raku on `kb5-az`: heap-buffer-overflow, READ of size 8 (`ob-repro/KB4-nativecall/`) | a read past the source | from Raku: `nativecast` with a sub-byte native type | shared C |
| OB84 | binding a value of a wider subclass to an inlined CStruct member copies the value's `struct_size` into the member's room: the check compares the REPR id only | 6model/reprs/CStruct.c 640-642 | reproduced from Raku on `kb5-az`: heap-buffer-overflow, WRITE of size 40 | a write past the member, into the next members or past the struct | from Raku: an `HAS` member bound to an object of a subclass with more members | shared C; CPPStruct and CUnion to be checked for the same |
| OB85 | a second compose that CArray refuses frees the type's REPR data and nulls the pointer before it throws: an array that exists segfaults at its next use | 6model/reprs/CArray.c:compose | reproduced: exit 139 (`ob-repro/KB4-nativecall/recompose/`) | a crash | a second `compose_type` of a CArray type with an element type it refuses | shared C |
| OB86 | CStruct's `bind_attribute` has an inlined arm for CStruct members only: for an inlined CArray member it re-points the bound array at the member's room and then writes that room's address, 8 bytes, into the room; for an inlined CUnion or CPPStruct member it writes the value's pointer into the room; a type object writes 8 bytes of NULL. CPPStruct and CUnion have no inlined arm at all | 6model/reprs/CStruct.c:bind_attribute 640-676 (and the same function of CPPStruct.c, CUnion.c) | reproduced from ordinary Raku on `kb5-az`: `HAS int8 @.a[4] is CArray; Small.new` is a heap-buffer-overflow, WRITE of size 8 at 672, on every construction; on ordinary builds the first 8 bytes of an `HAS` array hold the struct's own address, a bound array's elements are not copied in (`ob-repro/KB4-nativecall/review/`) | a write past a small member or struct; wrong contents of every inlined array; by reading, `free` or `realloc` of an interior pointer when the re-pointed array is freed or grown | from Raku: any struct with an `HAS` array, union or C++ struct member | shared C |
| OB87 | the inlined CStruct arm of `bind_attribute` points the bound value object at the member's room: a value of a wider subclass then reads and writes the outer struct's next members at its own layout, and one object bound into two structs aliases both (OB84 is the copy that precedes it) | 6model/reprs/CStruct.c:bind_attribute 643 | reproduced on `kb5-zz`: writes through a wider bound value changed the next two members; `first.inner.a = 42` changed `second.inner.a` | silent corruption of neighbouring members; aliasing between structs | from Raku: an `HAS` struct member bound to an existing object | shared C |
| OB88 | `nativesizeof` and `nativecast` read a struct type's REPR data without testing that the type is composed | core/nativecall.c:MVM_nativecall_sizeof, MVM_nativecall_make_cstruct (and the union and C++ struct twins) | reproduced: a stubbed CStruct used in a BEGIN block exits 139 on `kb5-zz`, `kb5-c4`; SEGV under AddressSanitizer in both functions | a crash at compile time | from Raku: `nativesizeof` or `nativecast` of a struct type whose declaration is not closed yet | shared C |
| OB89 | the width of an inlined array member is computed in 32 bits from a dimension nothing checks: a negative dimension gives a struct of size 0 or overlapping members, a large one wraps | 6model/reprs/CStruct.c:compose (and CPPStruct.c, CUnion.c) | reproduced: `@.a[-4]` struct size 0 and a WRITE of size 8 on `kb5-az`; `@.a[-1]` two members overlap; `@.a[2**29]` of int8 size 8 where 536870920 is meant | writes past the struct; a struct smaller than its members | from Raku: an `HAS` array with such a dimension | shared C; the part of OB41 that is real for the struct REPRs |
| OB90 | a native call that throws leaves its `dcNewCallVM` (8 KB) and, for a variadic call, its argument type list | core/nativecall_dyncall.c | read | a leak per throwing call | from Raku: a native call whose argument marshalling throws | shared C; the libffi backend was not read |
| OB91 | a negative index into a CArray reads memory before the array | 6model/reprs/CArray.c:at_pos | reproduced on `kb5-zz` (a non-element value read); the one AddressSanitizer run reported nothing | a wild read | from Raku: `$carray[-1]` | shared C |
| OB92 | CStruct's spesh hook puts a member's 32-bit offset into a 16-bit operand | 6model/reprs/CStruct.c 1015, 1053 | reproduced from Raku (`big-offset.raku`): at offset 70008 about 299,500 of 300,000 writes are wrong with and without the JIT; at 40008 only with the JIT (that half is OB63); none with the specialiser off | silent wrong reads and writes of members past 64 KiB | from Raku: a struct with a member at an offset of 65,536 or more, in hot code | shared C |
| OB93 | `bind_attribute` of the three struct REPRs caches the bound value as the member's child object before it tests the value: a refused bind leaves the refused value as the member | 6model/reprs/CStruct.c 622, CPPStruct.c 603, CUnion.c 553 | reproduced | a later get returns the refused value | from Raku: a bind that throws and is caught | shared C |
| OB94 | an inlined CArray whose elements are structs is laid out as structs and read as pointers | 6model/reprs/CStruct.c:compose, CArray.c:at_pos | reproduced: SEGV | a crash at the first element access | from Raku: `HAS` array of a struct type | shared C |
| OB95 | inlined-array layouts that are not C's: CUnion makes an inlined array a pointer (`char a[3]` gives size 8); CPPStruct aligns it as a pointer (16 where C++ gives 4); an array without a shape gets one element's room | 6model/reprs/CUnion.c, CPPStruct.c, CStruct.c:compose | reproduced (sizes) | a layout that does not match the C library's | from Raku: such declarations | shared C |
| OB96 | CUnion's `bind_attribute` writes NULL for a CPPStruct or CUnion value at a pointer member (the two arms are missing) | 6model/reprs/CUnion.c:bind_attribute | reproduced | the C side reads a null pointer | from Raku | shared C |
| OB97 | the NativeCall REPR's `deserialize` narrows the number of arguments to 16 bits unchecked and stores references without the write barrier | 6model/reprs/NativeCall.c:deserialize | read | a wrong argument count from a damaged file; an unmarked reference | a precompiled module with a native sub | shared C |
| OB98 | `MVM_nativecall_build` narrows the argument count unchecked and leaks what it allocated on its own throws | core/nativecall.c 593, 620, 628 | read | a wrong count above 32,767 arguments; a leak per failed build | `nqp::buildnativecall` | shared C |
| OB99 | the C block of a struct or union made in Raku is never freed (the `free` is commented out); the views of inlined members rely on it | 6model/reprs/CStruct.c:gc_free (and the twins) | read | a leak per struct object | from Raku: every `CStruct` object made with `.new` | shared C; upstream's choice, not Task 4's |
| OB100 | CStruct's spesh hook tests `getattrs_i` in the branch for a bind | 6model/reprs/CStruct.c 1031 | read, not run | a specialisation taken or missed for the wrong op | hot code that binds struct members | shared C |
| OB101 | the refresh after a native call drops the cached child of every pointer member and every view of an inlined struct member: it compares the address of the member's slot, never what the slot holds, with the pointer the child has; the child is the only owner of what was bound, so a `CArray` bound to a struct member in Raku is collected after the next native call that takes the struct and the struct keeps pointing at freed storage; the function has no CUnion arm | core/nativecall.c:MVM_nativecall_refresh 965, 975-981, 1017, 1027-1033; called at nativecall_dyncall.c 800, 875 | reproduced from Raku (`rr-refresh-pointer-member.raku`, the shape of `06-struct.t`'s `MyStruct`): 20,000 of 20,000 structs read garbage after `refresh` on `kb5-zz` and `kb5-c4` (run again by the controller on `kb5-c4`), 0 of 20,000 without it; AddressSanitizer on `kb5-a4`: READ in `at_pos`, CArray.c 276; `rr-view-refresh-owner.raku` the same through `$outer.inner` | use after free: wrong values read, and C reads freed memory | from Raku: a struct with a pointer member bound in Raku, passed to any native sub, read afterwards | shared C; the suites read the member before the call, never after |
| OB102 | CArray's `copy_to` of an array of strings shares the string pointers and leaves the clone's `child_objs` NULL: both arrays free the same strings, and reading the clone crashes | 6model/reprs/CArray.c:copy_to, 156, 304 | reproduced from Raku (`rr-carray-clone-strings.raku`): `kb5-az` "attempting double-free" at CArray.c 156 and a SEGV at 304; `kb5-zz` a corrupted free list, exit 139 on reading the clone | double free; crash | from Raku: `.clone` of a `CArray[Str]` | shared C |
| OB103 | the slot number a struct REPR takes from its name map is used unchecked: the map is a hash object read lazily, outside the row the reader checks, and its boxed integer indexes the REPR data's arrays | 6model/reprs/CStruct.c:try_get_slot 379-393 (and the twins) | read; the six get and bind sites also take any non-negative hint unchecked, where P6opaque.c 269 bounds it | a read outside the arrays | a damaged precompiled module | shared C |
| OB104 | `MVM_nativecall_refresh` recurses on every kept child with no guard: an array of arrays that holds itself overflows the stack | core/nativecall.c:MVM_nativecall_refresh 944-947 | reproduced from Raku (`second-refresh-cycle.raku`): exit 139 on `kb5-zz` and `kb5-c4`, both settings; the control survives | a crash at `refresh` or at any native call that takes the array | from Raku: a `CArray[CArray]` that holds itself | shared C |
| OB105 | a CArray of CUnion or CPPStruct elements composes and can be written but cannot be read: `at_pos` and `make_wrapper` have no case ("Unknown element type in CArray") | 6model/reprs/CArray.c 418-429, at_pos | reproduced, both kinds, exit 1 | a clean refusal at the read; a feature that is missing | from Raku | shared C |
| OB106 | after Raku writes one member of a CUnion, an overlapping pointer member still answers the child cached before | 6model/reprs/CUnion.c:bind_attribute | reproduced (`second-refresh-union.raku`) | a wrong answer: the array after 0 was written over its pointer | from Raku | shared C |
| OB107 | CUnion's compose and reader store member types and a string member's STable by plain assignment where CStruct and CPPStruct use `MVM_ASSIGN_REF` | 6model/reprs/CUnion.c 165, 166, 178, 184, 202, 220, 238, 796 | read | a missing write barrier | a CUnion type composed or read once its STable is in the old generation | shared C |
| OB108 | the string branch of `MVM_nativecall_dispatch` calls `MVM_oops` when the parameter is not a string type, where the integer and number branches throw | core/nativecall_dyncall.c 1135, nativecall_libffi.c 1145 | reproduced from nqp (`second/str-arg-at-int-parameter.nqp`): "MoarVM oops: Internal error: unhandled dyncall argument type for str 8", exit 1, not caught by `try`, on `kb5-c4` and `kb5-zz`; from Raku not tried | the process ends | a string passed where the native sub's signature says otherwise | shared C |
| OB109 | the C string a `Str` member is encoded into at bind is never freed; the same for a string set through an unmanaged CArray | 6model/reprs/CStruct.c 669 (and the twins), CArray.c 393-397 | read | a leak per bind | from Raku | shared C; with OB99 |
| OB110 | the escape analysis maps an attribute offset through `MVMint16` | spesh/pea.c 392-395, 606-609, 643 | reproduced from nqp: a class with an attribute at offset 32,768 or more, in hot code, gives "MoarVM oops in spesh thread: P6opaque: slot offset not found", exit 1, JIT on or off, all four prefixes | the process ends | nqp; two tries from Raku did not reach it | shared C |
| OB111 | `MVM_args_set_dispatch_result_uint` boxes with `autobox_int` | core/args.c 843-864 | reproduced from Raku: a NativeCall sub `--> ulong`/`ulonglong`/`uint64` returning ULONG_MAX gives -1 in object context, both prefixes, both settings | a wrong value | from Raku | shared C |
| OB112 | `nqp::existspos` on a native array throws "MVMArray: atpos with an object register, but array type 2 is not MVM_ARRAY_OBJ" (candidate) | (see `kb-spesh-proposal.md`) | reproduced from nqp and Raku with `use nqp`; Raku's `:exists` is right | a wrong refusal | `use nqp` | shared C and the Zig VMArray (to check) |
| OB113 | `MVM_args_set_result_uint` boxes an unsigned result as signed (and its exit-handler arm with `MVM_repr_box_int`) | core/args.c 793-794, 807 | reproduced from plain Raku: `sub f(--> uint)` returning the largest value, taken into a scalar, gives -1 interpreted and 18446744073709551615 specialised | a wrong value, differing by specialisation | from Raku | shared C |
| OB114 | a start block's dynamic-variable lookup relative to another thread's context (`getlexreldyn` on `Promise.$!dynamic_context`) stores a new `extra` and its dynamic-variable cache into that thread's frames, unsynchronised: OB56's race by another path | core/frame.c 1430-1458 (`try_cache_dynlex`); 6model/reprs/MVMContext.c 450-457 | read; 13 probe runs on Debug, ASan and ordinary prefixes did not show it | a race on a frame's `extra` | from Raku: dynamic variables looked up from `start` blocks | shared C |
| OB115 | a num result for an exit handler is boxed with `MVM_repr_box_int` into `num_box_type` | core/args.c 881-883 | read; one Raku try did not reach it | a wrong box | not known from Raku | shared C |
| OB116 | P6opaque's `box_u` arm into `sp_fastbox_bi[_ic]` is dead code (compose never makes a P6bigint the uint slot) and would read the value as signed | 6model/reprs/P6opaque.c 2320-2350 | read | none while dead | none | shared C |
| OB117 | the interpreter's `atkey_u` has no concreteness check, where `atkey_i`/`_n`/`_s` have one | core/interp.c 5235-5241 | reproduced: on a `BOOTHash` type object it gives the REPR's "does not support native type storage" instead of "atkey_u requires a concrete object" | a misleading message | nqp | shared C |
| OB118 | the uint dispatch-result setter's refusal says "from int" | core/args.c 862 | read | a wrong word in a message | - | shared C; cosmetic |
| OB120 | `MVMStaticFrameSpesh`'s `describe_refs` omits its candidates and its argument guard: a heap snapshot holds no specialisation candidate; `MVM_spesh_arg_guard_gc_describe` is never called; a frame's `spesh_cand` is no reference in a snapshot either | 6model/reprs/MVMStaticFrameSpesh.c 72-76 (against `gc_mark` 26-36); spesh/arg_guard.c 623-637; gc/roots.c 420 | reproduced (`KB6-small` `ob42-snapshot`: 0 objects of type SpeshCandidate, 56 specialisations made, all four prefixes) | heap snapshots miss every specialisation | from Raku: any heap snapshot | shared C |
| OB121 | a repossession target that is still young, object or STable, is read through unrooted locals: `repossess`/`install_object_repos` queue the original object of another context without checking its generation, and `deserialize_stable` holds `st` across calls that can block while STables are allocated in the nursery (widened by the review, 2026-12-09) | 6model/serialization.c 3130-, 3478-, 2866-2868; gc/allocation.c 58 | read, not reproduced (needs a collection by another thread while the reader waits for a mutex) | stale `obj`, `root` and body pointers | nqp only: a context made by hand (`nqp::createsc` with the handle a unit depends on, `nqp::scsetobj` of a fresh object), then the unit loaded | shared C; the Zig REPRs' `deserialize` are called by it |
| OB122 | NFA.c and NativeCall.c store references read during deserialization without a write barrier | 6model/reprs/NFA.c:deserialize, NativeCall.c:deserialize | read | an old object pointing at a young one with no remembered-set entry, only with a young value (OB121's case) | as OB121 | shared C |
| OB140 | `sc.c`'s version-skew texts encode a context's description, which is null for a context made by `nqp::createsc`: the throw becomes "chars requires a concrete string, but got null" | 6model/sc.c (the "Probable version skew" texts) | reproduced (E wave, `kb-ewave.md`) | a misleading message | nqp | shared C |
| OB141 | a second `nqp::scdisclaim` of the same context segfaults in `MVM_repr_elems` from `MVM_sc_disclaim` | 6model/sc.c:MVM_sc_disclaim | reproduced on `kb5-c4`, `kbe-c4` and under AddressSanitizer | a crash | nqp | shared C |
| OB142 | `MVM_sc_disclaim` writes through null for a hole among a context's object slots (every context whose load failed has such holes) | 6model/sc.c 397-409 | reproduced (`review-ewave/disclaim-object-hole.nqp`): exit 139 on `kb5-c4`, `kbe-c4`, `kbe-zz`; AddressSanitizer SEGV WRITE at `MVM_sc_disclaim` sc.c 409 | a crash | nqp | shared C |
| OB143 | after E2 any throw in a lazy demand frees the reader, and `sc_working` (sc.c 199-202) loads `sr` and then `sr->working` without the lock from the fast paths of `MVM_sc_get_*` on any thread and from the specialiser thread: another thread can read the freed reader | 6model/sc.c 199-202; spesh/facts.c 124-132; spesh/inline.c 438 | read (a race, not reproduced) | a read of freed memory | threads using a context after a failed lazy demand | shared C; widened by E2 |
| OB150 | after P6's fix a build over a body read from a precompiled module still leaks one read body's `sym_name`, `arg_types` and `arg_info` | core/nativecall.c, 6model/reprs/NativeCall.c (cause not found) | reproduced under LeakSanitizer (`precomp-native`: 3,594 bytes in 65 allocations, 3,608 in 68 before) | a leak per load | from Raku: a precompiled module with a native sub | shared C |
| OB151 | Q1g (i-b)'s tail: a file's last STable row is followed by 1 to 7 zero bytes of padding; a zero first byte is the 9-byte form of `MVM_serialization_read_int`, so a file written before the fix whose last STable row is a CStruct or CPPStruct with an inlined array fails to load ("Read past end of serialization data buffer") when the STables data is not a multiple of 8 bytes (corrected by the review of the fix, 2026-12-09: not "dimensions of 0") | 6model/reprs/CStruct.c, CPPStruct.c readers (the tail) | reproduced (`review-fix/ob151-sc.sh`: written by `kbe-zz`, read by `kbn-zz`, 6 of 8 pads refused); in every compiled unit tried the last row was Uninstantiable or P6opaque | an old file refused at load | a precompiled file written before the fix with such a last row | shared C; fix: count a dimension only if its encoded integer ends before the row's end |
| OB152 | a write through the view of an inlined member of a CUnion, or rule 7's take-over inside a union, leaves the other members' cached children stale (they still own what they wrap) | 6model/reprs/CUnion.c | read (review of Task 4's fix, m4) | a stale answer, not unsafe | from Raku | shared C |
| OB153 | `free_unbuilt_body` can free a read body's names while another thread is in `restore_library` → `setup` on the same body | core/nativecall.c | read (review of Task 4's fix, m5) | use after free | nqp code that builds and calls a native sub without a lock (Rakudo's `$setup-lock` prevents it) | shared C |
| OB160 | a bind over a string element of a managed CArray does not free the old string | 6model/reprs/CArray.c (bind_pos, string arm) | reproduced for a clone (`fix-dimensions.raku` with leaks on: 6 bytes from CArray.c 153); any managed array by reading | a leak per overwritten element | from Raku | shared C; near OB109 |
| OB170 | a refusal inside `repossess` after the first row leaves the earlier rows repossessed | 6model/serialization.c:repossess | read (review of Task 6's proposal, I2 note) | a half-repossessed context after a refused load | a damaged or inconsistent unit | shared C |
| OB171 | `MVM_calloc`'s panic for a count times size that wraps says "could not allocate 0 bytes" | core/alloc.h | read | a misleading panic text | - | shared C |
| OB180 | `sub f(--> uint)` returning an Int of 2^63 or more into a scalar gives a negative value | Rakudo / MoarVM return path (not placed) | reproduced, before and after Task 5 | a wrong value | from Raku | not placed |
| OB181 | the origin walk in `run_handler` (exceptions.c 408, from `throwobj` on a worker thread) leaks `MVMFrameExtra` blocks: 44 to 142 per OB56 run on the fixed ASan build (2,326 before, in the one unfixed run that did not crash) | core/exceptions.c | reproduced (`kb-spesh-raw/fix/ob56`) | a leak per throw that walks | threads that throw | shared C; cause (review of Task 5's fix, I1): two threads throwing one exception object for the first time both set `origin` and both walk, one over the other's chain (`Channel.fail` + several `receive`); pre-existing; fix in the follow-up wave |
| OB182 | `MVM_coerce_u_s` prints unsigned values as signed (`i64toa_jeaiii` for `u64toa_jeaiii`): 2^64-1 prints "-1" | core/coerce.c:199 | reproduced (`review-fix/out-coerce-us.txt`) | a wrong string from `nqp::coerce_us`, JIT `coerce_us`, OB32's `dispatch_s` translation; Rakudo `uintarray.unique`/`.repeated` (hash keys only, results unchanged) | from nqp; upstream the same | shared C, no Zig twin; one word |
| OB183 | `elems` on a type object returns 0 once specialised: VMArray's spesh hook rewrites it into `sp_get_i64` without a concreteness check (the interpreter refuses) | 6model/reprs/VMArray.c spesh; Zig twin `vmarray/spesh.zig` 52-63 | reproduced (`review-fix/out-elems-typeobj-hot.txt`: 949 refusals then 199,051 zeros), before and after Task 5 | a silent 0 instead of an exception | from nqp | C and Zig |
| OB184 | a uint dispatch result into a str register: the interpreter throws "from int NYI" (no STR arm in `MVM_args_set_dispatch_result_uint`), specialised code converts with `coerce_us` (OB182) | core/args.c; spesh dispatch translation | read (not reachable from nqp) | interpreter and specialiser disagree | - | shared C; the int arm splits the same way (OB118) |
| OB185 | with spesh on, a hot `die` loses its inlined subs from the backtrace: the full chain in 198 to 202 of 20,000 throws (20,000 of 20,000 with spesh off) | spesh inlining / backtrace (not placed) | reproduced (`ob-repro/KB5-spesh/review-followup/`), the same before and after Task 5 | an incomplete backtrace | from Raku | not placed; may be a known limit of inlining (the owner's ruling) |
| OB186 | a thread asked to suspend while running that then enters a blocking call gets UNABLE+SUSPENDED and is counted as settled by global destruction; when it unblocks it spins in `MVM_gc_mark_thread_unblocked` reading `tc->instance`, which `MVM_vm_destroy_instance` frees last | core/threads.c, gc/orchestrate (C and Zig) | read (OB13's diagnosis, `kb-ob13.md`) | a use after free at exit | `--full-cleanup` with threads | shared; OB13's family |
| OB187 | threads blocked on a mutex, condition variable or queue owned by an object wait on memory the gen2 sweep of global destruction frees | 6model/reprs (ReentrantMutex, ConditionVariable, ConcBlockingQueue) | read (the same) | a use after free at exit | `--full-cleanup` with threads | shared; OB13's family |
| OB188 | `MVM_nativecall_inlined_get`, `MVM_nativecall_inlined_bind` and the bind's struct branch ignore what `native_struct_parts` returns (gcc: 8 × `-Wmaybe-uninitialized`); the 0 return looks unreachable from the callers, not proven | core/nativecall.c (from Task 4's `d3d614cb2`) | read (gcc warnings of the Perl build, `kb-task7.md`) | uninitialised reads if reachable | - | this campaign's code; checked in the OB182/OB183 wave |
| OB189 | the P6 family's spesh lowering (P6int `unbox_i`/`decont_i`/`unbox_u`/`decont_u`, P6num `unbox_n`/`decont_n`, P6str `unbox_s`/`decont_s`) rewrites to `sp_get_*` without a concreteness fact: on a type object specialised code returns 0, a denormal, or a null string where the interpreter refuses | 6model/reprs/P6int.c, P6num.c, P6str.c; Zig `p6/shared.zig` `lowerToDirectRead` | reproduced (`kb-last-wave-raw/`) | a silent wrong value | from nqp | C and Zig; OB183's sibling |
| OB190 | Rakudo's `uintarray.join` and `.Str` print 2**64-1 as `-1`: `native_array.rakumod` 2060-2066 boxes `nqp::atpos_u` with `nqp::p6box_i` | rakudo src/core.c/native_array.rakumod (not MoarVM) | reproduced (`ob-repro/KB-last-wave/review/raku-coerce-us.txt`), before and after OB182 | a wrong string | from Raku | Rakudo; outside this repository |
| OB191 | `build/Makefile.in`'s `HEADERS` lacks seven headers, so the Perl build does not rebuild an object when one of them changes: `core/nativecall_dyncall.h`, `core/nativecall_libffi.h`, `spesh/dead_bb_elimination.h`, `strings/shiftjis.h`, `strings/unicode_ops.h`, `6model/reprs/MVMStaticFrame.h`, `core/oplabels.h` (the port's own gap was OB15b's `hash_internal_strategies.h`, fixed) | build/Makefile.in (HEADERS) | read (the review of the last wave, o3; `kb-final-review.md` m7) | a stale object after a header change (a dependency, not a build failure) | the Perl (Configure.pl) build | upstream's; the zig build is not affected by this list |
| OB192 | an exception thrown with `MVM_exception_throw_adhoc` inside the serialization reader is allocated in the old generation (the gen2 count of every entry the throw abandons is still raised, put back only by `MVM_serialization_unwind_reader_entries` after `run_handler`), and its `origin` is stored with a plain store, no write barrier (the message beside it uses `MVM_ASSIGN_REF`); a young heap frame as origin is then moved or freed by the next nursery collection and a later backtrace reads a stale frame | core/exceptions.c 1016 (allocation), 1032 (`ex->body.origin = tc->cur_frame`); 6model/serialization.c 1543-1554, 3295 | reproduced by the final review (`ob-repro/KB-final-review/run.sh`, `gdb.txt`): a damaged P6int row (`repr-data` or `row-start`), read lazily from a method that took a closure, caught, 400,000 allocations, then `nqp::backtracestrings`: exit 139 on `kbt-zz` both settings and on `kbt-c4`, SIGSEGV in `MVM_exception_backtrace_line`; exit 0 without the allocations or without the backtrace; `pb2-zz` (the start) nospesh exit 0 | a read of a freed or moved frame (crash) in a backtrace of a caught failed load | nqp and Raku: a caught exception from a damaged or refused unit, the program going on | shared C, no Zig twin; upstream's plain store, exposed by OB53's fix (`76fdc99f5`: the count stays raised until the unwinder; `fail_deserialize` no longer lowers it first); K21 (`b40c6b0e6`) put the barrier on the same store in `MVM_exception_throwobj` only |
| OB193 | if the STable row of a unit's own P6opaque class is refused while one of its stored instances is demanded, the next full collection crashes: `st->REPR_data` is still NULL; before OB78's fix `gc_mark` (P6opaque.c:144), after it `gc_free` (P6opaque.c:164) | 6model/reprs/P6opaque.c gc_mark, gc_free | reproduced (`ob-repro/KB-final-review/ob78-review/ROBOpaque.nqp`, `full-gc.nqp`: exit 139 on c4/zz both settings, ASan SEGV) | a crash at the next full collection | a damaged unit | C (P6opaque is C in every selection); pre-existing |
| OB194 | `deserialize_closure` puts the closure into `root_codes` before demanding its code object; after a refusal the code slot is emptied (OB78) but the closure keeps the stub, and `MVM_serialization_demand_code` with no reader returns it | 6model/serialization.c deserialize_closure | read (review of OB78) | the refused stub reachable through a closure | a damaged unit | C |
| OB195 | `MVM_sc_get_object`'s (and `MVM_sc_get_code`'s) lock-free fast path reads the slot before the reader, while `fail_deserialize` and the unwinder clear the reader before emptying the slots: another thread can pick up a stub in a narrow window | 6model/sc.c, serialization.c | read (the same) | a stub handed to another thread | concurrent load and lookup of one context | C |
| OB196 | two contexts that depend on each other (repossession or hand-made contexts): a finished one can keep pointers to the other's emptied stubs and hand them on | 6model/serialization.c | read (the same) | a stub reachable after OB78's emptying | hand-made or mutually repossessing contexts | C |
| OB197 | `MVMHash` `deserialize` puts each key into the hash without a write barrier (only the value goes through `MVM_ASSIGN_REF`); a nursery-string key in an old hash is not on the inter-generational roots, the next nursery collection moves it and leaves the hash with the old address; a full collection then panics ("invalid thread ID", "Invalid owner in item added to GC worklist", "pointer to past fromspace") | 6model/reprs/MVMHash.c deserialize 206-207 | reproduced (`ob-repro/KB-final-review/ob193-review/ob197.nqp`, `run-ob197.sh`; start build `pb2-zz` too; C collector and Zig collector alike; gdb on `kbq-d4`) | a stale key, a panic at the next full collection | callers handing `nqp::deserialize` fresh strings (nqp `t/serialization` style); precompiled loads use unit strings, already old | C, upstream the same (`origin/main`, read); no Zig twin |
| OB198 | `MVM_sc_disclaim` dereferences NULL object slots | 6model/sc.c | read (OB194's fix) | a crash | an emptied or never-filled slot | C; pre-existing; also throws partway through after a refused load (it demands an emptied closure slot and leaves the context half disclaimed): disclaim should skip empty slots when the context has no reader (review of OB194, M2) |
| OB199 | `MVM_sc_disclaim` on a context whose reader is still live sets the object and STable counts to 0 and the code list to NULL while the reader stays; a later lookup throws, or reads a NULL code list | 6model/sc.c MVM_sc_disclaim | read (OB198's fix) | a crash or a refusal after a disclaim | `scdisclaim` during a lazy load (no nqp or Rakudo source uses the op) | C; pre-existing |
| OB200 | after a disclaim, three more places assume the code list exists: `MVM_sc_set_code` (`scsetcode`) binds into NULL; `MVM_sc_find_code_idx` walks a NULL list once the tag is cleared; the serializer's `writer->codes_list` would be NULL | 6model/sc.h, sc.c, serialization.c | read (OB141's fix) | a crash | `scdisclaim` then one of those (no nqp or Rakudo source uses the op) | C; pre-existing |
| OB201 | P6opaque's `mk_storage_spec` adds `CAN_BOX_INT` for the int box slot and again for the uint one (`+=`); `can_box` is a set of bits (INT 1, NUM 2, STR 4), so a type with both reads as one that boxes a num and not an int, and with a num box target too as one that boxes a str (X1 of the P6opaque spec) | 6model/reprs/P6opaque.c mk_storage_spec 719-726 | reproduced (`ob-repro/P6O-X1/`: `can-unbox-to-int 0, can-unbox-to-num 2` for int + uint box targets; `0, 0, 4` with a num one too) | wrong answers from `can-unbox-to-*` and every reader of `can_box` | a type with an int and a uint box target | shared C (P6opaque is C) |
| OB202 | `attribute_as_atomic` with an object kind returns the address of any attribute, a flattened one too: `atomicbindattr` and `casattr` store an 8-byte object pointer into a native or str slot (X2) | 6model/reprs/P6opaque.c attribute_as_atomic 539-541 | reproduced (`ob-repro/P6O-X2/`: int8 neighbours `b=7 c=9` become other bytes; a str slot reads empty after a collection) | an overrun into the next attributes; an unmarked pointer in a str slot | `nqp::atomicbindattr`/`casattr` on a native or str attribute | shared C |
| OB203 | the positional and associative delegate functions read the delegate slot and call `REPR(del)` with no check for NULL or a type object, and do not auto-vivify as `get_attribute` does (X3) | 6model/reprs/P6opaque.c 1812-1964 | reproduced (`ob-repro/P6O-X3/`: push, elems, atkey on an unbound delegate, push on an `@!` delegate and on one bound to `NQPArray`: segmentation faults, ASan SEGV at P6opaque.c:1852) | a crash | `is positional_delegate`/`associative_delegate` attributes never bound | shared C; two fix shapes (auto-vivify or throw) |
| OB204 | P6opaque's `unbox_u`/`decont_u` spesh arm lowers to `sp_p6oget_bi`, which reads the P6bigint as signed (`MVM_p6bigint_get_int64`): 2**63 and more throws "Cannot unbox 64 bit wide bigint into native integer", a negative big throws a width message instead of get_uint's (X4) | 6model/reprs/P6opaque.c 2510-2565; core/interp.c sp_p6oget_bi 6245 | reproduced through X5's crafted file (`ob-repro/P6O-X4/`; spesh only) | a wrong refusal where the interpreter returns the value | a P6bigint uint box target (only from a crafted file, OB205) | shared C; R13's `sp_p6oget_bu` |
| OB205 | the reader's box-slot check asks only that the slot is a flattened attribute, not that its type boxes the slot's kind as compose would choose (X5) | 6model/reprs/P6opaque.c deserialize_repr_data 1505-1519 | reproduced (`ob-repro/P6O-X5/`: a P6bigint as the uint box target and an unsigned P6int as the int box target, crafted with `P6O-row.py`, both load) | the routes to OB116 and OB204 | a crafted precompiled file | shared C |
| OB206 | `bind_attribute` of an object into a flattened attribute accepts a type object of the attribute's type and copies from `OBJECT_BODY` of it, past its end (X6) | 6model/reprs/P6opaque.c bind_attribute 413-417 | reproduced (`ob-repro/P6O-X6/`: binding `int` gives x=73014444036, `num` 1.445079133651e-311, `str` a crash in the collector) | garbage values; a crash | `nqp::bindattr($o, $class, '$!native', int)` | shared C |
| OB207 | the `box_n` and `unbox_n`/`decont_n` spesh arms ignore the width of a P6num box target: a num32 box target is written and read as 8 bytes (X7) | 6model/reprs/P6opaque.c 2377-2408, 2566-2593 | reproduced (`ob-repro/P6O-X7/`: spesh box of 1.5 reads 0, unbox of 2.5 reads 5.315350785e-315; nospesh right) | wrong values once specialised | a `num32` box target | shared C |
| OB208 | `attribute_as_atomic`'s atomic-integer check (inlineable, BP_INT, 64 bits) passes a P6bigint attribute, whose body is a tagged union (X8) | 6model/reprs/P6opaque.c 532-534 | reproduced (`ob-repro/P6O-X8/`: atomicinc returns 180388626431, the next unbox crashes) | a corrupted big integer; a crash | an int attribute reference to a P6bigint attribute | shared C |
| OB209 | `serialize` throws between the serializer's `gen2_default_set` and `_clear` (X9; an instance of OB74) | 6model/reprs/P6opaque.c serialize 1658-1680 | not reproduced: neither throw is reachable (`ob-repro/P6O-X9/out/source-check.txt) | allocation left in gen2 after a caught throw | none found | shared C |
| OB210 | the reader's first pass lays out a flattened attribute by the spec's align and bits and never asks `inlineable`: a non-inlined type (P6opaque, bits 0) takes 0 bytes where `deserialize_stable_size` gave it 8 (X10) | 6model/reprs/P6opaque.c 1306-1318, 1332 | not reproduced as a wrong layout (`ob-repro/P6O-X10/`: refused by the size check, "layout needs an object of 40 bytes and the type's size is 48") | an accidental refusal; L where the size check is skipped | a crafted precompiled file | shared C |
| OB211 | P6opaque functions read `st->REPR_data` with no NULL check (X11); the one site a probe reaches is `MVM_p6opaque_get_bigint_offset`, from the specialiser's bigint lowerings with an uncomposed type object as the known type | 6model/reprs/P6opaque.c 2826-2834 (and the sites of spec 1.1) | reproduced at get_bigint_offset (`ob-repro/P6O-X11-get_bigint_offset/`: ASan SEGV on the specialiser's thread); the other seven sites not reproduced (their probes) | a crash on the specialiser's thread | bool_I on an uncomposed P6opaque type object, hot | shared C |
| OB212 | P6bigint's `get_uint` returns a negative small integer as its two's complement and refuses only a negative big one (X12) | 6model/reprs/P6bigint.c 140-151 | reproduced (`ob-repro/P6O-X12/`: -1 unboxes to 18446744073709551615, -2**70 refused); relied on: roast `S02-types/signed-unsigned-native.t` 60-70 (`my uint $u = -1` is 18446744073709551615), gdb shows the path through get_uint | inconsistent refusals | `nqp::unbox_u` of a negative Int | shared C; relied on by roast |
| OB213 | L: a non-inlined flattened attribute in the row of a repossessed STable (the read-aside STable has size 0, so OB210's accidental size refusal does not run) | 6model/reprs/P6opaque.c 1306-1332; serialization.c repossessed_layout_differs 2751-2752 | not reproduced (`ob-repro/P6O-L/`): the exchange compares flattened STables by identity; only a held STable without REPR data lets it through | a 0-byte slot in the exchanged layout | a repossession of a type that has no REPR data, with a crafted row | shared C; one root cause with OB210 |
| OB214 | M10: the specialiser's bigint lowerings (`sp_bool_I`, `sp_add_I`, ...) read the P6bigint at a fixed offset of the object, never through `MVM_p6opaque_real_data`; an object reblessed to a mixin type has a stale inline copy there | spesh/optimize.c 1885-1960; core/interp.c 6590, 6683; the JIT's forms | reproduced on a mixin (`ob-repro/P6O-M10/`: after the rebless and a bind of 0, `bool_I` reads 1 with spesh, 0 without); a non-mixin target is refused by `rebless` | a wrong truth value once specialised | a hot `bool_I` on a reblessed big-integer box | shared C; not closed by OB81 |
| OB215 | the dump helper `dump_p6opaque` prints three `MVM_string_utf8_maybe_encode_C_string` results and never frees them | 6model/reprs/P6opaque.c 2903-2905 (under DEBUG_HELPERS) | read (`ob-repro/P6O-dump-leak/out/source-check.txt) | a leak per dumped code attribute | a debugger session on a `Configure.pl --debug` build | shared C |
| OB216 | X13 (new in Task 1 of the P6opaque campaign): the specialiser lowers `bool_I` to `sp_bool_I` for a known P6opaque type without asking that the operand is concrete; `sp_bool_I` then reads the P6bigint at the type object's address + offset | spesh/optimize.c optimize_bigint_bool_op 1936-1957 (and optimize_bigint_binary_op) | reproduced (`ob-repro/P6O-X11-get_bigint_offset/`, case composed: a crash with spesh, JIT and interpreter alike; nospesh throws) | a crash instead of a refusal | a hot `bool_I` on a big-integer box type object | shared C; outside P6opaque.c |
| OB217 | the specialiser drops a write that precedes a `try` when the `try` block overwrites the register: in `my $answer := 'thrown'; try { $answer := nqp::bool_I($object); CATCH { } }; $answer` the specialised code has no `set` of 'thrown', and the handler paths' PHIs merge the register's version 0, never written; when the `bool_I` throws, the sub returns NULL | spesh (where the write is removed: not located; the dead-instruction or SSA handling of handler edges) | reproduced (`ob-repro/P6O-X11-get_bigint_offset/uncomposed-bool.nqp`, case uncomposed, on po-r-base from `d60a84f43`: exit 139, `decont` of NULL at interp.c:2873 under gdb, JIT and `MVM_JIT_DISABLE=1` alike; without the specialiser "last thrown"; `out-t2-x11/spesh-handler-path.txt`) | a crash (or a wrong value) after a caught exception in specialised code | a hot sub whose `try` overwrites a variable set before it and whose CATCH does not set it | shared C; not P6opaque |
| OB218 | `isrwcont` asks the container spec's `can_store` of a type object in the interpreter (`OP(isrwcont)` tests only for null) and in the expression JIT's template (tests only for VMNull), while the lego JIT's form (`jit/graph.c` `op_to_func`) calls `MVM_6model_container_iscont_rw`, which answers 0 for a type object; for a Scalar type object `value_desc_cont_can_store` then reads past it (OB219) | core/interp.c `OP(isrwcont)`; jit/core_templates.expr `isrwcont` | reproduced (Task 2 Step 6 of the P6opaque campaign: `t/spec/S02-names/name.t` crashed 20 of 20 runs on po-r-base, passed 20 of 20 on 0db6c385c; `po-raw/cref/name-t/`, gdb at `read_container_descriptor` from `isrwcont`; `ob-repro/P6O-isrwcont/`: `use Test; my $a = 1; is-deeply $a.VAR.+name, ("$a",), "x";` exit 139 in the default setting, with `MVM_SPESH_DISABLE=1` and with `MVM_JIT_DISABLE=1`) | a crash since OB67's fix (the read past the type object follows the neighbouring word as a replaced body); before it a wrong answer read from the neighbour | Raku: `isrwcont` of a Scalar type object (`$a.VAR.+name` under Test's `is-deeply`) | shared C; the three forms of one op disagree |
| OB219 | `value_desc_cont`'s `fetch` and `can_store` read the value and the descriptor in the body of the container they are given, a type object too (24 bytes, no body): they read the words that follow it in memory. `can_store` is reached with a type object by OB218; `fetch` by `args.c` (`decont_arg`, the unboxing of an object argument to a native parameter, and `decont_result`, of an object result to a native return), a native callback's result (`nativecall.c`, `nativecall_libffi.c`, `nativecall_dyncall.c`) and the debug server's decont, none of which checks for a concrete object | 6model/containers.c `value_desc_cont_fetch`, `value_desc_cont_can_store` (and `read_container_value`, `read_container_descriptor`) | reproduced (unit row "a container's type object is not read as a container": a type object with a list right after it, fetch gave another object and can_store 1) | a wrong value or, through OB67's hop, a crash | `can_store`: OB218's callers; `fetch`: a type object of a Scalar-like container passed where a native is expected (not built as a program here) | shared C; P6opaque (OB67's hop made it a crash) |
| OB220 | `nqp::casattr` on an object attribute that was never bound returns the slot's content, a C NULL, in an object register: `MVM_repr_casattr_o` returns what `MVM_casptr` found at the address P6opaque's `attribute_as_atomic` gave, and nothing turns NULL into VMNull. And the expected value `nqp::null()` (VMNull) never matches the empty slot, so a compare-and-swap that means "store if unset" stores nothing | 6model/reprconv.c `MVM_repr_casattr_o` 925-934; 6model/reprs/P6opaque.c `attribute_as_atomic` | reproduced (Task 3 of the P6opaque campaign, `po-base.md` 8.1: `po-raw/base/casattr-null-witness.nqp` on po-r-base: the witness passed to a routine under `MVM_SPESH_BLOCKING=1`: SIGSEGV in `MVM_spesh_log_entry`, through `MVM_frame_dispatch`; under `MVM_SPESH_DISABLE=1` "stored: 0", "not null: 0", "done") | a crash when the NULL witness reaches the argument logger; a compare-and-swap against null that never stores | nqp: `casattr` on an unbound object attribute | shared C; whose defect (P6opaque's `attribute_as_atomic`, reprconv.c, or none) is not ruled; `p6opaque-autoviv.nqp` keeps the case (`atomic.casattr.empty`) and tests the witness only with `isnull` in place |
| OB221 | the attribute atomics do not ask whether their object is concrete: `atomicbindattr_o` and `casattr_o` (`MVM_repr_atomic_bind_attr_o`, `MVM_repr_casattr_o`) and the integer atomics of an attribute reference (`MVM_nativeref_as_atomic_attribute_i`, under `atomicload_i`, `atomicstore_i`, `cas_i`, `atomicinc_i`, `atomicdec_i`, `atomicadd_i`; `attrref` makes a reference to an attribute of a type object without asking) pass `OBJECT_BODY` of a type object (24 bytes, no body) to the REPR's `attribute_as_atomic`. P6opaque's reads the word after the type object as the body's replaced pointer (`MVM_p6opaque_real_data`) and answers an address in the memory after the type object, or wherever that word points; the store goes there. `getattr`, `bindattr`, `attrinited` and a read or a write through the reference all refuse a type object | core/interp.c `OP(atomicbindattr_o)`, `OP(casattr_o)` 5226-5237 (no specialised or JIT form); 6model/reprconv.c 915-934; 6model/reprs/NativeRef.c `MVM_nativeref_as_atomic_attribute_i` 764-769 (`attrref` 424); 6model/reprs/P6opaque.c `attribute_as_atomic` 526-534 | reproduced (`ob-repro/P6O-OB221/`, po-r-base and po-r-asan at `1bc60f5ed`, spesh and nospesh: `atomicbindattr` on a class's own type object returns, then the collection panics "invalid thread ID ... in GC work pass" or the process hangs until the 120 s timeout; with a list allocated right after a type made at run time, the list then reads as a type object ("elems requires a concrete object (got a NQPArray type object instead)") or the collection panics; `atomicload_i`, `cas_i`, `atomicinc_i` through `getattrref_i` of the type object return a pointer's value, then exit 139, under AddressSanitizer a SEGV in `gc.collect.markCollectable`; `casattr` on an uncomposed type object gets "P6opaque: must compose  before using get_attribute" after the read); unit row "an atomic operation on an attribute of a type object is refused" (`p6opaque_test.zig`: the atomic bind changed the header of the list after the type object) | memory unsafety: an atomic store or increment into the object that follows a type object (its owner, flags and size; its STable pointer), or to a wild address | nqp: `atomicbindattr` or `casattr` with a type object; `getattrref_i` of a type object, then an integer atomic. Raku: not run | shared C (reprconv.c, NativeRef.c); P6opaque is where it lands (the one REPR with `attribute_as_atomic`) |
| OB222 | the integer atomics of a positional or multi-dimensional reference do not ask whether the array is concrete either (OB221's siblings): `MVM_nativeref_as_atomic_positional_i` and `MVM_nativeref_as_atomic_multidim_i` pass `OBJECT_BODY` of a type object to `pos_as_atomic` / `pos_as_atomic_multidim`, which read the element count, the start and the slots pointer (VMArray) or the dimensions and the slots pointer (MultiDimArray) from the memory after the type object; `posref` and `multidimref` make the reference without asking. A read or a write through a positional reference refuses a type object ("atpos_i requires a concrete object", "bindpos_i ..."); through a multi-dimensional one it does not (OB223) | 6model/reprs/NativeRef.c 770-783 (`posref` 460); 6model/reprs/VMArray.c `pos_as_atomic` 1381-1400 (port: `vmarray/elements.zig` `posAsAtomic`); 6model/reprs/MultiDimArray.c `pos_as_atomic_multidim` 820-842 | reproduced (`ob-repro/P6O-OB222/`, po-r-base and po-r-asan at `27e61ceb1`, spesh and nospesh, each type object made at run time with a list right after it: through `atposref_i` or `multidimref_i` of a VMArray type object, `atomicload_i`, `cas_i` and `atomicinc_i` answer "Index out of bounds in atomic operation on array" (a count of 0 read from the memory after the type object; the unit row checks that the list is the neighbour); of a MultiDimArray type object, exit 139, under AddressSanitizer a SEGV, a READ in `indices_to_flat_index` (MultiDimArray.c 27) from `pos_as_atomic_multidim`; `decont_i` of the positional reference answers "atpos_i requires a concrete object (got a  type object instead)"); first seen by R26's task (`po-raw/t2/ob221/posref-type-object.nqp`, `.out`); unit row "an integer atomic through a reference to an element of an array type object is refused" (`reprconv_test.zig`) | an out-of-bounds read; with a neighbour whose bytes read as a count and a slots pointer, an atomic operation at an address taken from them | nqp: `atposref_i` of an array type object, then an integer atomic | shared C: the two callers in NativeRef.c; the REPR functions they call are VMArray's (C and Zig) and MultiDimArray's |
| OB223 | the positional functions that take a list of indices, or two or three indices, do not ask whether the array is concrete: reprconv.c's `at_pos_multidim`, `at_pos_2d`, `at_pos_3d`, `bind_pos_multidim`, `bind_pos_2d` and `bind_pos_3d` (under `MVM_repr_at_pos_multidim_*`, `MVM_repr_at_pos_2d_*`, `MVM_repr_at_pos_3d_*` and the `bind` forms) pass `OBJECT_BODY` of a type object to the REPR's `at_pos_multidim` / `bind_pos_multidim`. The interpreter's `atposnd_*`, `atpos2d_*`, `atpos3d_*`, `bindposnd_*`, `bindpos2d_*`, `bindpos3d_*` call them with no check of their own, and so do a read and a write through a multi-dimensional reference (`MVM_nativeref_read_multidim_*`, `MVM_nativeref_write_multidim_*`). The one-index functions got the check with OB23 (`CHECK_CONCRETE`); these did not | 6model/reprconv.c 197-202, 234-238, 270-274, 361-366, 394-398, 426-430; core/interp.c `OP(atposnd_i)` 4554 and its siblings (no JIT form: `grep atposnd\|atpos2d src/jit/graph.c` finds nothing); 6model/reprs/NativeRef.c `MVM_nativeref_read_multidim_*`, `MVM_nativeref_write_multidim_*` | reproduced (`ob-repro/P6O-OB222/`, cases plain and nd-store, po-r-base and po-r-asan at `27e61ceb1` and at `c4238bbb2` alike: `atposnd_i` of a VMArray type object returns 0, `decont_i` of a multi-dimensional reference to it returns 0 (the count read from the memory after the type object); `bindposnd_i` into it: exit 139, under AddressSanitizer a SEGV, a WRITE in `memset` under `vmarray/storage.zig` `setSize`: the array is grown in the neighbour's header) | an out-of-bounds read; a write that resizes an array whose body is the next object's header (memory corruption, a crash) | nqp: `atposnd_i`, `bindposnd_i`, `atpos2d_i`, ... with an array type object; a read or write through `multidimref_i` of one. Raku: not run | shared C (reprconv.c, interp.c, NativeRef.c); the REPR functions reached are VMArray's (C and Zig) and MultiDimArray's; not in R28's ruling (the integer atomics); it is why R28's multi-dimensional text names `atposnd_i` without a read's text to copy |
| OB224 | P6bigint keeps -2**31 in two forms by origin: `box_i(-2147483648, BigBox)` stores it small, so `unbox_u` wraps it to 18446744071562067968, while `fromstr_I` or a bigint op leaves it big, so `unbox_u` refuses it with get_uint's text | 6model/bigintops.c `can_be_smallint` (tests the magnitude, so -2**31 is never made small there); 6model/reprs/P6bigint.c `get_uint` | seen (`tools/bench/repr/p6opaque-box.nqp` prints both lines since Task 3; `po-base.md` 10.3) | the same value unboxes to uint differently by how it was made | nqp: `unbox_u(box_i(-2147483648, BigBox))` against `unbox_u` of the same value from `fromstr_I` | shared C (bigintops.c, P6bigint.c); not P6opaque's |
| OB225 | the specialiser lowers `decont_i`/`decont_u`/`decont_n`/`decont_s` of an object whose type has a container spec as if it were an unbox: unspecialised, the instruction is the container spec's `fetch_*` for a concrete container (what the container holds); the REPR hooks rewrite it into a read of the object's own box value, or fold a known object's own value. P6opaque's hook (`sp_p6oget_bi`/`_bu`/`_n`/`_s` and the folds) and, the same shape, the P6 family's hooks (`sp_get_i64` and narrower, `sp_get_u64` and narrower, `sp_get_n`, `sp_get_s`). The C hooks and their caller did not ask for a container spec; the Zig hooks do (`p6/shared.zig` `decontIsAFetch`: P6opaque's hook from the start, the P6 family's since `73015a25d`) and leave the instruction. **The C hooks ask it too since `0bbe7c736`** (`MVM_6model_container_decont_is_a_fetch`, a static inline of 6model/containers.h, asked where the Zig hooks ask, before the operand's facts are read or used) and leave the instruction; `unbox_*` is lowered as before. A further site, outside the hooks and so outside the decline: the box/unbox elimination turned a `decont_X` of a `box_X`'s result into a `set` of the boxed native whenever `box_keeps_value` said the box keeps the value, which asked nothing of a container spec either (for a str box it said yes for any type; for P6int and P6num, a composed 64-bit type; for P6opaque it asks `MVM_p6opaque_box_keeps_value`, in C or in Zig). **That site is fixed in the C** (`f398ebefa`, the author's ruling of 2026-12-15): `box_keeps_value` now reads the type that the box instruction's facts know before anything else and says no when it has a container spec, the str shortcut included. One shape of the site was left by that commit: a str box into a type that the facts do not know is answered yes (no type can be asked, and the shortcut does not need one), so the `decont_s` of such a box still became a `set` (probed, `box-then-decont-unknown-type.nqp`; for int, uint and num a type that is not known was a no already). **Fixed in the C too** (`01f6c438a`, the author's ruling of 2026-12-15, "decont needs known type"): `try_eliminate_box_unbox_pair` removes a `decont_X` user of the box only when the box's type is known (`box_keeps_value` has then said no for a type with a container spec); for a type that is not known only the `unbox_X` users are removed, as before. The Zig decline reads `container_spec` when the routine is specialised and leaves no guard on it (the guards are on the STable, which `setcontspec` does not change, and `setcontspec` invalidates no specialization: interp.c 2891-2907): a type given its spec after a routine was specialised keeps the lowering made without it, a stale read of the box value, in the C and the Zig alike (by the code; not probed) | 6model/reprs/P6opaque.c 2551-2745 (the `unbox_*`/`decont_*` arms); spesh/optimize.c 2733-2745 (`post_inline_visit_bb` hands every `decont_*` of a known type to the REPR's hook); 6model/containers.c 934-970 (`MVM_6model_container_decont_*`, the fetch). Siblings: 6model/reprs/P6int.c 348-370 (`decont_i`) and 373-396 (`decont_u`), P6num.c 266-284 (`decont_n`), P6str.c 102-121 (`decont_s`); their Zig ports `p6/int.zig` 681-682, `p6/num.zig` 431, `p6/str.zig` 211, all through `p6/shared.zig` `lowerToDirectRead` (lines of the port at 8d4f9bac0; the ports were fixed at `73015a25d`). The box/unbox elimination: spesh/optimize.c 2714-2725 (`post_inline_visit_bb` hands every `box_X` to `try_eliminate_box_unbox_pair` with `decont_X` beside `unbox_X`), 2635-2658 (`try_eliminate_box_unbox_pair`), 2582-2594 (`walk_set_looking_for_unbox`), 2567-2581 (`try_eliminate_one_box_unbox`, the rewrite into `set`), 2599-2634 (`box_keeps_value`), all as before `f398ebefa`; since `01f6c438a` `known_box_type` is 2595-2604, `box_keeps_value` 2615-2644 (the comment from 2605), `try_eliminate_box_unbox_pair` 2645-2673 and the `box_X` arms of `post_inline_visit_bb` 2729-2740; 6model/reprs/P6opaque.c 2907-2945 (`MVM_p6opaque_box_keeps_value`) and its Zig port `p6opaque/box.zig` 188-212 (`boxKeepsValue`, at 37876565d) | reproduced (`ob-repro/P6O-decont-container/`, 2026-12-14; `out/summary.tsv`, `out/spesh-log.<prefix>.txt`). P6opaque (`decont-container-box.nqp`: a `value_desc_cont` type with a str and a num box target of its own, the container as an argument): with the C's hook (`po-f-base`, `po-c-base`) `decont_s`/`decont_n` read held/99.5 unspecialised and own/7.5 once specialised (`sp_p6oget_s`, `sp_p6oget_n` on an operand with KnTyp Concr); with the Zig hook (`po-o-base`) held/99.5 in both. P6 family (`decont-container-p6family.nqp`: P6int, unsigned P6int, P6num and P6str types with `code_pair`): with the operand read from an outer lexical, `decont_i`/`_u`/`_n`/`_s` read the held value unspecialised and the box's own once specialised (`sp_get_i64`, `sp_get_u64`, `sp_get_n`, `sp_get_s` after `sp_guardconc`, KnTyp Concr), the same on the C hooks (`po-f-base`) and the Zig ports (`po-c-base`, `po-o-base`); from a call's result the same for i, u and n in the second round; from a list and as an argument the type is not known and the decont stays. Those outputs, with the prefixes at 8d4f9bac0, are kept as `out-8d4f9bac0/`. After the Zig ports' fix (`73015a25d`; `out/`): `po-c-base` and `po-o-base` read the held value in every shape and round of the P6 family program, specialised as not (the log has `decont_i`/`_u`/`_n`/`_s` where it had `sp_get_*`); `po-f-base`, the C hooks, reads as before (those outputs are kept as `out-73015a25d/`). After the C hooks' fix (`0bbe7c736`, the three prefixes rebuilt at `4c15b2a89`; `out/`; `po-spesh.md` section 12): `po-f-base`, `po-c-base` and `po-o-base` print the same lines, specialised as not: held and 99.5 in the P6opaque program, held in every shape and round of the P6 family program; the log extracts of the three prefixes are equal and have `decont_*` where the C hooks had `sp_get_*` and `sp_p6oget_*`. The box/unbox elimination (`run-box-then-decont.sh`, 2026-12-15, `out/box-then-decont/`; `po-spesh.md` section 10, P1): a routine `decont_X(box_X(own, $type))`, the type an outer lexical, on P6int, unsigned P6int, P6num and P6str types with `code_pair` (`box-then-decont.nqp`) and on P6opaque types with `code_pair` and an int, num or str box target (`box-then-decont-p6opaque.nqp`): all eight read held unspecialised and **own** once specialised, on `po-f-base`, `po-c-base` and `po-o-base` alike (the same lines); the log has, after optimization, `set` of the native's register where it had `box_X` + `decont_X`, the box's result register left with no user and a dead writer (those outputs are kept as `out-7eecc5948/box-then-decont/`). After the fix of the site (`f398ebefa`, the three prefixes rebuilt; `out/box-then-decont/`; `po-spesh.md` section 11): the pair stays in all eight routines on all three prefixes (the log has the box and the decont, or what a hook made of each, and no `set`), and what the routine then reads is the hook's: held in all eight on `po-o-base` (every hook Zig); on `po-c-base` held in the P6 family's four and in P6opaque's `decont_i`/`_u`, **own** in P6opaque's `decont_n`/`_s` (the C hook's `sp_p6oget_n`/`_s`); on `po-f-base` **own** in the P6 family's four (the C hooks' `sp_get_i64`, `sp_get_u64`, `sp_get_n`, `sp_get_s`) and in P6opaque's `decont_n`/`_s`, held in P6opaque's `decont_i`/`_u` (P6opaque's C hook lowers a `decont_i`/`_u` only for a big-integer box target). The type not known (`box-then-decont-unknown-type.nqp`, the P6 family's four with the type an outer lexical that alternates between two container types, so the box's type operand has no facts): `decont_i`/`_u`/`_n` read held and keep the pair, `decont_s` reads **own** once specialised on all three prefixes alike (the log: the routine is left with `return_s` of the constant, the box's result a dead writer); those outputs are kept as `out-f398ebefa/box-then-decont/`. After the second fix (`01f6c438a`, the three prefixes rebuilt; `out/box-then-decont/`; `po-spesh.md` section 11, the addendum): `decont_s` of the type that is not known reads held on all three prefixes and the log keeps `box_s` and `decont_s`; every other line of the three programs is as at `f398ebefa` (the own of the C hooks stays; those outputs are kept as `out-01f6c438a/box-then-decont/`). After the C hooks' fix (`0bbe7c736`; `po-spesh.md` section 12): all 24 lines of the three programs read held on all three prefixes, specialised as not, and the three log extracts are equal | a program reads another value once its routine is specialised: the container's own box value in place of the value it holds | a type that is a container and has a box value of its own: a P6opaque type with a container spec and a str, num or big-integer box target; a P6int, P6num or P6str type with `code_pair` (the two other specs cannot usefully sit on one, `other-specs.nqp`). None is known in Rakudo or nqp (Rakudo's `Scalar` has no box target, its box types no container spec); hand-made types reach it | P6opaque: not in the Zig hook (it asks `decontIsAFetch` first and leaves a `decont_*` of a container type as it is; a test holds it); in the C hook until `0bbe7c736`. P6 family: **fixed in the Zig ports**, `73015a25d` (tests `fe93b36b6`), by the author's ruling of 2026-12-14 on the siblings (`po-spesh.md` section 9): `shared.lowerToDirectRead` asks `decontIsAFetch` before it reads the facts, `unbox_*` is lowered as before; the helper is one, in `p6/shared.zig`, and P6opaque's hook asks it there. In the C hooks of P6int, P6num and P6str it stayed, register only, until the author's ruling of 2026-12-15 ("fix C hooks now"): **fixed in the C hooks**, `0bbe7c736` (tests `b0d6c6d90`, which hold the library's hook to the decline in every selection; `po-spesh.md` section 12): P6int.c, P6num.c and P6str.c ask `MVM_6model_container_decont_is_a_fetch` in the unbox arms' condition before the facts are used, P6opaque.c at the head of its hook, so the C and the Zig hooks give the same instruction for every row. The box/unbox elimination is in optimize.c, which no Zig file ports, and is on every prefix: the decline does not cover it. **Fixed in the C**, `f398ebefa`, by the author's ruling of 2026-12-15 (it is this bug; `po-spesh.md` section 11): `box_keeps_value` says no for a type with a container spec before it asks anything else, so the pair stays and the decont goes to the REPR's hook like any other. `boxKeepsValue` (`p6opaque/box.zig`), the one Zig function on that path, is unchanged: it is reached only through `box_keeps_value`, after the container spec was asked for. The hooks' site stayed register only in the C at that commit, so a prefix with a C hook still read the box's own value where that hook lowered the decont that now stays; that ended with `0bbe7c736` (above). The str box into a type that is not known (above), which that ruling's wording did not reach: **fixed in the C**, `01f6c438a`, by the author's second ruling of 2026-12-15 ("decont needs known type"): a `decont_X` user is removed only when the box's type is known; `box_keeps_value` keeps `f398ebefa`'s check as it is, and an `unbox_X` user keeps its answer, the str shortcut for a type that is not known included |
| OB226 | `setcontspec` sets the container spec on the type before it configures it, and nothing takes it off when the configuration throws: the type stays a container (`iscont` 1) with the spec's data as `set_container_spec` left it, and a second `setcontspec` is refused ("Cannot change a type's container specification"), so the type cannot be repaired. For `value_desc_cont` that is a spec whose value and descriptor offsets were never computed (0, from the `calloc`), whatever made the configuration throw: a missing key, a value that is no code handle, or `MVM_p6opaque_attr_offset` refusing the type (one that is not a P6opaque, an attribute the class does not have) | core/interp.c 2905-2906 (`OP(setcontspec)`: `cc->set_container_spec(tc, st); cc->configure_container_spec(tc, st, config)`); 6model/containers.c 435-441 (`value_desc_cont_set_container_spec`), 452-480 (`value_desc_cont_configure_container_spec`, whose last call is `calculate_attr_offsets`, 201-206), 212-220 (`container_attribute_address` and `read_container_value`: the read is at `value_offset - sizeof(MVMObject)` from the body) | reproduced (`ob-repro/P6O-contspec-setup/refused-configure.nqp`, 2026-12-14, `out/summary.tsv`; the same on `po-f-base`, `po-c-base` and `po-o-base`). A P6opaque type whose configuration lacks `descriptor_attr`: `setcontspec` dies with "Container spec must be configured with a 'descriptor_attr'", an object of the type is a container afterwards, the second `setcontspec` with every key dies with "Cannot change a type's container specification", and `decont` of an object whose `$!value` attribute holds a string gives a null (by the code, the fetch reads at offset 0 of the object, the first word of its header). A P6str type (first seen in `ob-repro/P6O-decont-container/other-specs.nqp`): `setcontspec` dies with "P6opaque: cannot get the offset of an attribute of , a type of the representation P6str", a box of the type is a container afterwards, and `decont` of it gives something that is neither a null nor the box without the specialiser and ends the process on SIGSEGV (exit 139) with `MVM_SPESH_BLOCKING=1` | a program that catches the refusal goes on with a type that is a container it did not get: every decont of an object of the type reads outside the attribute (a wrong value, or a pointer that is no object) | nqp or any HLL code: `setcontspec` with `value_desc_cont` in a `try`, with a configuration the spec refuses. Rakudo configures its `Scalar` once, with a configuration that is accepted | no Zig file has it: the op is interp.c's and the configurers are containers.c's, neither ported. `MVM_p6opaque_attr_offset`'s refusal of a type that is not a P6opaque (P6opaque.c, and `p6opaque/attrs.zig` where P6opaque is Zig) is right in itself and is one of the throws that reach the shape. `p6opaque_test.zig`'s helper that makes a container type calls the two functions in the op's order, with a configuration that is accepted |
| OB227 | the `native_ref` container spec is accepted on a type of any representation (`native_ref_set_container_spec` sets it, its configuration does nothing), and its fetches and the JIT's devirtualization read the type's REPR data as a NativeRef's (`MVMNativeRefREPRData`: `primitive_type`, `ref_kind`, `is_unsigned`) without asking for the REPR. `MVM_6model_container_iscont_i` and its siblings do ask (`REPR(cont)->ID == MVM_REPR_ID_NativeRef`) | 6model/containers.c 758-764 (`native_ref_set_container_spec`, `native_ref_configure_container_spec`), 492-609 (`native_ref_fetch_i`/`_u`/`_n`/`_s` and `native_ref_fetch`: `(MVMNativeRefREPRData *)STABLE(cont)->REPR_data`), 611-718 (the stores, the same cast), 766-850 (`MVM_container_devirtualize_fetch_for_jit` and `..._store_for_jit`, the same cast on the STable); jit/graph.c 1197-1253 (`consume_reprop`'s `decont_*` arm: for a known, concrete type with a container spec, 1217-1220, it calls the devirtualization, 1222); the check that is there: 897-930 | reproduced (`ob-repro/P6O-contspec-setup/native-ref-on-a-box.nqp`, 2026-12-14, `out/summary.tsv`; the same on `po-f-base`, `po-c-base` and `po-o-base`, with the specialiser and without). In every case `setcontspec` does not die and a box of the type is a container afterwards. A P6int type of 64 bits (first seen in `ob-repro/P6O-decont-container/other-specs.nqp`): `decont_i` of a box dies with "This container does not reference a native integer" (the REPR data's `bits`, 64, read as the primitive type). An unsigned P6int type of 1 bit (`bits` 1 reads as the int primitive type, `is_unsigned` 1 as a lexical reference, so the box's body is read as a NativeRef's): `decont_i` ends the process on SIGSEGV (exit 139). A P6str type, which has no REPR data: `decont_s` ends the process on SIGSEGV (exit 139). In the JIT (`run-native-ref-jit.sh`, 2026-12-15, `out/native-ref-jit/`; `po-spesh.md` section 10, P2; `MVM_SPESH_BLOCKING=1`, the JIT on and `MVM_JIT_DISABLE=1`), `native-ref-hot.nqp`: the decont in a routine that is specialised and compiled before the decont first runs. P6str, JIT on, `po-c-base` and `po-o-base` (the Zig hooks leave the decont): SIGSEGV during the warm-up, before the decont ran, on the spesh thread in `MVM_container_devirtualize_fetch_for_jit` (`MVM_jit_try_make_graph` ← `MVM_spesh_candidate_add`; the read of `ref_kind` at offset 2 of the NULL REPR data), a crash at JIT compile time; with the JIT off, SIGSEGV when the decont runs, in the interpreter's `native_ref_fetch_s`. `po-f-base` (the C hooks lower a concrete P6str's `decont_s`, OB225): the program completes with the JIT on and off and reads "own". Unsigned P6int of 1 bit: on all three prefixes (no hook lowers a 1-bit read) the JIT compiles the decont into a call to `MVM_nativeref_read_lex_i`, which ends on SIGSEGV when it runs; with the JIT off the interpreter's fetch does. P6int of 64 bits: `po-f-base` reads 1 (lowered, OB225); `po-c-base` and `po-o-base` compile a call to the spec's `fetch_i` (the devirtualization finds no `ref_kind`), which throws as the interpreter does. The once-in-the-mainline cases give what they gave with the JIT on and off, on the three prefixes. Those outputs are kept as `out-7eecc5948/native-ref-jit/`. **Since the C hooks leave the decont too** (`0bbe7c736`, OB225; rerun 2026-12-15 on the prefixes at `4c15b2a89`, `out/native-ref-jit/`; `po-spesh.md` section 12) `po-f-base` prints what `po-c-base` prints, line for line: P6str with the JIT on ends on SIGSEGV during the warm-up, on the spesh thread in `MVM_container_devirtualize_fetch_for_jit` (the same instruction and backtrace), and with the JIT off when the decont runs; P6int of 64 bits dies with "This container does not reference a native integer" in both. `po-c-base` and `po-o-base` are as they were | a type that is no native reference becomes a container whose every fetch reads the wrong struct: an error that names something else, a NULL read, or the object's body read as a reference to a lexical, an attribute or an array element | nqp or any HLL code: `setcontspec(type, 'native_ref', ...)` on a type that is not a NativeRef. Rakudo sets it on its native reference types only | no Zig file has it: containers.c is not ported, and nothing ported puts a container spec on a type or reads REPR data on the strength of one. The P6 family's hooks leave a `decont_*` of such a type to the fetch since `73015a25d` (OB225), so the specialised read fails as the interpreted one does; with the JIT on, that left `decont_s` of a P6str box reaches the JIT's devirtualization, so the crash moved from the decont's first run to the routine's compilation. On the C hooks that did not happen while they lowered the decont to the box's own string (OB225); since `0bbe7c736` they leave it as the Zig hooks do, and the all-C build compiles into the same crash |
| OB228 | the dump helper `dump_p6opaque` reads the pointer to a replaced body (`MVM_p6opaque_real_data(tc, OBJECT_BODY(obj))`) before it asks whether the object is concrete: for a type object, the outermost one or one in an attribute, that is the 8 bytes after the type object's 24. The value is not used on that path | 6model/reprs/P6opaque.c 2977 (the read), 2983 (the `IS_CONCRETE` test), under DEBUG_HELPERS | read (the two lines; a type object's `header.size` is 24, `po-raw/dump-gdb/out/code-type.stdout`). Not shown by a run: nothing printed depends on the value, and a memory checker was not run on a `--debug` build | an out-of-bounds read of 8 bytes whose value is dropped; of a type object that is the last of its page, past the page | a debugger session on a `Configure.pl --debug` build: every dump of a type object, and of an object with a type object in an attribute (Raku and nqp objects have them) | never in the Zig dump (`p6opaque/dump.zig`, MoarVM 11c4e1901: `dumpObject` reads the body of a concrete object only). **Fixed in the C** on `zig-p6opaque`, 6a13e4869 (the author's ruling, 2026-12-14: a bug, the C's dump is fixed too): the read is after the `IS_CONCRETE` test. A compile without DEBUG_HELPERS is byte for byte the same (`po-raw/dump-fix/non-debug-object.txt`) |
| OB229 | `dump_p6opaque` takes an attribute's value for a code object with a static frame whenever its REPR is MVMCode: it reads `code->body.sf`, `code->body.name` and through `sf` without asking whether the value is concrete or whether `sf` is NULL. A code type object (BOOTCode) has no body: the frame and the name are read from the memory after it. A code object that was only allocated has a NULL frame | 6model/reprs/P6opaque.c 3021-3027 (under DEBUG_HELPERS) | reproduced (`po-raw/dump-gdb/`, scenarios code-type and frameless of `dump-harness.c`, `call MVM_dump_p6opaque(tc, obj)` under gdb 18.1 on a `perl Configure.pl --debug` build at `f9f1f6178`, 2026-12-14: both print the attribute's name and then SIGSEGV, the first in `MVM_string_check_arg` with `s=0xffffffff00000001` (a word of the memory after the type object, taken for the code object's name), the second at P6opaque.c 3026 (`sf->body.name` through the NULL frame); `out/code-type.gdb`, `out/frameless.gdb`) | the debugged process gets a SIGSEGV inside the function the debugger called (gdb then stays in that frame); with other neighbours, text from unrelated memory | a debugger session on a `Configure.pl --debug` build: the dump of an object one of whose attributes holds a code type object, or a code object made by `nqp::create` of a code type | never in the Zig dump (`p6opaque/dump.zig`, MoarVM 11c4e1901: `printReference` prints the two as an object of any other REPR, `=MVMCode (BOOTCode) <address>`; unit row "the dump prints a code type object and a code object without a frame as any other object"). **Fixed in the C** on `zig-p6opaque`, 1adadb866 (the author's ruling, 2026-12-14): the code arm asks for a concrete object with a frame. Under gdb on a `--debug` build the fixed C prints the Zig dump's line for both (`po-raw/dump-gdb/out-c-fixed/`) |
| OB230 | `dump_p6opaque` reads every flattened P6int attribute with `get_int`, which takes the attribute's bits as signed whatever the type, and prints with `PRIi64`: an unsigned attribute whose highest bit is set is printed as a negative number | 6model/reprs/P6opaque.c 3059-3062 (under DEBUG_HELPERS); 6model/reprs/P6int.c `MVMP6int_get_int` 97-105 | reproduced (`po-raw/dump-gdb/`, scenario unsigned, the same session: a uint8 of 200, a uint16 of 60000, a uint32 of 2147483648 and a uint64 of 9223372036854775813 are printed `$!byte=-56, $!ushort=-5536, $!uword=-2147483648, $!unsigned=-9223372036854775803`; `out/unsigned.stderr`) | the dump shows a value the attribute does not have | a debugger session on a `Configure.pl --debug` build: the dump of an object with an unsigned native attribute at or above half its range | never in the Zig dump (`p6opaque/dump.zig`, MoarVM 11c4e1901: `printFlattened` asks the type's storage spec and reads an unsigned type with `get_uint`, printed with `PRIu64`; unit row "the dump prints an unsigned native attribute as unsigned"). **Fixed in the C** on `zig-p6opaque`, d9ba7d382 (the author's ruling, 2026-12-14), the same way. Under gdb the fixed C prints `$!byte=200, $!ushort=60000, $!uword=2147483648, $!unsigned=9223372036854775813` (`po-raw/dump-gdb/out-c-fixed/unsigned.stderr`) |
| OB231 | `dump_p6opaque` counts the attributes it has printed in an `MVMint16` and compares with the type's count narrowed to an `MVMint16` (`cur_attribute++ < num_attributes - 1`): for a type of 32,768 attributes, the most a type can have (`MVM_P6OPAQUE_MAX_ATTRIBUTES`), the count is -32768 and no attribute is followed by `, ` | 6model/reprs/P6opaque.c 2980-2981, 3094-3095 (under DEBUG_HELPERS) | reproduced (`po-raw/dump-gdb/`, scenario wide, the same session: a type of 32,768 one-byte attributes is dumped as `Wide.new(#`(from WideKey) $!a=0$!a=0...`, 163,868 bytes with no `, ` in them; `out/check.txt`, `out/wide.stderr.head`) | the attributes of the largest type are printed without a separator | a debugger session on a `Configure.pl --debug` build: the dump of an object of a type with exactly 32,768 attributes (none is known outside a test) | never in the Zig dump (`p6opaque/dump.zig`, MoarVM 11c4e1901: `dumpObject` counts in 32 bits; unit row "the dump separates the attributes of a type that has as many as a type can have"). **Fixed in the C** on `zig-p6opaque`, a04c326bb (the author's ruling, 2026-12-14): both counts are `MVMuint32`, the test `++cur_attribute < num_attributes`. Under gdb the fixed C dumps the type of 32,768 attributes with 32,767 separators (`po-raw/dump-gdb/out-c-fixed/check.txt`) |
| OB232 | a `perl Configure.pl --debug --zig=<zig>` build does not link `moar`: `--debug` builds the Zig object with `-Doptimize=debug`, that object has an undefined `__assert_single_arg` (the symbol of OB26: glibc's assert.h declares it and never defines it), `libmoar.so` links with it undefined, and the link of the executable against the library then fails. OB26's fix gave the collector's test root a definition in Debug; the library's object has none | Configure.pl 870 (`--debug` is `-Doptimize=debug` for the Zig object); the Zig object in Debug; Makefile rule `moar` | reproduced (`po-raw/dump-c1324b6d9/perl-debug-zig/build.txt`, 2026-12-14, at `c1324b6d9` + the held-back line: `linking moar`, `/usr/bin/ld: ./libmoar.so: undefined reference to `__assert_single_arg'`, make exit 2; `nm` shows the symbol undefined in `zig-out/lib/moar_zig.o` and in `libmoar.so`, and in the same object built without `-Ddebug-helpers`, so the option of Task 6 does not bring it; with `-Wl,--allow-shlib-undefined` added to `LDFLAGS` on make's command line the executable links, runs nqp's stage0 and the dump). The zig build's own `-Doptimize=debug` link of `moar` was not tried | build: `--debug` and `--zig` cannot be used together without a linker flag, which is the one Perl build that has the Zig dump of a P6opaque object | port build (Perl driver with `--zig`) | port only. **Fixed** on `zig-p6opaque`, 607172f42 and be0cf7b22 (the author's ruling, 2026-12-14: fix it now): the Debug Zig object is built by LLVM, as in every other mode and as the test roots since OB27, and its modules without the stack check (`build/zig/zigimpl.zig`). In Debug Zig picked its own x86_64 backend, whose debug info refers to the symbol of a function that is only declared; LLVM's object has no such reference, so nothing is defined. LLVM's Debug code asks for `__zig_probe_stack` of Zig's compiler-rt instead, which gcc's link has not, hence no stack check (that backend emitted none either). Neither shape the ruling named works: a hidden definition is not hidden with that backend (`po-raw/dump-fix/hidden-definition-tried.txt`, `backend/out.txt`), and a safe-mode object asks for `__zig_probe_stack` too (`po-raw/dump-fix/object-undefined.txt`). The Perl build then links `moar` with nothing added and runs nqp's stage0 (`po-raw/dump-fix-7eecc5948/perl-debug-zig/`); the zig build's own Debug `libmoar.so` no longer has the undefined symbol (`zig-debug.txt`; before: `po-raw/dump-fix/zig-debug-before.txt`). The fast object is byte for byte the same with and without the fix. `po-dump.md` section 8.3 |
| OB233 | the specialiser's box/unbox elimination removes a box that would throw. (a) `box_keeps_value` says yes for a str box into any type without a container spec, known or not ("a string box keeps its string"), and does not ask whether the type can box a string at all: a P6int, a P6num, a P6opaque without a str box target. An `unbox_s` (through the `set` that the `decont` before it becomes) or a `decont_s` of that box becomes a `set` of the boxed string, and the box, then without a user, is deleted. (b) a `box_X` whose result has no user is deleted whether or not it would throw, for every kind: a `box_i` into a P6str type too. `try_eliminate_box_unbox_pair` and `post_inline_pass` delete one, and, **not seen when this row was first written**, so does the dead instruction pass: `box_i`, `box_n`, `box_s` and `box_u` are `:pure` in `src/core/oplist`, and `MVM_spesh_eliminate_dead_ins` deletes every unused pure instruction, in fact discovery before the optimizer and after each of the optimizer's two passes. Unspecialised, the box throws in the REPR's `set_str`/`set_int` ("This representation (P6int) cannot box a native string", "This type cannot box a native string: P6opaque", "This representation (P6str) cannot box a native int"); once the routine is specialised nothing throws and it returns the native (a) or goes on (b). The str analogue of OB29, which was about the value a narrower box keeps; this is about a box that keeps nothing because it cannot be made | spesh/optimize.c 2617-2644 (`box_keeps_value`: the str shortcut, 2620-2621), 2645-2674 (`try_eliminate_box_unbox_pair`: the users become `set`, and the box without users is deleted, 2671-2673), 2567-2581 (`try_eliminate_one_box_unbox`); `post_inline_pass` deletes a seen box that became unused the same way (2812-2815, "Box instruction became unused; delete"). Lines at `4c15b2a89`. For (b) also: core/oplist 339-341 and 771 (`box_i`, `box_n`, `box_s`, `box_u`, each `:pure`); spesh/dead_ins_elimination.c 21-29 (an unused instruction whose `info->pure` is set is deleted); its callers spesh/facts.c 799 (`MVM_spesh_facts_discover`) and spesh/optimize.c 2947 and 2963 (`MVM_spesh_optimize`, after the first pass and after `post_inline_pass`). At `d652a39bc`: `box_keeps_value` 2626-2655, `try_eliminate_box_unbox_pair` 2656-2683 (the deletion 2680-2682), `post_inline_pass`'s deletion 2821-2824. The throws: 6model/reprs/P6int.c, P6num.c, P6str.c and P6opaque.c, the `set_str`/`set_int` that a REPR without that box has | reproduced (`ob-repro/P6O-box-s-no-str-target/`, 2026-12-15, the prefixes at `4c15b2a89`; `out/summary.tsv`, `out/spesh-log.<prefix>.txt`; `po-spesh.md` section 12). Ten routines, one a process, the type an outer lexical (known from the log), 200,000 calls a round, two rounds. Eight pairs: `unbox_s` and `decont_s` of `box_s('own', type)` for a P6int, a P6num, a P6opaque with an int box target and a P6opaque without attributes, none with a container spec. Two unused boxes: `box_s` into the P6int type and `box_i` into a P6str type, the result read by nobody. Unspecialised (`MVM_SPESH_DISABLE=1`) all ten throw at every call, on `po-f-base`, `po-c-base` and `po-o-base` alike. Specialised (`MVM_SPESH_BLOCKING=1`), the same lines on the three prefixes: every routine throws at its first call and returns after the 200,000 calls of round 1 and throughout round 2, the eight pairs "own", the two unused boxes the routine's own value. The log, after optimization: the pairs are `const_s`, the type's `sp_getlex_o` and `sp_guardtype`, `set` and `return_s`, the unused boxes `const_s` and `return_s`; no `box_s` or `box_i` is left. Not from f398ebefa or 01f6c438a: (a) is the str shortcut as OB29's fix (`5ca80115c`) left it, (b) the deletion as upstream has it. **After (a)'s fix** (`d652a39bc`, the three prefixes rebuilt; the outputs above kept as `out-4c15b2a89/`; `po-spesh.md` section 13): specialised, the eight pairs throw at every call as unspecialised, the same lines on the three prefixes, and the log keeps `box_s` and its `unbox_s`/`decont_s`; four control routines added (the same pair into a P6str type and into a P6opaque type with a str box target) return "own" both ways and their pair is still a `set`. The two unused boxes still stop throwing once specialised ((b), open). Two trials of (b) on `po-o-base`, neither committed (`po-raw/ob233-d652a39bc/trial-b/`): guarding the two deletions in optimize.c alone leaves the two rows as they are; guarding the dead instruction pass too makes both throw at every call | a program stops throwing once its routine is specialised: a box into a type that cannot hold the native is refused by the interpreter and silently skipped by specialised code, which then returns the native as if it had been boxed and unboxed | a `box_s` into a type that cannot box a string (or, for (b), any `box_X` into a type that cannot box that native) whose result is only unboxed, decont-ed or dropped in the same routine after inlining, the type known to the specialiser for (a). None is known in Rakudo or nqp, whose box types can box what they are given; hand-made types and wrong code reach it | ruled a bug, both facets, "fix now" in the C (author 2026-12-15); optimize.c is the C's on every build, so the Zig REPRs see it alike. **(a) fixed** (`d652a39bc`): `box_keeps_value` says yes for a str box only when the type is known and boxes a string, a P6str or a P6opaque whose storage spec has `MVM_STORAGE_SPEC_CAN_BOX_STR` (asked through the REPR table); a type that is not known says no for str too, which supersedes 01f6c438a's rule for the `unbox_s` users of such a box; the P6int arm names int and uint (it said yes for a str, which the shortcut kept from reaching it); **CStr says no, after the audit the author asked for** ("audit and allow", 2026-12-15; `d82d6761b`, the comment; `po-spesh.md` section 13, the addendum): its `get_str` returns the string `set_str` stored, so a box that was made keeps its value, a NUL in it too; but `set_str` also encodes the string as UTF-8 and throws where a `set` does not, for a string with a lone surrogate (`nqp::chr(0xD800)`: "Error encoding UTF-8 string: could not encode Unicode Surrogate codepoint 55296 (0xD800)") and for a null string ("chars requires a concrete string, but got null"); allowed on one prefix as a trial, both come back without a throw once specialised (`po-raw/cstr-d82d6761b/trial-cstr-allow/`; the probe's CStr rows). **(b) open, register only (author 2026-12-15).** The ruling had named the two deletions in optimize.c, and they are not what deletes the box in the probe: `box_i`, `box_n`, `box_s` and `box_u` are `:pure` (core/oplist), and the dead instruction pass (`MVM_spesh_eliminate_dead_ins`) deletes every unused pure instruction, before the box/unbox elimination and after it. The three options, none taken: (1) leave it to that pass, as upstream does: it deletes every other unused pure instruction that can throw as well (`unbox_X` of a type object, `decont_X`, ...); (2) keep an unused `box_X` in that pass, and at the two places in optimize.c, unless it cannot throw: the trial, kept and not committed (`po-raw/ob233-d652a39bc/trial-b/trial-b-with-dead-ins.diff`), with which both unread rows of the probe throw at every call on `po-o-base`, while guarding the two places in optimize.c alone (`trial-b-two-sites.diff`) changes nothing; it is a change to a general pass, keeps every unused box of a type that is not known or not listed (`po-spesh.md` section 13 has the list), and its cost was not measured; (3) take `:pure` off the four ops (not tried). **The type-used mark, a question beside the throw**: the `allocate` of P6int and P6num marks the type as used (`MVM_6model_note_type_used`), after which a compose to another width is refused; deleting an unread box of such a type drops that mark, so "cannot throw" is not the whole of what a deleted box leaves undone, and option (2) as tried does not account for it |
| OB234 | P6bigint's `set_int` (through `MVM_p6bigint_store_as_mp_int`) and `copy_to` write a fresh `mp_int` into the body without asking what the body holds: a body that already holds a big integer loses its `mp_int` and digits (24 + 256 bytes for a 64-bit value). A fresh P6bigint object's body is a small integer (`initialize`), so a box never leaks; a flattened P6bigint attribute of a P6opaque object is bound in place (`bind_attribute` calls the flattened type's `set_int`, or `copy_to` for an object value), so every bind of a big value after the first leaks the one before | 6model/reprs/P6bigint.c 76-91 (`copy_to`, the malloc at 81), 93-101 (`MVM_p6bigint_store_as_mp_int`), 116-125 (`set_int`); also `MVM_p6bigint_store_uint64_as_mp_int` 106-114 from `set_uint` 137-146 (same shape, not probed); 6model/reprs/P6opaque.c `bind_attribute` (the flattened arms); lines at `2b3e4caa6` | reproduced under LeakSanitizer on `po-c-asan` (the control of the P6opaque gate, `po-evidence.md` 3.9): `tools/bench/repr/p6opaque-attrs.nqp` reports about 280 MB in 2,000,000 allocations, spesh and nospesh, every stack `set_int` or `copy_to` from `bind_attribute`; the probe `po-raw/evidence/asan/bigint-rebind/` (one object, N binds of 2**32 + i): N = 1 clean, N = 2 one 24-byte direct leak, N = 1000 999 direct and 999 indirect (279,720 bytes); `set_uint`, `copy_to` and a small value written over a big one probed the same way before the fix (`out-before-fix/`: each leaks, the small-over-big one from N = 1); **fixed 2026-12-15 (MoarVM 9d6ce945b)**: no report for any kind at N = 1, 2, 1000 (`out-after-fix/`), `p6opaque-attrs.nqp` clean (`po-evidence.md` section 4). **The race** (the review of that fix, 2026-12-15): 9d6ce945b freed the held `mp_int` at once, so a thread that reads the attribute while another binds it, or the specialiser's thread folding an unbox of a known object (P6opaque.c's spesh hook and spesh.zig's), could read freed memory where it had read the leaked `mp_int`. Ruled first (2026-12-15): the `mp_int` and its digits are both freed at a safe point (c4e847233: an entry of the safe-point list names the function that frees it; 87cc76f7e: the bytes that wait are taken off the nursery's room; unit rows a09dc3288). Measured (`po-evidence.md` section 4.1, `po-raw/evidence/asan/bigint-rebind/growth-*/` and `list-length/`): what waits is freed by the next collection, and a loop that binds and allocates nothing on the collector's heap reaches none: a million writes peak at 381 MB against 34 MB freed at once (333 MB leaked), about 330 bytes a write without bound, the list 999,999 long at its one collection; a loop that also allocates is bounded (79 MB against 64.5 MB). The only general cure, a collection the thread asks of itself at its next sync point, is not small. **Ruled last (2026-12-15): back to the free at once** (the three commits reverted: c853263d2, a9b1c57f2, 52d07eb51; the comment on `free_held_big_integer` says why, 8b47532f1; unit row 59a1c0a37). **Known and accepted by that ruling: a reader that races the write and took the body's pointer before it can read the freed `mp_int`** (a use after free under a data race in the program). Since OB238's fix the new value is stored before the held one is freed, so only a reader that loaded the body before the store is exposed (`po-evidence.md` section 4.2) | memory grows with every rebind of a big value into a flattened big-integer attribute; nothing reads a wrong value | `nqp::bindattr_i` or `nqp::bindattr` of a big value into a P6opaque attribute whose type is a P6bigint, more than once on one object; Rakudo's `Int` keeps its value in such an attribute but binds it once, at the box | shared C (P6bigint.c is not ported; both the C and the Zig P6opaque call it) |
| OB235 | `MVM_serialization_serialize` frees its writer (the 280-byte `MVMSerializationWriter`, its `dependent_scs` and its nine tables, 6,288 bytes for a one-type context) only after `serialize` and `concatenate_outputs` return; a throw from anything it calls skips the frees. Seen through P6opaque's `serialize_repr_data`, which refuses a type that was never composed ("Representation for %s must be composed before it can be serialized", upstream since b8653caec). The leak beside OB74, which is the same throw leaving `allocate_in_gen2` raised | 6model/serialization.c 1394-1424 (the allocations), the frees after `concatenate_outputs`; 6model/reprs/P6opaque.c 1208-1212 (the refusal seen); lines at `2b3e4caa6` | reproduced under LeakSanitizer on `po-c-asan` (the control of the P6opaque gate, `po-evidence.md` 3.9): `tools/bench/repr/p6opaque-serial.nqp` (case `opaque.uncomposed`) and `p6opaque-errors.nqp` (`serialize.uncomposed`), spesh and nospesh, each one direct leak of 280 bytes at serialization.c 1394 and ten indirect, 6,288 bytes in 11 allocations, from `MVM_interp_run`'s `serializetobuf`; one refused serialization a process in both programs; **fixed 2026-12-15 (MoarVM d362b00b2)**: both programs clean (`po-evidence.md` section 4) | a leak of a few kilobytes per refused serialization | a caught throw out of `nqp::serialize`/`serializetobuf` (an uncomposed P6opaque type in the context, or any REPR's `serialize` that throws) | shared C (serialization.c is not ported) |
| OB236 | two blocks of the serialization writer's that are not the writer's own are still lost when a call between their allocation and their free throws (OB235's fix frees the writer and its tables only): (a) `concatenate_outputs` holds the concatenated `output` (the size of the whole serialized context) across `REPR(type)->allocate`, `initialize` and `write_buf` of the result for `serializetobuf`, each of which throws for a `type` that cannot take the bytes (the default `write_buf`, an uncomposed P6opaque's `allocate`); (b) `write_hash_str_var` holds its sorted `keys` array across `MVM_serialization_write_str` and `MVM_serialization_write_ref` of every pair, and `write_ref` throws for a value that cannot be serialized (a closure without a static code reference, an unhandled kind) | 6model/serialization.c `concatenate_outputs` (the `MVM_calloc` of `output`, the three calls under `if (type)`), `write_hash_str_var` (the `MVM_malloc` of `keys`, the loop); lines at `d362b00b2` | read, while OB235 was fixed (2026-12-15); not run | a leak per refused serialization: the size of the output for (a), 8 bytes a key for (b) | `nqp::serializetobuf` with a type that is not a buffer; `nqp::serialize` of a context with a hash that holds a value the writer refuses | shared C (serialization.c is not ported) |
| OB237 | P6bigint's `set_uint` keeps a value as a small integer when it is below 2147483647 (`value < 2147483647ULL`) and makes an `mp_int` of 2147483647 itself, which fits the signed 32 bits of a small integer: `set_int` (`MVM_IS_32BIT_INT`) and the fast box of an unsigned value (`sp_fastbox_bu`, `sp_fastbox_bu_ic`: `value <= 2147483647ULL` in interp.c, `ja` above it in emit.dasc) store it small. One value, two representations by the path that boxed it | 6model/reprs/P6bigint.c `set_uint` (the comparison); core/interp.c `sp_fastbox_bu`, `sp_fastbox_bu_ic`; jit/x64/emit.dasc (the unsigned arm of the fast box); lines at `87cc76f7e` | read (the review of OB234's fix, its M2); a unit row holds the bound (`p6bigint_test.zig`, a09dc3288) | none that a program sees: both representations read back as 2147483647 (`get_int`, `get_uint`, `isbig_I` 0); the big one costs an `mp_int` and its digits | `nqp::box_u` or `nqp::bindattr_u` of 2147483647 into a P6bigint through the REPR function | shared C (P6bigint.c is not ported) |
| OB238 | a reader of a P6bigint body tests the flag and then loads the pointer, two loads (`get_int`, `get_uint`, `MVM_p6bigint_get_int64`, the unbox ops of interp.c, P6opaque's spesh hook in C and Zig); a write of a small value over a big one stores the flag and then the value, two 32-bit stores (`set_int`, `set_uint`, `copy_to`, as they always did). Between a reader's two loads the flag can change: the reader then takes the pointer's high half with the flag `0xFFFFFFFF` as its low half for an `mp_int` and reads through it. This is the half of OB234's race that freeing at a safe point does not close (the `mp_int` is whole; the pointer the reader built is not one). A big value over a small one is one 64-bit store, and a reader between the two loads reads the pointer's high half as the value: a wrong value, no wild read | 6model/reprs/P6bigint.c `set_int`, `set_uint`, `copy_to` (the two stores of the small arm), `get_int`, `get_uint`; core/interp.c the `sp_p6oget_bi`-family reads; 6model/reprs/P6opaque.c and src/zig/6model/reprs/p6opaque/spesh.zig (the fold of a known body); lines at `87cc76f7e` | read, while OB234's second fix was made (2026-12-15); not run (it needs two threads and the window of two instructions: a unit row with a second thread watching the word did not catch a writer made to store the two halves apart, in 600,000 writes, and is not kept). **Fixed 2026-12-15 and, after two reviews, 2026-12-16 (MoarVM 19ac7e214, 01d8fc6c9; b981f199a, f5457bcd1, 2683329be; 5ba35fe37, 817a08d33; unit row 59a1c0a37):** every C writer stores a whole value with one store of the word that holds the flag and the pointer (`MVM_p6bigint_body_store`, P6bigint.h), a release store (`MVM_store_release`, moar.h; a relaxed one until b981f199a, the review's I1: with no order a reader on ARM64 or POWER could take the pointer of a new `mp_int` before its digits), and every reader of a live body loads the word once with an acquire load and works on the copy (`MVM_p6bigint_body_load`; in Zig `loadBigIntegerBody`, layout.zig, `@atomicLoad(.acquire)`): the readers of P6bigint.c, `MVM_p6bigint_get_int64` and `_get_uint64`, interp.c's `sp_p6oget_bi`, `sp_p6oget_bu` and `sp_bool_I`, the x64 emitter's same three, P6opaque.c's spesh hook and dump, the debug server, the Zig spesh hook and dump, and since f5457bcd1 (the review's I2) every operation of bigintops.c, which copies each operand's body once (`load_bigint_body`; the three `MVM_bigint_fallback_` functions at entry; `force_bigint` is given a copy). The expression JIT's template of `sp_p6oget_bi`, a flag load and a value load, is removed (2683329be, the review's M1): the emitter compiles the op with one load. The arm for two small integers of `sp_add_I`, `sp_sub_I` and `sp_mul_I`, which loaded each operand's flag and then its value (a wrong value in a race, never a pointer), loads each operand once since 5ba35fe37 (the second review's I-a): the interpreter works on two copies, the x64 emitter loads each body as one qword, compares its low half with the flag and shifts for the value. The body is one 64-bit word and nothing else: the helpers' arms for 32-bit pointers are gone and a `_Static_assert` stands where they were (817a08d33; the author's project ruling of 2026-12-16, 32-bit is dropped). **No reader of a live body tests the flag and then loads the pointer or the value** (the audit of every flag test in src/ and src/zig: `po-raw/evidence/fixes-fast-arms/readers.txt`). **Left:** `gc_free` and `gc_cleanup` read the body in the object, of a dead object that no other thread has; they do not test for a NULL pointer, so a body that is still zero (an object allocated and never given a value, as a deserialization stub whose read threw before the store) is a NULL `mp_int` for `mp_clear` there: the first review's M2, known and not ruled, read and not run. The emitter's stores of a small integer go into an object it has just made. What a racing reader can still meet is OB234's, accepted: the `mp_int` its copy points at freed by a write (`po-evidence.md` sections 4.2, 4.3, 4.4) | a read through a pointer that is half flag: memory unsafety, only under a data race in the program | one thread binds a small value into a flattened big-integer attribute that holds a big one while another reads it; Rakudo's `Int` binds its attribute once | shared C; the Zig spesh hook reads the same way |
| OB239 | with the expression JIT on (`MVM_JIT_EXPR_ENABLE=1`; it is off otherwise) `tools/bench/repr/p6opaque-box.nqp` dies with SIGSEGV after 529 of its 719 lines, at the reads of a type object whose box target is a P6bigint attribute (`BigBoxExtra.typeobject`). The fault is the load of the body in P6bigint.c's `get_int`, called from JIT-compiled code with a data pointer that is not an address (`0xe00000015`). The expression JIT's templates of `unbox_i` and `unbox_u` call the REPR's `box_funcs.get_int` and `get_uint` on the object with no test that it is concrete, where the interpreter tests ("Cannot unbox a type object") and the JIT without expressions calls `MVM_repr_get_int` and `MVM_repr_get_uint`, which test: for a type object the template gives P6opaque's `get_int` a body that is not there. That this is the cause is read and not shown: two small programs did not die (the specialised code turned the type object away before the unbox) | jit/core_templates.expr `unbox_i`, `unbox_u` (the candidate; upstream's text); the fault in 6model/reprs/P6bigint.c `get_int` | run: the check of the expression JIT after `sp_p6oget_bi` lost its template (2026-12-16, `po-raw/evidence/fixes-acquire/exprjit/`, `crash.txt`). Not of that change: the same exit 139 after the same 529 lines in every library tried, back to e866e80ad (the ported-bugs interlude), with every REPR in C and with every REPR in Zig. nqp's `make test` passes with the expression JIT on; no upstream build was run | a crash, only with the expression JIT asked for; no row of the gate sets the variable | an unbox to a native int of a type object, in a frame the expression JIT has compiled, where no guard of the specialised code turns the type object away | shared C (upstream's templates); not tied to a Zig REPR |
| OB240 | MVMContinuation's REPR table has NULL in its `elems` slot, the only core table that does (every other one has its own function or `MVM_REPR_DEFAULT_ELEMS`). Nothing that calls a REPR's `elems` tests the slot, so `elems` of a continuation is a call through a NULL pointer | 6model/reprs/MVMContinuation.c 94 (the slot); the callers: 6model/reprconv.c 107, 726 (`MVM_repr_elems`), core/interp.c 2458, 2492, core/coerce.c 464, 466, core/args.c 85, 101, 6model/reprs/MVMIter.c 229, 6model/bootstrap.c 198, 6model/reprs/VMArray.c 1123, 1208 (a splice's source), 6model/reprs/P6opaque.c 796, 821, 826, 1030 (compose's three lists), 2051, 2055 (a delegate); lines at `bce81db8a` | reproduced: `continuation-elems.nqp` (seven cases: `nqp::elems` of a continuation; of a P6opaque whose positional or associative delegate is one; a compose with one as the class list, a parent list or an attribute list; a splice with one as the source), exit 139 in 48 of 48 runs on `po-o-base`, `po-c-base` and `po-f-base` at `bce81db8a` (spesh and nospesh); under gdb the C faults with pc 0, the Zig P6opaque in `moar.nullDeref` (`po-raw/fixwave/elems/`) | a crash (SIGSEGV, a jump to address 0) | nqp: `nqp::elems`, `nqp::splice` or `nqp::composetype` given a continuation, or a continuation bound to a delegating attribute; Raku through `nqp::` ops only (no continuation reaches user code as a list) | P6opaque's two sites faulted on purpose as the C does since `5bb5ebb22` (`delegate.zig` `elems`, `layout.zig` `elemsOf`: `moar.nullDeref(0)`), and VMArray's splice likewise (`elements.zig` `reprFn`). **Fixed in the C** (shared: MVMContinuation.c is not ported), `d66b807a7`: the slot holds `MVM_REPR_DEFAULT_ELEMS`, and the seven cases throw "This representation (MVMContinuation) does not support elems (for type BOOTContinuation)". The Zig calls are unchanged (a table without `elems` still faults; no core table is one) |
| OB241 | an object repossession gives the object found in its slot the STable the repossessing unit wrote for it, through `REPR(orig_obj)->change_type(...)` when the two differ, and did not test the slot first. 46 of the 47 C REPR tables leave `change_type` NULL (every one but P6opaque's; the Zig tables of VMArray and the P6 family leave it NULL as their C tables do), so for an object of any other REPR the call went through NULL. The other callers test the slot and throw: the interpreter's `rebless` (interp.c 1759) and `sp_rebless` (5764), the x64 emitter's `sp_rebless` (emit.dasc 3414). No consistent set of files holds such a row: nothing changes the STable of an object whose REPR lacks the slot, and the writer writes the object's own STable. The two differ when the row was written against another object than the reader finds: a row names its target by the handle of the owning context and an index, and the reader takes whatever the context of that handle holds there (`install_object_repos`), so a dependency built again under the same handle with an object of another type at the index reaches the call | 6model/serialization.c `repossess` 3785 (`if (updated_st != orig_obj->st) REPR(orig_obj)->change_type(...)`); lines at `a24d8401c` | reproduced: `repossess-change-type.nqp` (one program, one case per process: a context repossesses an object of its owner, a mutant of the owner is read under the owner's handle, the repossessing blob is read), exit 139 in 20 of 20 runs of the five cases with a VMArray, VMHash, P6int or P6bigint object under a VMArray row and a VMArray object under a P6opaque row, on `po-c-base` and `po-o-base` at `a24d8401c` (spesh and nospesh); under gdb pc 0, called by `call *0x158(%rcx)` (the offset of `change_type`) in a static function under `MVM_serialization_deserialize`; a P6opaque object in the slot is refused by P6opaque's `change_type` (`po-raw/fixwave/ob241/`) | a crash (SIGSEGV, a jump to address 0) | loading a precompiled unit against another build of a dependency that keeps its context handle, when the unit repossesses an object of a REPR other than P6opaque (the write barrier repossesses any object but a BOOTArray or BOOTHash that no object owns, sc.c 483); nqp: a handle of the program's choice through `nqp::createsc`, as the reproduction does; NQP's compiler makes the handle from the sha1 of the source and a counter (`src/NQP/Grammar.nqp` 26), so the same source built by another compiler build would keep it (by reading, not shown) | shared C (serialization.c is not ported; nothing in the Zig calls `change_type` through a table). **Fixed in the C**, `ea0aff227`: `repossess` reads the STable and refuses the row through `fail_deserialize` before the body is cleared ("Object type conflict detected during deserialization: repossession slot 0 gives an object of type ArrayOne (VMArray) the type OriginalArray, and that REPR cannot change type." and the hint of the STable layout conflict); the object keeps what it held |
| OB242 | `repossess` cleared the object in its slot (the REPR's `gc_free`, then a memset of the body, "Ensure the object is clean in case the deserialization never happens") and only then called `change_type` for a row whose STable is not the object's. P6opaque's `change_type` refuses a type the object cannot take (not a mixin type, not composed, another MRO, another class layout), and the refused object was left with the zeroed body. A zeroed P6bigint body is not clean: it is a big integer with a NULL `mp_int`, so a flattened P6bigint attribute of the refused object faults when read; a reference attribute reads back as nothing. The same state is left by anything else that stops the load between an object's clear and its deserialize: a refusal of a later repossession row, a throw in the work loop before the object's turn, a throw in the object's own deserialize | 6model/serialization.c `repossess` 3795-3798 (the clear), 3803 (`change_type`, after it); 6model/reprs/P6opaque.c `change_type` 1777 (its refusals come before any change); lines at `ea0aff227` | reproduced: `after-clear-probe.nqp`, target `holder` (a P6opaque with a flattened P6bigint at the owner's index under a row of a non-mixin P6opaque type; the load is caught and the object read): "New type OriginalOpaque for BigHolder is not a mixin type", then exit 139 on the read, on `po-c-o241` and `po-o-o241` at `ea0aff227` (and on the base prefixes at `a24d8401c`, 6.6); without the read, exit 0. Target `later-row` (the first row taken and cleared, the second refused by OB241's test): exit 139 on the read of the first row's object (`po-raw/fixwave/ob242-243/before.tsv`) | a crash (SIGSEGV) at the first read of a big integer of the refused object; otherwise an object that lost its attributes without a word | as OB241 (a unit loaded against another build of a dependency that keeps its context handle), with a P6opaque object of a type the row's type is no mixin of at the index, in a program that catches the failed load and goes on using the dependency's object | shared C (serialization.c is not ported). The Zig P6opaque's `changeType` refuses as the C's does and was reached the same way (`po-o-o241` as `po-c-o241`). **Fixed in the C** for every refusal of the row itself, `335804518`: `change_type` runs before the clear, so a refused object keeps what it held; nothing changed in P6opaque, C or Zig. **Open:** a later row's refusal, the work loop before the object's turn, the object's own deserialize |
| OB243 | `repossess` cleared whatever its slot held by calling the REPR's `gc_free` on it, with no test that it is an object. A REPR's `gc_free` is written for an object (the collector calls it for nothing else); a type object is the header and nothing more, so on one the function reads past it and frees what it reads. Nor was the row's concreteness flag compared with the object's (`read_object_table_entry(..., NULL)`): a type object's row has no data, and an object under it was cleared and then read from the row's offset, where the next row's data begins. The writer makes no such row: every place that hits the object write barrier has tested that what it wrote to is concrete (interp.c's 28 sites, reprconv.c's 3, the JIT graph's 9 through the same functions or under a concrete fact; `rebless` through P6opaque's `change_type`; by reading). The slot holds a type object when the row was written for another object than the one found, as for OB241 | 6model/serialization.c `repossess` 3782 (the flag not read), 3795-3796 (`gc_free`); `deserialize_object` 3196 (reads the row for any concrete object); lines at `ea0aff227` | reproduced: `type-object-in-slot.nqp` (a context repossesses an object of its owner; a mutant of the owner with type objects at the index is read under the owner's handle; the repossessing blob is read): exit 139 in 16 of 16 runs with a type object in the slot of a VMArray, VMHash or P6opaque type of the row's own type, or of a P6opaque type of another (the four runs with a VMArray type object of another type exit 1, refused by OB241's test), on `po-c-o241` and `po-o-o241` at `ea0aff227` (spesh and nospesh); under gdb SIGSEGV in `mi_free` with `0x30000000e` / `0x20000000e` (the next cell's context tag read as a pointer) for the array and the P6opaque, in `MVM_str_hash_demolish` for the hash, called from `repossess`. The other direction by a unit child with a hand-made table: "Read past end of serialization data buffer", the array left with 0 elements (`po-raw/fixwave/ob242-243/`) | a crash (SIGSEGV), or a free of whatever lies after the type object; in the other direction an object emptied and read from another row's data | as OB241: a unit loaded against another build of a dependency that keeps its context handle and holds a type object where the unit repossessed an object. A type object's row is made by no writer (a hand-made file only) | shared C (serialization.c is not ported; the Zig `gc_free` functions of VMArray and P6opaque were reached the same way). **Fixed in the C**, `e35468d15`: both are refused through `fail_deserialize` before anything is cleared ("... repossession slot 0 targets a type object (OriginalArray), and only an object can be repossessed." and "... repossession slot 0 is the row of a type object and targets an object of type Original.", with the hint of the STable layout conflict) |

Items 16-20 were added in this pass; where each was found is in its section. Items 21-25 were added on
2026-11-24 by the ob-fixes campaign (Task 7), with OB2's slice sibling; every entry now has a status line
under its heading (traces/llm/bench/ob-fixes.md has the details and the commits). Items 28 and 29 were added on
2026-12-04 by the P6 family campaign (Task 2, traces/llm/bench/p6-differences.md section 4), items 30 to 34
on 2026-12-05 by the fix round of that task (the same section), items 35 and 36 on 2026-12-05 by Task 3 of
that campaign (the P6int port, traces/llm/bench/p6-int.md). Items 37 to 39 were added on 2026-12-07 by Task 2
of the ported-bugs interlude (traces/llm/bench/pb-p6.md), which also closed OB30 and OB36 in the port and in
its C. Item 40 was added on 2026-12-07 by Step 0 of that interlude's Task 3, which also corrected items 38
(a wider window) and 39 (CArray; what happens per REPR and direction). Items 41 to 43 were added on
2026-12-07 by that Task 3 (traces/llm/bench/pb-layout.md), which also closed OB28. Item 44 was added on
2026-12-07 by Step 0 of that interlude's Task 4, from a crash the reviewer of Task 3 ran; the same step
sharpened window 3 of item 37 and item 39's pointer to it. Item 45 was added on 2026-12-07 by that Task 4
(traces/llm/bench/pb-vmarray.md), which also closed OB11 and the VMArray row of OB39 in the port and in its
C, and added the tip's run to item 44.
Task 5 of that interlude (2026-12-07) added no item; it added the table of states below, the commits to the
summary rows of items 11, 28, 30, 36 and 39, and a second note to item 37 (the array's two windows).
Items 47 and 48 were added on 2026-12-07 by Task 1 of "the other known bugs" campaign
(traces/llm/bench/kb-ob44.md), which also closed item 44 in the port and in its C, added the form by
repossession to it, and added a note to item 38 (what the cleared pointer changes in its window).
Items 49 to 55 were added on 2026-12-07 by Step 0 of Task 2 of that campaign
(traces/llm/bench/kb-repossession-proposal.md), which fixed nothing and added notes with what it ran to items
38, 40, 45 and 47.
Items 56 and 57 were added on 2026-12-08 by that campaign's AddressSanitizer build (traces/llm/bench/kb-asan.md),
which fixed nothing in `src/` and added a note to item 15c.
Items 58 and 59 were added on 2026-12-08 by the fix of Task 2 of that campaign
(traces/llm/bench/kb-repossession.md), which closed items 38, 40, 45, 47, 49, 50, 51 and 52 in the port's C
(each has a status line under its heading), and added a note to item 55.
Items 191 and 192 were added on 2026-12-10 after the final review of that campaign
(traces/llm/bench/kb-final-review.md, m7 and I1), which also raised item 78 to reproduced (I2) and had the
state table below brought up to date (I3, m2, m3, m6).

Items 201 to 216 were added on 2026-12-11 by Task 1 of the P6opaque campaign
(traces/llm/bench/po-interlude.md; plan traces/llm/plans/2026-12-11-zig-p6opaque-repr.md), from candidates X1-X12,
L, M10 and the dump's leak of its spec and one candidate found by a probe (X13, item 216); the same task
reproduced items 67, 79, 80 and 116 and ran item 81's route again (their state rows). Nothing in `src/` changed.
Item 217 was added on 2026-12-11 by Task 2 of that campaign (po-interlude.md section 3). Items 218 and 219
were added on 2026-12-12 under the author's ruling R24, after Task 2 Step 6 (the C reference run) stopped on
`S02-names/name.t` (po-interlude.md section 4 and "R24: isrwcont of a type object").
Items 220 to 222 were added on 2026-12-13 under the author's rulings R25 and R26, after Task 3 (the C baseline):
item 220 is that task's finding (po-base.md 8.1), item 221 the defect R26 has fixed (po-interlude.md "R26: OB221"),
item 222 a sibling of it that the fix's task read in NativeRef.c (the positional references).
Item 222 was fixed on 2026-12-13 under the ruling R28 (po-interlude.md section 7); its task added item 223 (the
multi-dimensional reads and writes on a type object), found by the controls of item 222's probe.
Item 223 was fixed on 2026-12-13 under the ruling R30 (po-interlude.md section 8), in the shape OB23 gave the
one-index functions.
Item 225 was added on 2026-12-14 under the author's ruling on Task 5 of that campaign (po-spesh.md section 5
and "Fix wave after the review"): register only. The C hooks stay as they are, the Zig P6opaque hook does not
carry it, and the P6 family's hooks, C and Zig, waited for the author's ruling on the siblings. That ruling came
the same day (po-spesh.md section 9): the Zig hooks of P6int, P6num and P6str are fixed (`73015a25d`), their C
hooks stay as they are, register only as P6opaque's. Items 226 and 227 were added by the same ruling, both
register only: two defects of how a container spec is put on a type, seen while the siblings were probed
(`ob-repro/P6O-contspec-setup/`). Neither is in a Zig file.
Items 228 to 231 were added on 2026-12-14 by Task 6 of that campaign (the dump's port; po-dump.md section 5):
four defects of the debugger helper `dump_p6opaque`, which only a `Configure.pl --debug` build compiles. The Zig
dump (`p6opaque/dump.zig`, under `-Ddebug-helpers`) has none of them; the C is as found, and whether each is a
bug, and whether the C is fixed, is the author's to rule.
Item 232 was added the same day by the same task: the Perl `--debug --zig` build that the task's last check
asks for does not link its executable. It is a build item of the port, older than the task.
All five were ruled on by the author on 2026-12-14 and fixed in the task's fix wave: 228 to 231 in the C's dump,
one commit each (6a13e4869, 1adadb866, d9ba7d382, a04c326bb), so that the C prints what the Zig dump prints
(confirmed under gdb, `po-raw/dump-gdb/out-c-fixed/`); 232 in the build (607172f42, be0cf7b22). No upstream PR carries the
four C commits yet: they are on `zig-p6opaque`, each a change inside `#ifdef DEBUG_HELPERS`.

### State of every entry at the end of the ported-bugs interlude (2026-12-07)

Added by Task 5 of the ported-bugs interlude (`pb-evidence.md`). The table above describes each defect as
it was found, and its last column was not rewritten when an entry was fixed; this table is the state now.
"Fixed in the port" means in the port's tree, in the C and (where the code is ported) in the Zig alike; no
entry of this file is fixed upstream by that. The commits of the entries fixed before 2026-12-06 are in
each entry's status line (several are hashes from before the rebase of 2026-12-02; the map is
`traces/llm/hash-map-2026-12-02-rebase.tsv`). "Open" means for the next campaign ("the other known bugs", the
owner's order of work of 2026-12-06), unless the row says otherwise.

Brought up to date on 2026-12-10 after the final review of "the other known bugs" (`kb-final-review.md` I3,
m2, m3, m6, I1, I2; records only): every entry that campaign fixed names all its commits and its evidence at
the tip (`kb-evidence.md`, Task 8); "fixed (read)" is a fix no run can show; "reviewed (`kb-final-review.md`)"
means the final review of the whole branch read it and raised nothing against it. Task 4's states follow
`kb-nativecall.md` 7 and 9.4, corrected where the commits say more (OB97, OB98). At this edit the valgrind
job of Task 8 was still running (KB3; the part 2 run had ended and was not yet read).

| id | state | by |
|---|---|---|
| OB1 | fixed in the port (C; the Zig never had it) | ob-fixes, 2026-11-24 |
| OB2 | fixed in the port | ob-fixes, 2026-11-24 |
| OB3 | fixed in the port (shared C) | ob-fixes, 2026-11-24 |
| OB4 | fixed in the port (area Z: growth zeroes what it exposes) | ob-fixes, 2026-11-24 |
| OB5 | fixed in the port (shared C), by reading only; the rest is OB24 | ob-fixes, 2026-11-24 |
| OB6 | gone: no array of a kind without storage can exist | ob-fixes area K, 2026-11-24 |
| OB7 | fixed in the port | ob-fixes, 2026-11-24 |
| OB8 | fixed in the port | ob-fixes, 2026-11-24 |
| OB9 | fixed in the port (shared C) | ob-fixes, 2026-11-24 |
| OB10 | fixed in the port (shared C), by reading only | ob-fixes, 2026-11-24 |
| OB11 | **fixed in the port** | ported-bugs interlude, area G, 2026-12-07: `d437a4618` (C), `ad11f6d74` (Zig), on the byte set by `74d00ce0b` (C), `012df1b62` (Zig); not airtight between threads (OB37) |
| OB12 | fixed in the port | ob-fixes, 2026-11-24 |
| OB13 | fixed on `zig-known-bugs` (`c0c9064c5`: `MVM_thread_sleep` unblocks in C; cause in `kb-ob13.md`; upstream's bug), reviewed (`kb-final-review.md`); the rate at the committed fix: 0 in 10,000 stress runs at `b40c6b0e6`, both collectors (`kb-ob13.md` 11), against 29 in 12,500 unfixed; the evidence job ran no rate loop, its 900 stress runs at the tip had no crash (`kb-evidence.md` 7, and its correction) | found 2026-11-17; diagnosed by "the other known bugs", 2026-12-09 |
| OB14 | fixed in the port (branch `zig-safe-build`, merged into `zig-hash-engine` 2026-12-04) | stage B, 2026-12-04 |
| OB15a | explained: the known clang and dyncall failure, not a defect of the port's code; it is the one failing file of Rakudo's `make test` on every prefix but the Debug build `kb5-d4`, where tests 17-18 pass (2026-12-09) | 2026-12-04 |
| OB15b | exercised and fixed on `zig-known-bugs` (`14690dead`: `build/Makefile.in` HEADERS lacked `hash_internal_strategies.h`); Configure.pl plain, `--zig`, `--zig --cc=zig`: build, install and nqp `make test` pass (`kb-task7.md`); the seven headers upstream's HEADERS lacks are OB191 | - |
| OB15c | **the C side closed in the port** (`-Dasan`, prefixes `kba-c4` and `kba-zz`); **the Zig side has an instrument** (valgrind 3.22 in a podman container, `kb-valgrind.md`, prefixes `kbv-zz` and `kbv-c4`); open for memory inside the collector's own blocks, which neither instrument watches | "the other known bugs", Task 7 first item, 2026-12-08: `69e71d642`, `d38ddd6d8`; `kb-asan.md`, `kb-valgrind.md` |
| OB15d | gone with area K | ob-fixes, 2026-11-24 |
| OB16 | fixed in the port (the message) | ob-fixes, 2026-11-24 |
| OB17 | gone with area K | ob-fixes, 2026-11-24 |
| OB18 | first half fixed in the port, second half gone with area K; the limit itself is as its status line says | ob-fixes, 2026-11-24 |
| OB19 | fixed in the port for pop and shift | ob-fixes, 2026-11-24 |
| OB20 | gone with area K | ob-fixes, 2026-11-24 |
| OB21 | fixed in the port | ob-fixes, 2026-11-24 |
| OB22 | fixed on `zig-known-bugs`, reviewed, evidence at the tip 2026-12-09 (`kb-p6opaque.md` 11) (Task 3, `kb-p6opaque.md`: `cb918374b`: `nqp::slice` of an object with a positional delegate is refused, the owner 2026-12-08); at the tip (Task 8): the spectest on roast `9d4a9873c` byte-identical to the start's (`kb-evidence.md` 6), the suites pass (5), the rows equal to the kept after (3.1); valgrind in the container (`kb-evidence.md` 10, 2026-12-10): 0 errors in 1,116 runs (KB2, part 2, KB3 with a case limit of 1800 s, OB60's unsuppressed set, KB4 Raku; with and without blocking), every row's exit and output as on the ordinary build | - |
| OB23 | fixed on `zig-known-bugs` (`b65a073ba`; `kb-spesh.md`), reviewed (`kb-final-review.md`); evidence Task 8, KB5 `ob23` rows, all settings and AddressSanitizer, equal to the kept after; cost P1 +1.4 to 1.7% (`kb-evidence.md` 3.1, 9) | - |
| OB24 | struck: not a defect as registered (the object read is old and rooted on every path; comment and Debug assertion `56a479c10`); its one hole is OB121 (`kb-small.md`) | - |
| OB25 | fixed on `zig-known-bugs` (`3d570cf61`, S1 W2': the wrappers retry with one byte when the allocator returns NULL for a zero size; `c294d9bb7`: the path after a NULL is one cold call; `kb-small.md`), reviewed (`kb-final-review.md`); evidence Task 8, KB6 `ob25` rows and the shim rows on `kbt-nm`, every program exit 0 where the C before panics (`kb-evidence.md` 3.1) | - |
| OB26 | fixed in the port (branch `zig-safe-build`) | stage B, 2026-12-04 |
| OB27 | fixed on `zig-known-bugs` (`d47a6874e`: Zig 0.17.1's self-hosted x86_64 backend, used for Debug test binaries, writes a libmoar.so thread-local as if local, with no TPOFF relocation; the shim tests now use LLVM; `kb-task7.md`) | - |
| OB28 | **fixed in the port** (shared C: P6opaque.c) | ported-bugs interlude, area E, 2026-12-07: `bacb2bd5e` (one function, no change), `3431d45ce` (the fix); the same division in the native-call REPRs is OB41 |
| OB29 | fixed on `zig-known-bugs` (`5ca80115c`; `kb-spesh.md`), reviewed (`kb-final-review.md`); evidence Task 8, KB5 `ob29` rows, probe `review/ob29-bool-path.nqp`; cost P2 8-bit +40%, by construction (`kb-evidence.md` 3.1, 9) | - |
| OB30 | **fixed in the port** | ported-bugs interlude, area A, 2026-12-07: `06da51ea0` (C), `0f59bb09c` (Zig) |
| OB31 | fixed on `zig-known-bugs` (`3d3e24aaf`; `kb-spesh.md`), reviewed (`kb-final-review.md`); evidence Task 8, KB5 `ob31` rows (`kb-evidence.md` 3.1) | - |
| OB32 | fixed on `zig-known-bugs` (`17873bb99`; `kb-spesh.md`), reviewed (`kb-final-review.md`); evidence Task 8, KB5 `ob32` rows, last-wave probe `ob32-contexts.nqp` (`kb-evidence.md` 3.1) | - |
| OB33 | fixed on `zig-known-bugs` (`6a87528d8`; `kb-spesh.md`), reviewed (`kb-final-review.md`); evidence Task 8, KB5 `ob33` rows (`kb-evidence.md` 3.1) | - |
| OB34 | fixed on `zig-known-bugs` (`8faa5b78e`, P5: a variadic `_ulong`/`_ulonglong` argument is read by the box's signedness; `kb-nativecall.md`), reviewed (`kb-final-review.md`); evidence Task 8, diff `p6-raku` `native.variadic.unsigned8.{128,255}` print 128 and 255 (`kb-evidence.md` 4), KB4 Raku rows (3.1) | - |
| OB35 | fixed on `zig-known-bugs` (`7f2ba3cc4`, `_Alignof` on GCC and Clang, `_Static_assert`s in `moar.c`; `kb-small.md`), reviewed (`kb-final-review.md`); evidence Task 8, compile time: the checks hold in all eleven builds, the unit tests (`kb-evidence.md` 1, 2) | - |
| OB36 | **fixed in the port** | ported-bugs interlude, area C in area A's commits, 2026-12-07: `06da51ea0` (C), `0f59bb09c` (Zig) |
| OB37 | **kept as a known limit by the owner's ruling of 2026-12-06** (spec of the interlude, amendment 5): the refusals of areas D and G are not airtight between threads; recorded with its windows, not closed | - |
| OB38 | **fixed in the port** (shared C) | "the other known bugs", Task 2, 2026-12-08: P1 `44e05a5fb`: the row of a repossessed STable is read into a second STable and exchanged when it is whole; `kb-repossession.md`. Found by the interlude, 2026-12-07 |
| OB39 | VMArray's row **fixed in the port** (the interlude); the rows of CStruct, CPPStruct, CUnion, CArray, MultiDimArray (and NativeRef's referent) fixed on `zig-known-bugs` (`421911eac`, P1/Q5 (a): the type is marked used where its width is taken, after the compose's last check; the readers mark with `09c79e33e`; `kb-nativecall.md`), reviewed (`kb-final-review.md`); evidence Task 8, KB4 nqp `layout` rows, `raku/stub-native-member.raku` (3.1) | ported-bugs interlude, Task 4, 2026-12-07: `de0fa8faa` (C), `784eddebf` (Zig) |
| OB40 | **fixed in the port** (shared C) | "the other known bugs", Task 2, 2026-12-08: P2 `1bb6296c7`: a row with another width or signedness is refused; `kb-repossession.md`. Found by the interlude, 2026-12-07 |
| OB41 | **member half struck** (the three struct REPRs refuse a member of 1, 2 or 4 bits at compose on every path; its real remainder is OB89, fixed: `kb-nativecall-proposal.md` 6, after the review of the proposal); **the `nativecallsizeof` half fixed on `zig-known-bugs`** with D12 (`2995079a3`, Q2 (a): `(bits + 7) / 8`; `kb-nativecall.md`), reviewed (`kb-final-review.md`); evidence Task 8, nqp `subbyte` rows, `raku/nativecast-subbyte*.raku` (3.1) | found by the interlude, 2026-12-07 |
| OB42 | fixed on `zig-known-bugs` (`bf4c75589`, with OB120; `kb-small.md`), reviewed (`kb-final-review.md`); evidence Task 8, KB6 `ob42-snapshot`, 56 SpeshCandidate objects, every reference described (`kb-evidence.md` 3.1; the 20 StaticFrameSpesh lists that refer by index are the guard's form, by design under S3: its correction) | found by the interlude, 2026-12-07 |
| OB43 | fixed on `zig-known-bugs`, reviewed, evidence at the tip 2026-12-09 (`kb-p6opaque.md` 11) (Task 3, `kb-p6opaque.md`: `4e2dafe1c`); at the tip (Task 8): the spectest on roast `9d4a9873c` byte-identical to the start's (`kb-evidence.md` 6), the suites pass (5), the rows equal to the kept after (3.1); valgrind in the container (`kb-evidence.md` 10, 2026-12-10): 0 errors in 1,116 runs (KB2, part 2, KB3 with a case limit of 1800 s, OB60's unsuppressed set, KB4 Raku; with and without blocking), every row's exit and output as on the ordinary build | found by the interlude, 2026-12-07 |
| OB44 | **fixed in the port** (state after the interlude; in P6int and P6num, where the stub's answer is given, not in P6opaque) | "the other known bugs", Task 1, 2026-12-07: `5284efcb0` (C), `8e0013c8c` (Zig); `kb-ob44.md`. Open at the interlude's end (a segfault from nqp and from Rakudo: `pb-evidence.md`) |
| OB45 | **fixed in the port** (shared C) | "the other known bugs", Task 2, 2026-12-08: P2 `1bb6296c7`: a row with another slot type or element size is refused; `kb-repossession.md`. Found by the interlude, 2026-12-07 |
| OB46 | fixed on `zig-known-bugs` (`7f7bbaea8`; `kb-spesh.md`), reviewed (`kb-final-review.md`); evidence Task 8, KB5 `ob46` rows (`kb-evidence.md` 3.1) | found by the interlude's final review, 2026-12-07 |
| OB47 | **fixed in the port** (shared C) | "the other known bugs", Task 2, 2026-12-08: P1 `44e05a5fb`: the STable holds what it held, whole, while its row is read; `kb-repossession.md`. Found by "the other known bugs", Task 1, 2026-12-07, after the interlude |
| OB48 | fixed on `zig-known-bugs` (`09c79e33e`, P4: the seven readers check a row before they allocate; `fd7cd09f2`: the struct reader's first pass allocates nothing; tests `3ed479aca`, `670251bf2`; `kb-nativecall.md` 1 and 9), reviewed (`kb-final-review.md`); evidence Task 8, KB4 nqp `rows` cases, 21 damages refused (3.1), and the unit rows of `nativecall_rows_test.zig` (2) | found by "the other known bugs", Task 1, 2026-12-07, after the interlude |
| OB49 | **fixed in the port** (shared C) | "the other known bugs", Task 2, 2026-12-08: P1 `44e05a5fb`: the cache and its length are read aside and exchanged together; `kb-repossession.md`. Found by "the other known bugs", Task 2 Step 0, 2026-12-07 |
| OB50 | **fixed in the port** (shared C) | "the other known bugs", Task 2, 2026-12-08: P2 `1bb6296c7`: a row with another layout is refused, for P6opaque and the six other REPRs; one limit for the struct REPRs in the entry's status line; `kb-repossession.md`. Found by "the other known bugs", Task 2 Step 0, 2026-12-07 |
| OB51 | **fixed in the port** (shared C) | "the other known bugs", Task 2, 2026-12-08: P3 `bfdd27f90`, completed after the review by `8a5bb530d` (a row whose REPR name is no REPR's, or missing, is refused as a conflict too, without a lookup that throws): the slot and the row's REPR are checked where the entry is read; `kb-repossession.md` sections 5 and 12.1. Found by "the other known bugs", Task 2 Step 0, 2026-12-07 |
| OB52 | **fixed in the port** (shared C) | "the other known bugs", Task 2, 2026-12-08: P4 `3bd9ddd23`: the copy takes what the source holds and the new block takes; `kb-repossession.md`. Found by "the other known bugs", Task 2 Step 0, 2026-12-07 |
| OB53 | fixed on `zig-known-bugs`, reviewed, evidence at the tip 2026-12-09 (`kb-p6opaque.md` 11) (`76fdc99f5`, `39ab3df93`: an exception puts back the gen2 count, the working count, the read position and the mutex; `kb-repossession-part2.md`; every exception removes the reader since E2, `3a656277e`); at the tip (Task 8): the spectest on roast `9d4a9873c` byte-identical to the start's (`kb-evidence.md` 6), the suites pass (5), the rows equal to the kept after (3.1); valgrind in the container (`kb-evidence.md` 10, 2026-12-10): 0 errors in 1,116 runs (KB2, part 2, KB3 with a case limit of 1800 s, OB60's unsuppressed set, KB4 Raku; with and without blocking), every row's exit and output as on the ordinary build. Putting the gen2 count back after the handler exposes OB192 (the final review's I1) | found by "the other known bugs", Task 2 Step 0, 2026-12-07 |
| OB54 | fixed on `zig-known-bugs`, reviewed, evidence at the tip 2026-12-09 (`kb-p6opaque.md` 11) (`17447ad80`: the container spec and data are read aside and exchanged with the row); at the tip (Task 8): the spectest on roast `9d4a9873c` byte-identical to the start's (`kb-evidence.md` 6), the suites pass (5), the rows equal to the kept after (3.1); valgrind in the container (`kb-evidence.md` 10, 2026-12-10): 0 errors in 1,116 runs (KB2, part 2, KB3 with a case limit of 1800 s, OB60's unsuppressed set, KB4 Raku; with and without blocking), every row's exit and output as on the ordinary build | found by "the other known bugs", Task 2 Step 0, 2026-12-07 |
| OB55 | fixed on `zig-known-bugs`, every item: CArray's element type with the barrier (`09c79e33e`, Task 4, `kb-nativecall.md`); P6opaque's reader in two passes (`51a0e1e26`, Task 3, `kb-p6opaque.md`); its MultiDimArray item no longer happens since Task 2's fix, 2026-12-08 (`kb-repossession.md` section 11); reviewed (`kb-final-review.md`) (which did not check every sub-item in the code); evidence Task 8, KB3 and KB4 rows (3.1) | found by "the other known bugs", Task 2 Step 0, 2026-12-07 |
| OB56 | fixed on `zig-known-bugs` (`a4c6e3718`; `3b7c7aca3`, with OB181: only the throw that sets the origin walks, from the frame it set; `b40c6b0e6`, K21: a throw that loses the swap runs no barrier; `kb-spesh.md`), reviewed (`kb-final-review.md`); evidence Task 8, `26-channel-closed-promise-race.t` 40 of 40 runs, the AddressSanitizer and the Debug Rakudo suites pass it (`kb-evidence.md` 3.1, 5) | found by "the other known bugs", the AddressSanitizer build's suites, 2026-12-08; `kb-asan.md` section 8.1 |
| OB57 | fixed on `zig-known-bugs` for the build and MultiDimArray's two frees (`24ae5d051`, P6/Q4 (a): a built site is refused, a read body freed before a build; nqp `aedc16465` changes `t/nativecall/01-basic.t`; `kb-nativecall.md`), reviewed (`kb-final-review.md`); the leak of one read body after a load of a precompiled native sub remains (OB150); evidence Task 8, KB4 nqp `leaks` rows under LeakSanitizer (3.1) | found by "the other known bugs", the AddressSanitizer build's leak trial, 2026-12-08; `kb-asan.md` section 8.2 |
| OB58 | fixed on `zig-known-bugs` (`0ab69ded5`, P2: a second compose of CArray, MultiDimArray, NativeRef, CStruct, CPPStruct or CUnion is refused or changes nothing; `kb-nativecall.md`), reviewed (`kb-final-review.md`); evidence Task 8, KB4 nqp `recompose` rows (3.1) | found by "the other known bugs", Task 2's fix, 2026-12-08; `kb-repossession.md` section 11 |
| OB59 | fixed on `zig-known-bugs` for the struct readers (`09c79e33e`: member types, class keys and name maps stored through `MVM_ASSIGN_REF`; MultiDimArray's reader already had the barrier; CArray's is OB55's item; `kb-nativecall.md`), reviewed (`kb-final-review.md`); evidence: read only (no row can show a missing barrier); the suites and the stress runs pass (`kb-evidence.md` 5, 7) | found by "the other known bugs", Task 2's fix, 2026-12-08; `kb-repossession.md` section 11 |
| OB60 | fixed on `zig-known-bugs` (`4132b9f5a`; `kb-spesh.md`), reviewed (`kb-final-review.md`); evidence Task 8: valgrind without the suppression file, KB2's 81 rows with the specialiser on and `MVM_SPESH_BLOCKING=1` on both prefixes, 0 errors in 162 runs (before the fix the `realloc() with size 0` report was on 71 of 72 such rows), rows as on the ordinary build (`kb-evidence.md` 10, 2026-12-10) | found by "the other known bugs", the valgrind container runs, 2026-12-08; `kb-valgrind.md` sections 8 and 14 |
| OB61 | open (cause unknown after three rounds; round 3: a per-thread hardware write watchpoint works without root but no watched run reached a corruption; spesh-off 0/4, JIT-off 0/4, controls 1/8, the rate fell, so neither is implicated; all eight reports: the replaced pair at offset 0x20 of a cache line in the last 0x1a0 bytes of a page; remaining writers: the push, the resize copy (glibc AVX2 `memcpy` into fresh ASan pages), or kernel/hardware; the copy alone ran 2.4 TB clean; kept open by the owner's ruling of 2026-12-10) | found by "the other known bugs", 2026-12-08; `kb-ob61.md` (rounds 2 and 3), `ob-repro/OB61-collector-worklist/` |
| OB62 | fixed on `zig-known-bugs`, reviewed, evidence at the tip 2026-12-09 (`kb-p6opaque.md` 11) (Task 3, `kb-p6opaque.md`: `e8211b6d7`); at the tip (Task 8): the spectest on roast `9d4a9873c` byte-identical to the start's (`kb-evidence.md` 6), the suites pass (5), the rows equal to the kept after (3.1); valgrind in the container (`kb-evidence.md` 10, 2026-12-10): 0 errors in 1,116 runs (KB2, part 2, KB3 with a case limit of 1800 s, OB60's unsuppressed set, KB4 Raku; with and without blocking), every row's exit and output as on the ordinary build | found by "the other known bugs", Task 3 Step 0, 2026-12-08; `ob-repro/KB3-p6opaque/` |
| OB63 | fixed on `zig-known-bugs` (`d35bbc898`; `kb-spesh.md`), reviewed (`kb-final-review.md`); evidence Task 8, KB5 `ob63` rows, KB3 big rows under AddressSanitizer, census `liti16` to `litui16` only (`kb-evidence.md` 3.1, 4); valgrind at the tip: `big-4200` and `big-8187` with the specialiser on exit 0 with 0 errors (`kb-evidence.md` 10) | the same |
| OB64 | fixed on `zig-known-bugs`, reviewed, evidence at the tip 2026-12-09 (`kb-p6opaque.md` 11) (Task 3, `kb-p6opaque.md`: `cb06d49bf`); at the tip (Task 8): the spectest on roast `9d4a9873c` byte-identical to the start's (`kb-evidence.md` 6), the suites pass (5), the rows equal to the kept after (3.1); valgrind in the container (`kb-evidence.md` 10, 2026-12-10): 0 errors in 1,116 runs (KB2, part 2, KB3 with a case limit of 1800 s, OB60's unsuppressed set, KB4 Raku; with and without blocking), every row's exit and output as on the ordinary build | the same |
| OB65 | fixed on `zig-known-bugs`, reviewed, evidence at the tip 2026-12-09 (`kb-p6opaque.md` 11) (Task 3, `kb-p6opaque.md`: `972308381`; the limits are refusals: 65,528 bytes, 32,768 attributes, 65,535 classes); at the tip (Task 8): the spectest on roast `9d4a9873c` byte-identical to the start's (`kb-evidence.md` 6), the suites pass (5), the rows equal to the kept after (3.1); valgrind in the container (`kb-evidence.md` 10, 2026-12-10): 0 errors in 1,116 runs (KB2, part 2, KB3 with a case limit of 1800 s, OB60's unsuppressed set, KB4 Raku; with and without blocking), every row's exit and output as on the ordinary build | the same |
| OB66 | fixed on `zig-known-bugs`, reviewed, evidence at the tip 2026-12-09 (`kb-p6opaque.md` 11) (Task 3, `kb-p6opaque.md`: `d56ae135b`); at the tip (Task 8): the spectest on roast `9d4a9873c` byte-identical to the start's (`kb-evidence.md` 6), the suites pass (5), the rows equal to the kept after (3.1); valgrind in the container (`kb-evidence.md` 10, 2026-12-10): 0 errors in 1,116 runs (KB2, part 2, KB3 with a case limit of 1800 s, OB60's unsuppressed set, KB4 Raku; with and without blocking), every row's exit and output as on the ordinary build | the same; read only |
| OB67 | **fixed in the port** (shared C): `39ceccd1d`, Task 2 of the P6opaque campaign, 2026-12-11 (`po-interlude.md` section 3): value_desc_cont reads through `MVM_p6opaque_real_data`, its specialiser hook leaves a mixin type's decont alone (R6); unit row "a container whose body was replaced reads its value from the new body"; `P6O-OB67/out-t2-ob67`: "new" everywhere, no crash | found by Step 0 of the P6opaque task, 2026-12-08; reproduced 2026-12-11 |
| OB68 | fixed on `zig-known-bugs`, reviewed, evidence at the tip 2026-12-09 (`kb-p6opaque.md` 11) (`9d4b3f891`); at the tip (Task 8): the spectest on roast `9d4a9873c` byte-identical to the start's (`kb-evidence.md` 6), the suites pass (5), the rows equal to the kept after (3.1); valgrind in the container (`kb-evidence.md` 10, 2026-12-10): 0 errors in 1,116 runs (KB2, part 2, KB3 with a case limit of 1800 s, OB60's unsuppressed set, KB4 Raku; with and without blocking), every row's exit and output as on the ordinary build | the same |
| OB69 | fixed on `zig-known-bugs`, reviewed, evidence at the tip 2026-12-09 (`kb-p6opaque.md` 11) (Task 3, `kb-p6opaque.md`: `6e44154e1`); at the tip (Task 8): the spectest on roast `9d4a9873c` byte-identical to the start's (`kb-evidence.md` 6), the suites pass (5), the rows equal to the kept after (3.1); valgrind in the container (`kb-evidence.md` 10, 2026-12-10): 0 errors in 1,116 runs (KB2, part 2, KB3 with a case limit of 1800 s, OB60's unsuppressed set, KB4 Raku; with and without blocking), every row's exit and output as on the ordinary build | found by the review of the P6opaque proposal, 2026-12-08; `kb-reviews.md` |
| OB70 | fixed on `zig-known-bugs`, reviewed, evidence at the tip 2026-12-09 (`kb-p6opaque.md` 11) (Task 3, `kb-p6opaque.md`: `81ae10fdf`); at the tip (Task 8): the spectest on roast `9d4a9873c` byte-identical to the start's (`kb-evidence.md` 6), the suites pass (5), the rows equal to the kept after (3.1); valgrind in the container (`kb-evidence.md` 10, 2026-12-10): 0 errors in 1,116 runs (KB2, part 2, KB3 with a case limit of 1800 s, OB60's unsuppressed set, KB4 Raku; with and without blocking), every row's exit and output as on the ordinary build | the same |
| OB71 | fixed on `zig-known-bugs`, reviewed, evidence at the tip 2026-12-09 (`kb-p6opaque.md` 11) (Task 3, `kb-p6opaque.md`: `b5b4d711c`); at the tip (Task 8): the spectest on roast `9d4a9873c` byte-identical to the start's (`kb-evidence.md` 6), the suites pass (5), the rows equal to the kept after (3.1); valgrind in the container (`kb-evidence.md` 10, 2026-12-10): 0 errors in 1,116 runs (KB2, part 2, KB3 with a case limit of 1800 s, OB60's unsuppressed set, KB4 Raku; with and without blocking), every row's exit and output as on the ordinary build | the same |
| OB72 | fixed on `zig-known-bugs` (`kb-ewave.md`: `542683e4d`: a lookup of an empty slot of a context without a reader throws one of three texts, E1, the owner 2026-12-09; `eff2c4952`: a context without a description is named `<unknown>`, E5), reviewed (`kb-final-review.md`); evidence Task 8, KB2 `fresh` rows, exit 139 at the start, the refusal at the tip (`kb-evidence.md` 3.1, 3.2); valgrind at the tip: the four part2 rows that showed its null read now have 0 errors in every prefix-setting (`kb-evidence.md` 10) | found by "the other known bugs", Task 2 second part, 2026-12-08 |
| OB73 | open; not in a task | the same; read only |
| OB74 | open; not in a task | the same; read only |
| OB75 | open; not in a task | the same; read only |
| OB76 | open; not in a task | the same; read only |
| OB77 | open; not in a task | the same; read only |
| OB78 | fixed on `zig-known-bugs` (`34e89bd6e`, owner's ruling 2026-12-10: a refused load empties the slots its run stubbed; a later use is refused with E1's text; repossessed slots left as they are (OB170); probe `row-start`: "second box: 9" 8/8 before, refused 8/8 after; the specialiser crash gone on c4/zz/d4/a4; `kb-final-fixes.md` 5), review pending | the same; read only |
| OB79 | **fixed in the port** (shared C): `b6250b905`, Task 2 of the P6opaque campaign, 2026-12-11 (`po-interlude.md` section 3): the reader refuses a null class key ("P6opaque's class N of the name map has no class key."); unit row and `P6O-OB79/out-t2-ob79` | found by "the other known bugs", Task 3's fix, 2026-12-08; reproduced 2026-12-11 |
| OB80 | **fixed in the port** (shared C): `8a6b591c3`, Task 2 of the P6opaque campaign, 2026-12-11 (`po-interlude.md` section 3): the reader refuses a null attribute name ("P6opaque's name N of class M of the name map is null."); unit row and `P6O-OB80/out-t2-ob80` (no specialiser oops) | the same; reproduced 2026-12-11 |
| OB81 | **fixed in the port** (shared C): `f9781d4a8` and `586313d49`, Task 2 of the P6opaque campaign and its fix wave, 2026-12-11/12 (`po-interlude.md` section 3 and "Fix wave after the review"): `deserialize_stable` refuses a repossessed row whose layout needs another size than the objects of a used, sized stub without REPR data have ("the repossessed type T already has objects of N bytes and the row needs M."; placed next to the layout check, not in the exchange). The check tests `type_has_been_used`, which nothing set for a P6opaque type until `586313d49` (R23): `stub_object` notes the type of a concrete stub it allocates. Unit row in `serialization_demand_test.zig` reaches the mark through a real stub object (failed without `586313d49`: `Held used: no`, the row installed over a 48-byte object). The refusal leaves the STable partly written: HOW, WHAT, WHO, mode flags, HLL owner and role, the parametric or parameterized fields (with an entry pushed onto the parametric type's lookup) and `is_mixin_type` are read into it before the check; the layout, size and REPR data stay | found by the wave after Task 3, 2026-12-09; route run again 2026-12-11 |
| OB82 | fixed on `zig-known-bugs` (`kb-ewave.md`: `ab8bcec29`: `compose` refuses an alignment of 0, E4, the owner 2026-12-09), reviewed (`kb-final-review.md`); evidence Task 8, unit only: E4's unit test in the three selections, plain and safe (`kb-evidence.md` 2) | the same; read only |
| OB83 | fixed on `zig-known-bugs` (`2995079a3`, Q2 (a): the cast of a type of 1, 2 or 4 bits reads one byte; `af27d16a8` and `bf75537bf`, P3: the cast's integer and num switches of the P6opaque and P6num arms refuse a width they have no case for; `kb-nativecall.md`, `kb-small.md` follow-up), reviewed (`kb-final-review.md`); evidence Task 8, nqp `subbyte` rows, `raku/nativecast-subbyte*.raku` under AddressSanitizer (3.1) | found by "the other known bugs", Task 4 Step 0, 2026-12-09; `ob-repro/KB4-nativecall/` |
| OB84 | fixed on `zig-known-bugs` (`d3d614cb2`, P7: an inlined struct member is bytes in the outer's memory, a value of another layout refused; `kb-nativecall.md`), reviewed (`kb-final-review.md`); evidence Task 8, `fix/fix-inline-members.raku`, `fix-inline-rules.raku`, KB4 Raku rows under AddressSanitizer (3.1) | the same |
| OB85 | fixed on `zig-known-bugs` (`0ab69ded5`, P2; `kb-nativecall.md`), reviewed (`kb-final-review.md`); evidence Task 8, KB4 nqp `recompose` rows (3.1) | the same |
| OB86 | fixed on `zig-known-bugs` (`d3d614cb2`, P7; the view of an inlined array has a length, `ee95b9204`, and its dimensions in the row's tail, Q1g (i-b), `6c60d4c6e`, with `7baac6c47` (OB151) and `0915c55d7`; `kb-nativecall.md` 1 and 9), reviewed (`kb-final-review.md`); evidence Task 8, KB4 Raku `fix-inline-*` rows under AddressSanitizer, `fix/q1g/q1g.sh` (3.1) | found by the review of the native-call proposal, 2026-12-09; `kb-reviews.md` |
| OB87 | fixed on `zig-known-bugs` (`d3d614cb2`, P7: the member is copied, the bound object is not re-pointed; `kb-nativecall.md`), reviewed (`kb-final-review.md`); evidence Task 8, KB4 Raku `fix-inline-*` rows (3.1) | the same |
| OB88 | fixed on `zig-known-bugs` (`a595383fe`, P9: a struct type that is not composed is refused at its four sites; `kb-nativecall.md`), reviewed (`kb-final-review.md`); evidence Task 8, `raku/stub-struct-*.raku` (3.1) | the same |
| OB89 | fixed on `zig-known-bugs` (`f6f736a15`, P8, Q3a, Q3b: an inlined array's dimension is checked, row 8 with it; `kb-nativecall.md`), reviewed (`kb-final-review.md`); evidence Task 8, `fix/fix-dimensions.raku` checks 1-12, nqp `dimensions` rows (3.1) | the same |
| OB90 | open; ruled out of Task 4 (Q7b, the owner 2026-12-09); not in a task. Reproduced again under LeakSanitizer by Task 4's rows (`kb-nativecall.md` 9.2) | the same; read only |
| OB91 | fixed on `zig-known-bugs` (`fd5f357a6`, Q7a: a negative index into a managed CArray is refused; `kb-nativecall.md`), reviewed (`kb-final-review.md`); evidence Task 8, `fix/fix-carray-negative-index.raku` (3.1) | the same |
| OB92 | fixed on `zig-known-bugs` (`81ef08fa6`, Q7c: CStruct's spesh hook leaves alone an offset above 32,767; `kb-nativecall.md`), reviewed (`kb-final-review.md`); evidence Task 8, `raku/big-offset.raku` (3.1). The bound was not raised to 65,535 after OB63's `d35bbc898` (`kb-nativecall.md` 7 says it could be; `CStruct.c` still has 32,767): offsets of 32,768 to 65,535 stay unspecialised, a cost only; the spesh bound raised to 65,535 (`f5c28466b`, owner's ruling 2026-12-10; offsets 40,008 and 65,528 now specialised, 65,536+ not; `kb-final-fixes.md` 5) | found by the revision of the native-call proposal, 2026-12-09; `ob-repro/KB4-nativecall/` |
| OB93 | fixed on `zig-known-bugs` (`d3d614cb2`, P7: the bound value is cached only after its checks; `kb-nativecall.md`), reviewed (`kb-final-review.md`); evidence Task 8, `fix/fix-inline-rules.raku` (3.1) | the same |
| OB94 | refused as ruled (Q1f (ii), the owner 2026-12-09): get and bind of an inlined CArray of struct elements throw "CStruct can't perform get (bind) on an inlined CArray attribute of struct elements yet" where they crashed (`d3d614cb2`; `kb-nativecall.md`), reviewed (`kb-final-review.md`); the layout as structs stays, the feature is missing | the same |
| OB95 | partly fixed: CUnion's inlined array is refused at compose (Q1e (i), `524b5085f`; `kb-nativecall.md`); CPPStruct's alignment and an array without a shape stay (Q7d ruled out, the owner 2026-12-09); not in a task | the same |
| OB96 | fixed on `zig-known-bugs` (`49d8db74c`; `kb-nativecall.md`), reviewed (`kb-final-review.md`); evidence Task 8, `fix/fix-inline-rules.raku` (3.1) | the same |
| OB97 | fixed on `zig-known-bugs` by reading (`09c79e33e`, P4: the NativeCall body's reader refuses a count outside 0 to 32,767 and stores its references with barriers; the commit's message and diff, [read] for this record; the final review was not told of this entry); unit rows of the NativeCall body (`3ed479aca`, 9 rows). `kb-nativecall.md` 7 lists it as "not touched": that list is wrong for this entry | the same; read only |
| OB98 | fixed on `zig-known-bugs` by reading (`24ae5d051`, P6: the count is refused above 32,767 before anything is allocated or installed; the commit's message and diff, [read] for this record; the final review was not told of this entry). `kb-nativecall.md` 7 lists it as "not touched": that list is wrong for this entry | the same; read only |
| OB99 | open; upstream's choice, not Task 4's (the proposal); not in a task. Its leak shows in Task 4's leak rows (`kb-nativecall.md` 9.2) | the same; read only |
| OB100 | open; not in a task (not Task 4's, the proposal); read, not run | the same; read only |
| OB101 | fixed on `zig-known-bugs` (`bc2251242`, P7 rule 5: the refresh keeps what C did not replace; `kb-nativecall.md`), reviewed (`kb-final-review.md`); evidence Task 8, `fix/fix-refresh.raku` (13 checks), KB4 Raku rows (3.1) | found by the revision of the native-call proposal, its fault by the re-review, 2026-12-09; `ob-repro/KB4-nativecall/review/` |
| OB102 | fixed on `zig-known-bugs` (`32c2c3a77`, Q7e: a clone has its own strings and a child table; `kb-nativecall.md`), reviewed (`kb-final-review.md`); evidence Task 8, `fix/fix-dimensions.raku` checks 13-15, `review/rr-carray-clone-strings.raku` (3.1); the overwritten string of a bind is OB160 | found by the re-review of the native-call proposal, 2026-12-09; `ob-repro/KB4-nativecall/review/` |
| OB103 | fixed on `zig-known-bugs` (`4383f9474`, P4 (I3): the slot of a name map and a hint are bounded where they are used; unit test `3ed479aca`, which fails with the fix reverted; `kb-nativecall.md` 9.1), reviewed (`kb-final-review.md`) (which did not check every sub-item in the code); evidence: the unit rows only (`kb-evidence.md` 2) | the same; read only |
| OB104 | fixed on `zig-known-bugs` (`bc2251242`, P7 rule 5: the refresh is a loop with an entered set; `kb-nativecall.md`), reviewed (`kb-final-review.md`); evidence Task 8, `second-refresh-cycle.raku`, KB4 Raku rows (3.1) | found by the second revision of the native-call proposal, 2026-12-09; `ob-repro/KB4-nativecall/` (`raku/second-*.raku`, `second/`) |
| OB105 | open; ruled out of Task 4 (Q7g, the owner 2026-12-09); not in a task | the same |
| OB106 | fixed on `zig-known-bugs` (`4ae04dde9`, Q7f: a CUnion write drops the other members' cached children; `kb-nativecall.md`), reviewed (`kb-final-review.md`); evidence Task 8, `fix/fix-inline-rules.raku`, `second-refresh-union.raku` (3.1); the views' side is OB152 | the same |
| OB107 | fixed on `zig-known-bugs` (`e44dc7859`: CUnion's and CStruct's composes store member types with `MVM_ASSIGN_REF`; the reader's stores with `09c79e33e`; `kb-nativecall.md`), reviewed (`kb-final-review.md`); evidence: read only (a barrier) | the same; read only |
| OB108 | fixed on `zig-known-bugs` (`b977cdeca`, Q7h: the string branch throws; `nativecall_libffi.c` not compiled here; `kb-nativecall.md`), reviewed (`kb-final-review.md`); evidence Task 8, KB4 nqp rows (3.1) | the same |
| OB109 | open; ruled out of Task 4 (Q7i, the owner 2026-12-09); not in a task | the same; read only |
| OB120 | fixed on `zig-known-bugs` (`bf4c75589`, S4), reviewed (`kb-final-review.md`); evidence Task 8, KB6 `ob42-snapshot`, 1,033 StaticFrameSpesh objects, "verdict: fixed" (`kb-evidence.md` 3.1); 20 of their lists still refer by index, the guard's form, by design under S3 | found by Task 6 Step 0, 2026-12-09; `ob-repro/KB6-small/` |
| OB121 | fixed on `zig-known-bugs` (`56a479c10`, S2 B: a load whose repossession table names a young object or STable is refused before any repossession), reviewed (`kb-final-review.md`); evidence Task 8, KB6 `ob121` rows (`kb-evidence.md` 3.1) | the same; read only |
| OB122 | fixed (read) on `zig-known-bugs` (`bcf8e4a22` for NFA.c; NativeCall.c already by Task 4's `09c79e33e`), reviewed (`kb-final-review.md`): no row can show a missing write barrier; the stress runs, the suites and the AddressSanitizer suites pass (`kb-evidence.md` 5, 7) | the same; read only |
| OB110 | fixed on `zig-known-bugs` (`5faf1b3b6`; `kb-spesh.md`), reviewed (`kb-final-review.md`); evidence Task 8, KB5 `ob63` `big-pea-4200` and `big-create-4200` rows (`kb-evidence.md` 3.1) | found by Task 5 Step 0, 2026-12-09; `ob-repro/KB5-spesh/` |
| OB111 | fixed on `zig-known-bugs` (`8c0728fcd`; `kb-spesh.md`), reviewed (`kb-final-review.md`); evidence Task 8, KB5 Raku `ob111` rows; cost P8 0.997 to 1.002 (`kb-evidence.md` 3.1, 9) | the same |
| OB112 | open (candidate) | the same |
| OB113 | fixed on `zig-known-bugs` (`8c0728fcd`; `kb-spesh.md`), reviewed (`kb-final-review.md`); evidence Task 8, probe `review/ob111-sibling-return-u.raku`, both settings and selections (`kb-evidence.md` 3.1) | found by the review of the Task 5 proposal, 2026-12-09; `ob-repro/KB5-spesh/review/` |
| OB114 | open; the owner's question Q9 of `kb-spesh-proposal.md` | found by the revision of the Task 5 proposal, 2026-12-09; `ob-repro/KB5-spesh/revision/` |
| OB115 | open; not in a task | the same; read only |
| OB116 | **fixed in the port** (shared C): `b8cec5ae9`, Task 2 of the P6opaque campaign, 2026-12-11 (`po-interlude.md` section 3): `sp_fastbox_bu[_ic]` (ops 974, 975) box the uint64 as unsigned (R13); `P6O-OB116/out-t2-ob116-nox5` and `out-t2-x4-nox5`: spesh = nospesh; the crafted route is refused at load since `1c478d35e` (OB205) | the same; reproduced 2026-12-11 |
| OB117 | fixed on `zig-known-bugs` (`b65a073ba`; `kb-spesh.md`), reviewed (`kb-final-review.md`); evidence Task 8, probe `revision/atkey-u-typeobj.nqp` (`kb-evidence.md` 3.1) | the same |
| OB118 | open; not in a task | the same; read only |
| OB140 | open; not in a task | found by the E wave, 2026-12-09; `kb-ewave.md` |
| OB141 | fixed on `zig-known-bugs` (`4be770a1f`: a second disclaim counts no codes on a NULL `root_codes` and leaves the context as it was; `disclaim-hole.nqp` 139 before, 0 after; `kb-final-fixes.md` 9) | the same |
| OB142 | fixed on `zig-known-bugs` by OB198's `a8fae9b6d` (the object-slot half of OB198; `disclaim-object-hole.nqp` exits 0 on `kbm2-c4`/`kbm2-zz`; review "OB197 and OB198") | found by the review of the E wave, 2026-12-09; `ob-repro/KB2-repossession/review-ewave/` |
| OB143 | fixed (read) on `zig-known-bugs` (`7a6a9b1a3`: the reader struct freed at the next safepoint, open entries of the thread that hold it cleared; `kb-ewave.md` 13), reviewed (`kb-final-review.md`): a race no row reproduces; KB2's part 2 `demand` rows equal to the kept after, the suites pass (`kb-evidence.md` 3.1, 5) | found by the review of the E wave, 2026-12-09; read only |
| OB150 | open; found by Task 4's fix (P6 not fully met) | `kb-nativecall.md`, 2026-12-09 |
| OB151 | fixed on `zig-known-bugs` (`7baac6c47`: a dimension counts only if its integer ends before the row's end and does not start the 9-byte form; `kb-nativecall.md` 9), reviewed (`kb-final-review.md`); evidence Task 8, `fix-wave/ob151-sc-rows.sh`, 48 reads of 24 files, the eight written before Task 4 included; the unit rows of `nativecall_rows_test.zig` (`kb-evidence.md` 11) | found by Task 4's fix and corrected by its review, 2026-12-09 |
| OB152 | open; not in a task | found by the review of Task 4's fix, 2026-12-09; read only |
| OB153 | open; not in a task | the same |
| OB160 | open; not in a task | found by Task 4's fix wave, 2026-12-09; `kb-nativecall.md` 9 |
| OB170 | open; not in a task | found by Task 6, 2026-12-09; `kb-small.md` |
| OB171 | open; not in a task | the same |
| OB180 | open; not in a task | found by Task 5, 2026-12-09; `kb-spesh.md` |
| OB181 | fixed on `zig-known-bugs` (`3b7c7aca3`: `run_handler` walks from the frame this throw set, origin set by CAS; `kb-spesh.md` "After the review"), reviewed (`kb-final-review.md`); evidence Task 8, the 20 AddressSanitizer runs of OB56 with LeakSanitizer on, no report (`kb-evidence.md` 3.1) | found by Task 5, cause by its review, 2026-12-09 |
| OB182 | fixed on `zig-known-bugs` (`0602263cd`, `u64toa_jeaiii`; `kb-last-wave.md`), reviewed (`kb-final-review.md`); evidence Task 8, last-wave probe `ob182-coerce-us.nqp`, diff lines print unsigned (`kb-evidence.md` 3.1, 4) | found by the review of Task 5's fix, 2026-12-09 |
| OB183 | fixed on `zig-known-bugs` (`ee7efb9a4`, C and Zig: rewrite only on a concrete fact; siblings OB189), reviewed (`kb-final-review.md`); evidence Task 8, last-wave probes `elems-typeobj-hot.nqp`, `elems-concrete-hot.nqp` on c4 and zz (`kb-evidence.md` 3.1) | found by the review of Task 5's fix, 2026-12-09 |
| OB184 | open; not in a task | the same |
| OB185 | open; not in a task | found by the review of the follow-up wave, 2026-12-09 |
| OB186 | open; not in a task | found by OB13's diagnosis, 2026-12-09; read only |
| OB187 | open; not in a task | the same |
| OB188 | fixed on `zig-known-bugs` (`619ec4a51` the calls; `a99a98ddc` the reader refuses an inlined member whose type is of another REPR or missing, owner's ruling 2026-12-10; `kb-last-wave.md`), reviewed (`kb-final-review.md`); evidence Task 8, the OB188 rows and the reader lines, KB4 rows (`kb-evidence.md` 3.1) | found by Task 7 (OB15b), 2026-12-09 |
| OB189 | fixed on `zig-known-bugs` (`1d24998c6`, C and Zig), reviewed (`kb-final-review.md`); evidence Task 8, last-wave probes `unbox-typeobj-hot.nqp`, all eight ops (`kb-evidence.md` 3.1). Fixed under OB183's ruling ("fix OB183") as the same defect, the controller's call with no ruling of its own; the review of the last wave agreed (`kb-reviews.md`, "The last wave and Task 7, reviewed 2026-12-09": "plainly OB183's defect") and the final review found the fix right (m6). The subject of `1d24998c6` ("The P6 family lowers an unbox only of a concrete object (OB183's siblings)") does not name OB189 | found by the OB183 sibling check, 2026-12-09 |
| OB190 | open; Rakudo's, not in a task | found by the review of the last wave, 2026-12-09 |
| OB191 | open; upstream's, not in a task | found by the review of the last wave (o3), registered after the final review (m7), 2026-12-10; read only |
| OB192 | fixed on `zig-known-bugs` (`fec62c5fc`, `MVM_ASSIGN_REF` on the ad hoc origin; probe `repr-data` 8/8 exit 139 before, exit 0 after on c4/zz/d4/a4; `row-start` under spesh still crashes, which is OB78; `kb-final-fixes.md`) | found by the final review of "the other known bugs", 2026-12-10; `ob-repro/KB-final-review/` |
| OB193 | fixed on `zig-known-bugs` (`091b13ef5`: per-object hooks return first on NULL REPR data: P6opaque gc_mark/gc_free, VMArray unmanaged_size/describe_refs (C and Zig), NativeRef/CStruct/CPPStruct/CUnion gc_mark, CStruct/CArray unmanaged_size; probe ROBOpaque exit 139 before, 0 after; `kb-final-fixes.md` 7), reviewed (accept, `kb-reviews.md` "OB193 and OB194") | found by the review of OB78, 2026-12-10 |
| OB194 | fixed on `zig-known-bugs` (`1db91c0b0`: the run records the closures it stored, a refusal empties them; a later lookup refused with E1's code text; probe `clos-sc.nqp`; `kb-final-fixes.md` 7), reviewed (accept, `kb-reviews.md` "OB193 and OB194") | the same; read only |
| OB195 | open; not in a task | the same; read only |
| OB196 | open; not in a task | the same; read only |
| OB197 | fixed on `zig-known-bugs` (`e55f0b85f`: the key goes through the write barrier; every other reader checked, none omits it; probe `ob197.nqp` panics before on c4/zz/cs, exit 0 after on six builds; `kb-final-fixes.md` 8), reviewed (accept, `kb-reviews.md` "OB197 and OB198") | found by OB194's fix, diagnosed by its review, 2026-12-10 |
| OB198 | fixed on `zig-known-bugs` (`a8fae9b6d`: empty object, STable and code slots skipped, nothing demanded; probe `disclaim.nqp` 4 modes exit 139 before, 0 after; `kb-final-fixes.md` 8), reviewed (accept, `kb-reviews.md` "OB197 and OB198") | found by OB194's fix and its review, 2026-12-10 |
| OB199 | code half fixed on `zig-known-bugs` (`4be770a1f`: `MVM_sc_get_code` on a NULL code list throws "Probable version skew ... no code ref at index N"); the rest (counts zeroed while a reader lives) open, not in a task | found by OB198's fix, 2026-12-10; read only |
| OB200 | open; not in a task | found by OB141's fix, 2026-12-10; read only |
| OB201 | **fixed in the port** (shared C): `25405f5d1`, Task 2 of the P6opaque campaign, 2026-12-11 (`po-interlude.md` section 3): can_box bits or-ed in; unit row; `P6O-X1/out-t2-x1`: `1, 0, 0` and `1, 2, 0` | found by Task 1 of the P6opaque campaign (`po-interlude.md`), 2026-12-11 |
| OB202 | **fixed in the port** (shared C): `ee4776fbe`, Task 2 of the P6opaque campaign, 2026-12-11 (`po-interlude.md` section 3): an object operation is refused on a flattened attribute; unit row; `P6O-X2/out-t2-x2` | the same |
| OB203 | **fixed in the port** (shared C) but for one case: `4e1c94243`, Task 2 of the P6opaque campaign, 2026-12-11 (`po-interlude.md` section 3): an unbound delegate is auto-vivified as get_attribute does (R15); unit rows (gen2, and in the nursery with a collection inside the vivification, fix wave 2026-12-12); `P6O-X3/out-t2-x3`: the four unbound cases refused, not crashed. Open, register only (R20; no fix in this campaign, the Zig copies the C): a delegate that is a type object, bound by the program (`push-typeobject`, still a crash) or bound by the vivification itself when the auto-viv value is a type object (`get_delegate` binds a type object as it is, then calls its REPR, as `get_attribute` binds it); nqp's `@!` attribute has no auto-viv value, so VMNull refuses (R21, accepted) | the same |
| OB204 | **fixed in the port** (shared C): `9e8300590`, Task 2 of the P6opaque campaign, 2026-12-11 (`po-interlude.md` section 3): `sp_p6oget_bu` (op 976) and the `unbox_u` arm follow `get_uint` (R13, R14); `P6O-X4/out-t2-x4-nox5`: spesh = nospesh | the same |
| OB205 | **fixed in the port** (shared C): `1c478d35e`, Task 2 of the P6opaque campaign, 2026-12-11 (`po-interlude.md` section 3): the reader refuses a box slot compose would not make (R4); unit row; `P6O-X5/out-t2-x5` | the same |
| OB206 | **fixed in the port** (shared C): `b0f267cfe`, Task 2 of the P6opaque campaign, 2026-12-11 (`po-interlude.md` section 3): binding a type object into a flattened attribute is refused (R18's text); unit row; `P6O-X6/out-t2-x6` | the same |
| OB207 | **fixed in the port** (shared C): `8bf8c9e33`, Task 2 of the P6opaque campaign, 2026-12-11 (`po-interlude.md` section 3): the box_n rewrite and the sp_p6oget_n lowering ask for a 64-bit P6num; `P6O-X7/out-t2-x7`: spesh = nospesh | the same |
| OB208 | **fixed in the port** (shared C): `c2c3882ee`, Task 2 of the P6opaque campaign, 2026-12-11 (`po-interlude.md` section 3): the atomic integer check asks for a P6int; unit row; `P6O-X8/out-t2-x8` | the same |
| OB209 | open; not reproduced (no route); returned to the author | the same; read only |
| OB210 | **fixed in the port** (shared C): `5eef84126`, Task 2 of the P6opaque campaign, 2026-12-11 (`po-interlude.md` section 3): the reader's first pass refuses a flattened type that is not inlined (spec 3, R19); unit row; `P6O-X10/out-t2-x10`, `P6O-L/out-t2-x10`: the new text instead of the size text | the same |
| OB211 | **fixed in the port** at get_bigint_offset (shared C): `d60a84f43`, Task 2 of the P6opaque campaign, 2026-12-11 (`po-interlude.md` section 3): 0 without REPR data (R7); unit row; the other sites not reproduced, no check (R7) | the same |
| OB212 | **not a bug (author, R14)**: `get_uint` wraps a small negative and refuses a big negative one, as roast relies on; unchanged; X4's `sp_p6oget_bu` copies it (Task 2 of the P6opaque campaign, 2026-12-11 (`po-interlude.md` section 3)) | the same |
| OB213 | **fixed in the port** (shared C) with OB210: `5eef84126`, Task 2 of the P6opaque campaign, 2026-12-11 (`po-interlude.md` section 3) | the same; read only |
| OB214 | **fixed in the port** (shared C): `31db690c4`, Task 2 of the P6opaque campaign, 2026-12-11 (`po-interlude.md` section 3): `sp_add_I`/`sp_sub_I`/`sp_mul_I`/`sp_bool_I` follow `MVM_p6opaque_real_data` in interp.c and the x64 JIT (R16); `P6O-M10/out-t2-m10`: hot `bool_I` 0 with and without the specialiser | the same |
| OB215 | **fixed in the port** (shared C): `b0fb57c93`, Task 2 of the P6opaque campaign, 2026-12-11 (`po-interlude.md` section 3): the three names freed; checked by a compile with `DEBUG_HELPERS` | the same; read only |
| OB216 | **fixed in the port** (shared C): `ab565e0c7`, Task 2 of the P6opaque campaign, 2026-12-11 (`po-interlude.md` section 3): the big-integer lowerings ask for concrete operands (R17); `P6O-X11-get_bigint_offset/out-t2-x13/handler-sets-*.tsv`: exit 139 → "last thrown" | the same |
| OB217 | open, register only (R22, 2026-12-12); found by Task 2 of the P6opaque campaign behind X11's fix (it was hidden by the crash on the specialiser's thread); not fixed (not P6opaque) | found by Task 2 of the P6opaque campaign (`po-interlude.md` section 3), 2026-12-11 |
| OB218 | **fixed in the port** (shared C): `f5e3e1b30`, R24 of the P6opaque campaign, 2026-12-12 (`po-interlude.md` section 5): the interpreter's `isrwcont` calls `MVM_6model_container_iscont_rw`, as the lego JIT does, and the expression JIT's template gives 0 for a type object before it reads the container spec; `ob-repro/P6O-isrwcont/`: exit 139 in the three settings on po-r-base before → `ok 1 - x`; `S02-names/name.t` alone 20 of 20 pass on po-r-base (and on po-b-base) | found by Task 2 Step 6 of the P6opaque campaign (`po-interlude.md` section 4), 2026-12-12 |
| OB219 | **fixed in the port** (shared C): `4af5a87b0`, R24 of the P6opaque campaign, 2026-12-12 (`po-interlude.md` section 5): `value_desc_cont_can_store` gives 0 and `value_desc_cont_fetch` gives the container itself for a type object; unit row "a container's type object is not read as a container" (`p6opaque_test.zig`: fetch another object and can_store 1 before → the type object and 0). Not changed, reached only through a concrete check: `fetch_i`/`_u`/`_n`/`_s`, `atomic_load`; no body read in C: the stores, `cas`, `atomic_store` | the same |
| OB220 | open, register only (R25, 2026-12-13) | found by Task 3 of the P6opaque campaign (`po-base.md` 8.1), 2026-12-13 |
| OB221 | **fixed in the port** (shared C): `27e61ceb1`, R26 of the P6opaque campaign, 2026-12-13 (`po-interlude.md` section 6): `MVM_repr_atomic_bind_attr_o` and `MVM_repr_casattr_o` refuse a type object with bind_attribute's text ("Cannot bind attributes in a %s type object. Did you forget a '.new'?"), `MVM_nativeref_as_atomic_attribute_i` with get_attribute's ("Cannot look up attributes in a %s type object. Did you forget a '.new'?"); unit row "an atomic operation on an attribute of a type object is refused" (`p6opaque_test.zig`: returned, the neighbour's header changed → refused; the three checks shown one by one); `ob-repro/P6O-OB221/out` (before) → `out-t2-ob221` (the fix): every atomic case on a type object refused, exit 0, no AddressSanitizer report | registered and fixed by R26's task of the P6opaque campaign, after Task 3 (the plan's rulings after Task 3), 2026-12-13 |
| OB222 | **fixed in the port** (shared C; no Zig line has the fixed code): `c4238bbb2`, R28 of the P6opaque campaign, 2026-12-13 (`po-interlude.md` section 7): `MVM_nativeref_as_atomic_positional_i` refuses a type object with `MVM_repr_at_pos_i`'s text ("atpos_i requires a concrete object (got a %s type object instead)"), `MVM_nativeref_as_atomic_multidim_i` with the same text for `atposnd_i`; the REPRs' `pos_as_atomic` (VMArray.c, the Zig `posAsAtomic`, MultiDimArray.c) unchanged, their only callers being these two; unit row "an integer atomic through a reference to an element of an array type object is refused" (`reprconv_test.zig`: "Index out of bounds in atomic operation on array" → refused; each check shown alone); `ob-repro/P6O-OB222/out` (before) → `out-t2-ob222` (the fix): every atomic case on a type object refused, exit 0, no AddressSanitizer report in them (the one report left is the case `nd-store`, OB223's) | found by R26's task while reading NativeRef.c's other atomic entry points; fixed by R28's task, 2026-12-13 |
| OB223 | **fixed in the port** (shared C; no Zig line has the fixed code): `f95602a80`, R30 of the P6opaque campaign, 2026-12-13 (`po-interlude.md` section 8), in OB23's shape: reprconv.c's `at_pos_multidim`, `at_pos_2d`, `at_pos_3d`, `bind_pos_multidim`, `bind_pos_2d` and `bind_pos_3d` do `CHECK_CONCRETE` with the name of the interpreter's op, which each of the thirty `MVM_repr_*` functions passes ("atposnd_i requires a concrete object (got a %s type object instead)" and its siblings; the `_o` forms refuse too), before the indices are read; a read through a multi-dimensional reference so gives `atposnd_*`'s text and a write `bindposnd_*`'s, the text OB222's check names; the REPRs (VMArray.c, the Zig VMArray, MultiDimArray.c) unchanged; no other path: the interpreter's ops are the only callers beside NativeRef.c, the JIT has no form of the ops (a frame with one is not compiled) and the specialiser keeps them; unit rows "the multi-index positional functions refuse a type object with the op's text" and "a read or a write through a reference to an element of an array type object is refused" (`reprconv_test.zig`: 60 of 60 and 4 of 8 cases failed before, by an answer, another text or a SEGV; the read side shown alone); `ob-repro/P6O-OB223/out` and `out-t2-ob223-prnt` (before) → `out-t2-ob223` (the fix): all 104 cases on a type object refused with the op's text, exit 0, the list after the type object as made, no AddressSanitizer report; the cases `plain` and `nd-store` of `P6O-OB222` refuse too (`P6O-OB222/out-t2-ob223`, no report left) | R30's task of the P6opaque campaign (`po-interlude.md` section 8), 2026-12-13; found by R28's task |
| OB224 | open, register only (R31, 2026-12-14) | found by the Task 3 follow-ups of the P6opaque campaign (`po-base.md` 10.3), 2026-12-14 |
| OB225 | **fixed**, every site, in the C and in the Zig (`zig-p6opaque`). The hooks' site: P6opaque's Zig hook never carried it; the Zig hooks of P6int, P6num and P6str fixed at `73015a25d` (author 2026-12-14, `po-spesh.md` section 9); the four C hooks fixed at `0bbe7c736` (author 2026-12-15, "fix C hooks now"; tests `b0d6c6d90`; `po-spesh.md` section 12). The box/unbox elimination site (optimize.c, every build): fixed at `f398ebefa` for a box into a type the specialiser knows and at `01f6c438a` for a str box into a type it does not know (author 2026-12-15, twice; `po-spesh.md` section 11 and its addendum; tidied at `143455958`). Left as the description says: the hooks' decline reads `container_spec` when the routine is specialised and leaves no guard (a type given its spec afterwards; by the code, not probed) | found by Task 5 of the P6opaque campaign (`po-spesh.md` section 5; the siblings by its fix wave, "Fix wave after the review"), 2026-12-14 |
| OB226 | open, register only (author 2026-12-14) | seen by the fix wave of Task 5 of the P6opaque campaign while OB225's siblings were probed (`po-spesh.md` section 8, I3; registered by section 9), 2026-12-14 |
| OB227 | open, register only (author 2026-12-14) | the same, 2026-12-14 |
| OB228 | fixed in the C (6a13e4869, `zig-p6opaque`); never in the Zig dump (11c4e1901) | found by Task 6 of the P6opaque campaign (`po-dump.md` section 5), 2026-12-14; ruled a bug and fixed in the task's fix wave the same day (`po-dump.md` section 8) |
| OB229 | fixed in the C (1adadb866, `zig-p6opaque`); never in the Zig dump (11c4e1901; a unit row holds it) | the same, 2026-12-14 |
| OB230 | fixed in the C (d9ba7d382, `zig-p6opaque`); never in the Zig dump (11c4e1901; a unit row holds it) | the same, 2026-12-14 |
| OB231 | fixed in the C (a04c326bb, `zig-p6opaque`); never in the Zig dump (11c4e1901; a unit row holds it) | the same, 2026-12-14 |
| OB232 | **fixed** in the port's build (607172f42, be0cf7b22, `zig-p6opaque`); the shape is neither of the two the ruling named (`po-dump.md` 8.3), and the author accepted it on 2026-12-15 | the same, 2026-12-14 |
| OB233 | (a) fixed d652a39bc; (b) open, register only (author 2026-12-15) | found by the review of OB225's two optimize.c commits (f398ebefa, 01f6c438a) and probed (`po-spesh.md` section 12), 2026-12-15; (a) fixed and (b) traced, `po-spesh.md` section 13; CStr audited and (b) ruled register only, its addendum |
| OB234 | fixed in the C (9d6ce945b, `zig-p6opaque`; the author's three rulings of 2026-12-15: fix it in the C now; after the review, free the `mp_int` and its digits at a safe point (c4e847233, 87cc76f7e); after the growth was measured, back to the free at once (reverts c853263d2, a9b1c57f2, 52d07eb51; comment 8b47532f1)): `set_int`, `set_uint` and `copy_to` free the `mp_int` the body held, at once, after they have stored the new value. **Known and accepted by the last ruling: a reader that races the write can read the freed `mp_int`.** The measurements that decided it are in `po-evidence.md` section 4.1; the state after it in section 4.2. P6bigint.c is not ported and both P6opaques reach it through the attribute's STable, so the Zig has no change. The other writers of a body were read and left: the results of bigintops.c and the `sp_fastbox_b*` ops write a new object's body, `deserialize` a stub's zeroed body or a repossessed one the reader has freed and zeroed | the P6opaque campaign's gate (Task 7), the ASan row on the control, 2026-12-15; `po-evidence.md` 3.9; fixed the same day, `po-evidence.md` section 4 |
| OB235 | fixed in the C (d362b00b2, `zig-p6opaque`; the author's ruling 2026-12-15: fix it in the C now): the serializer keeps its writer in `tc->serialization_writer` for the time of the call and the ad hoc throw frees it (`MVM_serialization_unwind_writer`, beside `MVM_serialization_unwind_reader_entries`). serialization.c is not ported; no Zig change. OB74 (the same throw leaves `allocate_in_gen2` raised) is not touched and stays open | the same; fixed the same day, `po-evidence.md` section 4 |
| OB236 | open; read only, the author's ruling pending (2026-12-15: not ruled, stays open) | found while OB235 was fixed, 2026-12-15 |
| OB237 | fixed in the C (ec1848876, `zig-p6opaque`; the author's ruling 2026-12-15: `set_uint` takes the fast box's bound, `<=`); unit row 59a1c0a37 (a09dc3288's, reverted with its neighbour and brought back) | the review of OB234's fix (its M2), ruled with it |
| OB238 | fixed in the C and the Zig (19ac7e214, 01d8fc6c9, after the first review b981f199a, f5457bcd1, 2683329be, after the second 5ba35fe37, 817a08d33, `zig-p6opaque`; the author's rulings 2026-12-15: fix now; 2026-12-16 on the first review: release and acquire (I1), bigintops.c now (I2), the expression template (M1); 2026-12-16 on the second: the small arms of `sp_add_I`, `sp_sub_I`, `sp_mul_I` now (I-a), and 32-bit dropped): one release store for every C writer of a body, one acquire load for every reader of a live body, bigintops.c's operations and the three ops' small arms in the interpreter and the x64 emitter included, C and Zig alike; `sp_p6oget_bi` has no expression template; the body helpers are for 64-bit pointers only, asserted at compile time; unit row 59a1c0a37. No flag-then-pointer and no flag-then-value reader of a live body is left (`po-raw/evidence/fixes-fast-arms/readers.txt`). Left and recorded in the row: `gc_free` and `gc_cleanup` on a dead object (and their missing NULL test, the first review's M2, not ruled); the emitter's stores into a new object | found while OB234's second fix was made, 2026-12-15; fixed the same day and, after the reviews, 2026-12-16; `po-evidence.md` sections 4.2, 4.3, 4.4 |
| OB239 | out of scope: the opt-in expression JIT (author's project ruling 2026-12-16). The hand-enabled JIT (`MVM_JIT_EXPR_ENABLE`, `src/jit/*.expr`) needs no attention: the code is left as it is, and no more checks run under the variable. As found: the crash is run and older than the P6opaque campaign; the cause is a candidate, read and not reduced | found by the expression JIT check of OB238's third fix, 2026-12-16; ruled out of scope the same day; `po-evidence.md` sections 4.3, 4.4, `po-raw/evidence/fixes-acquire/exprjit/crash.txt` |
| OB240 | **fixed** in the C (d66b807a7, `zig-p6opaque`; the author's ruling 2026-12-16 on 5bb5ebb22: keep the Zig's fault, fix the C too); the Zig comments a24d8401c; three unit rows hold it (`reprconv_test.zig`, `p6opaque_test.zig`, `repr_ops_test.zig`: no core REPR has NULL in a slot with a default function but P6opaque's `ass_funcs.get_value_storage_spec`, which nothing calls) | found by the code fix wave of Task 8 of the P6opaque campaign while the spellings of a call through another REPR's table were written down (`po-evidence.md` 6.4), 2026-12-16; fixed the same day (`po-evidence.md` 6.5, `po-raw/fixwave/elems/`) |
| OB241 | **fixed** in the C (ea0aff227, `zig-p6opaque`; the author's rulings 2026-12-16: reproduce, then fix in the C if real; then, on the fix: accept the move of the STable read before the clear): reproduced (SIGSEGV, 20 of 20 runs), then refused by `repossess` before the body is cleared; one unit row holds it (`serialization_demand_test.zig`); no Zig change | found by the NULL-slot survey of OB240's fix, 2026-12-16 (`po-evidence.md` 6.5); reproduced and fixed the same day (`po-evidence.md` 6.6, `po-raw/fixwave/ob241/`) |
| OB242 | **fixed** in the C for the refusals of the row itself (335804518, `zig-p6opaque`; the author's ruling 2026-12-16: fix both in C): `repossess` calls `change_type` before the body is cleared, and every refusal it can make for an object row now comes before the clear (`po-evidence.md` 6.7, the survey); one unit row holds it (d248b4d82, `serialization_demand_test.zig`); no P6opaque change, C or Zig. **Open by the author's ruling 2026-12-16 ("register rest as open"):** an object cleared by its row is still found cleared when a later row is refused (`later-row`: exit 139 on the read, before and after), when the work loop throws before the object's turn, or when its own deserialize throws; shapes noted, none tried: defer the clear to the object's turn (closes the first two), initialize after the memset (no crash, object emptied), deserialize into a fresh body and swap (closes all three). **Also open, recorded in Task 8 Step 4 (the scoped re-review's M-2), not ruled:** on a refusal of the row, `install_object_repos` has already re-homed the object of an empty slot: its context and index are set to the failing context's, and a backup is pushed onto `repo_conflicts` when another context had re-homed it already; after the refused load the dependency's object stays claimed by a context whose reader is gone. Not new: P6opaque's own refusal in `change_type` did the same before this fix. Shapes the reviewer proposed, neither tried: split the locate step out of `install_object_repos` so that the refusals come before the re-homing; or move OB241's and OB243's tests into the pre-pass `refuse_young_repossession_targets`, which would also close `later-row` for refusals of those kinds | found beside OB241's fix, 2026-12-16 (`po-evidence.md` 6.6); fixed in part the same day (`po-evidence.md` 6.7, `po-raw/fixwave/ob242-243/`) |
| OB243 | **fixed** in the C (e35468d15, `zig-p6opaque`; the author's ruling 2026-12-16: fix both in C): reproduced (SIGSEGV, 16 of 16 runs), then refused by `repossess` before the clear, a type object in the slot and a type object's row over an object alike; one unit row of three children holds it (d248b4d82); no Zig change. That no writer makes a row for a type object is by reading; Rakudo's settings load; Rakudo's `make test` and the spectest run in §7 | found beside OB241's fix, 2026-12-16 (`po-evidence.md` 6.6); reproduced and fixed the same day (`po-evidence.md` 6.7, `po-raw/fixwave/ob242-243/`) |

## OB1. Win64: `~0xfffUL` truncates the rounded size

Status 2026-11-24: fixed in the port (C 30134b931; the Zig already had a 64-bit mask), see ob-fixes.md "Shared
C". Not run (no Windows build).

**Location** [checked: `git show origin/main:src/6model/reprs/VMArray.c | sed -n 405,476p`]:
VMArray.c, `set_size_internal`, line 447.

```c
    if (ssize < 8192) {
        ...
    }
    else {
        ssize = (n + 0x1000) & ~0xfffUL;
    }
```

**What goes wrong.** `n` is `MVMuint64` [record: cfix-G.md section 6 cites src/moar.h:103]. Where
`unsigned long` is 32 bits (LLP64, 64-bit Windows), `~0xfffUL` is 0xFFFFF000. It is zero-extended for the `&`,
so the upper 32 bits of the sum are cleared. For `n >= 2**32 - 4096` (and an array that already has 8192 or
more slots) the new `ssize` is below `n`. Upstream then reallocates to that smaller size, `zero_slots` runs
from the old size to the smaller one, and `elems = n`: later accesses go past the buffer. With #2077 merged the
`ssize < n` check throws "Unable to allocate an array of N elements" instead: memory-safe, but a size that
would fit is refused.

The reasoning above is mine from the types [checked: the line]; the conclusion matches cfix-G.md section 6.
That `unsigned long` is 32 bits on Win64 is the LLP64 model, not checked on a Windows machine.

**How found.** Task 2 review of area G (cfix-ledger.md, Task 2 review line; cfix-G.md section 6 "Win64 mask").
Named as "a related observation" in #2077's text (cfix-G.md section 5).

**Reproducer.** None. It needs a 64-bit Windows build: `nqp::setelems($a, 8192)` on an int8 array, then
`nqp::setelems($a, 4294967296)`, then a read near the end. Upstream would be expected to crash; with #2077 to
throw.

**Zig port.** No. storage.zig:167 is `ssize = (n +% 0x1000) & ~@as(u64, 0xfff);` [checked], a 64-bit mask on
every target; storage.zig:171-172 also carry #2077's `ssize < n` check [checked].

**Fix sketch.** Use a 64-bit constant (`~(MVMuint64)0xfff` or `~UINT64_C(0xfff)`). No behaviour choice. With
#2077 merged the fix also removes a spurious throw on Win64.

**Uncertain.** Nothing was run on Windows.

## OB2. A VMArray type object as the splice source

Status 2026-11-24: fixed in the port (C 771b359b6, Zig 14b817180), see ob-fixes.md "Y and Q".

**Location** [checked: `sed -n 1040,1121p` of origin/main VMArray.c; `git show origin/main:src/core/interp.c |
sed -n 2321,2329p`; `git show origin/main:src/gc/allocation.c | sed -n 71,81p`]:
VMArray.c, `asplice`, line 1045.

```c
    MVMuint64 elems0 = body->elems;
    MVMuint64 elems1 = REPR(from)->elems(tc, STABLE(from), from, OBJECT_BODY(from));
```

**What goes wrong.** `OP(splice)` checks only the target with `CHECK_CONC(obj)` (interp.c:2323) [checked].
asplice never checks that `from` is concrete. A type object is allocated with `sizeof(MVMObject)` bytes
(allocation.c:74-76) [checked], so `OBJECT_BODY(from)` points just past it, and `elems` reads `body->elems`
from whatever follows the type object in memory. The target is then grown to `offset + elems1 + tail`, and
`copy_elements` reads `from`'s slots pointer from the same foreign memory. P's checks (#2079) do not catch it:
the REPR is VMArray, and the type object's REPR data is that of an object array [record: cfix-P.md section 6].
`MVM_repr_pos_splice` (reprconv.c:82-86) passes the source through unchecked as well [checked].

**How found.** Task 3 review (cfix-ledger.md Task 3 review, "Seen, out of scope"); cfix-P.md section 6; the
Raku route in cfix-P.md section 5 (table row `Buf.new(array[int])`, via Buf.rakumod:410 and the `int @values`
candidate) [record].

**Reproducer** (record: cfix-P-raw/round1/typeobj/typeobj.nqp, with its outputs in the same directory):

```
my $a := nqp::list(1, 2, 3);
my $t := nqp::what(nqp::list());
say("source is concrete: " ~ nqp::isconcrete($t));
my $r;
try { nqp::splice($a, $t, 1, 0); $r := 'returned, elems ' ~ nqp::elems($a); CATCH { $r := 'DIED ' ~ nqp::getmessage($!) } }
say("splice from a type object: $r");
```

- cfix-base, MemoryMax=2G: prints `source is concrete: 0`, then exit 137 (killed by the memory cap) [record,
  and ran: same output and exit 137].
- cfix-asan: `requested allocation size 0x16800000038 ... in set_size_internal` [record].
- Raku: `Buf.new(array[int])` gives "MoarVM panic: Memory allocation failed; could not allocate
  264965122424860 bytes" on cfix-base and cfix-P [record: cfix-P.md section 5 table].

The count read is whatever lies after the type object, so the result varies: a huge count fails the
allocation; a small count would copy from a garbage slots pointer. The second case was not seen.

**Zig port.** Yes. elements.zig:695 reads `elems1` through `moar.objectBody(from_obj)` with no concreteness
check [checked]; the P checks that follow (elements.zig:705-718) test the REPR ID and the kinds only.

**Fix sketch.** Refuse a non-concrete source in asplice (or in `OP(splice)` and `MVM_repr_pos_splice`).
Choices: throw (message such as "MVMArray: Cannot splice from a type object"), or treat a type object as an
empty source (a delete). Throwing matches `writeint`/`readint`, which throw "Cannot write to a %s type object".
The same question applies to `aslice`'s target and to `copy_elements`; not checked here.

**Sibling: `nqp::slice` of a type object** (added 2026-11-24; found and fixed in ob-fixes Task 3, the same
commits). `OP(slice)` (interp.c), `MVM_repr_pos_slice` (reprconv.c, the JIT's path) and P6opaque's `oslice`
never check that the array sliced from is concrete. `aslice` read `elems` from the type object's missing body:
`nqp::slice(nqp::what(nqp::list()), 0, 0)` segfaulted (exit 139) on vf-c-base, vf-n-base and the ob-c/ob-n
builds before Task 3 [record: ob-fixes.md "Y and Q"]. It now throws `MVMArray: Cannot slice from a type
object` before that read (C VMArray.c aslice, tip line 1103-1104; Zig elements.zig 701-702) [checked in
Task 7].
Reproducer: `ob-repro/OB2-typeobj-slice.nqp`. origin/main has the same aslice without the check
(`git show origin/main:src/6model/reprs/VMArray.c`, aslice 969-974) [checked]. Only `aslice` was fixed. An
`nqp::slice` of a *P6opaque* type object (with a positional delegate) is still unchecked: OP(slice) allocates
`dest`, then `oslice` (P6opaque.c 1502-1510) calls `MVM_p6opaque_real_data` on the type object's missing body
(it reads `replaced` from past the allocation) and fetches the delegate from a garbage offset [by reading in
fix round 1 of Task 7; not run]. A delegate attribute holding a type object, and P6opaque's own `dest` handed to
the delegate, are the same `oslice` path; the latter is OB22. The former is noted in ob-fixes.md "Y and Q",
"Not verified" (not run).

## OB3. Missing size checks on the buffer ops (JIT readuint, JIT writeint/writeuint, writenum)

Status 2026-11-24: fixed in the port (C f2c32559a, shared C; Zig readBuf/writeBuf unchanged by ruling), see
ob-fixes.md "Shared C".

**Location** [checked: `git show origin/main:src/jit/graph.c | sed -n 2375,2478p`;
`git show origin/main:src/core/interp.c | sed -n 5288,5440p`]:
- src/jit/graph.c, `case MVM_OP_writeuint`/`MVM_OP_writeint`, lines 2384-2430.
- src/jit/graph.c, `case MVM_OP_readuint`, lines 2432-2476.
- src/core/interp.c, `OP(writenum)`, lines 5313-5354.
- The interpreter checks for comparison: writeint/writeuint 5297-5299, readint/readuint 5381-5384.

```c
    /* interp.c:5294-5299, writeint/writeuint */
    unsigned char const size  = 1 << (flags >> 2);
    ...
    if ((flags & 3) == 3 || size > 8) {
        MVM_exception_throw_adhoc(tc, "Invalid flags (%"PRIu64") or size (%hhu) value for writeint", flags, size);
    }

    /* graph.c:2390-2392, the JIT's writeint/writeuint (readuint 2438-2440 is the same) */
    if (facts->flags & MVM_SPESH_FACT_KNOWN_VALUE) {
        if ((facts->value.i & 3) != MVM_SWITCHENDIAN) {
            unsigned char const size  = 1 << (facts->value.i >> 2);
```

**What goes wrong.**
- (a) JIT readuint. The interpreter refuses `(flags & 3) == 3` and `size > 8`. The JIT bails out only when the
  flags are not a known value or ask for an endian switch; then it calls `read_buf` (directly, or through
  `MVM_repr_read_buf`, graph.c:222) with `size` up to 128. `read_buf` copies `count` bytes into its 8-byte local
  `result` (VMArray.c:1018, 1030-1034) [checked]: a stack buffer overflow. The direct-call branch takes the type
  facts of operand 0, which for readuint is the destination register, not the buffer (graph.c:2441 vs 2433-2434)
  [checked], so that branch is probably never taken [record: cfix-B.md section 6 says "probably"].
- (b) JIT writeint/writeuint. Same shape: with flags 3 the value is written in native order (`MVM_SWITCHENDIAN`
  is 2 on little-endian, interp.h:99-103 [checked]), and a size of 16..128 makes `write_buf` copy that many bytes
  from the address of an 8-byte register (`MVM_JIT_REG_ADDR, value`) [checked: graph.c:2403, 2411]: a stack or
  register-file over-read.
- (c) writenum. Every size but 4 goes to the `default` arm, which passes `size` bytes of an 8-byte
  `double_memory` to `write_buf` (interp.c:5335-5346) [checked]. Sizes over 8 over-read the stack. Sizes 1 and 2
  (flags 0..7) write the low bytes of the double, which is in bounds but has no defined meaning. writenum also does
  not refuse `(flags & 3) == 3`. graph.c has no writenum case [checked: grep], so this is the interpreter.

**How found.** (a) and (c): Task 4 implementer, ASAN-confirmed (cfix-ledger.md Task 4 implementer line;
cfix-B.md section 6). (b): Task 4 review, by reading, "Not run" (cfix-B.md section 6, third bullet).

**Reproducers** [record: cfix-B-raw/hand/, outputs `*.cfix-base.txt`, `*.cfix-asan.txt`]:

(a) `cfix-B-raw/hand/jit-readuint-size16.nqp` (abridged; the full file defines `inttype` the same way):

```
my $at := nqp::newtype(nqp::null(), 'VMArray');
nqp::composetype($at, nqp::hash('array', nqp::hash('type', inttype(8, 1))));   # uint8 elements
my $a := nqp::create($at);
my int $i := 0; while $i < 64 { nqp::push_i($a, $i); $i++ }
sub rd($a) { nqp::readuint($a, 0, 16) }
my int $died := 0; my int $ret := 0; my $last := '';
$i := 0;
while $i < 200000 { try { $last := rd($a); $ret++; CATCH { $died++ } }; $i++ }
say("died $died, returned $ret, last $last");
```

- cfix-base: `*** stack smashing detected ***: terminated`, exit 134.
- cfix-asan: `stack-buffer-overflow ... WRITE of size 16`, in `read_buf`, on `'result' (line 1018)`.

(c) `cfix-B-raw/hand/writenum-size16.nqp`: the same uint8 array type, then
`nqp::writenum($a, 0, 1.5, 16); say("elems " ~ nqp::elems($a));`

- cfix-base: `elems 16`, exit 0.
- cfix-asan: `stack-buffer-overflow ... READ of size 16` in `MVM_interp_run`.

(b) None. It would need a hot loop like (a) calling `nqp::writeint($a, 0, 1, 16)` (flags 16: size 16) or
flags 3, so that the frame is JIT-compiled with the flags as a known value.

**Zig port.** Yes. graph.c and interp.c are the same C in the port (`git diff origin/main HEAD -- src/jit/graph.c`
is empty; interp.c differs only by the port's `hashstrategy` op) [checked]. The REPR functions they call are the
Zig ones under the default build: elements.zig:readBuf copies `count` bytes into the 8-byte `result`
(elements.zig:876-878, `@memcpy((to + at)[0..count], ...)` through a many-pointer, so no length check), and its
doc comment says so ("more would overrun `result`, as in the C", elements.zig:861-863); writeBuf copies `count`
bytes from `from` (elements.zig:851) [checked]. On a big-endian target `8 -% count` would also wrap (line 877).

**Fix sketch.** Put the interpreter's checks in the JIT: bail out (or throw) for `(flags & 3) == 3` and
`size > 8` in both cases, so the interpreter's exception is raised. Add a size check to writenum (4 or 8 only, as
readnum has: "Cannot read a num of %d bytes", interp.c:5432) and decide whether flags 3 is refused there too.
Optionally make `read_buf`/`write_buf` refuse `count > 8` themselves, as defence for C API callers
(`MVM_repr_read_buf`). Choice: whether sizes 1 and 2 for writenum become an error (today they write bytes).

**Uncertain, noticed in this pass, not followed.** The JIT writeint path does not emit the interpreter's
`MVM_SC_WB_OBJ(tc, buf)` (interp.c:5309), and neither JIT path checks `IS_CONCRETE(buf)` as the interpreter does;
whether spesh guarantees either elsewhere was not checked. `1 << (flags >> 2)` is an `int` shift and is undefined
for `flags >> 2 >= 31`; the interpreter evaluates it before any check. Not run.

## OB4. Adopted buffers: the room past elems is never written

Status 2026-11-24: fixed in the port by area Z (C 591f3c20b, 963665442, eb98fd0ba; Zig 8223cc952, 8b1ff900c,
30ce0ba0a), see ob-fixes.md "Z, first mechanism", "Z, second mechanism", "Z, fix round 1". The adopting sites
are unchanged; growth zeroes what it exposes.

**Location** [checked: `git show origin/main:<path> | sed -n` / `grep -n` on each]:
- strings/normalize.c, `MVM_unicode_normalize_codepoints`: malloc of `result_alloc` elements (56-57), adopted at
  86-90 (`ssize = result_pos * sizeof(MVMuint32)` at 90 upstream: that is N1, fixed by #2083 to `result_alloc`).
- strings/normalize.c, `MVM_unicode_string_to_codepoints`: malloc 161-162, adopted at 199-203
  (`ssize = result_alloc`).
- io/procops.c:684-687, io/asyncsocket.c:48-51, io/asyncsocketudp.c:111-114: a libuv read buffer adopted with
  `ssize = buf->len`, `elems = nread`.

```c
    /* asyncsocket.c:47-51 */
    res_buf      = (MVMArray *)MVM_repr_alloc_init(tc, ri->buf_type);
    res_buf->body.slots.i8 = (MVMint8 *)buf->base;
    res_buf->body.start    = 0;
    res_buf->body.ssize    = buf->len;
    res_buf->body.elems    = nread;
```

**What goes wrong.** VMArray keeps slots past `elems` zero: `set_size_internal` grows within `ssize` without
zeroing (VMArray.c:430-434, `if (n <= ssize) { body->elems = n; return; }`), because pop, shift and shrinking
zero what they give up [checked: 427-429, and record cfix-N.md section 5]. The adoption sites hand over buffers
whose tail was never written (`maybe_grow_result` reallocs without zeroing, normalize.c:31-37 [checked]; libuv's
buffer comes from `MVM_malloc`, asyncsocket.c:21 [checked]). So `nqp::setelems` (or a growth by
`bind_pos` past elems) inside `ssize` shows uninitialized heap bytes as elements. No out-of-bounds access: the
bytes are inside the allocation (once N1 is fixed; upstream's normalizecodes overstates ssize, which is N1's
heap overflow).

**How found.** Task 5 implementer (cfix-ledger.md Task 5 line "New bug seen, not fixed"); cfix-N.md section 5;
cfix-E.md section 1 ("Why the memset is needed") and section 5. Confirmed real by the Task 5 review.

**Reproducer** (record: cfix-E-raw/hand-unwritten-slot.nqp; outputs quoted in cfix-N.md section 5 and cfix-E.md):

```
my $t := nqp::newtype(nqp::null(), 'VMArray');
my $e := nqp::newtype(nqp::null(), 'P6int');
nqp::composetype($e, nqp::hash('integer', nqp::hash('bits', 32, 'unsigned', 1)));
nqp::composetype($t, nqp::hash('array', nqp::hash('type', $e)));
my $in := nqp::create($t); nqp::push_i($in, 101); nqp::push_i($in, 769); nqp::push_i($in, 97);
my $a := nqp::create($t);
nqp::normalizecodes($in, nqp::const::NORMALIZE_NFC, $a);
nqp::setelems($a, 3);
say("normalized 233 97, setelems 3: element 2 = " ~ nqp::atpos_i($a, 2));
```

- cfix-base: `element 2 = 1450128640` [record]; in this pass `element 2 = 3597082224` [ran]: the value varies.
- cfix-asan, cfix-N-asan, cfix-E-asan: `3200171710` (0xbebebebe, ASAN's fill of new blocks) [record].
- The expected value is 0.

**Reach from Raku.** The record says every Rakudo caller of normalizecodes passes a fresh output and Raku cannot
grow NFC/NFD objects (cfix-N.md sections 1 and 5) [record]. For socket and process reads the result is a Buf the
user holds; `Buf.reallocate` is `nqp::setelems(self, $elements)` (src/core.c/Buf.rakumod:1343 in the port's
rakudo checkout, not in upstream c6d6fc3c6b) [checked], so a received Buf grown by `reallocate` within its libuv
capacity would show uninitialized bytes. Not run.

**Zig port.** Yes. The adoption sites are the same C in the port (normalize.c 52-56, 90, 207 [checked: grep];
the io files are unchanged against origin/main except procops.c's O fix). The Zig growth within ssize does not
zero: storage.zig:130-131 `if (n <= ssize) { body.elems = n; return; }` [checked].

**Fix sketch.** Two places, one choice:
- zero the tail `[elems, ssize)` at each adoption site (five sites; the libuv buffer can be large, suggested
  size 64 KiB, so this costs a memset per read), or
- zero `[elems, n)` in `set_size_internal` when it grows within ssize (one place; costs a memset on every growth
  within ssize, e.g. every push into spare room, unless restricted to the path that skips the realloc).
A third option is to have the adopting sites shrink `ssize` to `elems` (or realloc to it). Choose by cost. E's fix
(#2084) already zeroes the bytes it adds itself.

## OB5. MVMHash deserialize holds `key` across read_ref

Status 2026-11-24: fixed in the port (C fd8f245f5, shared C), by reading only, see ob-fixes.md "Shared C"
("OB5 and OB10 by reading"). `root` and the body pointers stay unrooted: OB24.

**Location** [checked: `git show origin/main:src/6model/reprs/MVMHash.c | sed -n 175,203p`]:
src/6model/reprs/MVMHash.c, `deserialize`, lines 194-200.

```c
            MVMString *key = MVM_serialization_read_str(tc, reader);
            if (!MVM_str_hash_key_is_valid(tc, key)) {
                MVM_str_hash_key_throw_invalid(tc, key);
            }
            MVMObject *value = MVM_serialization_read_ref(tc, reader);
            MVMHashEntry *entry = MVM_str_hash_insert_nocheck(tc, hashtable, key);
            MVM_ASSIGN_REF(tc, &(root->header), entry->value, value);
```

**What goes wrong.** This is the shape #2086 fixed in serialization.c's `read_hash_str_var`
(serialization.c:1827-1849 at origin/main [checked]): `key` is a C local across `MVM_serialization_read_ref`,
then inserted. The argument for why that matters is cfix-D.md section 1 steps 3-6 [record]: read_ref can block
on another SC's reentrant mutex; a collection can then run with this thread's work stolen, which marks the
thread's roots but not its C locals; `key` can be a nursery string (from a runtime string heap list) and move, so
the C local goes stale. I did not re-check those steps. `root` is also a C local here, but it is the object being
deserialized, reachable from its SC, and allocated during deserialization; I did not check whether it is always
in gen2 (cfix-D.md step 2 argues gen2 allocation for objects created under read_ref).

**How found.** Task 5 review of area D (cfix-ledger.md Task 5 review line: "D: MVMHash.c:194-200 holds its key
across read_ref (seen, not fixed)"). Not in cfix-D.md itself.

**Reproducer.** None. It would need two threads deserializing SCs that reference each other, with a
nursery-resident key string and a collection timed while one thread is blocked in `demand_object`. cfix-D.md
section 3 says D1 itself was not reproduced either.

**Zig port.** The REPR code is the same C: port MVMHash.c 196 (`key`) and 200 (`read_ref`) [checked: grep];
the port only changed the hash build call to `MVM_str_hash_build_strategy`. Whether the port's Zig collector has
the same stolen-work path: src/zig/gc/orchestrate.zig defines a `stolen` status and `addWork(tc, stolen_tc)`
(lines 53, 161) [checked: grep], so probably yes; not traced.

**Fix sketch.** `MVMROOT(tc, key) { value = MVM_serialization_read_ref(tc, reader); }`, as #2086 does in
`read_hash_str_var`. Check `root` at the same time. No behaviour choice.

## OB6. at_pos default arm uses the register-kind name table

Status 2026-11-24: gone with area K (C ce6393516, Zig 75e171c31): no array of a kind without storage can
exist, so the arm is unreachable; see ob-fixes.md "K and M".

**Location** [checked: `sed -n 340,358p` of origin/main VMArray.c; `git show origin/main:src/core/interp.h |
sed -n 66,77p` and `139-168`]: VMArray.c, `MVM_VMArray_at_pos`, lines 355-356.

```c
        default:
            MVM_exception_throw_adhoc(tc, "MVMArray: Unhandled slot type, got '%s'", MVM_reg_get_debug_name(tc, repr_data->slot_type));
```

**What goes wrong.** `MVM_reg_get_debug_name` (interp.h:139-168) maps register kinds (`MVM_reg_int8` = 1 ...
`MVM_reg_uint64` = 20). The default arm is reached only for the six storage-less slot types 12-17
(`MVM_ARRAY_U4` .. `MVM_ARRAY_I1`, VMArray.h:57-62). 12-16 are no register kind ("unknown"); 17 is `MVM_reg_uint8`
("uint8"). Only the message is wrong.

**How found.** va-kind-differences.md row 12e ("report to the user"); va-differential.md section 4 (the
differential printed `'unknown'`, `'uint8'`); cfix-P.md section 6; cfix-B.md section 3 note.

**Reproducer** [ran on cfix-base, program written for this pass]:

```
sub int_type(int $bits, int $u) { my $t := nqp::newtype(nqp::null(), "P6int");
    nqp::composetype($t, nqp::hash("integer", nqp::hash("bits", $bits, "unsigned", $u))); $t }
for (4, 2, 1) -> $bits { for (1, 0) -> $u {
    my $t := nqp::newtype(nqp::null(), "VMArray"); my $a := nqp::create($t); nqp::push($a, nqp::hash());
    nqp::composetype($t, nqp::hash("array", nqp::hash("type", int_type($bits, $u))));
    my $r := "returned"; try { nqp::atpos_i($a, 0); CATCH { $r := "DIED " ~ nqp::getmessage($!) } };
    say("bits $bits unsigned $u: atpos_i: $r") } }
```

Output: `got 'unknown'` for bits 4/2/1 unsigned and bits 4/2 signed; `got 'uint8'` for bits 1 signed (I1 = 17).
(Run as one line with `nqp-m -e`.) The array is made by the first-compose route of OB11.

**Zig port.** Yes, on purpose: elements.zig:336-344 `unhandledAtPos` calls `c.MVM_reg_get_debug_name(tc,
slot_type)` [checked].

**Fix sketch.** Name the slot type (a small table "u4", "u2", "u1", "i4", "i2", "i1", as debugserver.c's
`write_vmarray_slot_type` already has at 2526-2531), or use the plain "MVMArray: Unhandled slot type" of the
other arms. Choice of wording only.

## OB7. A rejected push or bind_pos has already grown the array

Status 2026-11-24: fixed in the port (C 981c4a8f2, restructured by b87b79815; Zig 7ff607fd1), see ob-fixes.md
"Y and Q" and "Push follow-up".

**Location** [checked: `sed -n 478,500p` and `576-600p` of origin/main VMArray.c]:
VMArray.c, `MVM_VMArray_push` line 580 (growth) before the kind checks from 581; `MVM_VMArray_bind_pos` lines
490-491 (growth) before the kind checks from 497.

```c
    set_size_internal(tc, body, body->elems + 1, repr_data);   /* push, 580 */
    switch (repr_data->slot_type) {
        case MVM_ARRAY_OBJ:
            if (kind != MVM_reg_obj)
                MVM_exception_throw_adhoc(tc, "MVMArray: push expected object register");
```

**What goes wrong.** The register kind is checked after the growth. A rejected push leaves one more element (a
zero, NULL or VMNull-on-read slot). A rejected bind_pos at an index past the end leaves the array grown to
`index + 1`, which can be many slots, not one. No memory hazard: the new slots were zeroed by the growth.
The vmarray-stale-slots PR (#2078) fixed the same order in pop and unshift and disclosed this sibling in its
body (cfix-ledger.md Task 7) [record].

**How found.** va-differential.md section 4 ("A rejected push or bindpos has already grown the array");
cfix-baseline.md section 5; cfix-T.md section 6; cfix-ledger.md Task 7 final review.

**Reproducer** [ran on cfix-base, program written for this pass, one line with `nqp-m -e`]:

```
my $a := nqp::list(1, 2); my $r := "returned";
try { nqp::push_i($a, 7); CATCH { $r := "DIED " ~ nqp::getmessage($!) } };
say("push_i: $r; elems " ~ nqp::elems($a));
my $b := nqp::list(1, 2); $r := "returned";
try { nqp::bindpos_i($b, 5, 7); CATCH { $r := "DIED " ~ nqp::getmessage($!) } };
say("bindpos_i 5: $r; elems " ~ nqp::elems($b) ~ "; element 5 isnull " ~ nqp::isnull(nqp::atpos($b, 5)));
```

Output: `push_i: DIED MVMArray: push expected object register; elems 3` and
`bindpos_i 5: DIED MVMArray: bindpos expected object register; elems 6; element 5 isnull 1`.
Expected: elems 2 in both.

**Zig port.** Yes, on purpose: elements.zig:522-531 `push` calls `S.setSize(... body.elems +% 1 ...)` (526) before
the dispatch; `bindPos` (502-510) calls `bindIndex`, which grows at 167, before the dispatch [checked].

**Fix sketch.** Check the register kind against the slot type before growing (as #2078 does for pop and
unshift). Choice: whether a rejected bind_pos with an index past the end should still grow (no: the operation
failed). The JIT entry points (`vmarray_bind_pos_int64`, VMArray.c:1559-1582) grow too; they are only chosen for
a matching kind, so not affected (by reading, not checked in depth).

## OB8. write_buf grows to `offset + count` elements, count being bytes

Status 2026-11-24: fixed in the port (C 48fd69052, on #2080; Zig 1c80e9440), see ob-fixes.md "W, V and H".

**Location** [checked: `sed -n 988,1012p` of origin/main VMArray.c]: VMArray.c, `write_buf`, lines 1006-1007.

```c
    /* No need to account for start, set_size_internal will take care of that */
    if (elems * elem_size < offset * elem_size + count) {
        set_size_internal(tc, body, offset + count, repr_data);
```

**What goes wrong.** `offset` is in elements, `count` in bytes. For elements wider than one byte the array grows
to `offset + count` elements where `offset + ceil(count / elem_size)` would hold the write. This is not only an
over-allocation (the description in the plan's Outcome): `elems` is set to that count, so the caller sees extra
zero elements. It happens only when the write needs growth.

**How found.** Task 1 (cfix-baseline.md section 5); va-differential.md section 4 (`u16.buf.writeint.f12` grows
a 3-element array to 9); cfix-B.md section 6.

**Reproducer** [ran on cfix-base, programs written for this pass]:

nqp (one line with `nqp-m -e`):

```
my $e := nqp::newtype(nqp::null(), "P6int");
nqp::composetype($e, nqp::hash("integer", nqp::hash("bits", 16, "unsigned", 1)));
my $t := nqp::newtype(nqp::null(), "VMArray"); nqp::composetype($t, nqp::hash("array", nqp::hash("type", $e)));
my $a := nqp::create($t); nqp::push_i($a, 1); nqp::push_i($a, 2); nqp::push_i($a, 3);
nqp::writeint($a, 1, 0x0102030405060708, 13);          # flags 13: 8 bytes, little endian
# print elems and the elements
my $b := nqp::list_i(); nqp::writeint($b, 0, 7, 13);  # empty int64 array
```

Output: `elems 9: 1 1800 1286 772 258 0 0 0 0` (5 would hold the write) and `elems 8` for the int64 array
(1 would). Raku: `my $b = buf16.new(1,2,3); $b.write-uint64(1, 1); say $b.elems` prints `9` [ran, rakudo-m
of cfix-base].

**Zig port.** Yes, on purpose: elements.zig:844-845 grow with `S.setSize(tc, body, u(offset) +% count, ...)`
[checked]. The growth condition was rewritten by #2080 (B2), but the target size is the same.

**Fix sketch.** Grow to `offset + (count + elem_size - 1) / elem_size` (with the #2077/#2080 overflow rules
kept). Behaviour choice: this changes `elems` after a write into a wide Buf, which Raku code could observe;
whether any code relies on the old count was not searched. Note that with a rounded-up count the spare bytes of
the last element must be zero (they are, since growth zeroes, except for OB4's adopted buffers).

## OB9. normalizecodes of empty input leaves the output untouched

Status 2026-11-24: fixed in the port (C a8bfc11fd, on #2083, shared C), see ob-fixes.md "Shared C".

**Location** [checked: `git show origin/main:src/strings/normalize.c | sed -n 38,57p`]:
strings/normalize.c, `MVM_unicode_normalize_codepoints`, lines 52-53.

```c
    input_codes = ((MVMArray *)in)->body.elems;
    if (input_codes == 0)
        return;
```

**What goes wrong.** The output keeps whatever it held. `MVM_unicode_string_to_codepoints` (strtocodes) of an
empty string replaces its output with an empty result (normalize.c:199-203) [checked]. Every Rakudo caller passes
a fresh output, so it shows only from nqp [record: cfix-N.md section 5].

**How found.** Task 5 implementer, cfix-N.md section 5; cfix-N.md section 2 records
`normalizecodes of empty input into 10 20 30: elems 3: 10 20 30` from N-adopt-state.nqp.

**Reproducer** [ran on cfix-base, program written for this pass, one line with `nqp-m -e`]:

```
my $t := nqp::newtype(nqp::null(), "VMArray"); my $e := nqp::newtype(nqp::null(), "P6int");
nqp::composetype($e, nqp::hash("integer", nqp::hash("bits", 32, "unsigned", 1)));
nqp::composetype($t, nqp::hash("array", nqp::hash("type", $e)));
my $in := nqp::create($t); my $out := nqp::create($t);
nqp::push_i($out, 10); nqp::push_i($out, 20); nqp::push_i($out, 30);
nqp::normalizecodes($in, nqp::const::NORMALIZE_NFC, $out);
say("elems " ~ nqp::elems($out) ~ ": " ~ nqp::atpos_i($out, 0) ~ " " ~ nqp::atpos_i($out, 1) ~ " " ~ nqp::atpos_i($out, 2));
my $o2 := nqp::create($t); nqp::push_i($o2, 10); nqp::strtocodes("", nqp::const::NORMALIZE_NFC, $o2);
say("strtocodes of empty: elems " ~ nqp::elems($o2));
```

Output: `elems 3: 10 20 30` and `strtocodes of empty: elems 0`.

**Zig port.** Yes: the port's normalize.c has the same early return at 52-53 [checked].

**Fix sketch.** Set the output's elems to 0 (keep or free its slots; with the #2083 rule, freeing first and
adopting an empty result is consistent with the non-empty path). Choice: whether normalizecodes replaces or
appends; the non-empty path replaces, so empty input should give an empty output.

## OB10. nqp::encode leaks the encoded buffer when the resize throws

Status 2026-11-24: fixed in the port (C 2c7d1dfb9, on #2084, shared C), by reading only, see ob-fixes.md
"Shared C". The commit message does not name #2084; the PR text must (ob-fixes.md "Commits by bug id").

**Location** [checked: `git show origin/main:src/strings/ops.c | sed -n 1871,1921p`]:
strings/ops.c, `MVM_string_encode_to_buf_config`, lines 1907-1912 (append branch).

```c
    if (((MVMArray *)buf)->body.slots.any) {
        MVMuint32 prev_elems = ((MVMArray *)buf)->body.elems;
        MVM_repr_pos_set_elems(tc, buf, ((MVMArray *)buf)->body.elems + output_size / elem_size);
        memmove(((MVMArray *)buf)->body.slots.i8 + prev_elems, (MVMint8 *)encoded, output_size);
        MVM_free(encoded);
    }
```

**What goes wrong.** `encoded` is a malloc'd buffer held in a C local. If `MVM_repr_pos_set_elems` throws, the
free is skipped and the buffer leaks. The throws set_size_internal can raise for an integer kind are the size
limit "Unable to allocate an array of N elements" (VMArray.c:451-460) and, after #2077, the wrap check; an
allocation failure panics instead. So this needs an array whose new size exceeds the limit (2**60 elements of 8
bytes, more for narrower kinds), which an existing array cannot practically have. Reachability is therefore
doubtful; I found no other throw on that path (not exhaustively checked; `enter_single_user` throws only with
`MVM_ARRAY_CONC_DEBUG`).

**How found.** Task 5 implementer, cfix-E.md section 5 ("This was so before as well; not changed").

**Reproducer.** None. It would need a target near the element limit, or a REPR whose set_elems throws for another
reason (VMArray only reaches here).

**Zig port.** The same C: port ops.c:1912 (`MVM_repr_pos_set_elems`) before 1919 (`MVM_free(encoded)`), after the
E fix [checked]. The resize itself is Zig (storage.zig:grow), which throws the same messages.

**Fix sketch.** Free `encoded` on the exception path: compute and check the new size before the resize, or wrap
with the exception-handler mechanism MoarVM uses elsewhere for temporary C buffers (e.g. a frame-cleanup /
`MVM_tc_set_ex_release_mem` style hook; whether that exists at origin/main was not checked). Low priority.

## OB11. Recompose gap: a first compose of a type that already has instances

Note 2026-12-07 (Task 7 of the ported-bugs interlude, after the hand-back): the refusal's text below is now `MVMArray: Type <name> is already in use and cannot be composed with another element kind`, by the owner's word (C `ef863ae07`, Zig `c0110e231`; `pb-evidence.md` section 16); nothing else about the fix changed.

Status 2026-12-07: **fixed in the port** by area G of the ported-bugs interlude, in C and Zig (record
`pb-vmarray.md`). The owner's ruling settled the design question below (spec
`2026-12-06-ported-bugs-interlude-design.md`, decision 1 and "Amendments after task 1", 1 and 2): the type
knows that it has been used by the byte `type_has_been_used` of its STable, set by the array's own
`allocate`, where a fast allocation of the type is emitted (the `create` arm of the REPR's `spesh`; one line
in `src/spesh/args.c` for the slurpy array) and when the type's REPR data is read from a file (C `74d00ce0b`,
Zig `012df1b62`). `compose` refuses a first compose of a type in use to a kind other than object, `MVMArray:
Type <name> already has instances and cannot be composed with another element kind` (`<anon>` for a type
without a debug name), after the refusal of an element type narrower than 8 bits and before anything is
stored (C `d437a4618`, Zig `ad11f6d74`). A first compose to an object array, and any first compose of a
type nothing has used, are accepted as before. The deserializer's direct allocations of `BOOTArray`,
`BOOTIntArray` and `BOOTStrArray` skip the byte and stay right (`pb-vmarray.md` 2.2). Reproduction:
`ob-repro/PB-G-vmarray-compose.nqp`, "BUG in 5 of 9 checks" on the start builds and "fixed (9 checks)" at
the tip, C and Zig; `PB-G-fast-emission.nqp` for the two emission sites. The native case that "Uncertain"
below says was not run was run on the start builds by PB-G's checks 1a, 1d and 1e (the compose is accepted;
the array's object slots are then refused to an object read, "atpos I8 expected int register"). Known
limit: the byte is not atomic, so the windows of OB37 apply to it. Not upstream: the C fix is on the port's
branch only.

Status 2026-11-24: not fixed: a design question for the maintainers (see Fix sketch). What remains: a first
compose of a type that already has instances, to `str` or to a native kind of 8 bits or more, reinterprets
their object slots (undefined; documented in docs/zig-build.md, "Fidelity to the C array"). A first compose to
4, 2 or 1 bits, and with it the storage-less states this entry describes, is gone with area K (ce6393516,
75e171c31).

**Location** [checked: `sed -n 1320,1333p` of origin/main VMArray.c; port VMArray.c `sed -n 1377,1405p`]:
origin/main has no check at all in `compose` (every recompose allowed). With #2081 (port VMArray.c:1395-1399):

```c
            if (repr_data->elem_type && (kind.slot_type != repr_data->slot_type
                    || kind.elem_size != repr_data->elem_size))
                MVM_exception_throw_adhoc(tc,
                    "MVMArray: Type %s is already composed with another element kind",
                    MVM_6model_get_stable_debug_name(tc, st));
```

**What goes wrong.** #2081 refuses a kind change only once `elem_type` is set. A type made with `nqp::newtype`,
instantiated with `nqp::create`, filled, and only then composed for the first time is allowed any kind, and its
live arrays are reinterpreted: object slots read as strings (type confusion), as a storage-less kind (then
`writeint` and splices hit the B3/P2 states, which #2080/#2079 make throw), or as a narrower native kind (object
pointers read back as integer bits; the buffer is larger than needed, so no overrun). A type without an element
type is OBJ with 8-byte slots (type_object_for, VMArray.c:33-35 [checked]), and no kind is wider than 8 bytes, so
X1's overflow shape (a narrow buffer read as a wide kind) needs a second compose, which #2081 refuses. The REPR
cannot know whether instances exist (cfix-R.md section 1 ruling) [record].

**How found.** Task 4 review (cfix-ledger.md Task 4 review: "a type with live instances composed for the FIRST
time ... gives the same state"; "a str first-compose over live object slots is a type confusion without a
crash"); cfix-R.md section 1 "What this closes, and what it does not"; named in #2081's PR text.

**Reproducers** [record: cfix-repro/R-first-compose-gap.nqp and cfix-repro/B3-write-first-compose.nqp;
outputs cfix-R.md section 2 table]:

```
my $t := nqp::newtype(nqp::null(), 'VMArray');
my $a := nqp::create($t);
nqp::push($a, nqp::hash('a', 1));
nqp::composetype($t, nqp::hash('array', nqp::hash('type', str)));
say("composed to str with a live object array");
my $s := nqp::atpos_s($a, 0);
say("chars: " ~ nqp::chars($s));
```

Output on cfix-base, cfix-asan, cfix-R and cfix-R-asan: `composed to str with a live object array`, `chars: 0`
(an MVMHash read as an MVMString; no crash in that run). B3-write-first-compose.nqp (first compose to uint4 of a
type with a 3-element object array, then 8-byte writeints) ends in SEGV on address 0 under ASAN on cfix-R; with
#2080 the writes throw [record: cfix-R.md section 1; cfix-mirror.md section 5 says it is "fixed" on the port].
The OB6 reproducer above also uses this route [ran].

**Zig port.** Yes: serial.zig:271-291 `compose` has the same `elem_type != null` condition (286) and its doc
comment names the gap (268-270) [checked].

**Fix sketch** (open design question for the maintainers, per the cfix-ledger Task 4 ruling):
- refuse a first compose with a non-object kind when the type has been instantiated: needs an "instantiated"
  flag on the STable or REPR data, set by `allocate`; but allocation of arrays does not always go through the
  REPR (cfix-ledger.md Task 4 re-review: `MVM_gc_allocate_object`, spesh `sp_fastcreate`, deopt bypass it), so
  every such path would need the flag;
- or refuse any compose with a kind other than OBJ unless it is the first thing done to the type (same flag);
- or accept the gap and document that composing after instantiation is undefined.
Also the str case: a STR array whose slots hold non-string objects; any rule that stops OBJ -> STR with live
elements closes it.

**Uncertain.** The statement that a first compose from OBJ cannot overflow (all kinds at most 8 bytes) is my
reading of spec_to_repr_data (VMArray.c:1224-1319, element sizes 8, 4, 2, 1, 0); not run for every kind. The
native case (a first compose to an integer kind over live object slots) was not run either.

## OB12. #2081's message has a double space for a type without a debug name

Status 2026-11-24: fixed in the port (C 02289298c, on #2081; Zig a1fa9aed7), see ob-fixes.md "K and M".

**Location** [checked]: port VMArray.c:1397-1399 (the #2081 hunk; not present at origin/main).
`MVM_6model_get_stable_debug_name` returns `""` when there is no debug name (origin/main src/6model/6model.h:
692-694 [checked]), so the format "Type %s is" gives "Type  is".

**How found.** Seen in cfix-R.md section 2 table notes ("these test types have none, hence `Type  is`"); listed
at Task 7 final review (cfix-ledger.md Task 7). Left as is in the PR.

**Reproducer** [ran on cfix-R, program written for this pass, one line with `nqp-m -e`]:

```
my $t := nqp::newtype(nqp::null(), "VMArray");
nqp::composetype($t, nqp::hash("array", nqp::hash("type", int)));
my $r := "returned";
try { nqp::composetype($t, nqp::hash("array", nqp::hash("type", str))); CATCH { $r := "DIED [" ~ nqp::getmessage($!) ~ "]" } };
say($r);
```

Output: `DIED [MVMArray: Type  is already composed with another element kind]`.

**Zig port.** Yes: serial.zig:287, same format and the same C helper [checked].

**Fix sketch.** Use `MVM_6model_get_debug_name`-style fallback text (e.g. "<anon>"), or drop the name when
empty ("MVMArray: Type is already composed ..."), or quote it. Wording choice only. If changed, change it in
the #2081 branch so C and Zig keep the same text (the port's differential compares messages).

## OB13. Intermittent segfault in full cleanup (`blocked.nqp --stress`)

Status 2026-11-24: not in this campaign.

Status 2026-12-04: still undiagnosed, suspects narrowed. The sentence below that it was "never run on
upstream" is out of date: on 2026-12-01/02 the same programs ran on upstream C (prt-record.md, stage 4).
Upstream main itself fails `blocked.nqp` (171 of 300 on a default build, 300 of 300 on a stress build), and
upstream's fix (#2071 + #2073 + #2074) was clean in 2,100 runs over nine cells, stress builds included. The
port's C `src/gc/orchestrate.c` equals that fix except for three debug-only blocks (stage-a-2026-12-04.md,
section 3), and the port had the fix nine days before this crash was observed. Both crashing builds ran the
Zig collector. So a wrong C fix is ruled out; the suspects are the Zig orchestration, something else in the
Zig collector, or the debug-only blocks that a `-Dgc-debug=1` build compiles in. The control that separates
them, a `-Dzig-gc=false` stress build of the port, has still not been built. The record reads the crash as
a use-after-free; Zig's safe modes do not detect those, so a ReleaseSafe build is not the tool for it
(concepts brief `egm/p6int-mvmcode-port`, finding 1).

Status 2026-12-04, later (stage-c-2026-12-04.md): the control was built and run, 300 runs per program per
cell. Zig collector: 900 of 900 clean. C collector (`-Dzig-gc=false`): one SIGSEGV in 300 `blocked` runs,
with this entry's signature and the main thread in `MVM_gc_collect_free_gen2_unmarked` under
`MVM_gc_global_destruction`. So the Zig collector is not needed for the crash, the rate is now about 1 in
600 and not 2 %, and upstream's clean 300 runs cannot exclude that rate: "port only" is not established.
The stage ended by its stop rule; the entry stays open.

Status 2026-12-06 (`ob13-raw/pure-gcc-2026-12-06/`): **reproduced on upstream C with no Zig involved.** The
tree is `gcx-2074` of `prt-record.md`: upstream PR #2074 (MoarVM 52682bc4e) built by `Configure.pl --cc=gcc
--debug=3` (gcc 16.2.1) with the stress headers (512 KiB nursery, `MVM_GC_DEBUG 1`); the program is
`blocked.nqp` with the stress loops, the same file as the port's `cleanup.sh --stress` makes (compared with
`cmp`); runs are serial, one process at a time, load 0.1 to 0.2.

- Count run, core dumps off: 3,000 runs, 2 SIGSEGV (runs 1226 and 1714), each after `main returning`.
- Core run, core dumps on, stopping at the first failure: SIGSEGV at run 3,752, after `main returning`.
- Together 3 in 6,752, about 1 in 2,250. With the 600 clean stress runs of 2026-12-01 on this tree and on
  #2073's: 3 in 7,352.
- The core (`core-backtrace.txt`) has this entry's signature: the crashing thread is not the main one, at an
  unmapped address called from `MVM_interp_run` under `start_thread`; the main thread is in
  `MVM_gc_collect_free_gen2_unmarked` under `MVM_gc_global_destruction`, called from
  `MVM_vm_destroy_instance` (at that moment inside `MVM_free`, in mimalloc).

So OB13 is not specific to the port, to Zig as the compiler, or to the Zig collector: it is a defect of
upstream's global destruction that #2073 and #2074 make rare and do not close. The rates seen (the port's C
collector 2 in 400, its Zig collector 0 in 400 since 2026-12-04, upstream 3 in 7,352) are too small to be
told apart; nothing here says the port's rate is higher or lower. `prt-record.md` reports #2074 clean in
2,100 runs over nine cells; that count stands, and it could not exclude a rate of 1 in 2,000. Not done:
finding which of the two ways out of the wait in `MVM_gc_global_destruction` the failing runs take
(stage-c-2026-12-04.md, "Where it points"), and any change to the PR's description.

**Count of 2026-12-07** [record: pb-evidence.md section 10]: at the tip of the ported-bugs interlude
(`2b8dab957`), `blocked.nqp --stress`: the default build 1 in 200 (run 93 of the first hundred), the build
with the C REPRs 0 in 200; over the three programs 1 in 600 and 0 in 600. The core has this entry's
signature, with the main thread in `MVM_jit_code_destroy` (`munmap`) under `MVM_gc_global_destruction` and
the other thread at an address in no module, called from `MVM_interp_run`. Counted, not chased.

**Location.** Unknown. Crash during `--full-cleanup` global destruction, in a background thread.

**What was observed** [record: va-cleanup.md; va-ledger.md Task 8; campaign 8 plan Outcome item 7]:
`tools/bench/gc/cleanup/blocked.nqp` starts an app-lifetime thread that loops on `nqp::sleep(0.001)` and
allocates between sleeps; the main thread sleeps 0.2 s and prints `main returning`. Run as
`<P>/bin/moar --full-cleanup ... nqp.moarvm blocked.nqp` with `cleanup.sh --stress` on the stress prefixes
(`-Dgc-debug=1 -Dnursery-size=524288`). About 2 % of runs die of SIGSEGV after `main returning`: pooled,
va-c-stress 2/120 and va-n-stress 3/120. The cores show the crashing (non-main) thread at an unmapped address,
called from libmoar at `MVM_interp_run+0x16aa0` from `MVM_interp_run+0x102` (nearest exported symbols, stripped
builds), at the same offsets on both builds. The record's reading: the background thread still runs interpreted
code while global destruction frees what it runs. Base (non-stress) prefixes: 120/120 clean.

Important for "C and Zig builds": va-c-stress is the port with C REPRs (`-Dzig-reprs=false`) but still the
port's Zig collector; neither side is unmodified upstream. It was never run on upstream MoarVM or with the C
collector (`-Dzig-gc=false` was not built, cfix-mirror.md section 6 / plan Outcome). So it is not shown to be an
upstream bug.

Small record discrepancy found in this pass: va-cleanup.md says the stress variant "allocates 4,000 hashes
between sleeps"; cleanup.sh's `--stress` rewrites `$j < 10` to `$j < 200` (tools/bench/gc/cleanup.sh:52-54)
[checked], and blocked.nqp's inner loop is `$j < 10` (blocked.nqp:8) [checked], so it is 200 hashes.

**How found.** Campaign 8 Task 8 gate (cleanup.sh --stress); ruled outside the array and not diagnosed.

**Reproducer.** `tools/bench/gc/cleanup.sh --prefix=/tmp/claude-1000/va-n-stress --runs=20 --stress` (needs
many runs; about 2 % failure rate). Not run in this pass.

**Zig port.** Seen on the port (both REPR settings). Unknown whether upstream has it.

**Next steps** (from the plan Outcome item 7): more runs per side; the same runs on a campaign-7 build and on
upstream with `--full-cleanup`; a diagnosis on unstripped `-syms` builds (va-c-syms and va-n-syms exist under
/tmp/claude-1000, not checked what they contain). A fix would have to define what full cleanup does with
app-lifetime threads that are still running (wait, stop at a safepoint, or skip freeing what they use).

## OB14. ReleaseSafe: VM-booting unit tests abort with "cast causes pointer to be null"

Status 2026-11-24: not in this campaign.

Status 2026-12-04: **located, not fixed** (stage-a-2026-12-04.md, section 1). Still present at the rebased
tip b3c4b390b: 140 aborts (shim-test 7, hash-str-test 31, gc-test 48 and 1 failure that is the same abort in
a forked child, repr-test 54). With `-Dstrip=false` every one has the same first frame,
`src/zig/gc/allocation.zig:167`, where `allocateStableExport` passes C's `how` (NULL during bootstrap:
bootstrap.c:19, 291, 298) to `allocateStable(..., how: Object)`, a parameter that cannot be null. It is the
first STable the VM allocates, so no VM-booting test has ever got past it in a safe mode, and what lies
behind it is unknown. The same panic at the same line happens in Debug, so it does not depend on LTO. The
missing stack trace was the default stripping of non-debug builds. The fix is an audit of the exported
functions' parameters against their C callers, of which this is the first case.

Status 2026-12-04, later: **fixed on branch `zig-safe-build`** (5c4630829; stage-b-2026-12-04.md), not
merged. `how` is optional. Behind it there was one more panic, in test code (odd integers stored as
pointers, bb1868738). With both fixed the safe build passes the unit tests, builds nqp and Rakudo, passes
nqp's suite and Rakudo's (bar OB15a) and the array differential, with no further panic. The exported
functions' C callers were not audited one by one; the evidence is those runs.

**What was observed** [record: va-ledger.md Task 5 "OBSERVATION for the user"; ngc-ledger.md Task 4 note; campaign
8 plan Outcome item 4; va-final-review.md minor 7 and "Declined to judge"]: `zig build unit-test
-Doptimize=ReleaseSafe` aborts every test that boots a VM with "panic: cast causes pointer to be null"
(shim-test 7 crashes, hash-str-test 31, repr-test 1 at that time). The reading in the record: some Zig code on the
VM boot path casts a null C pointer to a non-optional pointer; ReleaseFast hides it. Pre-existing since at least
campaign 6 (ngc-ledger.md). The tests that do not boot a VM pass under ReleaseSafe.

The description given for this file ("ReleaseSafe build aborts at boot") is wider than the record: the record
is about the unit tests under `zig build unit-test -Doptimize=ReleaseSafe`; no record says a full ReleaseSafe
`moar` was built and run.

**Location.** Unknown. The record does not name the cast. Not searched in this pass.

**Reproducer.** `zig build unit-test -Doptimize=ReleaseSafe` (raw output was W/task-5-safe.out in campaign 8's
work directory; not located in this pass). Not run (no builds allowed).

**Zig port.** Port only (Zig code). Whether it still happens at the tip 0d4149a90 is not known.

**Why it matters** (va-final-review.md minor 7): the Zig array has never run with runtime safety on a booted VM;
fixing the cast and running the differential against a ReleaseSafe build is the cheapest strong check left.

**Fix sketch.** Find the cast (a ReleaseSafe test run gives a stack trace), make the pointer optional and handle
NULL as the C does. No behaviour choice expected.

## OB15. Port-only notes

### OB15a. t/04-nativecall/02-simple-args.t tests 17-18

Status 2026-11-24: not in this campaign (still the only Rakudo `make test` failure on ob-c and ob-n).

Status 2026-12-04: **explained; not a defect of the port's Zig code.** The two tests are `TakeUint8(0xFE)`
and `TakeUint16(0xFFFE)` (the callee sees 0, the test expects 10 and 11). The test file skips them when
`$*VM.config<cc>` contains "clang" and the nativecall backend is dyncall (rakudo/rakudo#2124, a known
failure of that combination). The port compiles its C with `zig cc`, which is clang, and reports
`cc=zig cc`, so the skip does not apply. Control: upstream main built with clang and dyncall
(`.superpowers/prt-work/t/main-clang`), the same test with the skip condition replaced by `False`, fails
tests 17 and 18 with the same "expected 10, got 0" and "expected 11, got 0". Since 2026-12-02 the failure
was also known to follow the port's MoarVM and not its nqp or rakudo (rebase-2026-12-02.md: upstream nqp and
Rakudo on the port's MoarVM fail it). Open choice for the owner: let the port's reported `cc` value contain
"clang" (the skip then applies, as on upstream's clang builds), build with libffi, or leave the failure
standing as the documented one.

[record: cfix-baseline.md section 6; cfix-mirror.md section 5; va-suites.md section 2] Fails (Wstat 512, subtests
17-18) on every port prefix since campaign 4, C and Zig REPRs alike; passes on cfix-base. The two runs differ in
more than MoarVM: cfix-base used upstream nqp 305ff2f77 and upstream rakudo c6d6fc3c6b; the port runs used the
checkout's nqp (41e7210ba) and rakudo (042608fb82, branch zig-build-spec per cfix-baseline.md). So the cause may be
in the port's MoarVM, its nqp, or its rakudo. Not investigated. Next step: run the test with upstream rakudo
against the port's libmoar, or the port's rakudo against upstream MoarVM (bytecode compatibility permitting).

### OB15b. The Perl build path was never exercised

Status 2026-11-24: not in this campaign.

[record: va-ledger.md Task 1 ruling; va-final-review.md minor 8] The three-line Configure.pl change for the Zig
REPR section was accepted without a Perl (Configure.pl + make) build. The record calls the risk low (it mirrors
the `zig-gc` change). Next step: one Configure.pl build of the port and its `make test`.

### OB15c. No AddressSanitizer build of the port

Status 2026-11-24: not in this campaign.

Status 2026-12-08: **the build exists for the port's C** ("the other known bugs", spec Task 7, first item;
record `kb-asan.md`). `zig build -Dasan=true` (MoarVM `69e71d642`) compiles every C file of libmoar, of the
bundled libraries and of `moar` with `-fsanitize=address`, turns mimalloc off and links the system clang's
shared runtime: Zig 0.17.1 instruments C and ships no AddressSanitizer runtime (`zig cc -fsanitize=address`
ends with undefined `__asan_*` symbols) [ran]. Without the option the build is byte-identical [ran]. Two
prefixes are kept, `kba-c4` (`-Dzig-reprs=false`) and `kba-zz` (the default REPRs; nqp and Rakudo are
installed in it, built against it, so its runners start under the runtime).

- What it showed [ran]: of the 35 rows of `ob-repro/KB2-repossession/` it reports 15 on both builds, among
  them the row that ends with exit 0 on the ordinary builds and is a heap overflow (review finding M4 of
  Task 1: `allocate_replaced_body` writes 48 bytes into a block of 32), and the reads of freed REPR data of
  OB38 and OB47 with the line that freed it (`deserialize_stable`, serialization.c 2537). OB23 on `kba-c4`
  is the report upstream's build gave (`WRITE of size 9007199254740993` under `zero_slots`).
- The suites [ran]: nqp's build and `make test` and Rakudo's build and `make test` against `kba-zz` give
  the ordinary builds' verdict lists (Rakudo's one failing file is OB15a's) and the runtime wrote no
  report. The two `make test` with the `kba-c4` library: nqp the same; Rakudo one more failing file, with
  a report, which is the new entry OB56. A trial with leak detection on gave OB57.
- **What stays open under this entry: the Zig side.** The Zig code's own loads and stores are not
  instrumented (OB23 on `kba-zz` is a segmentation fault in zig's `memset`, not a report of the write), nor
  is anything inside the collector's own blocks (OB52's read past an object's body is not reported on either
  build). Valgrind, the instrument for that, does not start on the development machine: the installed
  glibc's dynamic linker is stripped and the configured debuginfod server answers 404 for its build id
  (`kb-asan.md` section 10; installing the matching `glibc-debug` package is the owner's).

Status 2026-12-08, later: **the Zig side has an instrument** (the owner: "Use docker for valgrind, as
before"). Valgrind 3.22 runs the port in a container (podman, Ubuntu 24.04 with glibc's debug symbols):
record `kb-valgrind.md`, scripts `kb-valgrind-raw/` (`kbv-build.sh` builds a commit in the container from a
`git archive` export, `kbv-nqp.sh` builds nqp and Rakudo there, `kbv-run.sh` runs a command under
valgrind). The build is the default one with `-Dmimalloc=false -Dstrip=false` (REPRs in Zig: `kbv-zz`; in
C: `kbv-c4`); stacks name file and line in C and Zig, the JIT's frames show as `???`. [ran]

- It sees what AddressSanitizer does not: the Zig code's own loads and stores (four rows of
  `KB2-repossession` whose bad access is in the Zig P6int, both settings: 8 cells that `kba-zz` misses) and
  OB23's wild `memset` inside the Zig VMArray, named at its first word (it needs
  `MVM_SPESH_BLOCKING=1`: under valgrind the specialiser's thread is otherwise too late). On the 288 runs
  of `KB2-repossession` at the unfixed tip it reports everything AddressSanitizer reports.
- nqp's suite passes under it on both REPR selections, with and without the blocking specialiser, without
  a report; Rakudo builds and starts under it, and `t/04-nativecall` plus
  `t/02-rakudo/26-channel-closed-promise-race.t` give the ordinary build's verdicts (OB15a only), no
  report. The rest of Rakudo's `make test` and the spectest were not run under it.
- One kind of noise, suppressed by `kbv.supp` and entered as OB60: a `realloc` of 0 bytes in the
  specialiser's `merge_graph`.
- **Still open for both instruments:** memory inside MoarVM's own blocks (the nursery and generation 2's
  pages are one block each to them; `src/memdebug.h`'s mempool macros are empty and unused), so OB52's row
  stays silent. Valgrind runs one thread at a time and costs 40 to 70 times the time: it is not the
  instrument for races (OB56) or for the whole spectest. The exit status after a report is 99, except
  when a wild write breaks valgrind's own heap (OB23: exit 1, no summary).

[record: cfix-mirror.md section 6; plan Outcome "Not run: ASAN"] The reproducers' ASAN halves were not run on the
port. Several cfix bugs show only under ASAN on glibc (S1, the B and P overruns). The Zig side has
`moar.nullDeref` checks and forked-child tests instead (va-kind-differences.md section 3). An ASAN-instrumented C
side of the port (zig cc supports `-fsanitize=address`; not checked how the build would enable it) would close
this.

### OB15d. Storage-less kinds: NULL slots in Zig, `malloc(0)` in C

Status 2026-11-24: gone with area K (ce6393516, 75e171c31): no array of a kind without storage can exist, so
the difference cannot be observed; see ob-fixes.md "K and M".

[checked: storage.zig:188-199, `if (len > 0) { ... }` around the allocator calls; storage.zig:56-58 `alloc`
returns null for 0 bytes; serial.zig:222-228 doc] Where the C passes 0 bytes to malloc or realloc (growth of a
kind without storage before zero_slots throws; copy_to and deserialize with elems > 0), the Zig array does not
call the allocator and keeps `slots` NULL (or its old value). Documented as the one deliberate difference
(va-kind-differences.md section 3, "The one deliberate difference"; cfix-ledger.md Task 6 ruling and Task 7
wider reason). Observable only through `MVM_nativecall_unmarshal_vmarray`, which passes `slots + start * 0`
to native code (NULL in Zig, a non-NULL zero-byte block in C) [record]. After #2079/#2080 every operation that
could read those slots throws first [record: cfix-ledger.md Task 6 ruling]. Fix choice: allocate as C does
(simple, but asks the allocator for 0 bytes, against the port's allocator rule), or leave documented.

## OB16. write_buf and read_buf accept the num kinds; the message says "integer type" (added)

Status 2026-11-24: fixed in the port, message only (C 48fd69052, Zig 1c80e9440), see ob-fixes.md "W, V and H".

**Where found.** va-kind-differences.md rows 24 and 25 ("report to the user (nums accepted, message says
integer)"); va-differential.md section 4. Not in the plan's Outcome list.

**Location** [checked: `sed -n 988,1024p` of origin/main VMArray.c]: `write_buf` 995-997, `read_buf` 1022-1024.

```c
    if (repr_data->slot_type < MVM_ARRAY_I64) {
        MVM_exception_throw_adhoc(tc, "MVMArray: write_buf requires an integer type");
    }
```

**What goes wrong.** The gate refuses only OBJ (0) and STR (1). N64 (6), N32 (7) and the six storage-less kinds
pass (VMArray.h:45-62) [checked]. `writeint`/`readint` on a num array therefore copy raw bytes. That is
memory-safe and may even be useful, but the message claims an integer type is required. (The storage-less kinds
are refused since #2080.)

**Reproducer** [ran on cfix-base, one line with `nqp-m -e`]:

```
my $n := nqp::list_n(1.5); nqp::writeint($n, 0, 4607182418800017408, 13);
say("num array after writeint: " ~ nqp::atpos_n($n, 0) ~ ", readint " ~ nqp::readint($n, 0, 13));
my $o := nqp::list(1); my $r := "returned";
try { nqp::writeint($o, 0, 1, 13); CATCH { $r := "DIED " ~ nqp::getmessage($!) } }; say("obj array: $r");
```

Output: `num array after writeint: 1, readint 4607182418800017408` and
`obj array: DIED MVMArray: write_buf requires an integer type`.

**Zig port.** Yes: elements.zig:840-841 (writeBuf, plus `elem_size == 0` from #2080) and 871 (readBuf) [checked].

**Fix sketch.** Decide the intent: either nums are allowed (change the message to "requires a native numeric
array" or similar) or they are not (gate on the integer kinds only, which would break any code that writes bytes
into a num buffer; not searched). Raku's `Blob.write-num*` work on Buf (uint8) and are not affected either way
(not checked in Rakudo).

## OB17. Storage-less kinds are misreported (added)

Status 2026-11-24: gone with area K (ce6393516, 75e171c31), see ob-fixes.md "K and M".

**Where found.** va-kind-differences.md row 28 ("the six reported as reference arrays"; va-differential.md
section 4) and section 3's debugger row. Not in the plan's Outcome list.

**Location** [checked]:
- VMArray.c `get_elem_storage_spec`, default arm 1185-1189: OBJ and the six get `MVM_STORAGE_SPEC_REFERENCE`,
  `BP_NONE`, `can_box = 0`.
- src/debug/debugserver.c `write_vmarray_slot_kind` 2535-2559: U4..I1 reported as "int" with `MVM_reg_int64`
  (2550-2556); `write_vmarray_slot_type` names them "u4".."i1" (2526-2531).

**What goes wrong.** Code that asks an array type for its element storage spec is told that a uint4 array holds
references. The debugger then reads such an array's elements with `at_pos` as int64, which throws (OB6's
message) [record: va-kind-differences.md section 3]. `bits` and `align` are 0 for every kind [checked: 1152-1153],
so the spec never states the element width.

**Reproducer.** None recorded as a program; the differential printed the spec [record]. A reproducer would compose
a uint4 array type and print `nqp::...` the element storage spec (I did not find an nqp op that exposes
`get_elem_storage_spec` directly; not searched).

**Zig port.** Yes: elements.zig:436 `referenceSpec` for OBJ and the six [checked]; the debugger is shared C.

**Fix sketch.** Decide what a storage-less kind is (the six are declared but cannot hold elements at all; every
storing op throws). Options: report them as `INLINED` + `BP_INT` with `bits` 4/2/1 (and make them work), or refuse
composing an array with them (simplest; then OB6, OB17, OB18's second half and OB20 disappear). The second option
changes behaviour for any code that composes such arrays without using them; not searched.

## OB18. deserialize: unchecked allocation size, and storage-less kinds cannot be deserialized (added)

Status 2026-11-24: first half fixed in the port (C ec2ad02f7, Zig 63a911508), see ob-fixes.md "W, V and H";
second half gone with area K (ce6393516, 75e171c31: such a type is refused at deserialize_repr_data). The
limit is set_size_internal's (`>`), so a count of 2**63 one-byte elements still reaches the allocator and
aborts (`could not allocate 9223372036854775808 bytes`): ob-fixes.md "Decisions for the owner", item 1.

**Where found.** va-kind-differences.md row 34b ("no limit check"; "the six cannot be deserialized"), and
va-differential.md section 4 last bullet. The wrap below is my reading.

**Location** [checked: `sed -n 1364,1426p` of origin/main VMArray.c]:

```c
    body->elems = MVM_serialization_read_int(tc, reader);
    body->ssize = body->elems;
    if (body->ssize)
        body->slots.any = MVM_malloc(body->ssize * repr_data->elem_size);
```

**What goes wrong.**
- No limit check, and `ssize * elem_size` is a 64-bit product that wraps for `elems >= 2**61` (8-byte kinds).
  A wrapped small malloc is followed by a loop that stores `elems` elements (1375-1422), each read with a
  bounds-checked reader (`MVM_serialization_read_int` calls `assert_can_read`, serialization.c:1584-1594
  [checked]), so the loop stops with an exception at the end of the data, but only after writing past the small
  block: a heap overflow driven by serialized data. Without wrap, a huge count panics in malloc. Reachable with
  crafted data through `nqp::deserialize` (interp.c:2994) [checked that the op exists]; not run. Serialized data
  is normally produced by MoarVM itself, so this matters for untrusted bytecode or blobs only.
- For a storage-less kind, `elems > 0` gives `MVM_malloc(0)` with `ssize = elems`, then the default arm throws
  (1423-1424); `elems == 0` throws too. An array of such a type serializes (empty) and then cannot be
  deserialized (va-differential.md section 4) [record].

**Reproducer.** None. The first needs a hand-made serialization blob with a large element count; the second a
serialized storage-less array (both would use `nqp::serialize`/`nqp::deserialize`).

**Zig port.** Yes: serial.zig:222-228 (`body.ssize = body.elems; ... S.alloc(body.ssize, elem_size)`), and
storage.zig:57 `const len = n_slots *% elem_size;` wraps on purpose ("a deserialized count is not checked
against any limit", storage.zig:52-55) [checked]. The Zig returns null for 0 bytes (OB15d).

**Fix sketch.** Apply set_size_internal's limit (and an overflow check on the product) before allocating; throw
the "Unable to allocate" exception or fail_deserialize. Decide what a storage-less kind should serialize to (see
OB17).

## OB19. Holes in OBJ arrays: NULL from pop/shift, VMNull from at_pos, generation-dependent copies (added)

Status 2026-11-24: fixed in the port for pop and shift (C bb0eda68f, Zig 922bbfb4d), see ob-fixes.md "W, V and
H".

**Where found.** va-kind-differences.md rows 12c, 18b, 22b, and section 4 ("Also new here, though not a crash:
the NULL-versus-VMNull holes of row 22b"). Kept as per-kind behaviour in campaign 8; listed here because the
record flags it for the user.

**Location** [checked: origin/main VMArray.c `sed -n`]: the at_pos OBJ arm turns a NULL slot into VMNull
(259-265: `value->o = found ? found : tc->instance->VMNull;`); `pop` returns the raw slot
`value->o = body->slots.o[slot];` (663); `copy_elements` (933-967) takes the memcpy path for OBJ only when the
target is not in gen2 (942 `d_needs_barrier = dest->header.flags2 & MVM_CF_SECOND_GEN`, 946), otherwise the
element path through at_pos/bind_pos (row 22b).

**What goes wrong.** A hole (made by setelems growth) reads as VMNull through at_pos but comes back as NULL from
pop/shift. Copying an OBJ array with holes keeps NULL holes into a nursery target and writes VMNull into a gen2
target, so the result of a splice or slice depends on the target's GC generation, and `serialize` then writes
`REFVAR_NULL` or `REFVAR_VM_NULL` [record: row 22b].

**Reproducer.** None as a standalone program; campaign 8's differential cases show it [record].

**Zig port.** Yes, on purpose: elements.zig readElem 220-235 maps NULL to VMNull only for at_pos, and its doc
says "pop and shift do not do this, row 18b" [checked]; the copy path follows the C's gen2 test (row 22b ruling)
[record].

**Fix sketch.** Decide one representation: either pop/shift also return VMNull for a NULL slot (cheap, matches
at_pos), and copy_elements' fast path is kept (holes stay NULL in storage, VMNull on every read), or holes are
filled with VMNull at growth (costly). The first makes reads consistent and leaves serialization's two forms;
check what `REFVAR_NULL` deserializes to.

## OB20. Growth of a storage-less kind stores realloc's result, then throws before ssize (added)

Status 2026-11-24: gone with area K (ce6393516, 75e171c31), see ob-fixes.md "K and M".

**Where found.** cfix-baseline.md section 5 ("set_size_internal for a kind without storage reallocs to 0 bytes,
stores the pointer and then dies in zero_slots before updating ssize"); va-kind-differences.md section 3.

**Location** [checked: `sed -n 462,476p` of origin/main VMArray.c]:

```c
    slots = (slots)
            ? MVM_realloc(slots, ssize * repr_data->elem_size)
            : MVM_malloc(ssize * repr_data->elem_size);
    body->slots.any = slots;
    zero_slots(tc, body, elems, ssize, repr_data->slot_type);   /* throws for the six */
    body->ssize = ssize;
```

**What goes wrong.** For elem_size 0 the allocation is 0 bytes. Under glibc and ASAN `realloc(p, 0)` frees `p` and
returns NULL; under mimalloc it returns a minimal block [record: cfix-baseline.md section 5]. The pointer is stored,
then zero_slots throws, so `ssize` and `elems` still describe the old storage. If the array had storage (the
first-compose route of OB11), it now has the old ssize over a freed or minimal buffer. #2080 (write_buf kind
check) and #2079 (splice) refuse the operations that would then use the slots [record: cfix-baseline.md section
5, cfix-ledger.md Task 4 review]; every other op throws on the kind. So no known memory unsafety remains after
those PRs; the state is still inconsistent (e.g. for gc_free, which frees `slots`, and nativecall unmarshal).

**Reproducer** [record: cfix-repro/B3-write-first-compose.nqp, see OB11]: upstream's second write "dies
'Unhandled slot type' after reallocating the slots to 0 bytes, the third writes through the pointer realloc left
(SIGSEGV on address 0 under AddressSanitizer)".

**Zig port.** No: storage.zig:190 skips the allocator for a 0-byte length and keeps `slots` (OB15d) [checked].

**Fix sketch.** Throw for a storage-less kind before allocating (check `elem_size == 0` at the top of the growth
path), or settle OB17 by refusing such kinds at compose.

## OB21. A splice at offset 0 removing every element leaves them in the slots (added 2026-11-24)

Status 2026-11-24: fixed in the port by area Z (C 591f3c20b, 963665442, eb98fd0ba; Zig 8223cc952, 8b1ff900c,
30ce0ba0a), see ob-fixes.md "Z, second mechanism", "OB21 (found in Task 5)" and "Z, fix round 1".

**Where found.** ob-fixes Task 5 (area Z), while listing which growth paths can expose non-zero slots
(ob-fixes.md "Which growth paths can expose non-zero slots"); the second route (through a reallocation) was
found by Task 5's review.

**Location** [checked in Task 7: `sed -n 1236,1252p` of VMArray.c at the branch tip d68a0ec8c;
`git show origin/main:src/6model/reprs/VMArray.c | sed -n 1060,1082p` and `sed -n 405,476p`]: VMArray.c,
`asplice`, the offset-0 adjustment, arm `if (n <= -(MVMint64)elems0)` (origin/main 1070-1075; tip 1240-1245):

```c
        if (n <= -(MVMint64)elems0) {
            elems0 = 0;
            count = 0;
            body->start = 0;
            body->elems = elems0;
        }
```

**What goes wrong.** The arm sets `start = 0, elems = 0` and leaves the removed elements in their slots.
Growth within the storage only set `elems` (origin/main set_size_internal, the `n <= ssize` branch:
`body->elems = n`, no zeroing), so a later setelems or bindpos past the end gave the removed elements back.
After a push and a shift (start 1), a growth past ssize moved the window to start 0 and reallocated, and
zeroed the new room only from the old ssize, so slots from the old window's end to the old ssize came back
too. For an object array those slots are pointers the collector no longer marks (it marks only the window),
so this is memory unsafety, not only a wrong result.

**Reproducers** [record: ob-fixes.md; ran in Task 7 on the four port prefixes and on cfix-base / cfix-asan,
outputs in ob-fixes-raw/gate-t7/]:
- `ob-repro/Z-splice-clear-setelems.nqp`: `splice($a, [], 0, 4)` on `11 22 33 44`, then `setelems 4`; and
  `splice($o, [], 0, 3)` on `a b c`, then `bindpos 2`.
- `ob-repro/Z-shift-realloc.nqp`: the same splice, a push and a shift, then setelems 20 / bindpos 19.

Outputs (Task 7):

| prefix | Z-splice-clear-setelems: int / obj | Z-shift-realloc: int / obj |
|---|---|---|
| cfix-base and cfix-asan (origin/main f112c3998) | `11 22 33 44` / `a b z` | `0 22 33 44 0 0 0 0` / `<null> b c <null>` |
| vf-c-base, vf-n-base [record: before-z, before-z-fix1] | the same | the same |
| ob-c, ob-n at the tip (after-t7) | `0 0 0 0` / `<null> <null> z` | `0 0 0 0 0 0 0 0` / `<null> <null> <null> <null>` |

ASAN reports nothing for either program on cfix-asan. The slots are inside the allocation, so the stale read
is not an out-of-bounds access. Upstream has the bug.

**Zig port.** Yes before the fix: elements.zig asplice has the same arm (`if (n <= @as(i64, 0) -% s(elems0))`,
tip line 765) [checked], and storage.zig setSize did not zero within ssize (OB4's entry).

**Fix (area Z).** Growth zeroes every slot it brings into the window, from the old window's end (taken at
entry), within the storage and after a reallocation; push and unshift, which write every slot they expose,
use an entry that does not zero. There is no separate clearing at the reset (controller's ruling in Task 5).

## OB22. P6opaque's slice hands its own P6opaque `dest` to the delegate's slice (added 2026-11-24)

Status 2026-11-24: not fixed: found by reading in ob-fixes Task 5, outside the campaign's areas; reproduced
in Task 7 (port prefixes and upstream).

**Where found.** ob-fixes Task 5 (third round), by reading (ob-fixes.md "Seen on the way (not verified, not
fixed; to be OB22)").

**Location** [checked in Task 7, the tip d68a0ec8c and `git show origin/main:<path>`, the same code in both]:
- src/core/interp.c `OP(slice)` (tip 5205-5214, origin/main 5196-): `dest = MVM_repr_alloc_init(tc,
  GET_REG(cur_op, 2).o)`, an instance of the *source's* type, then `REPR(src)->pos_funcs.slice(..., dest,
  ...)`. `MVM_repr_pos_slice` (reprconv.c 73-80, the JIT's path for `slice` through op_to_func) does the same.
- src/6model/reprs/P6opaque.c `oslice` (1502-1510 at both): finds the positional delegate `del` and calls
  `REPR(del)->pos_funcs.slice(tc, STABLE(del), del, OBJECT_BODY(del), dest, start, end)`, `dest` unchanged.
- VMArray.c `aslice` (tip 1094-1117, origin/main 969-): `d_body = (MVMArrayBody *)OBJECT_BODY(dest)` and
  `d_repr_data = STABLE(dest)->REPR_data`, then `set_size_internal(tc, d_body, elems, d_repr_data)` and
  `copy_elements(tc, src, dest, start, 0, elems)`. Zig `aslice` (elements.zig 697-711) takes the same two from
  `dest`.

**What goes wrong** (by reading). For `nqp::slice` of a P6opaque with a positional delegate, `dest` is a
P6opaque object: its body is the P6opaque's (attribute slots, `replaced` first) and its REPR data an
`MVMP6opaqueREPRData`. aslice reads `slot_type` and `elem_size` from that REPR data as if it were an
`MVMArrayREPRData` and writes `start`, `elems`, `ssize` and `slots` into the P6opaque body: type confusion,
and a write past the body if the P6opaque body is shorter than an `MVMArrayBody`. `osplice` passes the
caller's source array on, not an object of the P6opaque's type, so it does not have this shape.

**Reachability.** nqp classes declare a delegate with `has @!list is positional_delegate` (NQPCapture,
nqp src/core/NQPCapture.nqp:3). `grep -rn 'nqp::slice'` over nqp's and rakudo's src (without jvm/js) gives 58
call sites. Their sources, by reading the call sites: native arrays and Bufs (`self`/`SELF`), IterationBuffers
(`$!result`, `$reified`, `$!indices`), nqp lists and split results. None slices a P6opaque [checked]. How each
source is constructed was not followed further.

**Reproducer** [ran in Task 7 with `ulimit -c 0` and a 2G cap:
ob-fixes-raw/gate-t7/probes/oslice-delegate.nqp, outputs in probes/out/ and upstream/]. An nqp class with `has @!list is positional_delegate`, the list `a b c d`,
then `nqp::slice($h, 1, 2)`:
- vf-c-base, vf-n-base, ob-c, ob-n and cfix-base: `elems through the delegate: 4`, `atpos 1 ...: b`, then
  `MoarVM panic: Memory allocation failed; could not allocate 2251765453946888 bytes`, exit 1;
- cfix-asan: `AddressSanitizer: requested allocation size 0x7fff800000008 ... exceeds maximum supported
  size` in `aslice`, exit 1.

The size comes from reading the P6opaque REPR data as an array's, which confirms the reading. The garbage
happened to be a huge size here; a small one would write an array body into the P6opaque object. That was
not seen.

**Zig port.** Yes: the C OP(slice) and P6opaque are shared; the Zig aslice treats `dest` as the C does.

**Fix sketch.** Either `oslice` allocates its `dest` from the delegate's type (and the op returns that), or
OP(slice)/MVM_repr_pos_slice allocate `dest` through the REPR (a REPR hook, or P6opaque refusing slice). A
choice of what `nqp::slice` of a delegating object returns.

## OB23. The JIT's generic repr-op calls skip the concreteness check (added 2026-11-24)

Status 2026-11-24: not fixed: found in ob-fixes Task 6, outside its brief; the read_buf/write_buf pair is
fixed under OB3 (f2c32559a).

**Where found.** ob-fixes Task 6 (OB3's concreteness question), probe
ob-fixes-raw/adhoc-t6-ob3/probes/typeobj-bindpos-jit.nqp (ob-fixes.md "Shared C", "Seen on the way").

**Location** [checked in Task 7 at the tip; origin/main the same for the lines named]:
- src/jit/graph.c `consume_reprop` (661-): the REPR's own function is called directly only when the facts
  give a known type *and* `MVM_SPESH_FACT_CONCRETE` (757-760); otherwise the op is compiled as a call to
  `op_to_func`'s C function (176-218: `MVM_repr_push_*`, `pop_*`, `shift_*`, `unshift_*`, `at_pos_*`,
  `bind_pos_*`, `at_key_*`, `bind_key_*`, `exists_*`, `delete_key`, `pos_set_elems`, `pos_slice`,
  `pos_splice`; origin/main 213 `case MVM_OP_bindpos_i: return MVM_repr_bind_pos_i;` the same).
- src/6model/reprconv.c: of these, only `MVM_repr_at_pos_o` (160) and `MVM_repr_at_key_o` (600) test
  `IS_CONCRETE`; e.g. `MVM_repr_bind_pos_i` (288-293, origin/main the same) calls the REPR's `bind_pos` on
  `OBJECT_BODY(obj)` at once. The interpreter's `OP(bindpos_i)` does `CHECK_CONC(obj)` first
  (interp.c 2158-2166).

**What goes wrong.** A type object reaching one of these ops in JIT-compiled code is passed to the REPR, whose
body pointer then points past the `sizeof(MVMObject)` allocation (as in OB2). For VMArray `bind_pos` this
writes through garbage.

**Reproducer** [ran in Task 7, outputs in ob-fixes-raw/gate-t7/probes/]: typeobj-bindpos-jit.nqp `write`
(`nqp::bindpos_i(nqp::atpos($list, $k), 0, 7)`, the last 3 of 200,000 calls on the type object).

- vf-c-base, vf-n-base, ob-c and ob-n: SIGSEGV (exit 139), as Task 6 saw [ran];
- cfix-base (origin/main): SIGSEGV, exit 139; cfix-asan: `AddressSanitizer: unknown-crash ... WRITE of size
  9007199254740993` at a wild pointer, in `set_size_internal`, exit 1 [ran]. Upstream has the bug;
- Task 6: with `MVM_JIT_DISABLE=1` or `MVM_SPESH_DISABLE=1`, `bindpos_i requires a concrete object (got a
  type object instead)` [record: adhoc-t6-ob3/probes/probes.txt; not re-run].

Only bindpos_i was run; the other ops of the list are the same shape by reading.

**Zig port.** Yes: graph.c and reprconv.c are shared C; the Zig array's bind_pos gets the same body pointer.

**Fix sketch.** The fix OB3 used for the buffer ops: an `IS_CONCRETE` check with the interpreter's message in
each `MVM_repr_*` function the JIT calls (one compare per call), or the JIT emitting a guard. Which ops'
messages to copy is a list to settle (`CHECK_CONC`'s "%s requires a concrete object").

## OB24. Deserialization holds the object being read in unrooted C locals (added 2026-11-24)

Status 2026-11-24: not fixed: found by reading in ob-fixes Task 6's review; not verified.

**Where found.** ob-fixes Task 6 review (OB5's fix roots `key` only).

**Location** [checked in Task 7 at the tip; origin/main the same shape]:
- MVMHash.c `deserialize` (tip 177-207; origin/main 198-200 for the read and the insert): `root`, `hashtable =
  &body->hashtable` and `data` are C locals held across `MVM_serialization_read_ref` (204) and used after it
  (`MVM_str_hash_insert_nocheck(tc, hashtable, key)` 206, `MVM_ASSIGN_REF(tc, &(root->header), ...)` 207).
  Since OB5's fix only `key` is rooted there.
- serialization.c `deserialize_object` (tip 2685-2704; origin/main 2671-): `obj` is held while
  `REPR(obj)->deserialize(tc, STABLE(obj), obj, OBJECT_BODY(obj), reader)` runs.
- Every REPR's `deserialize` has that shape: e.g. VMArray.c `deserialize` (tip 1559-) holds `body`
  (`OBJECT_BODY(root)`) across `MVM_serialization_read_ref` in its OBJ loop.

**What goes wrong** (by reading). If a collection ran inside one of those calls and moved the object, the
locals would point at the old copy. What makes it safe in practice: deserialization allocates with gen2 as the
default (`MVM_gc_allocate_gen2_default_set`, serialization.c 1388, 2483, 2846, 2886, 2943, 2980, 3216), and
gen2 objects do not move; the object is also reachable from its SC's root_objects. Not shown: that an object
being deserialized (in particular a repossessed one) can never be in the nursery.

**Reproducer.** None.

**Zig port.** Yes: the C serialization code is shared, and the Zig VMArray deserialize (serial.zig) has the
same shape.

**Fix sketch.** Either a proof (an assertion that the object is in gen2 at `deserialize_object`) or rooting
`obj` in deserialize_object and re-deriving body pointers after each call that can allocate in every REPR.

## OB25. strtocodes of an empty string calls `MVM_malloc(0)` (added 2026-11-24)

Status 2026-11-24: not in this campaign (seen in ob-fixes Task 6, not fixed).

**Where found.** ob-fixes Task 6, while checking OB9 (task report, concern 4; ob-fixes.md "Shared C", "Seen on
the way").

**Location** [checked in fix round 1 of Task 7: `sed -n 164,174p src/strings/normalize.c` at the tip d68a0ec8c;
`git show origin/main:src/strings/normalize.c`, the function at 154, the line at 162; src/core/alloc.h
`MVM_malloc`]: normalize.c, `MVM_unicode_string_to_codepoints`:

```c
    result_alloc = s->body.num_graphs;
    result       = MVM_malloc(result_alloc * sizeof(MVMCodepoint));
```

**What goes wrong** (by reading). For `""`, `num_graphs` is 0, so this is `MVM_malloc(0)`. `MVM_malloc` calls
`mi_malloc` (with MVM_USE_MIMALLOC) or `malloc` and treats a NULL result as out of memory
(`MVM_panic_allocation_failed`). C allows `malloc(0)` to return NULL, so on such a C library (without mimalloc)
`nqp::strtocodes("", ...)` would panic. mimalloc and glibc return a non-NULL block, so it does not show on these
builds (the port's zig build compiles mimalloc, build/zig/moar.zig).

**Reproducer.** None (it needs a C library whose `malloc(0)` returns NULL).

**Zig port.** Yes: normalize.c is shared C.

**Fix sketch.** Skip the allocation for 0 (and hand the output an empty array, as OB9's fix does for
normalizecodes), or allocate at least one element.

## OB26. Debug: the collector's test root does not link (added 2026-12-04)

`zig build unit-test -Doptimize=debug` fails to build gc-test with `error: undefined symbol:
__assert_single_arg`, "referenced by gc_test.o:.debug_info"; shim-test, hash-str-test and repr-test build and
run in Debug (and abort at OB14's cast). Found in Stage A of the p6int-mvmcode brief
(stage-a-2026-12-04.md, section 2); not investigated. It matters because Debug gives the best stack traces
and the collector's own tests cannot use it.

Status 2026-12-04, later: fixed on branch `zig-safe-build` (c8132145a). glibc declares the symbol and never
defines it (it is used only inside an unevaluated `sizeof` in `assert`); the test root exports a definition
in Debug only.

## OB27. Debug: two thread tests segfault on the C thread-local (added 2026-12-04)

With OB26 fixed, `zig build unit-test -Doptimize=debug` runs gc-test: 60 pass, 5 skipped, 2 crash with a
segmentation fault (not a Zig panic): "allocation observes INTERRUPT set by another thread" and "a blocked
thread's collection is stolen by the coordinator". Both die in the translated
`MVM_set_running_threads_context` on the write to the thread-local `MVM_running_threads_context`, in a
thread spawned by the test with `std.Thread`. Safe and default builds pass both tests. Not investigated
(stage-b-2026-12-04.md); the likely area is how a Debug test binary addresses a thread-local defined in
libmoar.so.

## OB28. A P6opaque attribute of 1, 2 or 4 bits has no room of its own (added 2026-12-04)

**Where found.** P6 family campaign, Task 2: the differential program `tools/bench/repr/p6int-diff.nqp`
printed one value for two attributes (`opaque.subbyte.*`). Run on `.superpowers/p6/p6-c-base`
(`-Dzig-reprs=VMArray` at 5d2d09091: P6int and P6opaque are C).

**Location** [checked 2026-12-04, `sed -n 1016,1021p src/6model/reprs/P6opaque.c` and `grep -n 'default:'
src/6model/reprs/P6int.c` at 5d2d09091]: P6opaque.c, `compose`, where the layout of the flattened attributes
is made:

```c
            /* Add the required space for this type.
             *
             * Note: This is the only place in this function where cur_alloc_addr can
             * become unaligned.
             */
            cur_alloc_addr += bits / 8;
```

and P6int.c, the `default:` arm of every width switch, for example `MVMP6int_set_int` 85:

```c
        default: ((MVMP6intBody *)data)->value.i8 = (MVMint8)value; break;
```

**What goes wrong.** P6int's compose accepts `bits` of 1, 2 and 4 (P6int.c 154-155) and its storage spec
says so (`bits` 1, 2 or 4, alignment of one byte). P6opaque adds `bits / 8` to the offset, which is 0 for
these widths: the attribute gets an offset and no bytes. P6int reads and writes one whole byte at that
offset. So:

1. An attribute after it starts at the same offset: the two share a byte (reproduced).
2. When nothing comes after it and the attributes before it end on the alignment of the object size, the
   byte is the first byte after the object. In the nursery that is the first byte of the next object's
   header, `sc_forward_u` (reproduced: the neighbour then says it is in a serialization context). In the old
   generation it is the next block of the size class, or the allocator's own data.

**Reproducer.** `traces/llm/bench/ob-repro/OB28-subbyte-attribute.nqp`, with any spesh setting; the output
on `p6-c-base` is kept beside it (`OB28-subbyte-attribute.out`):

```
1. bound byte to 85, then nibble to 7: byte reads 7 (85 expected)
2. the neighbour is in a serialization context: before the bind 0, after it 1, after binding 0 again 0 (0 0 0 expected)
```

The program binds 0 again, so it ends normally; a program that leaves the byte set and then serializes, or
lets the collector look at the neighbour's header, was not driven.

**Reach.** nqp, through `nqp::composetype` with `integer => bits => 1, 2 or 4` and such a type as an
attribute type. Rakudo: no `int1`, `int2` or `int4` in the core (they are commented out in
src/core.c/Int.rakumod 218-230); a class with an attribute of a native type declared `is nativesize(4)`
is refused at compile time (`ob-repro/OB28-subbyte-attribute.raku`, output beside it: `===SORRY!===`,
`Unknown int size 4`, exit 1). Not searched further.

**Zig port.** Yes: P6opaque is shared C, and the Zig P6int keeps the one-byte store by decision
(p6-differences.md D1). The differential keeps the overlap of case 1 on record and has no class that ends in
such an attribute.

**Fix sketch.** In P6opaque's compose, give an attribute at least one byte (`(bits + 7) / 8`); or refuse
1, 2 and 4 in P6int's compose, if nothing uses them (to be searched: nqp, Rakudo, the ecosystem's
NativeCall bit fields).

**Fixed 2026-12-07 (ported-bugs interlude, Task 3, area E; record `pb-layout.md`).** The first sketch, and
in three places, not one: the same division was in `deserialize_stable_size` (the object's size when a class
is read from a file) and in `deserialize_repr_data` (the offsets then), which this entry did not name.
MoarVM `bacb2bd5e` puts the three into one function, `attribute_storage_bytes`, without changing what they
compute; `3431d45ce` makes it `(bits + 7) / 8`; the unit test is `019a1e80a` (before the fix), the
differential cases `43eb7e23e`. An attribute of 1, 2 or 4 bits has one byte of its own, at compose and when
the class is read back. Both cases above are gone on the fixed builds (`ob-repro/OB28-subbyte-attribute.nqp`
prints 85 and `0 0 0`; `ob-repro/PB-E-subbyte-layout.nqp` and `PB-E-object-sizes.nqp` say "fixed"). The
serialization format is unchanged. P6int is unchanged (the one-byte store stays: p6-differences.md D1). The
same division in the native-call REPRs is OB41, open.

## OB29. The box/unbox pair elimination ignores the width of the box type (added 2026-12-04)

**Where found.** P6 family campaign, Task 2: the first draft of `p6int-diff.nqp` printed different lines
with and without the specialiser for narrow types. Run on `.superpowers/p6/p6-c-base`.

**Location** [checked 2026-12-04, `sed -n 2545,2612p src/spesh/optimize.c` at 5d2d09091]: optimize.c,
`try_eliminate_one_box_unbox` (2545-2559), reached from `try_eliminate_box_unbox_pair` (2573-2596) and
`walk_set_looking_for_unbox` (2560-2572) for `box_i`, `box_n`, `box_s` and `box_u` (2651-2660):

```c
        /* Use the unboxed version instead, rewriting to a set. */
        unbox_ins->operands[1] = box_ins->operands[1];
        MVM_spesh_turn_into_set(tc, g, unbox_ins);
```

**What goes wrong.** A `box_i` followed in the same graph by an `unbox_i` or `decont_i` of its result is
taken to give back the value that went in, and the unbox becomes a `set` of that value. That holds for a
64-bit box type. A box type of 8, 16 or 32 bits (or 1, 2, 4) stores fewer bytes, and the interpreter's
unbox returns the truncated and extended value; a 32-bit num type stores a float. Nothing in the three
functions looks at the type operand of the box. The same code therefore gives one result interpreted and
another once specialised.

**Reproducer.** `traces/llm/bench/ob-repro/OB29-box-unbox-pair-width.nqp`; outputs on `p6-c-base` kept
beside it. With `MVM_SPESH_BLOCKING=1` (`OB29-box-unbox-pair-width.spesh.out`):

```
int8   unbox_i(box_i(128)):   first call -128, after 200000 calls 128
uint16 unbox_u(box_u(65537)): first call 1, after 200000 calls 65537
num32  unbox_n(box_n(0.1)):   first call 0.10000000149011612, after 200000 calls 0.1
DIFFERENT
```

With `MVM_SPESH_DISABLE=1` (`.nospesh.out`) the first and the last call agree (-128, 1,
0.10000000149011612) and the last line is `same`.

**Reach.** nqp code that boxes into a narrow type and unboxes in the same routine (or one inlined into it).
Rakudo boxes natives into Int, Num and Str, whose types are 64 bits wide or bigint; whether any Rakudo path
boxes into a narrow P6int or a num32 type and reads it back in one routine was not searched.

**Zig port.** Yes: optimize.c is shared C and does not depend on which language the REPR is in. The
differential programs of the P6 family keep it out of their output: every box that is read goes through an
array slot first (`hide`), and the loops call one small routine per operation (tools/bench/repr/README.md).

**Fix sketch.** Eliminate the pair only when the facts of the box's type operand show a type that stores
the full value (P6int at 64 bits, P6num at 64 bits, P6str; a P6opaque box of such a type); or replace the
unbox by the matching truncation or extension instead of a plain `set`.

## OB30. P6opaque's spesh hook and P6int disagree about an attribute's width after a failed compose (added 2026-12-05)

Status 2026-12-07: fixed in the port by area A of the ported-bugs interlude (C 06da51ea0, Zig 0f59bb09c): a
compose that throws stores nothing, so the spec and the REPR data cannot differ. The reproducer prints `same`
on both builds of the scratch pair (`ob-repro/pb-out-task2/`); see pb-p6.md. P6opaque's hook is unchanged. A
compose that would change the width of a type a class was laid out from is refused since area D (C 58f1ce770,
Zig 57d6ee2d9).

**Where found.** P6 family campaign, review of Task 2: by reading, then run on `.superpowers/p6/p6-c-base`.

**Location** [checked 2026-12-05 at 1d999d304, `sed -n 1700,1712p` and `1826,1836p src/6model/reprs/P6opaque.c`]:
the `spesh` function of P6opaque rewrites `getattr_i`/`getattr_u` and `bindattr_i`/`bindattr_u` of a flattened
P6int attribute by the type's storage spec:

```c
                const MVMStorageSpec *flat_ss = flat_st->REPR->get_storage_spec(tc, flat_st);
                ...
                if (flat_st->REPR->ID == MVM_REPR_ID_P6int &&
                        (flat_ss->bits == 64 || flat_ss->bits == 32)) {
```

(1706-1707 and 1733-1734 for the reads, 1831-1832 and 1859-1860 for the binds: `sp_p6oget_i`/`sp_p6oget_i32`,
`sp_p6obind_i`/`sp_p6obind_i32` and the `_u` forms). The interpreter's `bindattr_i` and `getattr_i` go
through P6opaque's `bind_attribute`/`get_attribute` to P6int's `set_int`, `get_int`, `set_uint` and
`get_uint`, which switch on `repr_data->bits` (P6int.c 59-97). P6int's `compose` stores `bits` in the REPR
data (137) before it checks it (154-156) and remakes the storage spec only after the check (165-166).

**What goes wrong.** A compose that throws leaves the rejected width in the REPR data and the old width in the
storage spec (C1 of p6-differences.md). A class with an attribute of such a type lays the attribute out by the
spec. Interpreted, a bind writes and a read reads what the REPR data says (for a width that is no case of the
switch: one byte); specialised, both use the spec's 32 or 64 bits. The same routine therefore gives one value
before it is specialised and another after.

**Reproducer.** `traces/llm/bench/ob-repro/OB30-attribute-width-spec-against-repr-data.nqp`; outputs on
`p6-c-base` beside it. With `MVM_SPESH_BLOCKING=1` (`.spesh.out`):

```
spec of the 32-bit type after the failed compose: bits=32; of the 64-bit type: bits=64
spec 32, REPR data 3: bind and read 0x12345678:         first call 120, after 200000 calls 305419896
spec 64, REPR data 3: bind and read 0x0123456789ABCDEF: first call -17, after 200000 calls 81985529216486895
the attributes around them: before=0 between=0 after=0
DIFFERENT
```

With `MVM_SPESH_DISABLE=1` (`.nospesh.out`) the first and the last call agree (120 and -17) and the last line
is `same`.

**Reach.** nqp code that composes a P6int type a second time with a rejected width, keeps the type and uses
it for an attribute. Whether any Rakudo path composes a native type a second time was not searched.

**Zig port.** Yes: P6opaque is shared C, and the Zig P6int keeps the C's compose (store, check, spec). The
differential programs keep it out of their output: no class of theirs has an attribute of a type that a
failed compose left with one width in the spec and another in the REPR data (`grep -n failed
tools/bench/repr/p6int-diff.nqp` shows such types only as box types). `diff.sh --programs=p6` now fails when
a program prints different lines with the two spesh settings, so a case that ran into this would be seen.

**Fix sketch.** Make compose atomic (check the new values before storing them, so that the REPR data and the
spec cannot part); or have P6opaque's hook ask the REPR data.

## OB31. A dispatcher that tracks a native attribute reads 64 bits whatever the attribute's width (added 2026-12-05)

**Where found.** P6 family campaign, review of Task 2 (which code reads the storage spec inside
`MVMP6intREPRData` at P6opaque.c 2346): by reading, then run on `p6-c-base`.

**Location** [checked 2026-12-05 at 1d999d304]: `MVM_disp_program_record_track_attr`, disp/program.c 1068-1082,
asks `MVM_p6opaque_attr_offset_and_arg_type` (P6opaque.c 2334-2351) for the offset and the kind, and reads

```c
        case MVM_CALLSITE_ARG_INT:
        case MVM_CALLSITE_ARG_UINT:
            attr_value.i64 = MVM_p6opaque_read_int64(tc, read_from, offset);
            break;
        case MVM_CALLSITE_ARG_NUM:
            attr_value.n64 = MVM_p6opaque_read_num64(tc, read_from, offset);
```

The recorded program does the same when it runs (`MVMDispOpcodeLoadAttributeInt`, `...Num`, 3456-3462).
`MVM_p6opaque_read_int64` and `_num64` (P6opaque.h 121-130) read eight bytes at the offset.

**What goes wrong.** The kind says integer or num, not how wide. For an attribute of 8, 16 or 32 bits the
eight bytes are the attribute and what follows it in the object; for a 32-bit num attribute the float and the
next four bytes are read as a double. For the last attribute of an object the read goes past the object.

**Reproducer.** `traces/llm/bench/ob-repro/OB31-track-attr-reads-64-bits.nqp`, any spesh setting; the output
on `p6-c-base` is beside it (`.out`, taken with `MVM_SPESH_DISABLE=1`; with `MVM_SPESH_BLOCKING=1` the same
bytes):

```
getattr_i of $!b: 34 (0x22 is 34)
the dispatcher while recording: primspec=1 value=-33645715804376286
the dispatch, first call (recording) -33645715804376286, second call (the recorded program) -33645715804376286
0xFF88776655443322 as a signed integer is -33645715804376286
WIDER THAN THE ATTRIBUTE
```

**Reach.** Only a dispatcher that tracks a native attribute narrower than 64 bits. Every `nqp::track('attr',
...)` in nqp's and Rakudo's sources (searched with `grep -rn "track('attr'"` over `src/` of both and
Rakudo's `lib/`) names an object attribute (`$!value`, `$!do`, `$!descriptor`, `$!code`, `$!next`,
`@!dispatchees`, `$!cached_all_method_table`, `$!cached_all_method_table_epoch`, `$!of`, `$!signature`,
`$!candidate`, `$!wrappers`, `$!cstr`, `$!target`), so nothing shipped reaches it.

**Zig port.** Yes: shared C. `p6int-diff.nqp` tracks only 64-bit attributes (`opaque.tracked.*`).

**Fix sketch.** Have `MVM_p6opaque_attr_offset_and_arg_type` also return the width (or refuse an attribute
that is not 64 bits wide), and read through the flattened REPR's getter.

## OB32. A dispatch whose outcome is an unsigned integer value ends the process (added 2026-12-05)

**Where found.** P6 family campaign, fix round of Task 2: the first draft of `opaque.tracked.u64` in
`p6int-diff.nqp` delegated to `boot-value` with a tracked attribute of an unsigned type and the VM stopped.
Run on `p6-c-base`.

**Location** [checked 2026-12-05 at 1d999d304, `sed -n 2975,3000p` and `3126,3152p src/disp/program.c`]: both
switches over `record->outcome.result_kind` for `MVM_DISP_OUTCOME_VALUE` (2985-3000 in `process_recording`,
3137-3152 where the outcome is delivered) have the cases `MVM_reg_obj`, `MVM_reg_int64`, `MVM_reg_num64` and
`MVM_reg_str` and

```c
                default:
                    MVM_oops(tc, "Unknown result kind in dispatch value outcome");
```

while `MVM_disp_program_record_result_constant` and `..._result_tracked_value` set `MVM_reg_uint64` for a
uint argument (1886, 1906).

**What goes wrong.** `MVM_oops` prints the message with a backtrace and exits with status 1. A value outcome
of kind uint is recorded and then cannot be delivered.

**Reproducer.** `traces/llm/bench/ob-repro/OB32-uint-value-outcome.nqp`, any spesh setting; output on
`p6-c-base` beside it (`.out`: stdout, the exit status, and the first three lines of stderr):

```
before the dispatch
the tracked attribute in the capture: primspec=10 (10 is uint)
exit status 1
MoarVM oops: Unknown result kind in dispatch value outcome
```

**Reach.** A dispatcher whose capture holds a uint argument and that delegates to `boot-value` (or
`boot-constant`) with it first. A tracked attribute of an unsigned P6int type gives one. `nqp::dispatch(
'boot-value', $uint_variable)` from nqp does not (it returned 5 when tried: the argument does not arrive with
the uint kind). No such dispatcher was found in nqp or Rakudo; not searched beyond the `track('attr'` list of
OB31.

**Zig port.** Yes: shared C. `p6int-diff.nqp` gives the tracked unsigned attribute to a routine
(`boot-code-constant`) instead, which works.

**Fix sketch.** Add the uint case to both switches (a result op and `MVM_args_set_dispatch_result_uint`).

## OB33. `captureposarg_u` refuses a uint argument (added 2026-12-05)

**Where found.** With OB32, in the same draft. Run on `p6-c-base`.

**Location** [checked 2026-12-05 at 1d999d304, `sed -n 234,252p src/6model/reprs/MVMCapture.c`]:

```c
MVMuint64 MVM_capture_arg_pos_u(MVMThreadContext *tc, MVMObject *capture_obj, MVMuint32 idx) {
    ...
    if (!(capture->body.callsite->arg_flags[idx] & MVM_CALLSITE_ARG_INT))
        MVM_exception_throw_adhoc(tc, "Capture argument is not an integer argument for captureposarg_u");
```

`MVM_CALLSITE_ARG_INT` is 2 and `MVM_CALLSITE_ARG_UINT` is 128 (core/callsite.h 9, 27).
`MVM_capture_arg_pos_i` (239) tests `& (MVM_CALLSITE_ARG_INT | MVM_CALLSITE_ARG_UINT)`.

**What goes wrong.** The op that reads an unsigned argument throws for an unsigned argument and returns the
value of a signed one.

**Reproducer.** `traces/llm/bench/ob-repro/OB33-captureposarg-u-refuses-uint.nqp`, any spesh setting; output
on `p6-c-base` beside it:

```
an unsigned attribute (uint argument): primspec=10, captureposarg_u throws "Capture argument is not an integer argument for captureposarg_u", captureposarg_i gives 5
a signed attribute (int argument):     primspec=1, captureposarg_u gives 6, captureposarg_i gives 6
```

**Reach.** nqp code that reads a uint argument of a capture with `captureposarg_u`. Not searched in Rakudo.

**Zig port.** Yes: shared C. `p6int-diff.nqp` reads the tracked attributes with `captureposarg_i`.

**Fix sketch.** Test `& (MVM_CALLSITE_ARG_INT | MVM_CALLSITE_ARG_UINT)` as the signed form does (or
`MVM_CALLSITE_ARG_UINT` alone, if the two ops are meant to be exclusive).

## OB34. A native call reads an unsigned long argument with the signed getter (added 2026-12-05)

**Where found.** P6 family campaign, fix round of Task 2, looking for a call that reaches
`MVMP6int_is_unsigned`. Run on `p6-c-base`.

**Location** [checked 2026-12-05 at 1d999d304, `sed -n 380,392p src/core/nativecall.c`]:

```c
unsigned long MVM_nativecall_unmarshal_ulong(MVMThreadContext *tc, MVMObject *value) {
    return (unsigned long)MVM_repr_get_int(tc, value);
}
unsigned long long MVM_nativecall_unmarshal_ulonglong(MVMThreadContext *tc, MVMObject *value) {
    return (unsigned long long)MVM_repr_get_int(tc, value);
}
```

(`_uchar`, `_ushort` and `_uint` above them have the same shape; their cast to the narrower C type cuts the
sign extension off again when the box is as wide as the C type.) `determine_type_from_arg` (122-141) gives a
variadic argument of the P6int REPR the type `MVM_NATIVECALL_ARG_ULONG` when `MVMP6int_is_unsigned` says so and
`MVM_NATIVECALL_ARG_LONG` otherwise; both are then pushed with `dcArgLong` (nativecall_dyncall.c 957-958,
1042-1043).

**What goes wrong.** `MVM_repr_get_int` of a box of an unsigned type narrower than 64 bits sign-extends (D2 of
p6-differences.md), so a uint8 box holding 255 is passed as 0xFFFFFFFFFFFFFFFF. And since a long and an
unsigned long are read by the same getter and passed by the same call, the answer of `MVMP6int_is_unsigned`
has no effect on what is passed on a platform whose long has 64 bits.

**Reproducer.** `traces/llm/bench/ob-repro/OB34-variadic-unsigned-read-signed.raku`; output on `p6-c-base`
beside it (the same with both spesh settings):

```
the unsigned box: istype Int 0, unbox_u 255, unbox_i -1
snprintf("%lu", <uint8 box of 255>): 18446744073709551615
snprintf("%ld", <uint8 box of 255>): -1
snprintf("%ld", <int8 box of 0xFF>): -1
snprintf("%lu", <uint8 variable 255>): 255
```

That the boxes arrive in `determine_type_from_arg` as objects was checked under gdb
(`p6-differential-raw/native-variadic/`: a breakpoint on the function prints the argument's callsite flag,
1 = object, for each variadic argument).

**Reach.** A variadic argument of a native call whose type has the P6int REPR, is unsigned and narrower than
64 bits and is not an `Int` (Rakudo's NativeCall dispatcher unboxes an `Int`, which every native integer type
of the core is: `lib/NativeCall/Dispatcher.rakumod`, the `$variadic` branch). So: a user-declared `native`
type. Small.

**Zig port.** Yes: shared C. `p6-diff.raku` drives the call (`native.variadic.*`) and prints what arrives.

**Fix sketch.** `MVM_repr_get_uint` in the five unsigned unmarshal functions.

## OB35. `ALIGNOF` is arithmetic on a null pointer (added 2026-12-05)

**Where found.** P6 family campaign, Task 3 (the P6int port). A probe added to the test-only
`src/zig/test/layout_probe.c` returned `ALIGNOF(MVMint64)`; the unit tests of a safe build
(`zig build unit-test -Doptimize=safe -Dstrip=false`), whose C is compiled with the undefined-behaviour
sanitizer, ended there: "Undefined Behavior Sanitizer: Alignment, null, or object-size error"
(`p6-int-raw/unit-safe-probe-trap.log`).

**Location** [checked 2026-12-05: `git show origin/main:src/moar.h | sed -n 107,117p`, origin/main fcbdd7ab7]:

```c
/* Alignment. */
#if HAVE_ALIGNOF
/* A GCC extension. */
#define ALIGNOF(t) __alignof__(t)
#elif defined _MSC_VER
/* MSVC extension. */
#define ALIGNOF(t) __alignof(t)
#else
/* Alignment by measuring structure padding. */
#define ALIGNOF(t) ((char *)(&((struct { char c; t _h; } *)0)->_h) - (char *)0)
#endif
```

`git grep -n HAVE_ALIGNOF origin/main` finds this one line: nothing defines it, in the Perl build or the Zig
one, so GCC and Clang take the third branch. `git grep -n "ALIGNOF(" origin/main -- src` finds 39 lines in 14
files: the macro's three definitions in moar.h and 36 uses (35 in the 13 REPR files, one in moar.h's
`MVM_ALIGN_SECTION_MASK`; corrected 2026-12-05, this said "39 uses").

**What goes wrong.** The third definition takes the address of a member through a null pointer and subtracts
a null pointer: undefined behaviour by the letter of the standard, which the pre-C11 `offsetof` idiom also
was. GCC and Clang fold it to the constant, so no build without a sanitizer shows anything. A build whose C is
compiled with `-fsanitize=undefined` traps at each use that runs. The port's library C is compiled with the
sanitizer off (build/zig/thirdparty.zig, `sanitize_c = .off`), so only C added to a Zig test module meets it.

**Reach.** Every build, unobservable; a sanitizer build of the C would stop in the first `mk_storage_spec`
at boot.

**Zig port.** Yes for the shared C. The Zig REPRs use `@alignOf`; `layout_probe.c` measures the same padding
with `offsetof` and the unit tests compare the two (`test/p6int_test.zig`).

**Fix sketch.** Use `_Alignof` under C11, or write the fallback with `offsetof`: both give the values the
macro gives today. Defining `HAVE_ALIGNOF` (so `__alignof__`) does not on every platform: on 32-bit x86
`__alignof__(int64_t)` and `__alignof__(double)` are 8, the preferred alignment, while the padding form,
`offsetof`, `_Alignof` and Zig's `@alignOf` are 4, so the storage specs of 64-bit integers and nums, and with
them the layout of P6opaque attributes, would change there. On x86-64 all of them agree. (Corrected
2026-12-05, P6 family Task 4 Step 0: the first sketch offered `HAVE_ALIGNOF` as one of three equal fixes, and
`p6-int.md` section 9 said it gives "the same values". The controller's ruling: the port does not define
`HAVE_ALIGNOF`.)

`_Alignof` is not safe on every compiler either, so **`offsetof` is the form that holds on every compiler**
(added 2026-12-05, P6 family Task 5 Step 0, a finding of Task 4's review). On 32-bit x86 older GCC gave the
preferred alignment, 8, for C's `_Alignof (double)`, where the padding form gives 4. That is GCC PR c/52023;
its fix is in GCC's `gcc/c/ChangeLog` under 2013-12-04 (Joseph Myers, "PR c/52023 ... c_parser_alignof_expression
... with min_alignof parameter depending on alignof spelling used"), between the releases 4.8.0 (2013-03-22)
and 4.9.0 (2014-04-22), so GCC 4.9.0 is the first major release with it. For C++ the same change to `alignof`
came in GCC 8: its release notes say the operator "has been corrected to match C `_Alignof` (minimum
alignment) rather than GNU `__alignof__` (preferred alignment); on ia32 targets this means that
`alignof(double)` is now 4 rather than 8". How this was checked: the ChangeLog entry and the two pages
(gcc.gnu.org/gcc-8/changes.html, gcc.gnu.org/releases.html) were read on 2026-12-05; the bug's own page could
not be fetched (the tracker refused the request), and no old GCC was run. Not confirmed by any source read:
that `long long` behaved as `double` did (the sources name `double`; the two types have the same 4-and-8
pair in the i386 ABI, so it is expected, and the review of Task 4 said so from memory), and whether a 4.8
point release carries the fix. So the version to write for C is 4.9, not 8: the review's "before version 8"
is the C++ operator's date. `offsetof (struct { char c; t _h; }, _h)` is defined behaviour and is the
alignment the struct layout uses, on every compiler and version, which is what the macro measures today.

## OB36. P6int's and P6num's `deserialize_repr_data` leak the REPR data when a read throws (added 2026-12-05)

Status 2026-12-07: fixed in the port by area C of the ported-bugs interlude, in the commits of area A (C
06da51ea0, Zig 0f59bb09c): both deserializers read and check before they allocate. Run since:
`ob-repro/PB-C-run.py` measured 15.7 bytes kept per failing load at the branch's start and 0.0 after, for
both REPRs, on both builds (`ob-repro/pb-out/`, `pb-out-task2/`); a unit test counts the blocks the Zig
deserializer allocates when a read throws or a width is refused (none; the C's order is shown by the run and
by reading). See pb-p6.md. VMArray's `deserialize_repr_data` was not looked at here either. What a
throw there leaves in a repossessed STable is OB38.

**Where found.** P6 family campaign, Task 3, porting `deserialize_repr_data`. Read only; not run.

**Location** [checked 2026-12-05 at 91c0858e4, `sed -n 182,199p src/6model/reprs/P6int.c`; the same text at
origin/main fcbdd7ab7]:

```c
static void deserialize_repr_data(MVMThreadContext *tc, MVMSTable *st, MVMSerializationReader *reader) {
    MVMP6intREPRData *repr_data = (MVMP6intREPRData *)MVM_malloc(sizeof(MVMP6intREPRData));


    repr_data->bits        = MVM_serialization_read_int(tc, reader);
    repr_data->is_unsigned = MVM_serialization_read_int(tc, reader);
```

P6num.c 126-130 has the same shape with one read.

**What goes wrong.** `MVM_serialization_read_int` throws when the buffer ends short (serialization.c
`assert_can_read` 1557-1565, `fail_deserialize` 1502-1518: "Read past end of serialization data buffer"). The
block is then referenced by nothing: `st->REPR_data` is stored only at the end. The width check four lines
below frees the block before its own throw, so the function means to not leak.

**Reach.** A serialized blob whose STable data segment is truncated. `fail_deserialize` abandons the whole
deserialization, so the leak is one block per failed load. Small.

**Zig port.** Yes: `reprs/p6/int.zig` `deserializeReprData` allocates before the reads, as the C (the unit
tests run the function under the testing allocator only on complete input).

**Fix sketch.** Read into locals, check, then allocate; or allocate after the reads.

## OB37. The refusal to recompose a type in use is not airtight between threads (added 2026-12-07)

Note 2026-12-07 (Task 7, after the hand-back): the refusals this entry is about have new texts for a type that is in use and was never composed (P6int, P6num: `... is already in use and cannot be composed with another width ...`; the array: `... is already in use and cannot be composed with another element kind`); the windows are unchanged, and a race on P6int's or P6num's `composed` byte can now also choose the other of the two texts (`pb-evidence.md` section 16).

**Status.** A known limit, entered by the owner's ruling of 2026-12-06 (spec
`traces/llm/specs/2026-12-06-ported-bugs-interlude-design.md`, "Amendments after task 1", 5): recorded with its
windows, not closed. It is a limit of the fix of area D (MoarVM `43a7c6fa0`, `58f1ce770` and their Zig twins
`1bbb6e31e`, `57d6ee2d9`), not a defect the C had before it: before, no compose was refused at all.

**Where found.** Ported-bugs interlude, review of Task 1 (the mechanism proposal), and Task 2 by reading the
code it wrote.

Note 2026-12-07 (Task 4): the same byte now guards VMArray's first compose (OB11; `74d00ce0b`, `d437a4618`
and their Zig twins), with the same two windows: window 1 (a compose reads the byte clear while another
thread allocates the type's first array; the array is an object array and the type becomes native) and
window 2 (the specialiser emits `sp_fastcreate` for the type, in the REPR's `spesh` or in `args.c` for a
slurpy array, while a compose runs). The array has no `composed` byte, so window 3 has no twin of that
form: its marker is `elem_type`, stored after the kind, and two first composes racing on one array type
both pass rule 2 and store in turn. By reading; not run.

Note 2026-12-07, later (Task 5 Step 0, from Task 4's review): for the array the two windows are not of one
weight, and the note above reads as if they were.
- *Window 2 lays nothing out wrongly.* A compose that runs between the emission of `sp_fastcreate` and the
  store of the byte (in VMArray.c's `spesh` and in `args.c` the store comes after the instruction is
  written; in P6int's and P6num's box rewrite it comes before) is accepted, and nothing follows from it:
  the instruction carries the size of the object (`sizeof(MVMArray)`, the same for every kind) and the
  STable, and nothing about the element kind. An array it allocates has no slots yet, and every later
  operation on it reads the slot type and the element size from the REPR data at that moment, so the arrays
  the specialised code makes are arrays of the composed kind. That is unlike P6int's `sp_fastbox_i`, which
  has the 64-bit width and the value's offset built in. What is lost in the window is only the refusal's
  promise "a type with a fast allocation emitted is not composed to another kind", for a type that still
  has no array.
- *Window 1 is the memory-safety window.* A first `allocate` on another thread between the compose's read
  of the byte and its stores gives an object array whose slots, once filled, are read and marked by the new
  kind: pointers read as integers or nums, or, composed to `str`, objects read as strings, and the
  collector no longer marks the slots of a kind that is not object or string. That is OB11's damage, by
  the race instead of by the order of the calls.
By reading (`VMArray.c` `spesh` 1722-1741, `args.c` 1127-1137, `interp.c`'s `sp_fastcreate`); not run.

**Location** [at MoarVM `57d6ee2d9`]: `MVM_6model_note_type_used` (6model.h) is `if (!st->type_has_been_used)
st->type_has_been_used = 1;`, a plain byte. It is called by `allocate` of P6int.c and P6num.c (any thread that
allocates), by their `spesh` functions (the specialiser's thread), by their `deserialize_repr_data` and by
P6opaque's compose and `deserialize_repr_data`. `compose` of P6int.c and P6num.c reads the byte and the REPR
data's `composed`, and then stores the new width, the signedness and the spec, with no lock and no atomic
operation. The Zig REPRs (`reprs/p6/shared.zig` `noteTypeUsed`, `isSettled`; `int.zig`, `num.zig` `compose`)
do the same.

**The windows.**

1. *A compose reads the byte clear while another thread allocates the type's first object.* Thread A, in
   `compose`, has read `type_has_been_used == 0` and `composed == 0`; thread B's `allocate` sets the byte and
   allocates an object at the old width; thread A stores the new width. The object exists and the compose was
   accepted. The same with P6opaque laying a slot out on thread B.
2. *The specialiser emits a fast box while a compose changes the width.* The specialiser's thread, in `spesh`,
   has read `repr_data->bits == 64` and goes on to emit `sp_fastbox_i` (or `sp_fastcreate` and `sp_bind_n`);
   between its read of the width and its store of the byte a compose on another thread reads the byte clear
   and stores another width. The specialised code then allocates and writes 64-bit boxes of a type that is
   narrower.
3. *Two first composes at once, on the `composed` byte.* The REPR data's `composed` byte is read and written
   as plainly as the STable's byte: `compose` tests `repr_data->composed || st->type_has_been_used` (P6int.c
   193; P6num.c 137) and stores `bits`, `is_unsigned`, the spec and `composed = 1` afterwards (P6int.c
   201-204; P6num.c the same shape), with nothing between the test and the stores that excludes another
   thread. Two threads that compose one fresh type to different widths both read `composed == 0`, both pass
   the refusal and both store. The type ends with one of the two widths (or the width of one and the spec of
   the other, since the fields are stored one after the other), and both calls returned. This is also a way
   for a type to become **wider while it is in use**, which no single thread can bring about: thread A's
   compose to 8 bits completes and the type is used at 8 bits (a CArray laid out from it, say), and thread
   B, which read the byte clear before A's store, then stores 32. OB39's memory-damage direction points
   here. (Added 2026-12-07, Task 4 Step 0 of the interlude: the first text named the two composes without
   the byte and without the widening.)
4. *The stores themselves.* The byte is written without synchronization from several threads; every writer
   writes 1, so the value cannot be wrong, but a reader on another thread is not guaranteed to see it at once.

**What goes wrong.** In each window a compose that the refusal exists to stop is accepted, and what follows is
what p6-differences.md C8 and D5 describe: objects, slots or specialised code made at one width are read and
written through another.

**Reach.** A program that composes a native type on one thread while another thread, or the specialiser, first
uses it. nqp and Rakudo compose a native type in the compilation that declares it, before the type is visible
to other code; no caller in the survey of Task 1 (`pb-survey.md`) composes a type that another thread can
reach.

**Fix sketch.** A compose and the first use would have to exclude each other: a lock per STable taken by
`compose` and by the first-use path (the test before the store keeps later allocations off it), or an atomic
state (unused, composing, used) changed by compare-and-swap. Both add a field or an atomic operation to
`MVMSTable`, which the owner ruled out for this interlude.

## OB38. A repossessed STable keeps the pointer to its freed REPR data when `deserialize_repr_data` throws (added 2026-12-07)

Status 2026-12-08: fixed in the port by Task 2 of "the other known bugs" campaign (MoarVM `44e05a5fb`, P1).
`deserialize_stable` no longer frees what a repossessed STable holds: it reads the REPR data, the type check
cache, the boolification spec and the debug name into a second STable of the same REPR and exchanges them
when the whole row has been read. A throw leaves the STable as it was; the collector frees what was read.
The rows `throw` (six that ended in 139, 1 or `istype` 0 now catch the exception and go on with a whole
type). Run on the five builds of the fix (`kb2-c4`, `kb2-c3`, `kb2-zz`, and under AddressSanitizer `kb2-a4`,
`kb2-az`), both settings: `ob-repro/KB2-repossession/run.sh`, 74 rows; record `kb-repossession.md` section
6. The serialization format and the REPR table are unchanged; nothing is fixed upstream by it.

**Where found.** Ported-bugs interlude, Task 2, reading the callers of `deserialize_repr_data` for area C
(what a throw there leaves behind). Read only; not run.

**Location** [checked 2026-12-07 at MoarVM `57d6ee2d9`, `sed -n 2533,2541p` and `2664,2666p
src/6model/serialization.c`; the text is upstream's]:

```c
    if (st->being_repossessed) {
        if (st->REPR->gc_free_repr_data)
            st->REPR->gc_free_repr_data(tc, st);
        ...
    }
    ...
    if (st->REPR->deserialize_repr_data)
        st->REPR->deserialize_repr_data(tc, st, reader);
```

`gc_free_repr_data` of P6int and P6num is `MVM_free(st->REPR_data)`; the pointer is not cleared (other REPRs'
are alike). `deserialize_repr_data` stores the new pointer as its last statement.

**What goes wrong.** If `deserialize_repr_data` throws (P6int, P6num: a width no type can have, or data that
ends early; any REPR whose deserializer throws), the STable goes on with the pointer to the freed block:
`get_storage_spec` and the box functions read it, and `gc_free_repr_data` frees it a second time when the
STable is collected.

**The window is wider than that (corrected 2026-12-07, Task 3 Step 0; read at MoarVM `bd8308995`).** The block
is freed at the top of `deserialize_stable` (serialization.c 2535-2537), before anything else of the STable
is read, and the pointer is stored again only by the last statement of the REPR's `deserialize_repr_data`
(called at 2665-2666). So every throw in between leaves it dangling, not only one inside
`deserialize_repr_data`: the reads of the HOW, WHAT and WHO (2545-2547), the legacy method cache (2550), the
type check cache (2553-2562), `assert_can_read` for the mode flags and the boolification byte (2567, 2575),
the "both parametric and parameterized" failure (2571), the boolification method (2582), a container
configuration that is not found (2592-2596) and the container spec's own `deserialize` (2600), the parametric
and parameterized reads (2635-2645), the debug name (2661). Each of these reads can end in `fail_deserialize` ("Read past end of serialization
data buffer" and the like) on truncated or damaged data. The type check cache, the boolification spec and the
debug name are freed with `MVM_free_null` in the same block, so of the four only the REPR data is left
dangling.

**Reach.** A repossession (an STable of an earlier compilation unit written again by a later one) whose
serialized REPR data is refused or truncated. Not reachable from data a correct build writes; a damaged or
crafted precompiled file.

**Zig port.** Not in a port: `serialization.c` is shared C. The fix of area C (read and check before
allocating) does not change it, in the C or in the Zig: the pointer that dangles is the old block's.

**Fix sketch.** Clear `st->REPR_data` after `gc_free_repr_data` in `deserialize_stable` (the REPRs' own
`get_storage_spec` already answer for an STable without REPR data).

**Note 2026-12-07 ("the other known bugs", Task 1; `kb-ob44.md` section 8; read, not run).** Not fixed: the
free and the reads are as above. For P6int and P6num the window is different since OB44's fix (MoarVM
`5284efcb0` C, `8e0013c8c` Zig): their `gc_free_repr_data` now frees the block and clears the pointer,
because their `deserialize_repr_data` fills the block an STable has. So after a throw in the window a
repossessed P6int or P6num STable has no REPR data instead of a pointer to a freed block: `get_storage_spec`
answers the default (64 bits, signed), nothing is freed twice when the STable is collected, and the
functions that take the block for granted (the box functions, `copy_to`, `spesh`, `compose`,
`MVMP6int_is_unsigned`) meet a null pointer where they read freed memory. The statement above that the
pointer is not cleared holds for every other REPR. The window without a throw is OB47.

**Note 2026-12-07 ("the other known bugs", Task 2 Step 0; `kb-repossession-proposal.md` sections 3.1 and 4;
run).** Reproduced at MoarVM `66544e954` on `kb1-c4` and `kb1-zz`, specialiser on and off:
`ob-repro/KB2-repossession/throw/` with `run.sh` (outputs `out/`). One byte of a file that nqp wrote is
changed (`damage-row.py`) so that the read of the repossessed STable's row throws, the exception is caught
and the type is used. A P6opaque class: reading an attribute ends in an unrelated error ("Cannot find method
'find_method' on object of type NQPNativeHOW", exit 1; exit 139 with the C library's allocator and
`MALLOC_PERTURB_`), a collection in exit 139. A P6int type: the width reads 64 where it was 8 and reading a
box is exit 139 (the cleared pointer of OB44's fix). The throw can be anywhere in the row, not only in
`deserialize_repr_data`: the damage at the WHO throws right after the free. Besides the REPR data three more
things are freed there (type check cache, boolification spec, debug name); the cache is OB49. Not fixed.
Proposed: nothing is freed at the top; what replaces the four is read into a second STable of the same REPR
and exchanged when all of it is read (prototype run: after the caught exception the type is as before).

## OB39. Only P6opaque marks a type as used when a slot is laid out from it (added 2026-12-07)

Note 2026-12-07 (Task 7, after the hand-back): a type that such a mark makes "used" was never composed, so the refusal it then meets has the text `... is already in use and cannot be composed with another width ...` since MoarVM `cb2293623` and `0d5e680cc`, not the "already composed" text (`pb-evidence.md` section 16).

Corrected 2026-12-07 (Task 3 Step 0, after the review of Task 2): the first text left CArray out, said "past
it" of every REPR alike, and did not say which direction a first compose can take. Every statement below was
read again at MoarVM `bd8308995`.

**Where found.** Ported-bugs interlude, Task 2, looking for every reader of a type's storage spec that lays
storage out from it (the owner's ruling names P6opaque). Read only; not run.

**Location** [checked 2026-12-07 at MoarVM `bd8308995`]. `MVM_6model_note_type_used` is called for a member's
or an element's type by P6opaque alone (P6opaque.c 865 in compose, 1175 in `deserialize_repr_data`; `grep -rn
note_type_used src`). These lay storage out from a type's storage spec and do not mark the type:

| REPR | where the layout is taken from the type's spec | how the storage is then read and written |
|---|---|---|
| CStruct | compose, CStruct.c 182-197 (`bits = spec->bits; align = spec->align; flattened_stables[i] = STABLE(type)`), offsets and size at 352-360 | `get_attribute` 552-569 and `bind_attribute` 683-700 call the member type's box functions at `cstruct + struct_offsets[slot]`: at the width the type has **now** |
| CPPStruct | compose, CPPStruct.c 177-190, 343-351 | the same (533-549, 652-668) |
| CUnion | compose, CUnion.c 140-153, 266-273 (the union's size is the widest member's `bits / 8`) | the same (483-499, 590-606) |
| CArray | compose, CArray.c 27-64: `elem_size = ss->bits / 8` (8, 16, 32 or 64 bits for an integer, 32 or 64 for a num; anything else is refused) | `at_pos` 270-287 and `bind_pos` 377-389 compute `storage + index * elem_size` with the size fixed at compose and call `REPR(elem_type)->box_funcs.get_int`/`set_int` (and the uint and num pairs) there: at the width the type has **now** |
| VMArray | compose and `deserialize_repr_data` through `spec_to_repr_data` (VMArray.c 1403; 1521, 1564), which stores the slot kind and the element size in the array type's REPR data | every access switches on the stored slot kind; the element type's box functions are never called (`grep -n box_funcs src/6model/reprs/VMArray.c`: no line) |
| MultiDimArray | the same (`spec_to_repr_data`, MultiDimArray.c 72; 229, 459) | the same (no `box_funcs` line) |

**What goes wrong.** A P6int or P6num type that was never composed with its key and has no object, used as a
member type or as an element type, can still be composed for the first time to another width or signedness
(the refusal of area D goes by the type's "composed" and "used" bytes, and nothing has set either). What that
does depends on the REPR and on the direction:

- *CStruct, CPPStruct, CUnion, the member type widened* (wider now than when the structure was laid out). A
  bind writes the type's present width at the member's offset: past the member's room into the next member
  or the padding, and for the last member past the structure (for a union: past the union, when the new width
  is more than the widest member's). The block is `calloc(1, struct_size)` (CStruct.c 426, CPPStruct.c 417,
  CUnion.c 363), or memory the C library owns when the structure came from a call. A read takes as many bytes
  from there. Memory damage.
- *The member type narrowed.* A bind writes the low bytes of the member's room and leaves the others; a read
  takes the low bytes. Inside the process a value goes in and comes out through the same width, but the
  structure no longer has the layout the C side was declared with: -1 bound to a member laid out for 64 bits
  through a type that is now 8 bits wide is 255 for the C function, and what a C function stored is read
  truncated. Wrong values, no memory damage.
- *CArray, the element type widened.* `bind_pos` writes the present width at `index * elem_size`: into the
  next element, and for the last element past the storage (`allocated * elem_size` bytes when the array
  manages its memory, the C library's memory when it does not); `at_pos` reads past it the same way. Memory
  damage. This is the case the first text did not have.
- *CArray, the element type narrowed.* The low bytes of each element's room are written and read; the C side
  sees elements of the laid-out size with the other bytes stale. Wrong values.
- *VMArray, MultiDimArray.* Nothing goes wrong inside a process, whatever the direction: the array type keeps
  the slot kind and element size it was composed with, and its arrays are read and written by that kind. The
  harm comes with a serialization round trip of the array type: `serialize_repr_data` writes the element type
  and nothing else (VMArray.c 1545-1548, MultiDimArray.c 432-441), and `deserialize_repr_data` works the kind
  out again from the element type's spec as it is then (VMArray.c 1551-1566, MultiDimArray.c 444-468). The
  type read back has another slot kind than the type that wrote its arrays, and their elements, written one
  integer or num at a time, are stored at the reader's width. Wrong values (truncated or widened), no memory
  damage: the reader allocates its storage by its own element size.

**Which direction a first compose can take (by reading).** A type that was never composed is 64 bits wide
(`type_object_for`, P6int.c 34 and P6num.c 28) and 64 is the widest width either REPR has. So a *first*
compose after the type was used as a member or element type can only narrow it or change its signedness: the
wrong-values cases. The memory-damage cases need the type to become wider after the layout, and since area D
a second compose to another width is refused; what is left for widening is a repossession that brings another
width (OB40) and the windows between threads (OB37: its window 3, two first composes racing on the REPR
data's `composed` byte, is the one that stores a wider width after a narrower one was used; windows 1 and 2
let a first compose through after a use, which can only narrow).

**Reach.** Narrow: the type must be created, used as a member or element type and only then composed. A type
that is composed first is covered (its `composed` byte), and so is one read from a precompiled file. nqp's
and Rakudo's native HOWs compose in the compilation that declares the type (`pb-survey.md`).

**Status.** VMArray's row is **closed 2026-12-07** (ported-bugs interlude, Task 4; C `de0fa8faa`, Zig
`784eddebf`; record `pb-vmarray.md` section 3): `compose` and `deserialize_repr_data` call
`MVM_6model_note_type_used` on the element type's STable when the array type took its kind from it, that
is when the resulting slot type is not the object kind. An object element type is not marked: nothing is
laid out from it, and marking one that is itself an array type would make that type refuse its own first
compose (OB11's rule) though it has no array. A compose that is refused marks nothing. `BOOTInt`, `BOOTNum`
and `BOOTStr` are marked at the VM's start for this reason (`bootstrap.c` composes the three typed boot
arrays with them); the nqp build, the Rakudo build and both suites meet no refusal with them. Held by the
cases `elemtype.*` of `vmarray-diff.nqp`, `late.elemtype` of `vmarray-serial.nqp` (the cross-read isolates
the call in `deserialize_repr_data`) and the unit tests. CStruct, CPPStruct, CUnion, CArray and
MultiDimArray are open for the next campaign.

**Zig port.** VMArray is Zig in the default build; the others are shared C.

**Fix sketch.** `MVM_6model_note_type_used(STABLE(type))` where each of these lays storage out from a type,
as P6opaque does.

## OB40. A repossession stores another width in a P6int or P6num type that is in use (added 2026-12-07)

Status 2026-12-08: fixed in the port by Task 2 of "the other known bugs" campaign (MoarVM `1bb6296c7`, P2).
The REPR data read from the row is compared with what the STable holds, before the two are exchanged;
another width (P6int, P6num) or signedness (P6int) is refused with "STable layout conflict detected during
deserialization of type ... (P6int).", and the type keeps its width. The rows `width`. Run on the five
builds of the fix (`kb2-c4`, `kb2-c3`, `kb2-zz`, and under AddressSanitizer `kb2-a4`, `kb2-az`), both
settings: `ob-repro/KB2-repossession/run.sh`, 74 rows; record `kb-repossession.md` section 6. The
serialization format and the REPR table are unchanged; nothing is fixed upstream by it.

**Where found.** Ported-bugs interlude, review of Task 2 (`pb-p6.md` section 2.4 presented repossession as
harmless: "the byte stays, and `deserialize_repr_data` sets it again"). Read only; not run.

**Location** [checked 2026-12-07 at MoarVM `bd8308995`]: serialization.c, `deserialize_stable` 2535-2537: for
an STable that is being repossessed `st->REPR->gc_free_repr_data(tc, st)` frees the REPR data it has; then,
at 2665-2666, the REPR's `deserialize_repr_data` runs. P6int's (P6int.c 223-244) reads `bits` and `unsigned`,
checks that the width is one a type can have, and stores a new REPR data with them; P6num's (P6num.c 164-182)
the same with `bits`. Neither compares what it read with what the STable held before: the old REPR data is
already freed when they run, and the STable is all they get. `st->type_has_been_used` is not touched by the
repossession, so it stays set, and the boxes and attribute slots that were made at the old width go on
existing. The Zig deserializers (`reprs/p6/int.zig`, `num.zig` `deserializeReprData`) do the same.

**What goes wrong.** After a repossession whose blob holds another width or signedness for the type than the
type had, every box of the type and every slot laid out from it is read and written through the new width:
what area D refuses of a compose (p6-differences.md D5). For a wider width a write goes past the box or the
slot.

**Reach.** A repossession writes the STable as the writer's process had it, and no compose can change the
width of a type in use any more (area D), so a blob written by a build with these fixes holds the width the
type already has. What can bring another: a crafted file, and a file written by a build before the fixes
(where a later compilation unit could compose a type of an earlier one again and repossess it).

**Zig port.** Yes, as the C: the comparison cannot be made inside the REPR's function.

**Not fixed here.** The comparison has to happen in `serialization.c` (keep the old REPR data until the new
one is read, or hand the old width to the REPR), or on a copy of the STable; `serialization.c` is not a file
of the interlude. Related: OB38 (the same block of `deserialize_stable`).

**Note 2026-12-07 ("the other known bugs", Task 2 Step 0; `kb-repossession-proposal.md` sections 3 and 4;
run).** Reproduced at MoarVM `66544e954` on `kb1-c4` and `kb1-zz` without a crafted file:
`ob-repro/KB2-repossession/width/` with `run.sh` (outputs `out/`). The unit that owns the types takes their
widths from its environment at BEGIN time, so its text and its context's handle are the same for every
width; it is compiled at 16 (32, 64) bits, the later unit against it, and again at 8 bits. Loading the later
unit: "widths before: int 8, num 32", "widths after: int 16, num 64"; four attributes holding 1, 2, 3, 4
read as `a=513 b=770 c=1027 d=4`; a bind at the new width writes over the neighbouring attribute; exit 139.
From 64 bits to 8: wrong values, exit 0. Reach, restated: besides a crafted file and a file of an older
build, a later unit loaded over an earlier unit that has the same handle and another width. The census of
that step (102,581 STable repossessions in Rakudo's build and tests) has none of a P6int or P6num type and
none with another layout. Not fixed. Proposed: compare the REPR data read with the REPR data held, in
`serialization.c`, and refuse another layout ("STable layout conflict detected during deserialization of
type %s (%s)"; the wording is the owner's). The same for P6opaque is OB50.

## OB41. CStruct, CPPStruct and CUnion give an integer member of 1, 2 or 4 bits no room (added 2026-12-07)

**Where found.** Ported-bugs interlude, Task 3 (area E): the search for every other division of a width in
bits by eight, after P6opaque's three were fixed (OB28). Read only; not run.

**Location** [checked 2026-12-07 at MoarVM `43eb7e23e`, `grep -rn 'bits */ *8' src`]:

- CStruct.c, `compose`: `bits = spec->bits` for a member whose type's spec is inlined and boxes an int, an
  unsigned int or a num (193); then `repr_data->struct_offsets[i] = cur_size; cur_size += bits / 8;` (352-353)
  and `struct_size = round_up_to_multi(struct_size, align) + bits/8;` (355).
- CPPStruct.c, `compose`: the same two lines at 344 and 346.
- CUnion.c, `compose`: `if (bits / 8 > total_size) total_size = bits / 8;` (267-268).
- nativecall.c, `MVM_nativecall_sizeof`: `((MVMP6intREPRData *)STABLE(obj)->REPR_data)->bits / 8` (874).
- Not CArray: its compose refuses an integer element type whose width is not 8, 16, 32 or 64 ("CArray
  representation can only have 8, 16, 32 or 64 bit integer elements", CArray.c 34-41), so its three divisions
  (35, 46, 57) only see whole bytes.

**What goes wrong.** P6int accepts widths of 1, 2 and 4 bits and stores a value of each as one byte
(p6-differences.md D1). A member of such a type gets an offset and no bytes: it shares its byte with the
member after it; as the last member (or the only one of a union) its byte is the first byte after what the
struct's size covers, which is the block `allocate` gets for the C struct. `nativecallsizeof` of such a type
is 0.

**Reach.** nqp, through `nqp::composetype` of a P6int type with `bits` 1, 2 or 4 that is then a member type
of a CStruct, CPPStruct or CUnion. Rakudo has no native type of those widths (OB28, "Reach"), and NativeCall's
own bit fields were not searched for.

**Zig port.** Not in a port: the three REPRs and nativecall.c are shared C. The Zig P6int keeps the one-byte
store, as the C.

**Not fixed here.** The files are not the interlude's (plan, Task 3 Step 4: entered as open for the next
campaign). A fix has to decide what a C struct member of 4 bits means (a byte, as P6opaque now gives it, or a
refusal as CArray's): that is the native-call REPRs' question, not P6opaque's.

## OB42. MVMSpeshCandidate's `describe_refs` is not in its table (added 2026-12-07)

**Where found.** Ported-bugs interlude, Task 3 (area F): the search for REPRs that hold references and have
no `describe_refs`, to see what P6str's absence had meant. Read only.

**Location** [checked 2026-12-07 at MoarVM `43eb7e23e`]: MVMSpeshCandidate.c 25-37 defines
`static void describe_refs(...)`, which reports the spesh slots as "Spesh slot entry" and the inlined static
frames as "Spesh inlined static frame"; the table's last line (171) is `NULL /* describe_refs */`. Nothing
else names the function. It has been so since the REPR was made (`c6d2d3552`, "Convert MVMSpeshCandidate to a
REPR").

**What goes wrong.** The function is dead. A heap snapshot takes a candidate's references from `gc_mark`
(`process_object` in profiler/heapsnapshot.c falls back on it), so they are all in the snapshot, with kind
unknown and no description. `gc_mark` also marks the type tuple's types, which the function does not
describe: putting the function in the table as it is would drop those references from a snapshot (a REPR
with `describe_refs` is not asked for its `gc_mark`).

**Reach.** Every heap snapshot of a process that has specialised code. No memory is at risk.

**Zig port.** Not in a port: shared C.

**Fix sketch.** Add the type tuple's types to the function, then name it in the table.

## OB43. P6opaque names the positional slot when it reports a second associative delegate (added 2026-12-07)

**Where found.** Ported-bugs interlude, Task 3 (area E), reading `compose` for the layout. Read only.

**Location** [checked 2026-12-07 at MoarVM `43eb7e23e`]: P6opaque.c, `compose`, 1009-1017. When a second
attribute is an `associative_delegate` the code saves a slot for the message, frees the REPR data and throws:

```c
                    MVMint16 pos_del_slot = repr_data->pos_del_slot;
                    free_repr_data(repr_data);
                    MVM_exception_throw_adhoc(tc,
                        "While composing %s: Duplicate associative delegate attributes: %d and %"PRId64, MVM_6model_get_stable_debug_name(tc, st), pos_del_slot, cur_slot);
```

It is the block for the positional delegate (986-994) repeated, with the message changed and the slot not:
`repr_data->ass_del_slot` is meant.

**What goes wrong.** The message names the positional delegate's slot (or -1 when the class has none) as the
first of the two associative delegates. Nothing else.

**Reach.** A class with two `associative_delegate` attributes, in nqp or Rakudo.

**Zig port.** Not in a port: shared C.

**Fix sketch.** Save and print `repr_data->ass_del_slot`.

## OB44. A mixin into an object of a class that was read from a file with stub attribute types writes past the new body (added 2026-12-07)

Status 2026-12-07: fixed in the port by Task 1 of "the other known bugs" campaign (MoarVM `5284efcb0` C,
`8e0013c8c` Zig; tests `4cc604094`; record `kb-ob44.md`). The fix is in P6int and P6num, not in P6opaque: a
stubbed type reads its REPR data when it is stubbed (`deserialize_stable_size`) and answers its own width,
so the class read from the file has the layout its compose made. The serialization format, `serialization.c`,
`P6opaque.c` and `change_type` are unchanged; `change_type` still compares classes only. Run on the three
builds of the fix (`kb1-c4`, `kb1-c3`, `kb1-zz`), both settings: `run.sh` 162 rows, all exit 0 (54 of the
162 exit 139 on the branch's start, `out-base-kb/`); `run-rakudo.sh` 36 rows, all exit 0 (18 exit 139
before); `MixBase` and the Rakudo module's `Holder` read from the file are 48 bytes (72 before); outputs in
`out-fixed/`. The two things listed below as not run were run: the widths of 1, 2 and 4 bits and a role
with no attribute fail on the start as the others do and pass with the fix. Not fixed upstream.

**A second form, by repossession (added 2026-12-07 by the same task; run).** No mixin and no `change_type`
is needed. A later compilation unit that changes the class's STable (here: its type check cache, in a
`BEGIN` block) repossesses it; `deserialize_stable` frees the REPR data and P6opaque's
`deserialize_repr_data` works the offsets out again, from attribute types that are whole by then, while
the STable keeps the size it has (the only check of the two is an `assert`, P6opaque.c 1312). The offsets
move under the objects that exist. `ob-repro/OB44-mixin-stub-layout/run-repossess.sh` (`repossess/`,
`out-repossess/repossess-summary.tsv`): on `pb2-c4`, `pb2-c3`, `pb2-zz`, both settings, an object bound to
`a=1 b=2 c=3 d=4` reads `a=1 b=0 c=0 d=0` after the second unit is loaded and the process ends in a
segmentation fault (6 rows, exit 139); on the three builds of the fix it reads as bound, a new object too,
and a collection is survived (6 rows, exit 0). Closed by the same fix, since the first layout is now the
real one. A repossession after which an attribute type answers another width than at the first layout is
OB40; the window inside the repossession is OB47.

**Where found.** Ported-bugs interlude, review of Task 3 (the reviewer ran `MixOne.nqp` and `usemix.nqp` on
the start build while checking `pb-layout.md` 3.4, which said `change_type` needed no change). Entered by
Task 4 Step 0, which ran the reviewer's programs again and added the ones that show the sizes, the values and
the other widths. Every statement marked [ran] is from `ob-repro/OB44-mixin-stub-layout/` (`run.sh`,
`run-rakudo.sh`; outputs in `out-start/` for the start builds `pb0-c4`, all REPRs in C, and `pb0-zz`, the
default, both specialiser settings).

Run again 2026-12-07 at the end of Task 4, on the pair `pbt-c4` (all REPRs in C) and `pbt-zz` (default) built
at MoarVM `129f3fae1`, both settings (`out-tip/`, load 1.13 to 1.57 before the runs): every row of
`summary.tsv` (72 cases, 20 of them exit 139) and of `rakudo-summary.tsv` (20 cases, 8 of them exit 139) is
the start builds' row. Still open, unchanged by Tasks 2 to 4 of the interlude.

**Location** [checked 2026-12-07 at MoarVM `46c3c9ebd`].

- P6opaque lays a class that is read from a file out twice, each time from what the flattened attribute
  types answer for their storage spec at that moment: the object's size in `deserialize_stable_size`
  (P6opaque.c 1067-1097, called when the STable is stubbed) and the offsets in `deserialize_repr_data`
  (1290-1310).
- A type of the same file that has not been read yet is a stub STable without REPR data, and P6int's and
  P6num's `get_storage_spec` answer a stub with their default: 64 bits (the Zig REPRs the same). So every
  native attribute whose type is such a stub gets eight bytes, whatever its width (`pb-survey.md` 1.3,
  `pb-layout.md` 3.6).
- A mixin type is made in the running process (`NQPClassHOW.generate_mixin`, Rakudo's
  `Metamodel::Mixins`): its compose asks the same attribute types, which are whole by then, and lays the
  parent's attributes out at their real widths.
- `change_type` (P6opaque.c 1394-1442) checks that the object is concrete, that both types are P6opaque,
  that the new one is a mixin type, and that the two name maps list the same classes (`class_key`) in the
  same order. It does not compare the offsets or the flattened types of the classes they share.
- When the sizes differ it calls `allocate_replaced_body` (1322-1344): `new = MVM_calloc(1, new_size);
  memcpy(new, old, old_size);`. With the old size the larger, the copy runs past the new block.

**What goes wrong** [ran]. `same-file/MixOne.nqp` declares `native mix_byte is repr('P6int') is
nativesize(8)` and a class with four attributes of it and one object attribute; it is compiled to
`MixOne.moarvm`. `usemix.nqp` loads it, makes an object, binds 1, 2, 3, 4 and a string, and mixes a role with
one attribute in.

- The sizes a heap snapshot records (`sizes.nqp`, `heap-snapshot-sizes.py`): objects of the class read from
  the file have **72 bytes** (a 24-byte header, the 8-byte body header, four attributes of 8 bytes, the
  object attribute); objects of the mixin type have **56 bytes** (four attributes of 1 byte, padding, two
  object attributes). The rebless therefore copies 48 bytes into a block of 32. With the native type in a
  file of its own (`own-file/`) or everything in one process the class's objects have 48 bytes and the
  rebless grows the body.
- `usemix.nqp` prints `before: a=1 b=2 c=3 d=4` and ends with a segmentation fault (exit 139) before it
  prints the line after the mixin, on `pb0-c4` and `pb0-zz`, with the specialiser and without. A backtrace of
  one run on `pb0-c4` (gdb, specialiser off) has the fault in `MVM_callsite_drop_positionals`, called from a
  dispatch program's recording: not in the copy but in what the copy overwrote or what was read through the
  new layout afterwards.
- `inproc.nqp` (the same declarations and the mixin in one process) and `own-file/usemix.nqp` (the native
  type compiled to a file of its own, so that it is whole when the class is read) print `after:  a=1 b=2 c=3
  d=4`, `obj: hello` and, for the second, `survived gc`: exit 0.
- **Without a copy** (`values/`): a class of two 8-bit attributes and nothing else has 16 bytes of attributes
  read from the file, and its mixin type has 16 too (two bytes, padding, the role's object attribute), so
  nothing is copied and only the STable changes. The program prints `after:  a=1 b=0` (`$!b` is read at byte
  1 of a body that has it at byte 8) and then segfaults in the collection it forces: the role's object
  attribute lies on the eight bytes that hold `$!b`'s 2. In one process: `after:  a=1 b=2`, `survived gc`.
- **The other widths** (`run.sh` changes the native type of `same-file/` with `sed`):

  | attribute type | across the file | in one process |
  |---|---|---|
  | P6int 8 bits | segfault after `before:` | as bound |
  | P6int 16 bits | segfault after `before:` | as bound |
  | P6int 32 bits | `after:  a=1 b=0 c=2 d=0`, then segfault | as bound |
  | P6num 32 bits | `after:  a=1 b=0 c=2 d=0`, then segfault | as bound |
  | P6int 64 bits, P6num 64 bits (controls) | as bound, `obj: hello`, `survived gc` | as bound |

  So it holds for every P6int width under 64 bits that an attribute of a real program has (8, 16, 32; the
  widths of 1, 2 and 4 bits were not run: since OB28's fix they take one byte, as 8 bits does) and for P6num
  at 32 bits. It is not a consequence of the interlude's fixes: the start builds are the branch before any
  of them.

All of the above is the same on `pb0-c4` and `pb0-zz` and with the specialiser on and off (72 lines of
`out-start/summary.tsv`).

**Rakudo** [ran: `run-rakudo.sh`, the checkout's `rakudo-m` at `96e42c25eb` with the prefix's library;
`out-start/rakudo-summary.tsv`].

- *A user module reaches it.* `rakudo/lib/OB44Narrow.rakumod` declares `my native narrow8 is repr('P6int')
  is Int is nativesize(8)` and a class `Holder` with four attributes of it and an object attribute.
  `use-narrow.raku` loads the module (precompiled by the run), makes an object and does `$o does Extra`: it
  prints `before: a=1 b=2 c=3 d=4` and segfaults (exit 139), in the run that precompiles the module and in
  the next one, on both builds and both settings. The same declarations in the program itself
  (`inproc-narrow.raku`) print `after:  a=1 b=2 c=3 d=4`, `obj: hello`, `survived gc`. The snapshot
  (`sizes.raku`): `Holder` 72 bytes, `Holder+{Extra}` 56.
- *The setting's own case does not.* CORE declares `int8` (`natives.rakumod`) and `class Hyper` with three
  `int8` attributes (`Hyper.rakumod`) in one compilation unit. `hyper.raku` mixes a role into a `Hyper`
  object and reads the three attributes back unchanged, exit 0; the snapshot has `Hyper` at 48 bytes (the
  real widths) and `Hyper+{Extra}` at 56. `int8` is whole when `Hyper` is read in these runs. Whether that
  holds for every order in which a program can come to ask the setting for the two was not examined.

So the reach in Rakudo is a module that declares a native type of its own (with `is nativesize`) and a class
with attributes of it in one file, and a caller that mixes into an instance. A class that uses the setting's
native types (`int8`, `int32`, `num32`, ...) from another compilation unit has them whole and is not
affected, as `own-file/` shows for nqp.

**Not run.** An upstream MoarVM build (the code of all five places is upstream's; the port did not change
it); AddressSanitizer; the widths of 1, 2 and 4 bits; a role with no attribute (the mixin type then has the
real widths and a smaller size still).

**Zig port.** Not in a port: P6opaque is shared C. The Zig P6int and P6num answer a stub with the same
default as the C ones (`reprs/p6/shared.zig`), which is what the C does and what `get_storage_spec` of a
stub has always done.

**Not fixed here.** P6opaque's layout is outside Task 4 of the interlude (VMArray), and the fix is a design
question:

- make the layout of a class read from a file the one its compose made: `deserialize_stable_size` and
  `deserialize_repr_data` would have to see whole attribute types (force their STables, as VMArray's and
  MultiDimArray's `deserialize_repr_data` do with `MVM_serialization_force_stable`; whether that can be done
  from `deserialize_stable_size`, which runs while an STable is being stubbed, was not examined), or the
  REPR data would have to carry the offsets (a format change);
- or make `change_type` see the difference: compare the offsets and flattened types of the shared classes
  and refuse, or copy attribute by attribute. That closes the memory damage and leaves the two layouts.

Related: `pb-layout.md` 3.6 (the observation), 3.4 (the row for `change_type`, corrected), OB28 (the
sub-byte room), OB31 (another reader that trusts an offset).

## OB45. A repossession stores another element kind in a VMArray type that is in use (added 2026-12-07)

Status 2026-12-08: fixed in the port by Task 2 of "the other known bugs" campaign (MoarVM `1bb6296c7`, P2):
a row whose slot type or element size is not the type's is refused with the layout conflict text. The
element type itself is not compared. The rows `kind`. Run on the five builds of the fix (`kb2-c4`, `kb2-c3`,
`kb2-zz`, and under AddressSanitizer `kb2-a4`, `kb2-az`), both settings: `ob-repro/KB2-repossession/run.sh`,
74 rows; record `kb-repossession.md` section 6. The serialization format and the REPR table are unchanged;
nothing is fixed upstream by it.

**Where found.** Ported-bugs interlude, Task 4, reading `deserialize_repr_data` of VMArray.c for the lines
area G adds to it. Read only; not run. It is OB40 for the array.

**Location** [checked 2026-12-07 at MoarVM `129f3fae1`]: serialization.c, `deserialize_stable` 2535-2537: for
an STable that is being repossessed `st->REPR->gc_free_repr_data(tc, st)` frees the REPR data it has
(VMArray.c 134-136); then, at 2665-2666, the REPR's `deserialize_repr_data` runs (VMArray.c 1574-1595). It
allocates new REPR data, reads the element type the blob names and works the slot kind and element size out
from that type's storage spec. Nothing compares the result with the kind the type had: the old REPR data is
freed before the function runs. `st->type_has_been_used` stays set, and the arrays that were made with the
old kind go on existing with their slots laid out for it. The Zig `deserializeReprData`
(`reprs/vmarray/serial.zig`) does the same.

**What goes wrong.** After a repossession whose blob names an element type of another kind than the type
had, every array of the type is read and written as the new kind: an object array's pointers as integers or
strings, or a narrow kind's storage as a wider one (a read or write past the block), which is what #2081's
rule and OB11's refuse of a compose.

**Reach.** As OB40's: a repossession writes the STable as the writer's process had it, and with #2081's rule
and OB11's refusal no compose in the writer can change the kind of a type that was read from a file (it
counts as used; a type with an element type keeps its kind). What can bring another kind: a crafted file,
and a file written by a build before those fixes.

**Not read.** MultiDimArray's `deserialize_repr_data` (it works the kind out the same way; whether it has
the same hole was not examined).

**Zig port.** Yes, as the C.

**Not fixed here.** As OB40: the comparison has to happen in `serialization.c` (keep the old REPR data until
the new one is read), which is not a file of Task 4.

**Note 2026-12-07 ("the other known bugs", Task 2 Step 0; `kb-repossession-proposal.md` sections 3 and 4;
run).** Reproduced at MoarVM `66544e954` on `kb1-c4` and `kb1-zz` without a crafted file, in OB40's way:
`ob-repro/KB2-repossession/kind/` with `run.sh` (outputs `out/`). An `int64`, object or string array type
repossessed as `int8`: the live arrays read as other integers, exit 0. An `int8` or `num` array type
repossessed as an object array: exit 139 at the first element read. The census has 2,854 repossessions of
VMArray types (`array`, `IterationBuffer`, by Rakudo's `CORE.c`), none with another kind or element type.
For the comparison: VMArray's `get_elem_storage_spec` answers the same for an 8-bit and a 64-bit integer
array, so the kind and the element size have to be read from the REPR data (a prototype that compared the
answer let `int64` to `int8` through). MultiDimArray's `deserialize_repr_data` was read: it works the kind
out the same way and compares nothing (OB50); with a count of 0 it stores nothing (OB55). Not fixed.

## OB46. The specialiser folds `objprimspec` of a type that can still be composed (added 2026-12-07)

**Where found.** Ported-bugs interlude, the final review of the whole branch (`pb-final-review.md`, finding
1), looking for a reader of a type's storage spec that the "used" byte does not know. Run.

**Location** [checked 2026-12-07 at MoarVM `fa97e6689`]: optimize.c, `optimize_objprimspec`, 560-567. When
the type of the operand is known, the instruction becomes a constant:

```c
        ins->info                   = MVM_op_get_op(MVM_OP_const_i64_16);
        result_facts->flags        |= MVM_SPESH_FACT_KNOWN_VALUE;
        result_facts->value.i       = REPR(obj_facts->type)->get_storage_spec(tc, STABLE(obj_facts->type))->boxed_primitive;
```

Nothing on that path calls `MVM_6model_note_type_used`. The interlude marks a type where its `allocate`
runs, where a fast allocation of it is emitted, where a slot or an array is laid out from it and where it is
read from a file (`pb-mechanism.md`); a question about its spec that the specialiser answers once and keeps
is none of these.

**What goes wrong.** A P6int type that was never composed and has no object answers 1 (a signed integer).
The constant 1 is compiled into the routine. The type's first compose, with `unsigned => 1`, is accepted
(neither byte is set), and from then on the type answers 10 and the specialised routine still answers 1. A
wrong introspection value; no memory is read or written at a wrong width, because `boxed_primitive` does
not carry the width. P6num always answers 2, so only P6int's signedness can go stale this way. It
contradicts the wording of commit `58f1ce770` and of the spec's area D, which say that code specialised for
a type is protected: only fast allocations are.

**Run.** `ob-repro/OB46-objprimspec-fold/primspec.nqp` (the reviewer's program): 200,000 calls of a routine
that asks `nqp::objprimspec` of a new P6int type, then the compose. With `MVM_SPESH_BLOCKING=1`, on the
start builds `pb0-c4` and `pb0-zz` and on the tip builds `pb1-c4`, `pb1-c3` and `pb1-zz` alike:
`compose ok`, then `after compose, specialised ask: 1; direct: 10`. With `MVM_SPESH_DISABLE=1`, on the same
five: `specialised ask: 10; direct: 10`. Outputs: `out-<build>-<setting>.txt` beside the program.

**Not run.** args.c, `prim_spec` (79-89), reads the spec of a parameter's type when a call's arguments are
specialised, for a type object as well as for an instance, and marks nothing either. What a compose after it
would leave stale was not worked out. (`cmp_prim_spec`, 91-110, asks only about concrete objects, and a type
with an object is marked.)

**Reach.** A type created, asked for its primitive spec in hot code, and composed for the first time
afterwards. None found in nqp or Rakudo: both native HOWs compose in the compilation that declares the type
(`pb-survey.md` section 2; its two composes after a spec query both say what the type already is).

**Zig port.** Not in a port: shared C (the specialiser). Older than the interlude.

**Fix sketch.** Mark the type where the specialiser keeps an answer taken from its spec (one call of
`MVM_6model_note_type_used` in `optimize_objprimspec`, and in `prim_spec` if the reading there confirms it),
so that the refusal of area D covers it; with the other spec readers of OB39.

## OB47. A repossessed STable is in use between the free of its REPR data and the store of the new one (added 2026-12-07)

Status 2026-12-08: fixed in the port by Task 2 of "the other known bugs" campaign (MoarVM `44e05a5fb`, P1;
see OB38's status line). The STable holds what it held while its row is read: a collection inside the read
marks through whole REPR data (`window-gc` on a build with the collection hook: exit 139 before, 0 after, 20
of 20 further runs), and a class stubbed inside the read gets the type's own width (the rows `window`). What
is left between threads is in the record, section 4.1: a reader of the type check cache without a lock can
pair one cache's length with the other's array during the exchange. Run on the five builds of the fix
(`kb2-c4`, `kb2-c3`, `kb2-zz`, and under AddressSanitizer `kb2-a4`, `kb2-az`), both settings:
`ob-repro/KB2-repossession/run.sh`, 74 rows; record `kb-repossession.md` section 6. The serialization format
and the REPR table are unchanged; nothing is fixed upstream by it.

**Where found.** "The other known bugs" campaign, Task 1 (OB44; `kb-ob44.md` section 7), while working out
what a cleared pointer in P6int's and P6num's `gc_free_repr_data` changes for OB38's window, and which places
read an STable that is not whole during deserialization. Read only; not run. No program shows it.

**Location** [checked 2026-12-07 at MoarVM `7e465eaca`; the text of `serialization.c` is upstream's]:

- `deserialize_stable` frees the REPR data of a repossessed STable first (2535-2537), then reads the HOW,
  WHAT, WHO, the type check cache and the rest of the row (2545-2661), and only then calls
  `deserialize_repr_data` (2665-2666), whose last statement stores the new pointer. OB38 is what a throw in
  between leaves behind. This entry is what happens in between without any throw.
- The reads in between demand objects and STables (`MVM_serialization_read_ref`, `read_obj_ref`). A demand
  on another serialization context takes that context's mutex (2821, 2913), and `MVM_reentrantmutex_lock`
  marks the thread blocked for the collector while it takes a mutex it does not hold (ReentrantMutex.c
  144-148): a collection that another thread starts can run then. Upstream's comment at the type check
  cache (2558-2560) says the same of this function: "deserializing an object may trigger GC, so make sure a
  gc_mark of the half-deserialized stable only sees the already deserialized objects".
- A demand on the same context stubs what it needs (`stub_object`, `stub_stable`), which calls the REPR's
  `deserialize_stable_size` of the STable it stubs.

**What goes wrong.**

1. *The collector.* A collection in the window that traces the STable calls its `gc_mark_repr_data`, and one
   that traces an object of the type calls `gc_mark`; both read the REPR data. For every REPR whose
   `gc_free_repr_data` leaves the pointer (all of them but, since OB44's fix, P6int and P6num) that is the
   freed block: P6opaque reads `flattened_stables`, `auto_viv_values`, the name maps and
   `gc_obj_mark_offsets` out of it (P6opaque.c 125-135, 164-197), VMArray and MultiDimArray the element
   type. Use after free, and whatever the freed block holds is taken for pointers and offsets.
2. *A layout.* An STable that is stubbed in the window and is sized from the repossessed type's storage spec
   (P6opaque's `deserialize_stable_size`, for a class with an inline attribute of that type) reads the spec
   in the window. P6int and P6num answered from the freed block until OB44's fix. Since it they clear the
   pointer and answer the default there, 64 bits: defined, and still not the type's width when the type is
   narrower. The class then has eight bytes for the attribute and its `deserialize_repr_data`, which runs
   after the window, the real width: the two layouts of OB44 again, for that class.

**Reach.** 1: a process with more than one thread, in which one thread reads a repossessed STable while
another starts a collection that traces that STable or an object of its type (a full collection, or one for
which the STable is among the roots of the old generation). P6opaque STables are repossessed in ordinary
programs (a later compilation unit changes a class of an earlier one). Not observed, and no program was
written. 2: an object that the repossessed native type's row names directly (its WHO, an entry of its type
check cache, a parameter of a parameterization) and whose class is in the same context, has an inline
attribute of that type and is not stubbed yet. No file that nqp or Rakudo writes is known to have that
shape; a crafted one can.

**Zig port.** Not in a port: `serialization.c` is shared C. The Zig P6int and P6num clear the pointer as the
C ones do (OB44's fix), so form 2 reads the default in both.

**Fix sketch.** With OB38's: the old REPR data has to stay whole, or be gone from the STable, for as long as
anything can reach the STable. Clearing the pointer in `deserialize_stable` (OB38's sketch) turns form 1
into a null pointer for the REPRs that do not test it (P6opaque's `gc_mark` reads `repr_data` unchecked) and
leaves form 2 as it is now. Reading the new REPR data before the old is freed (the REPR's
`deserialize_repr_data` stores into the STable, so the free would have to take the old block, not the
STable) closes both; that is a change to the REPR interface or to every `deserialize_repr_data`, and the
owner's design question.

**Note 2026-12-07 ("the other known bugs", Task 2 Step 0; `kb-repossession-proposal.md` sections 2, 3.2 and
4; run).** No longer read only. At MoarVM `66544e954`, `ob-repro/KB2-repossession/window/` with `run.sh`:

- *A third form, with one thread and no crafted file* (`kb1-c4`, `kb1-zz`: exit 139; with the C library's
  allocator: exit 0 and an object silently emptied). Three units compiled consistently. The row of the
  repossessed class names a type of a third context that has not been read; the demand runs that context's
  whole work loop, which reads an object of the repossessed class through P6opaque's `deserialize`, inside
  the window. An instrumented build prints the two events before the crash.
- *Form 2 runs* (the class stubbed in the window; review finding M4 of Task 1): a class with four inline
  attributes of a repossessed 8-bit type, named in that type's type check cache, then a mixin. No symptom
  with mimalloc; with the C library's allocator "malloc(): invalid size (unsorted)", exit 134. The
  instrumented build: 48 bytes of body copied into a block of 32. The "Reach" above said no file that nqp
  writes is known to have the shape: `window/KBStubB.nqp` is one.
- *Form 1 runs with a hook* (scratch builds only): a second thread starts collections, the loading thread
  is marked blocked where the REPR data has just been freed: exit 139 in 66 of 66 runs on three builds
  (`window-gc-repeated.txt`). Without a hook it is a race on a blocking mutex acquisition. The census counted such acquisitions inside the windows of
  `augment`ed types (a Raku module that augments `Int`: one per load).
- The census: in 102,581 windows of Rakudo's build and tests no object of the window's type was stubbed or
  read, no reference to it resolved by a REPR, and no mutex taken that the thread did not hold.

Not fixed. Proposed with OB38: the second STable (a prototype, scratch builds only, closes all three forms
in the runs above; with the same hook it survives 66 of 66 runs; the proposal's section 5.1).

## OB48. CStruct, CPPStruct and CUnion read their REPR data's counts unchecked and leak when a read throws (added 2026-12-07)

**Where found.** "The other known bugs" campaign, Task 1 (OB44), reading the `deserialize_repr_data` of the
native-call REPRs for the survey of `kb-ob44.md` section 7.3. Read only; not run.

**Location** [checked 2026-12-07 at MoarVM `7e465eaca`; upstream's text]: CStruct.c 881-926, CPPStruct.c
833-878, CUnion.c 771-816 (the three functions are the same text).

- The REPR data and four arrays are allocated from `num_attributes` as it comes from the blob, before the
  loop that reads the attributes; `num_classes` and `num_slots` are read later and each sizes an array of
  `1 + count` entries, filled by a loop `for (i = 0; i < count; i++)` and closed with an end marker at
  index `i`.
- None of the three counts is checked. With a count of -1 the array has no room and the end marker is
  written at index 0, past the 0 bytes that were asked for (16 bytes for the name map, 4 for the slots;
  the allocator returns a small block for a request of 0, so the write may land in that block's own slack:
  undefined by the letter, not shown to damage anything, noted 2026-12-07 by the reviewer of the task that
  found the entry); a smaller count
  asks `MVM_malloc` for a size near 2^64 and ends the process; a count larger than the data loops until a
  read throws.
- Every read in the function can throw ("Read past end of serialization data buffer"); the blocks
  allocated before it are then unreferenced, as OB36's were for P6int and P6num.

**What goes wrong.** A write past a heap block, or a leak, from a blob whose counts are wrong.

**Reach.** A damaged or crafted precompiled file with a type of one of these REPRs. Not reachable from data
a correct build writes.

**Zig port.** Not in a port: shared C.

**Not looked at.** The same two questions for P6opaque's, MultiDimArray's and the other REPRs'
`deserialize_repr_data` (VMArray's order of allocation and read is noted under OB36).

**Fix sketch.** Read and check before allocating, as OB36's fix does; refuse a negative count.

## OB49. The type check cache of a repossessed STable is freed with its length left (added 2026-12-07)

Status 2026-12-08: fixed in the port by Task 2 of "the other known bugs" campaign (MoarVM `44e05a5fb`, P1):
the cache and its length are read into the second STable and exchanged together; the repossessed STable
never has a null array with a length. Run on the five builds of the fix (`kb2-c4`, `kb2-c3`, `kb2-zz`, and
under AddressSanitizer `kb2-a4`, `kb2-az`), both settings: `ob-repro/KB2-repossession/run.sh`, 74 rows;
record `kb-repossession.md` section 6. The serialization format and the REPR table are unchanged; nothing is
fixed upstream by it.

**Where found.** "The other known bugs", Task 2 Step 0 (`kb-repossession-proposal.md` section 3.1), reading
what else `deserialize_stable` frees beside the REPR data, then run.

**Location** [checked 2026-12-07 at MoarVM `66544e954`; upstream's text]: `deserialize_stable` 2538
(`MVM_free_null(st->type_check_cache)`), 2545-2550 (the reads of the HOW, WHAT, WHO and the old method
cache), 2553-2554 (the new length read, `st->type_check_cache_length = 0`). Readers of the pair: the
collector (`collect.c` 371-372, `collect.zig` 592: `type_check_cache_length` entries of the array are
marked), `MVM_6model_istype_cache_only` (`6model.c` 31-32, which tests the pointer).

**What goes wrong.** Between 2538 and 2554 the STable has a null cache and its old length. A collection
there marks through the null array. After a throw there the state stays.

**Run.** `ob-repro/KB2-repossession/throw/`, damage `who` (the read of the WHO throws): after the caught
exception a collection is exit 139, on `kb1-c4` and `kb1-zz`, also for a P6int type, whose REPR data
pointer is cleared and which has no REPR data to mark; with the throw later in the row (damage
`repr-data`, the cache replaced by then) the same program survives the collection. `nqp::istype` of an
object against its own class answers 0 after the throw at the WHO.

**Reach.** A damaged file and a caught exception; or a collection started by another thread while one of
the four reads blocks. Related, read only: the op `settypecache` frees the old array at once and stores the
pointer before the length (`interp.c` 2490-2493), the same pair for a reader in another thread (OB37's
kind).

**Zig port.** Not in a port: shared C.

**Fix sketch.** Goes with OB38's as proposed: the new cache is read aside and the pointer and length are
exchanged when it is whole. On its own: set the length to 0 before the free.

## OB50. A repossession stores another layout in a P6opaque type that has objects (added 2026-12-07)

Status 2026-12-08: fixed in the port by Task 2 of "the other known bugs" campaign (MoarVM `1bb6296c7`, P2),
for P6opaque and for MultiDimArray, NativeRef, CArray, CStruct, CPPStruct and CUnion: what is compared for
each is in the record, section 1. The rows `layout`, `multidim`, `nativeref`, `carray`, `struct`. One limit
stays: the name map of a struct class is compared by its names and slots only when it is a VM hash (nqp);
when it is an object of a serialization context (Raku's `Hash`) the row holds a reference to it, and a unit
compiled against a build of the struct whose members were only renamed is not refused. Run on the five
builds of the fix (`kb2-c4`, `kb2-c3`, `kb2-zz`, and under AddressSanitizer `kb2-a4`, `kb2-az`), both
settings: `ob-repro/KB2-repossession/run.sh`, 74 rows; record `kb-repossession.md` section 6. The
serialization format and the REPR table are unchanged; nothing is fixed upstream by it.

**Where found.** "The other known bugs", Task 2 Step 0 (`kb-repossession-proposal.md` section 3),
generalising OB40 and OB45; `kb-ob44.md` 7.1 had the half of it that concerns `st->size`.

**Location** [checked 2026-12-07 at MoarVM `66544e954`]: `deserialize_stable` 2535-2537 and 2665-2666;
P6opaque's `deserialize_repr_data` (`P6opaque.c` 1175-1320) builds the new offsets, flattened STables and
name map from the blob and looks at nothing the STable had; `deserialize_stable_size` is not called for a
repossessed STable, so `st->size` is the old layout's.

**Run.** `ob-repro/KB2-repossession/layout/` on `kb1-c4` and `kb1-zz`, no crafted file (OB40's way: the
class is built at BEGIN time with a number of attributes from the environment). Four attributes in the
process, one in the repossession: the live objects' other three are gone ("no such attribute"). One in the
process, four in the repossession: exit 139 (objects of 24 bytes read and written at the offsets of four
attributes).

**Read only.** MultiDimArray, NativeRef, CArray, CStruct, CPPStruct and CUnion store what the blob has in
the same way. A CStruct class was repossessed by a Raku `augment` in the census, with the same layout.

**Reach.** As OB40's note of this date. The census has 82,603 repossessions of P6opaque types, none with
another layout or name map; four types (`Map`, `Hash`, `Stash`, `TypeEnv`) get another auto-vivification
value at every Rakudo start, which is not layout.

**Zig port.** Not in a port: shared C.

**Fix sketch.** The comparison proposed for OB40 and OB45, for P6opaque: number of attributes, offsets,
flattened STables, name map.

## OB51. `repossess` checks neither the slot nor the REPR of an STable repossession (added 2026-12-07)

Status 2026-12-08: fixed in the port by Task 2 of "the other known bugs" campaign (MoarVM `bfdd27f90`, P3):
`repossess` refuses a slot outside the unit's STables table and a row that names another REPR than the
STable has, with the conflict text it already had, before the STable is touched. The rows `repr` (three of
five ended in 139 before). Run on the five builds of the fix (`kb2-c4`, `kb2-c3`, `kb2-zz`, and under
AddressSanitizer `kb2-a4`, `kb2-az`), both settings: `ob-repro/KB2-repossession/run.sh`, 74 rows; record
`kb-repossession.md` section 6. The serialization format and the REPR table are unchanged; nothing is fixed
upstream by it.

**Where found.** "The other known bugs", Task 2 Step 0, reading `repossess`. Read only; not run.

**Location** [checked 2026-12-07 at MoarVM `66544e954`; upstream's text]: `repossess` 3081-3104. The object
branch refuses a slot outside the context ("Invalid object repossession slot", 3048-3050); the STable
branch passes its slot to `MVM_sc_set_stable` and to the work list unchecked. The row of the unit's STables
table for that slot begins with the REPR's name; only `stub_stable` reads it (2530), for an STable that is
new.

**What goes wrong.** The row is read into an STable of whatever REPR the original has, by that REPR's
functions; a slot outside the table is read as a row.

**Reach.** A damaged or crafted file; a later unit over an earlier one that has the same handle and other
indices. A consistent writer writes the STable's own REPR.

**Zig port.** Not in a port: shared C.

**Fix sketch.** Two comparisons in `repossess` before the STable is moved, refused with the text of the
conflict at 3089 or one of its own.

## OB52. P6opaque's `allocate_replaced_body` reads past the body of an object repossessed again as a mixin (added 2026-12-07)

Status 2026-12-08: fixed in the port by Task 2 of "the other known bugs" campaign (MoarVM `3bd9ddd23`, P4):
the size of the source is the size the object was allocated with when the body is its own, and the copy
takes no more than the source holds and the new block takes. Shown by the note of an instrumented scratch
build (the copy read 56 bytes out of a body of 24 before, 24 after) and by a census of 87,059 calls with
none past either end; AddressSanitizer does not see inside the collector's heap. Record section 6.3.

**Where found.** Row 6 of the P6opaque table (`traces/llm/egm/p6opaque-port/concepts_brief.md`), inferred
there; confirmed by "the other known bugs", Task 2 Step 0 (`kb-repossession-proposal.md` section 3.3).

**Location** [checked 2026-12-07 at MoarVM `66544e954`; upstream's text]: `P6opaque.c`
`allocate_replaced_body` 1322-1344: `old = body->replaced ? body->replaced : body`, `old_size =
STABLE(obj)->size - sizeof(MVMObject)`, `memcpy(new, old, old_size)`. `deserialize` 1351-1352 calls it
with the object's own type when `root->header.size != st->size` and there is no replaced body.
`serialization.c` `repossess` 3065-3069 frees the replaced body of a repossessed object and clears its own.

**What goes wrong.** An object allocated as class C, made a mixin M by one unit (its type is M, its
attributes are in a replaced body), is repossessed again by a second unit with type M. The replaced body
is freed, the type stays, and `deserialize` allocates a new one: `old` is the object's own body (C's
size), `old_size` is M's. The copy reads M's size out of C's body.

**Run.** `ob-repro/KB2-repossession/body/`, three files that nqp writes. On every build exit 0 and the
right values (`deserialize` writes every attribute afterwards). The instrumented scratch build's note:
"the object was allocated with 24 bytes of body, has_replaced_body=0, the copy reads 56 bytes into a new
block of 56". No tool that watches memory was available (OB15c; no valgrind).

**Reach.** Any object mixed into at compile time by one unit and written to again by a later one. The
census has no such call in 87,059 (nqp's and Rakudo's builds and tests).

**The other direction.** With an object larger than its type says, the copy writes past the new block:
OB44, and OB47's second form.

**Zig port.** Not in a port: shared C.

**Fix sketch.** The size of the source is the object's `header.size` when there is no replaced body, and
the copy takes the smaller of the two sizes.

## OB53. A throw inside the reader that is not `fail_deserialize`'s leaves its bookkeeping raised (added 2026-12-07)

**Where found.** "The other known bugs", Task 2 Step 0, asking what a caught exception of OB38's kind
leaves besides the STable. Read only; not run.

**Location** [checked 2026-12-07 at MoarVM `66544e954`; upstream's text]: `MVM_serialization_deserialize`
sets the gen2 default and `working` around `work_loop` and clears them after it; the demand functions lock
the context's mutex, raise `working`, run the loop when the count is 1, and undo all three afterwards.
`fail_deserialize` (1500-1518) frees the reader and clears the gen2 default once. An exception thrown by a
REPR's function (P6int's "Unsupported int size", P6opaque's "unbox slot out of range") or by any other
callee unwinds past all of it.

**What goes wrong.** After such an exception is caught: `tc->allocate_in_gen2` stays raised (the thread
allocates in the old generation from then on), the reader's `working` stays raised (a later demand on the
context stubs what it needs and never reads it), and a mutex taken by a demand stays held (the same thread
can take it again; another thread waits).

**Reach.** A damaged file, a caught exception, and the process going on.

**Zig port.** Not in a port: shared C.

**Fix sketch.** Not looked at. The REPRs' throws would have to go through the reader, or the reader's
entry points would have to catch.

## OB54. The container data of a repossessed container type is freed and zeroed before the new one is read (added 2026-12-07)

**Where found.** "The other known bugs", Task 2 Step 0, listing everything `deserialize_stable` replaces
in a repossessed STable. Read only; not run.

**Location** [checked 2026-12-07 at MoarVM `66544e954`; upstream's text]: `deserialize_stable` 2590-2600
(`cc->set_container_spec(tc, st)`, then the spec's `deserialize`) and 2669-2670 (`post_deserialize`, after
the REPR data). `containers.c` `value_desc_cont_set_container_spec` 405-411 frees the data the STable has
and stores a zeroed block; `deserialize` fills the code objects and names; `post_deserialize` works out the
attribute offsets. `code_pair_set_container_spec` 140-146 allocates without freeing.

**What goes wrong.** Between the two calls the container's offsets are 0 and its code objects null: a
fetch through such a container reads the object's first attribute. For `code_pair` the old block leaks.

**Reach.** `Scalar` is repossessed by Rakudo's `CORE.c` at every start (the census), with one thread. The
reader fetches from no container, so one thread cannot meet it; a second thread that uses a `Scalar` while
a unit that repossesses `Scalar` is loaded can.

**Zig port.** Not in a port: shared C.

**Fix sketch.** With OB38's, if the owner extends "read aside" to the container data.

## OB55. Smaller things in the REPRs' `deserialize_repr_data` (added 2026-12-07)

Note 2026-12-08 (Task 2's fix, `kb-repossession.md` section 11): the MultiDimArray item no longer happens.
`deserialize_stable` frees nothing in place any more, so there is no freed pointer to keep, and a row
without dimensions for a type that has REPR data is refused (the row `multidim ... none`). No line of
MultiDimArray was changed for it. The CArray item is covered for a repossessed STable by the write barrier
the exchange hits, and stays for a stubbed one. The P6opaque item stays.

**Where found.** "The other known bugs", Task 2 Step 0, reading every `deserialize_repr_data` for what it
uses of the STable (ten of the 47 REPRs that have the function do anything in it). OB48's "Not looked at"
asked two of these.

- CArray stores the element type with a plain assignment (`repr_data->elem_type =
  MVM_serialization_read_ref(...)`), without the write barrier that VMArray and MultiDimArray use. Read.
- MultiDimArray stores REPR data only `if (num_dims > 0)`. A repossessed type whose row has no dimensions
  keeps the pointer to the block that `deserialize_stable` freed, with no throw. Read.
- P6opaque allocates its arrays from the number of attributes as read (cast to 16 bits, unchecked), and leaves them
  unreferenced when a later read throws (it stores the REPR data last). The throw is run: `throw/` with
  the damage `attributes` (126 attributes: "Invalid dependencies table index encountered"); the leak is
  read.

**Reach.** Damaged or crafted files; for the barrier, a CArray type whose element type is in the nursery
when the type is read.

**Zig port.** Not in a port: shared C.

## OB56. `run_handler` writes the `extra` of frames that belong to another thread (added 2026-12-08)

**Where found.** "The other known bugs", the AddressSanitizer build of the port (OB15c; `kb-asan.md` section
8.1): Rakudo's `make test` with the `kba-c4` library, file `t/02-rakudo/26-channel-closed-promise-race.t`.
Not fixed.

**The report** [ran; `kb-asan-raw/suites/reports/rakudo-test-kba-c4.report.txt`]:

```
ERROR: AddressSanitizer: SEGV on unknown address 0x000000000012 (... T21)
The signal is caused by a WRITE memory access.
    #0 run_handler            src/core/exceptions.c:401:39
    #1 MVM_exception_throwobj src/core/exceptions.c:812:5
    #2 MVM_interp_run         src/core/interp.c
    #3 start_thread           src/core/threads.c:101:5
```

**Runs** [ran; `kb-asan-raw/repeat-race-test.sh`, `kb-asan-raw/race-test/runs.tsv`]: the file on its own, ten
times a build, one run at a time. `kba-c4`: 10 of 10 exit 66 after test 4 of 10, this report. `kba-zz`: 9 of
10 the same, one run passes. The ordinary builds of the same code, `kb1-c4` and `kb1-zz`: 10 of 10 pass
each. All 19 reports have the same two top frames.

**What goes wrong** [read; the disassembly ran]. exceptions.c 397-403 walks from the exception's `origin`
frame up the `caller` chain and sets `MVM_frame_extra(tc, frame)->caller_info_needed = 1` on each frame.
`caller_info_needed` is at offset 18 of `MVMFrameExtra`, and the faulting address is 0x12:
`MVM_frame_extra` returned NULL. That function is `if (!f->extra) f->extra = MVM_calloc(...); return
f->extra;` and `MVM_calloc` panics rather than return NULL; in the instrumented library it tests `f->extra`
and loads it a second time for the return value (`objdump -d`: `cmpq $0x0,(%rsi)` ... `mov (%rsi),%rax`).
The two loads differ only when another thread stores NULL between them. callstack.c 607-616 does: when a
frame is left, its thread hands `extra` to `MVM_free_at_safepoint` and sets `returner->extra = NULL`. An
exception's `origin` is set by its first throw only (exceptions.c 807-810). The test's fifth block has four
threads call `receive` on the same failed channels; each `receive` throws the exception the channel was
failed with, one object for all of them. So the second thread to throw it walks the frames of the thread
that threw it first, while that thread returns through them.

Which thread stored the NULL is not shown by a run; it is this reading. What the race does on an ordinary
build (the test passes there) was not looked at: with one load of `f->extra` the fault becomes a store into
a block that is queued for the safepoint, or a block from `MVM_calloc` that the other thread overwrites
with NULL; the walk also reads `caller`, which the leaving thread clears only when `need_caller` is 0
(`callstack.c` 618-620): if the first thrower's handler was an INVOKE handler, its own walk has set
`caller_info_needed` on the chain and `caller` is kept.

Added by the review of 2026-12-08 (`kb-reviews.md`). **[run]** In the ordinary libraries (`kb1-c4`,
`kb1-zz`) `MVM_frame_extra` loads `f->extra` once (`mov 0xa0(%rsi),%rax; test; je`), so it cannot return
NULL there: the ordinary builds' passes are structural, not luck. In `kba-c4` it compares and then loads
again. The test pinned to one CPU (`taskset -c 2`) on `kba-zz` passes 4 of 4, against 4 of 4 failing
unpinned in the same sitting: the fault needs two threads really running at once. With the reviewer's
runs the rate under the instrument is 27 failing of 28 (`kba-c4` 14 of 14, `kba-zz` 13 of 14), and 26 of
26 passing on the ordinary builds. **[read]** The other store of NULL to `extra`, `callstack.c` 200 (every
new stack frame), does not apply: the frames of the walked chain are heap frames. What would settle which
thread stores: a ThreadSanitizer build, or a scratch build in which `MVM_frame_extra` loads once and the
store at `callstack.c` 614 records its thread.

**Reach.** Raku code in which one exception object is thrown on more than one thread at a time, and the
frames of its first throw are still being left: several threads receiving from one failed `Channel` do it.

**Zig port.** Not in a port: shared C; the three files are the same as `origin/main`'s (`git diff --stat
origin/main -- src/core/exceptions.c src/core/callstack.c src/core/frame.c` is empty) [ran].

**Not run.** An upstream build; a thread sanitizer; the specialiser or the JIT off.

## OB57. LeakSanitizer reports lost blocks in two of nqp's test files (added 2026-12-08)

**Where found.** "The other known bugs", a trial of the AddressSanitizer build with leak detection on
(`kb-asan.md` section 8.2): nqp's `make test` on `kba-zz` with
`ASAN_OPTIONS=detect_leaks=1:allocator_may_return_null=1:exitcode=66`, once. Not triaged, not fixed.

**The reports** [ran; `kb-asan-raw/suites/reports/nqp-test-leaks.report-1.txt`, `-2.txt`]: 148 of the 150
files end as with leak detection off; two end with exit 66.

- `t/nqp/102-multidim.t` (all 213 tests pass, then the report): 192 bytes in 4 blocks, allocated in
  `set_dimensions` (MultiDimArray.c 700; called from `MVM_repr_set_dimensions` and from `set_elems`) and
  in `allocate` (MultiDimArray.c 62).
- `t/nativecall/01-basic.t` (1 of its 3 tests, then the report): 11 bytes in 3 blocks, allocated in
  `MVM_nativecall_build` (nativecall.c 621 and 622, the two argument arrays) and in
  `MVM_string_utf8_c8_encode_C_string` called from nativecall.c 571 (the symbol's name).

**What is not known.** `moar` ends without freeing its heap, and the other 148 files end without a report,
so the detector does not call everything that is alive at exit lost. Whether these blocks belong to objects
the collector freed without their `gc_free`, were replaced without a free, or are reachable in a way the
detector does not follow, was not read. They may be one cause or two.

**Zig port.** Not in a port: shared C (the collector that would call `gc_free` is the port's Zig).

## OB58. Six REPRs accept a second compose with another layout (added 2026-12-08)

**Where found.** "The other known bugs", Task 2's fix, reading the `compose` of the REPRs whose
repossession it compares. Run for four of the six.

**Location** [checked 2026-12-08 at MoarVM `fabde2b55`]: `compose` of CArray.c (25-31: a new block,
stored), MultiDimArray.c (235), NativeRef.c (125-129), CStruct.c (413-417), CPPStruct.c and CUnion.c (the same
shape as CStruct's). None looks at REPR data the STable already holds: the new block is stored over the
pointer and the old block is not freed.

**What goes wrong.** Objects of the type made before the second compose are read by the new layout.
`ob-repro/OB58-recompose/recompose.nqp` (`output.txt`, on `kb1-zz`, `kb2-c4`, `kb2-zz`, the same on each):
a CArray of three 64-bit elements 1,2,3 reads 1,0,0 after a second compose with an 8-bit element type; a
two-dimensional MultiDimArray answers one dimension; a NativeRef type takes another primitive and kind; a
CStruct takes a member of another width. Each second compose is accepted. The leak of the old block is
read, not measured.

**Reach.** `nqp::composetype` twice on one type. nqp's and Rakudo's meta-objects compose a type's REPR
once; code that calls the op by hand, as the reproductions do, reaches it.

**Zig port.** Not in a port: shared C. P6int, P6num and VMArray refuse a recompose of a type in use since
the ported-bugs interlude ("is already in use and cannot be composed with another ..."); P6opaque refuses
any second compose ("Type %s is already composed", P6opaque.c 749-751).

**Fix sketch.** The refusal the three ported REPRs have, in these six; the comparison functions of
`serialization.c` (`repossessed_layout_differs`) say what "another layout" is for each.

## OB59. The struct REPRs read their member types and name maps without the write barrier (added 2026-12-08)

**Where found.** "The other known bugs", Task 2's fix, reading the three `deserialize_repr_data` for what
the comparison may open. Read only; not run.

**Location** [checked 2026-12-08 at MoarVM `fabde2b55`]: CStruct.c 906 (`repr_data->member_types[i] =
MVM_serialization_read_ref(...)`), 912-913 (the name map's `class_key` and `name_map`); CPPStruct.c 858,
864-865; CUnion.c 796, 802-803. The flattened STables a few lines above are stored with `MVM_ASSIGN_REF`.

**What goes wrong.** If one of those objects is in the nursery when it is stored, the STable, which is in
the second generation, refers to it without the collector knowing. Deserialization allocates in the second
generation, so what it makes itself is not in the nursery; an object of another unit that is still young
could be.

**Reach.** Narrow. For a repossessed STable the exchange of Task 2's fix hits the barrier on the STable
after the read, so only a stubbed STable is left. OB55's CArray item is the same thing.

**Zig port.** Not in a port: shared C.

## OB60. `merge_graph` calls `realloc` with a size of 0 (added 2026-12-08)

**Where found.** "The other known bugs", the valgrind runs in the container (`kb-valgrind.md` section 8):
valgrind 3.22 reports "realloc() with size 0" on nearly every program the specialiser inlines in (71 of
the 72 specialiser-on rows of `ob-repro/KB2-repossession`). Reproduced.

**Location** [read by the valgrind runs' reviewer at MoarVM `14ad9984a`]: `src/spesh/inline.c` 996 and
1007, in `merge_graph`: `MVM_realloc(inliner->local_types, (inliner count + inlinee count) *
sizeof(MVMuint16))`, and the same for `lexical_types`.

**What goes wrong.** When neither frame has locals (or lexicals) the size is 0. With glibc the pointer
alternates between a 0-byte block and NULL; `MVM_realloc` accepts a NULL result for a size of 0, and
nothing reads through the pointer while the count is 0. No effect is known with glibc or mimalloc. The
call is implementation-defined in C17 and undefined in C23.

**Reach.** Any program the specialiser inlines in.

**Fix.** Skip the `realloc` when the new count is 0. Until then `kb-valgrind-raw/kbv.supp` keeps this one
site out of valgrind's reports (`fun:MVM_realloc*` under `fun:merge_graph*`).

**Zig port.** Not in a port: shared C.

## OB61. The collector follows a worklist entry that names no slot (`t/12-rakuast/sub.rakutest`, AddressSanitizer build; added 2026-12-08)

**Where found.** "The other known bugs", the final evidence of Task 2: Rakudo's `make test` under
AddressSanitizer on `kb3-az` (the default build: Zig collector, Zig REPRs) had one failing file more than
the two known ones. `kb-repossession.md` section 13.1; outputs in `ob-repro/OB61-collector-worklist/`.

**What is seen** [ran]. `t/12-rakuast/sub.rakutest` ends with exit 66 after 17 of 18 tests:
`AddressSanitizer: SEGV on unknown address 0x7b7e00000000`, a READ, in `gc.collect.processWorklist`
(`src/zig/gc/collect.zig` 406: `item_ptr.*`, the read of the slot that a worklist entry names) under
`drain`, `mainRun`, `collect`, `runGc`, `enterFromAllocator`, `allocateNursery`, `MVM_gc_allocate_frame`,
`MVM_frame_move_to_heap` (`frame.c` 674), `allocate_unspecialized_frame`, `MVM_frame_dispatch`,
`MVM_disp_program_run`. So a nursery collection, started when a frame is moved to the heap, takes from its
worklist an entry that is not the address of a slot. In four of six reports the address has its low 32
bits zero (`0x7b7e00000000`, `0x7bea00000000`, `0x7bcc00000000`, `0x7c0d00000000`), in one they are 5
(`0x7c0c00000005`), in one it looks like a heap address (`0x7bfc25aabed0`). One run instead ended with
exit 1 and "MoarVM panic: Heap corruption detected: pointer 0x7b7dd0ac5c78 to past fromspace" (the
collector's own check, `collect.zig` 452).

**Rate** [ran]. 25 runs a library, in turn, one at a time (`rate.sh`): with the libmoar of `kba-zz`
(`69e71d642`, before Task 2's fix) 4 runs with the report and 1 with the panic; with that of `kb3-az`
(`d38ddd6d8`, after it) 1 run with the report. Before that: `kba-zz`'s and `kba-c4`'s suites passed the
file once each; `kb3-az`'s suite failed it once. On the ordinary builds every suite on record passes the
file. Task 2's fix is therefore not its cause.

**Diagnosis, 2026-12-09** (`kb-ob61.md`, outputs `kb-ob61-raw/`) [ran unless marked]. Not the Zig
collector and not the Zig VMArray: the C collector with the C REPRs (AddressSanitizer, `d38ddd6d8`,
`-Dzig-gc=false`) crashes the same way, 1 run in 25, and 1 in 25 in a variant that makes the full pages
of the worklist read-only (no stray store was caught). Both crashes, like the six on the Zig collector,
are in the drain of the gen2 roots of a nursery collection during subtests 17 and 18 of the file. In the
second, the instrument names the entry: a read in the red zone 128 bytes past an 8-slot VMArray buffer
that was allocated before the collection. Every C adder reads the slot before it pushes it, and under the
instrument that read would have stopped in the adder; so the entry was changed after the push, or taken
from a list slot no push wrote [read, an argument; the instrumentation of the adders was checked for
`VMArray_gc_mark` only]. Rates of this session: the Zig collector 0 in 54 (28 of them instrumented; it
gave 5 in 25 the same afternoon, why the difference is not known), a build with no Zig at all 0 in 14
(which at 1 in 25 settles nothing), ordinary builds with `-Dgc-debug=1` and a 512 KiB nursery 0 in 80,
valgrind 0 errors in 2. No cheaper reproduction was found.

**Not known.** What changes the entry: a store into the list's top, partly filled page (the read-only
variant does not watch it), a take of a list slot that no push wrote, or the worklist's own fields being
overwritten. Whether upstream's C has it: the port's C collector differs from upstream in log formats,
counters, 64-bit worklist counts and two root fixes, and VMArray.c carries the interlude's changes; only
upstream's own C under its `--asan` would clear those.

**Next step.** The entry shadow of `kb-ob61.md` section 4a in the C collector together with the read-only
pages, each entry compared with its shadow when it is taken; about one hit an hour is to be expected.
With OB13 in Task 9. The builds are kept under `.superpowers/ob61/` (2.5 GB).

**Zig port.** Not the port's collector: the C collector has it.

## OB62 to OB68. Found by Step 0 of the P6opaque task (added 2026-12-08)

The rows of the table above are the entries; each one's evidence, line numbers and reproduction are in
`kb-p6opaque-proposal.md` (sections 2 and 6.3) and `ob-repro/KB3-p6opaque/` (outputs in
`kb-p6opaque-raw/`), all at MoarVM `5d1498624`. The same step reproduced OB43 (also from Raku without
`nqp::` ops, through `Attribute.new(..., :associative_delegate)` twice), OB22, and OB55's P6opaque item
(a count of -1 becomes 65,535 attributes and leaves 524,280 bytes behind), and found that `change_type`
with another layout of a shared class is reachable from Raku through `Metamodel::Primitives` (the spec
had said no test program reaches it). Rows 3, 5 and 10 of the P6opaque table of the brief
(`egm/p6opaque-port/concepts_brief.md`, B3), which were inferred, are now reproduced by runs; rows 9 and
12 are proposed to be struck (not defects by reading), which is the owner's ruling to make.

## OB69 to OB71, and what the review of the P6opaque proposal adds to OB63 to OB65 (added 2026-12-08)

From `kb-reviews.md`, "Task 3, the proposal before the owner's rulings". The rows above are the entries.
Added to earlier entries, all by reading: **OB63** also covers the expression JIT's `sp_fastcreate`
template, whose size operand is read as signed (`core_templates.expr` 2931, `jit/expr.c` 234); **OB65**
has a fifth limit, the number of classes in the name map, which `serialize_repr_data` counts in 16 bits (a
type of 65,536 or more classes makes the writer loop without end; the reader cuts the count to 16 bits);
**OB64**: the reader narrows each number to 16 bits before any comparison could run, so a damaged value
of 65,536 + k reads as k. The review's m6 (a plain throw inside the reader leaves the reader's
bookkeeping raised) is OB53.

## What Step 0 of the native-call task found (added 2026-12-09)

`kb-nativecall-proposal.md`, reproductions `ob-repro/KB4-nativecall/`, outputs `kb-nativecall-raw/`, at
MoarVM `240095695` on the `kb5-*` prefixes. Reproduced by runs: OB39 (not reachable from Raku: a HOW
composes a type in its declaring unit), OB58 (all six REPRs; CArray from Raku through
`Metamodel::Primitives.compose_type`), OB48 (two of its three counts, CStruct only; 136 bytes in five
blocks left by a throw), OB34 (from Raku: a `uint8` box of 255 made by `nativecast` prints
18446744073709551615 as `%lu`), D12 (from Raku: `nativesizeof` of a 1, 2 or 4-bit type is 0 and
`Pointer[...].add(2)` moves 0 bytes), row 8 of the P6opaque table (the object under a `dimensions` key
is read as P6opaque REPR data), OB57 (three leaks, all the VM's and not the tests': `set_dimensions`
leaks the storage on a failed CAS, `copy_to` overwrites the dimensions block `allocate` made,
`MVM_nativecall_build` overwrites the argument arrays and the symbol name of a body built before; from
Raku: a shaped array cloned, a native sub rebuilt). Read only: OB55's CArray and MultiDimArray items,
OB59. **Proposed to strike: the member half of OB41** (the three struct REPRs refuse a member of 1, 2 or
4 bits at compose, "only supports native types that are a multiple of 8 bits wide", so none reaches
`bits / 8`); the owner rules. New: OB83, OB84, OB85 in the table above.

## What the review of the native-call proposal changes (added 2026-12-09)

`kb-reviews.md`, "Task 4, the proposal before the owner's rulings" (two Critical, six Important, eight
Minor). Besides OB86 to OB91 above: **OB39 is reachable from plain Raku** (a native type stubbed with
`{...}`, used in a CStruct, then declared with `nativesize(8)`: `nativesizeof` gives 16 where C gives 2,
and 300 stored reads back as 44; run on `kb5-zz` and `kb5-c4`), so marking the type as used turns that
order of declarations into a compile-time refusal; **OB41's member half** is struck only as "a member of
1, 2 or 4 bits gets no room" (the compose guard holds on every path), its real remainder is OB89;
**OB48, OB55, OB59**: bounding the counts is not enough (offsets, child-slot indices and
`initialize_slots` indices are unchecked too, the counts are narrowed to 32 bits before any comparison,
the NativeCall REPR's own reader narrows `num_args` to 16 bits unchecked), and MultiDimArray's reader
already uses the barrier for its element type; **OB57**: freeing the arrays of a native-call body on a
rebuild is not safe by reading (a concurrent call uses them across the blocking C call, and the JIT bakes
the entry point and argument kinds into specialised code).

## What the revision of the native-call proposal adds (added 2026-12-09)

`kb-nativecall-proposal.md` as revised (section 0 lists each review finding and what became of it; all
sixteen were taken). To earlier entries: **OB86** is wider than registered: of twelve combinations of
outer REPR and inlined kind only CStruct in CStruct has the member's bytes in the member; a struct made
in Raku with an `HAS` array aborts an ordinary build when the array is collected or grown (exit 134, a
bad free at CArray.c 159 and 228). **OB88** has four sites (`nativesizeof`, `nativecast`, `initialize`
at CStruct.c 426, the compose of an inlined array of a stubbed struct at 244). **OB57**'s third leak
also happens at every load of a precompiled module with a native sub: Rakudo builds over a body read
from the file. **OB90** is reproduced under LeakSanitizer (five blocks of 8,352 bytes and five of 8
for five throwing variadic calls) and **OB91** under AddressSanitizer on `kb5-a4` (a READ of size 8 from
`at_pos`, CArray.c 276). OB92 to OB101 are new, in the table above.

## OB201 to OB216. Found by Task 1 of the P6opaque campaign (added 2026-12-11)

The rows of the table above are the entries; X1-X13, L and M10 are the names of spec section 1.1
(`specs/2026-12-11-zig-p6opaque-repr-design.md`) and of `po-interlude.md`, which has each probe's result and
the line evidence. Every probe is `ob-repro/P6O-<item>/` (X11 as `P6O-X11-<function>/`): its `run.sh` runs on
the prefixes `po-r-base`, `po-r-asan` and `po-r-dbug` (`po-prefixes.md`) at MoarVM `0db6c385c`, with
`MVM_SPESH_BLOCKING=1` and `MVM_SPESH_DISABLE=1` where the specialiser matters, and writes `out/` (one file
per prefix and setting, and `summary.tsv`). The crafted precompiled files are made by `ob-repro/P6O-row.py`
from the unit the probe compiles; each probe's header says the edit. The shared probe code is
`ob-repro/P6O-lib.sh`.

## Not verified in this pass

- Nothing was run on the port: the pass did not find the builds vf-c-base and vf-n-base (they exist under
  /tmp/claude-1000; the controller checked afterwards). Every "Zig port: yes" is by reading the Zig source and
  still needs a run on those builds.
- No ASAN run was made in this pass; every ASAN output quoted is from the records.
- OB1: no Windows build; the LLP64 width of `unsigned long` is assumed, not observed.
- OB2: the case where the garbage count is small (copy from a garbage slots pointer) was not seen; whether
  `aslice` or other ops have the same concreteness gap was not checked.
- OB3 (b), the JIT writeint/writeuint path, was not run by anyone. Whether spesh/JIT ever compiles readuint's
  direct-call branch (record: "probably never") was not checked. The missing SC write barrier and concreteness
  check on the JIT paths are my reading only.
- OB4: the Raku route through a socket or process Buf and `Buf.reallocate` was not run; Buf.rakumod:1343 was read
  in the port's rakudo checkout, not in upstream rakudo c6d6fc3c6b.
- OB5: cfix-D.md's argument (blocking in demand_object, stolen work, nursery key move) was taken from the record,
  not re-checked; whether `root` is always in gen2 there was not checked; the Zig collector's equivalent path was
  only grepped.
- OB7: the JIT bind entry points were read only briefly.
- OB10: I did not prove that no realistic input makes `MVM_repr_pos_set_elems` throw there; I did not check
  which exception-path cleanup mechanism MoarVM offers for C buffers.
- OB11: the claim that a first compose from OBJ cannot overflow (no kind wider than 8 bytes) is by reading
  spec_to_repr_data, not run per kind; the native first-compose case (pointers read as integers) was not run.
- OB13: never run on upstream MoarVM or with the C collector; the crash offsets and rates are from va-cleanup.md;
  va-c-syms / va-n-syms were not inspected.
- OB14: not reproduced; not known whether it still happens at 0d4149a90; the cast was not located; the raw file
  W/task-5-safe.out was not found.
- OB15a: which of the port's MoarVM, nqp or rakudo causes the failure is not known.
- OB15b, OB15c: taken from the records.
- OB16: whether any nqp/Rakudo code relies on writing ints into num arrays was not searched.
- OB17: no reproducer; whether an nqp op exposes the element storage spec was not searched.
- OB18: the crafted-blob overflow was not run; the claim that `nqp::deserialize` accepts an arbitrary blob that
  reaches VMArray's deserialize with a chosen count is by reading only.
- OB19: the element path of copy_elements (at_pos then bind_pos storing VMNull) and the serialize difference
  (`REFVAR_NULL` vs `REFVAR_VM_NULL`) are from the record; I read lines 259-265, 663 and 940-947 only.
- Line numbers in Zig files are at the port tip 0d4149a90; line numbers in the port's C files are at the same tip.
- OB35: no sanitizer build of the library's C was made; that it would stop at boot is by reading. OB36: not
  run (a truncated blob was not made); VMArray.c's `deserialize_repr_data` (1551) also allocates before its
  read and was not looked at for the same leak.
- Considered and not listed as a bug: unshift making front room before rejecting a wrong register kind when
  `start == 0` (cfix-ledger.md Task 3, "not caller-visible"); G2 (cfix-baseline.md, ruled not a bug); the
  `MVM_realloc(p, 0)` allocator difference (an environment fact, used in OB20).
