# The other known bugs: design

Date: 2026-12-07. Status: **the scope is ruled**. The owner started the campaign on 2026-12-07 with "let's
look at OB44 first, then tackle the rest of the known bugs", and answered the three questions of "Rulings
asked of the owner" the same day: "1. yes; 2. all are in; 3. add the layout check". OB13, the three
port-only build items and the check in `change_type` are therefore in. OB44 (Task 1) is done and reviewed.
Port branch: `zig-known-bugs`, from `zig-hash-engine` at 8ca3f7528.

Source of the list: the owner's order of work of 2026-12-06 (`traces/llm/egm/p6opaque-port/concepts_brief.md`,
"Author's decisions after the review", item 2): "finishing the other known bugs" is the rest of the register
(`bench/cfix-open-bugs.md`), the defects of `P6opaque.c` in that brief's B3 table, and the two entries ruled
"bug, but later" (D9, D12 of `bench/p6-differences.md`). The register's table "State of every entry at the
end of the ported-bugs interlude" is the starting state.

## Intent

The ported-bugs interlude took out the bugs the Zig REPRs reproduced. What is left is in code the port
shares with upstream as C (P6opaque, the native-call REPRs, serialization, the specialiser, the dispatcher,
the interpreter, the JIT) plus a few items of the port's own build. The owner wants them fixed before
P6opaque is ported, so that the port is written against C that has no known bug in it: "no detected bug
should ever by ported to Zig intentionally."

## Goals

1. Every open entry of the list below is, at the end, one of: fixed in the port's tree (in the C, and in the
   Zig where the code has a Zig twin); struck, because the task's first step showed by a run or by reading
   that it is not a defect, with the reason recorded; or kept by a ruling of the owner, with the ruling
   quoted.
2. Each fix is shown by itself: a program or test that shows the defect before and its absence after, on a
   build with the C REPRs and on the default build.
3. The two builds still agree: `tools/bench/repr/diff.sh --programs=all` between a build with the C REPRs
   and the default build exits 0 at the end, in both specialiser settings.
4. Each C fix is one commit per root cause, written so that it can become an upstream PR with little work,
   and listed in `bench/kb-upstream-candidates.md`. No PR is opened (the owner, 2026-12-07: "we will leave
   them for now, there is still a huge backlog of MoarVM tickets and I don't want to flood them").
5. The register says, per entry, which of the three outcomes of goal 1 it got and by which commit.

## Non-goals

- Porting anything to Zig. P6opaque stays C; that port is the next campaign.
- Speed. No fix is expected to cost anything measurable; a fix on a hot path (the interpreter's `box_u`, the
  dispatcher's attribute read, the specialiser) reports instruction counts before and after, and a rise is
  reported, not hidden.
- A serialization format change. A fix that seems to need one stops its task and comes to the owner.
- New upstream PRs, and changes to the open ones.
- Defects found on the way that are not on the list: they are entered in the register and reported; they are
  fixed here only when they lie in the lines a listed fix rewrites, or by the owner's word.

## Constraints

The Global Constraints of `plans/2026-12-06-ported-bugs-interlude.md` hold, with the branch and the record
names changed (`zig-known-bugs`; `bench/kb-*`): no worktrees; builds under a memory limit, one job at a
time, load under 2.0; explicit snake_case names in new and touched code; latest upstream roast for every
spectest comparison, the same commit on both sides; Fable implementers, Opus reviewers; nothing pushed or
merged without the owner's word. The start builds are the interlude's `pb2-c4`, `pb2-c3`, `pb2-zz` (built at
e866e80ad, the code of the branch's start).

## Approach

Every task has the same shape.

1. **Confirm at the tip.** Many entries are "read" or "inferred" (the B3 table says so per row). The task's
   first step reads the code at the tip, writes a reproduction where one can be written, and sorts each
   entry: reproduced; confirmed by reading (no run possible, with the reason); or not a defect. A fix whose
   definition is not obvious from the entry (what is refused, with what text; what a caller that relied on
   the old behaviour now gets) is written down as a proposal and ruled before code: by the controller where
   only one behaviour is defensible, by the owner where callers could depend on the old one or where the fix
   changes a message, a layout or what a serialized file means.
2. **Test first**, then the C commit, then the Zig commit where there is a twin.
3. **Before and after** on a C-REPR build and the default build, the differential between them, the unit
   tests, the nqp suite and Rakudo's `make test` against the start builds' verdict lists.
4. **Review** by an Opus reviewer per task; a whole-branch review at the end.

The spectest (latest roast), the full-cleanup stress runs against the control and an AddressSanitizer run
of the suites are the final gate, not run per task. Once the AddressSanitizer build exists (Task 7, first
item), each later task also runs its own reproductions on it.

Order of work: Task 1 (done); the AddressSanitizer build of Task 7; Tasks 2 to 6; Task 9 (OB13); the other
two items of Task 7; Task 8.

## The list, by task

Severity is the register's "consequence" column; "from Raku" means a Raku program can reach it without
`nqp::` ops.

### Task 1. OB44: a class read from a file with stub attribute types (in progress)

Memory damage and a segfault, from Raku (a module that declares a narrow native type and a class with
attributes of it; a caller that mixes a role into an instance).

Fix as designed by the controller and shown by a prototype on a C-REPR build (all 36 rows of the entry's
reproduction pass; the class read from the file has its real size): **P6int's and P6num's
`deserialize_stable_size` read the type's REPR data**, so a type that is only stubbed answers its real
storage spec. `stub_stable` already positions the reader at the REPR data before that call and restores it
after. In C and in the Zig twins alike; P6opaque and `serialization.c` do not change; no format change.

Not taken: forcing the attribute types' STables from P6opaque. It cannot be done cleanly from
`deserialize_stable_size`, which runs while the class's own STable is half stubbed, and forcing only in
`deserialize_repr_data` leaves the object size wrong.

### Task 2. Repossession: OB38, OB40, OB45, and row 6 of the B3 table

All in `serialization.c:deserialize_stable` and what it calls.

- OB38: a repossessed STable's REPR data is freed before the replacement is read; a throw in between leaves
  a pointer to freed memory.
- OB40, OB45: a repossession stores another width or signedness in a P6int or P6num type, or another element
  kind in a VMArray type, without comparing with what the type had, though boxes, slots and arrays of the
  old shape exist.
- B3 row 6 (inferred): P6opaque's `deserialize` after a repossession can copy past the original body.

To define in the task's first step and bring for a ruling: what a repossession that would change a type in
use does (the proposal will be a refusal on the model of the existing "STable conflict detected during
deserialization", since area D and #2081's rule refuse the same change when a compose asks for it), and
where the comparison lives (the register says it cannot be made inside the REPR's function as the interface
stands).

### Task 3. P6opaque.c: OB22, OB43, and rows 2 to 5, 7, 9 to 12 of the B3 table

| Entry | What |
|---|---|
| OB43 (row 1) | the message for a second associative delegate prints the positional slot |
| OB22 (row 13) | `oslice` hands its own P6opaque `dest` to the delegate's slice (type confusion; no known caller) |
| row 2 | the unbox list is written padded with (0,0) pairs and read back as real entries; the bounds check lets `slot == num_attributes` through |
| row 3 | `MVM_p6opaque_attr_offset` indexes with a not-found slot of -1 |
| row 4 | `deserialize_repr_data` allocates before its reads (OB36's pattern) |
| row 5 | compose frees the REPR data only on its own throw paths |
| row 7 | `is_attribute_initialized` reads a flattened slot's bytes as a pointer |
| row 9 | a string held only by REPR data not yet installed during compose (unmarked) |
| row 10 | `attribute_offsets` is 16 bits; an offset past 64 KiB is cut short |
| row 11 | the only check that the two layout computations of a deserialized class agree is an `assert` |
| row 12 | `allocate_replaced_body` copies object pointers without the write barrier upstream's own comment asks about |

Added 2026-12-08 from Task 2's review (`bench/kb-reviews.md`): row 11's `assert` also fires, in a Debug
build, before Task 2's refusal of a repossessed row with more or larger attributes (finding M2), so the
check that replaces it must let that refusal speak; and the bounded copy of `allocate_replaced_body`
(OB52, fixed in Task 2) has no test that an ordinary or AddressSanitizer run can fail (finding M3): the
unit test on hand-made types that covers the `change_type` check covers it too. OB55's P6opaque item
(blocks left unreferenced when a read throws, sized from an unchecked count) is row 4's pattern and is
done with it.

Rows 3, 5, 6, 9 and 10 are inferred in the brief and are confirmed or struck first. Row 2's fix is on the
reader's side or behind the writer's version, so that files already written stay readable.

Addition (ruled in by the owner, 2026-12-07: "add the layout check"): `change_type` compares the layouts of the classes the two types
share, and `allocate_replaced_body` never copies more than the new block holds. After Task 1 and Task 2 no
known path gives two layouts to one class, except the thread race the owner ruled a known limit (OB37); the
check turns that case, and any path not yet known, from a write past a heap block into an exception. No
test program can reach it once Tasks 1 and 2 are done, so it is covered by a unit test on hand-made types.
The exception's text is proposed to the owner before code, as every new message is.

Added 2026-12-08, after Step 0, its review and the owner's answers (`kb-p6opaque-proposal.md` section
5.1): the fixes are P1 to P10 of the proposal with the approved texts; `nqp::slice` of a delegating
object is refused; `attrinited` answers 1 for a flattened attribute other than `str`; oversized types are
refused (65,528 bytes, 32,768 attributes, 65,535 classes), not given wider fields; rows 9 and 12 are
struck; OB62, OB64, OB65, OB66 and, by the controller, OB69, OB70 and OB71 are fixed here; OB63 (the
JIT) goes to Task 5; OB67 and OB68 are not this task's (OB68 goes with OB53). The task's code comes after
the second part of Task 2.

### Task 4. The native-call REPRs and `nativecall.c`: OB39, OB41, D12, OB34, row 8 of the B3 table

- OB39: CStruct, CPPStruct, CUnion (members), CArray (elements) and MultiDimArray (element kind) lay storage
  out from a type's storage spec and do not mark the type as used, so it can still be composed to another
  width. Fix on the model of P6opaque's and VMArray's: mark it where the layout is taken.
- OB41 and D12: an integer member of 1, 2 or 4 bits gets no room (`bits / 8` is 0) in the three struct
  REPRs, and `nativesizeof` answers 0 for such a type and reads the width from the REPR data, not the spec.
  Fix on the model of OB28: one byte.
- OB34, from Raku: a variadic `unsigned long` / `unsigned long long` argument is read with the signed getter;
  255 in a narrow unsigned box arrives as 18446744073709551615.
- row 8: CStruct casts the REPR data of any `dimensions` object to P6opaque's.
- Added 2026-12-08: OB48 (the three struct REPRs' `deserialize_repr_data` use three counts of the blob
  unchecked and leak on a throw); OB55's CArray and MultiDimArray items; OB58 (CArray, MultiDimArray,
  NativeRef, CStruct, CPPStruct and CUnion accept a second compose with another layout while objects
  exist; found by Task 2, run for four of the six); OB59 (the struct REPRs' `deserialize_repr_data` store
  member types and name maps without the write barrier; read); OB57 (two leak reports under
  AddressSanitizer in nqp's `t/nqp/102-multidim.t` and `t/nativecall/01-basic.t`; to be triaged first).

### Task 5. The specialiser, the dispatcher, the interpreter, the JIT: OB29, OB46, OB31, OB32, OB33, D9, OB23

- OB29: the box/unbox pair elimination ignores the width of the box type (specialised and interpreted code
  disagree for a box type narrower than 64 bits).
- OB46: `objprimspec` of a known type is folded into a constant without marking the type as used
  (`spesh/args.c:prim_spec` reads a parameter type's spec the same way; read, not run).
- OB31: a dispatcher that tracks a native attribute reads 64 bits whatever the attribute's width.
- OB32: a dispatch whose outcome is an unsigned integer value ends the process.
- OB33: `captureposarg_u` refuses a uint argument and accepts an int one.
- D9: the interpreter's `box_u` never uses the int cache and the specialised one does, so two unsigned boxes
  of a small value are one object specialised and two interpreted.
- OB23: the JIT's generic repr-op calls skip the interpreter's concreteness check (memory unsafety given a
  type object; reproduced with AddressSanitizer).

- Added 2026-12-08: OB56 (found by the AddressSanitizer build): `run_handler` marks the frames of an
  exception's origin chain through `MVM_frame_extra` while the thread that owns those frames leaves them
  and clears `extra`; a segmentation fault when several threads throw one exception object (Rakudo's
  `t/02-rakudo/26-channel-closed-promise-race.t`, 27 of 28 runs under the instrument; the ordinary builds
  load the pointer once and pass). First step: settle which thread stores, with a ThreadSanitizer build or
  an instrumented one. A fix that changes who may write a frame's `extra` is proposed before code.
- Added 2026-12-08: OB60 (the specialiser's `merge_graph` calls `realloc` with a size of 0; found by
  valgrind, no effect known): skip the call when the count is 0, and drop the suppression.
- Added 2026-12-08: OB53 (a throw inside the serialization reader that does not pass through
  `fail_deserialize` leaves the reader's working count raised and the thread allocating in the old
  generation) and OB54 (the container data of a repossessed container type is freed and zeroed before the
  new one is read). They are `serialization.c`'s and `containers.c`'s, left open by Task 2 on purpose, and
  are done as a second part of Task 2 after its evidence is in.

These are the hot paths of the list: each fix reports instruction counts.

### Task 6. Separate small ones: OB25, OB35, OB42, OB24

- OB25: `strtocodes` of an empty string calls `MVM_malloc(0)`, which panics where `malloc(0)` returns NULL.
- OB35: `ALIGNOF` is arithmetic on a null pointer on every compiler but MSVC (`HAVE_ALIGNOF` is defined
  nowhere).
- OB42: MVMSpeshCandidate's `describe_refs` is not in its table.
- OB24: deserialization holds the object being read in unrooted C locals across calls that can allocate.
  Read only; the first step settles whether the object can move there (deserialization allocates in the old
  generation) and the entry is fixed or struck.

### Task 7. The port's own build and tests: OB15c, OB27, OB15b (all in: "2. all are in")

- OB15c: the port has no AddressSanitizer build. It is done second, before the fix of Task 2, because Tasks
  2 to 5 fix memory unsafety and such a build is the instrument that shows it.
- OB27: in a Debug build two unit tests that start a thread segfault on the C thread-local.
- OB15b: the Perl (`Configure.pl`) build path of the port's changes was never exercised.

### Task 8. Evidence at the tip, records, the whole-branch review, hand-back

As Tasks 5 and 6 of the interlude: the three builds at the tip plus the safe and the stress builds; the
reproductions of every entry; the differential; the suites; the spectest on the latest roast against the
start; the full-cleanup runs against the control; the register's state table; the candidates list.

### Task 9. OB13: the segfault in `--full-cleanup` global destruction (in: "1. yes")

About 1 in 600 to 1 in 2,000 stress runs, reproduced on upstream C without Zig, cause unknown. It is the
only entry of the list with no known cause, so its task is a diagnosis first: collect a core or a sanitizer
report of the failure (the AddressSanitizer build of Task 7, a ThreadSanitizer build if the first shows
nothing, `rr` or core files of the plain build), name the cause, then fix as the other tasks do. It runs
after Tasks 2 to 6 because several of those fix lifetime errors in the same phase of the process, and the
rate is measured again at that point. If the cause is not found, the task hands back what was ruled out and
what a next attempt would need; the entry is then the owner's to keep or to pursue.

Added 2026-12-08: **OB61**, the second entry with no known cause: under AddressSanitizer on the default
build Rakudo's `t/12-rakuast/sub.rakutest` ends, in about one run in five before Task 2's fix, in a
segmentation fault in the collector's `processWorklist` (a worklist entry that names no slot) or in the
collector's "pointer to past fromspace" panic. It is diagnosed the same way and, because it reproduces in
minutes where OB13 takes hundreds of runs, first. The diagnosis builds from a `git archive` export of a
commit, outside the working tree, so that it can run beside a task that changes `src/`.

### Not in the list

- OB37: kept as a known limit by the owner's ruling of 2026-12-06.
- OB15a: explained (the known clang and dyncall failure; not the port's code).

## Rulings asked of the owner

- Verbatim, 2026-12-10: "yes on OB197; yes on OB198" — `MVMHash`'s `deserialize` puts each key in through
  the write barrier (OB197); `MVM_sc_disclaim` skips empty slots and does not throw partway (OB198).

- Verbatim, 2026-12-10: "yes on OB193; yes on OB194" — P6opaque's `gc_mark` and `gc_free` tolerate an
  STable whose REPR data was never read (OB193); a refused load also drops the closures its run stored,
  so none keeps a refused stub (OB194).

- Verbatim, 2026-12-10: "yes on OB78; yes on OB92" — a refused lazy load leaves no stub type in its slot
  (OB78, final review I2); the specialiser's struct offset bound rises from 32,767 to 65,535 (OB92).

- Verbatim, 2026-12-10: "keep OB61 open; yes on OB188" — OB61 stays registered as open after three
  rounds (no fourth round); the native-call reader refuses a struct row whose inlined CArray member's
  type is of another REPR (OB188).

- Verbatim, 2026-12-09: "Third round; yes; yes" — to: a third round on OB61 (a hardware write watchpoint,
  runs with spesh and the JIT off); fix OB182 (`MVM_coerce_u_s` prints unsigned as signed) here; fix
  OB183 (specialised `elems` on a type object returns 0; C and the Zig twin) here.

- Verbatim, 2026-12-09: "E5 = <unknown>; the rest with your recommendations". E5 in `bench/kb-ewave.md` 14; Task 6 (S1 to S4) in `bench/kb-small-proposal.md`, "The
  owner's answers"; Task 5 (Q1 to Q9) in `bench/kb-spesh-proposal.md`, "The owner's answers".

- 2026-12-09, Task 4 and the open texts of Tasks 2 and 3 (verbatim): "Q1a-Q7i: your recommendation; T: yes;
  E1-E4: yes". Task 4's rulings in `bench/kb-nativecall-proposal.md` 5.1; E1 and E2 (OB72's exception;
  every exception that leaves the reader removes it) in `bench/kb-repossession-part2.md`; E3 (the class
  name count text) and E4 (`compose` refuses an alignment of 0, OB82) in `bench/kb-p6opaque.md`.

Answered by the owner on 2026-12-07: "1. yes; 2. all are in; 3. add the layout check". The questions as
they were asked:

1. **OB13** (a segfault in `--full-cleanup` global destruction, about 1 in 600 to 1 in 2,000 stress runs,
   reproduced on upstream C without Zig, undiagnosed). In this campaign, or left as it is now: counted
   against the control in the final gate and not chased? Proposed: left. It is the only entry with no known
   cause, and finding one is open-ended work of another kind than the rest of the list.
2. **The port-only build items** OB15b, OB15c, OB27. Proposed: OB15c in and early; OB27 in; OB15b only if the
   Perl build path is meant to stay supported for the port, which is the owner's to say.
3. **The check in `change_type`** (Task 3, "proposed addition"). Proposed: in. It cannot be reached by a test
   program once Tasks 1 and 2 are done, so it would be covered by a unit test on hand-made types only.

## Left to the builder

The reproduction programs' form; the order of fixes inside a task; where a helper function lives; the test
names. Not left to the builder: whether an unclear entry is a bug, what a refusal says, and anything that
changes a layout, a message callers may match, or what a serialized file means.
