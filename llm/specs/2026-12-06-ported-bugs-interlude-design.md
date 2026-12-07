# Fixing the bugs the Zig REPRs reproduce (P6 family and VMArray): design

Date: 2026-12-06. Status: approved by the owner 2026-12-06 with the five decisions ruled, and amended the same day after task 1 (section "Amendments after task 1", which overrides the text above it where they differ). Port branch: `zig-hash-engine` at d5d1e811f.
Source of the list and of every ruling: `traces/llm/egm/p6opaque-port/concepts_brief.md`, section "Author's
decisions after the review (2026-12-06)". Records it rests on: `bench/p6-differences.md` (C1 to C9, D1 to
D15), `bench/va-kind-differences.md`, `bench/cfix-open-bugs.md`.

## Intent

The P6 family campaign wrote P6int, P6num and P6str in Zig so that they do what the C does, "including what
looks like an accident", to keep its Zig-against-C comparison byte-identical. The owner's rule since
2026-12-06 is: "no detected bug should ever by ported to Zig intentionally", and of these: "these bugs never
should have been ported, it was a misunderstanding". This interlude takes them out, in the C and in the Zig,
before any further port. It is the first of the steps the owner ordered: this interlude, then the other
known bugs, then P6opaque, then a Zig-specific allocator.

## Goals

1. Every entry the owner ruled a bug (the table in "What each fix defines") is fixed in the port's tree on
   both sides: the C file and the Zig file that carries the same behaviour.
2. The two builds still agree: `tools/bench/repr/diff.sh --programs=all` between a build with the C REPRs
   and the default build exits 0 at the end, in both specialiser settings.
3. Each fix is shown by itself: a program that prints the bug before and its absence after, on both builds,
   and a list of the lines of the differential programs that the fix changes. The comparison of the branch's
   start with its end differs in exactly those lines.
4. Each C fix is one commit per root cause, written so that it can become an upstream PR with little work.
5. The register (`cfix-open-bugs.md`) and the two difference records say, per entry, fixed, kept by ruling,
   or moved to the next campaign.

## Non-goals

- No upstream PR, no push, no change to an open PR. Delivery upstream is a later step and needs the owner's
  say for each interaction.
- D9 (`box_u` and the int cache, `interp.c`) and D12 (`nativesizeof`, `nativecall.c`): ruled "bug, but
  later". They go to the next campaign with OB29, OB31 to OB35 and the defects of `P6opaque.c` in the
  brief's B3 table.
- C2, D2, C5, C7, D6, D8, D10: ruled keep. Nothing changes; their entries get the ruling's date.
- No further port of C to Zig, and no change to the specialiser, the dispatcher, the JIT or `interp.c`,
  with one exception the owner ruled in: the few lines of the specialiser's allocation rewrite that set
  decision 1's flag.
- No speed bar. The boxing benchmark's instruction counts are recorded before and after as evidence.

## Anti-goals

- A fix on one side only. The comparison of the two builds would then need an exclusion list.
- A fix that changes behaviour outside its bug without the commit message and the record saying so.
- A fix whose expected-differences list is written after looking at the diff. The list is written from the
  fix's definition first; a line that changes and is not on it is a finding.
- Tidying code a fix does not touch.

## Constraints

- No git worktrees; work in the main checkout on a new branch `zig-ported-bugs` from `zig-hash-engine`.
- Builds under `systemd-run --user --scope -q -p MemoryMax=10G` (the spectest under 24G); one job at a time;
  kill by PID only.
- Explicit snake_case variable names in new and touched code.
- The spectest runs on the latest upstream roast, fetched before the comparison; both sides run the same
  commit, which the record names.
- Commits end with the two attribution lines of the session. Nothing is pushed or merged without the owner.
- Models: Fable implementers, Opus reviewers, as in the P6 family campaign.
- Records go to `traces/llm/bench/` with the prefix `pb-`; the ledger is
  `.superpowers/sdd/2026-12-06-ported-bugs/progress.md` and is copied to `pb-ledger.md` at the end.

## Approach

Fix the C first, then write the Zig to the fixed C. For each root cause:

1. a reproduction program (in `traces/llm/bench/ob-repro/`, as the earlier fixes have) run on the two builds
   of the branch's start: both print the bug;
2. the expected-differences list: the whole lines of the differential programs that will change, old and
   new, written from the definition below;
3. the C commit, then the Zig commit;
4. the reproduction on both new builds: both print the fixed behaviour; `diff.sh` between them exits 0; the
   comparison with the build before the fix differs in the listed lines and no others.

Two same-commit controls exist and both are used: `-Dzig-reprs=false` (all four REPRs in C) for the VMArray
fixes and `-Dzig-reprs=VMArray` (the three box REPRs in C) for the P6 fixes.

## What each fix defines

### Area A. Compose and the deserializer check a width before they store it (P6int, P6num)

Entries: C1, D4, D13, D7, D14, D15 (OB30), C3, C6, C8, D11. One root cause: the width is narrowed to the
16-bit field and stored, and only then checked; `unsigned` is stored after that; the storage spec is remade
last, after the throw.

After the fix:

- `compose` reads `bits` and `unsigned` into 64-bit locals, maps a C type code to its width, and checks the
  64-bit value against the accepted widths (P6int 1, 2, 4, 8, 16, 32, 64; P6num 32, 64). Only when every
  read and check has passed does it store the width and the signedness and remake the storage spec. A
  compose that throws, from its own check or from a read, leaves the type exactly as it was.
- `unsigned` is stored as 0 or 1: any non-zero value means unsigned (decision 3).
- `deserialize_repr_data` reads into a 64-bit local, checks, and then stores. A stored width of 65544 is
  refused, not read as 8.
- The message of the width check prints the value that was given, as a 64-bit number (`(65544bit)`,
  `(32768bit)`); the rest of its text is unchanged.
- With that, a type can no longer hold a width its functions do not know. The arms that existed only for
  such a type (`get_storage_spec`'s default for a width of 0, P6num's unbox rewrite for a width of 0) are
  removed if the builder shows they cannot be reached, and kept with a comment if not.
- OB30 closes by this: the spec's width and the REPR data's width cannot differ any more.

### Area B. P6num's deserializer accepts num widths (C4)

`deserialize_repr_data` accepts 32 and 64 and says `MVMP6num: Unsupported num size`.

### Area C. The deserializer does not leak when a read throws (OB36)

P6int's and P6num's `deserialize_repr_data` read and check before they allocate the REPR data. This touches
the lines of area A's deserializer half; the builder may put the two in one commit and says so in it.

### Area D. A composed type is not recomposed to something else (D5, D3)

Once a compose of a P6int or P6num type has succeeded with its key present (`integer`, `float`), a later
compose whose result would be another width or another signedness throws
`MVMP6int: Type %s is already composed with another width or signedness` (P6num: `... another width`), on
the model of #2081's message for the array. A later compose whose result is the same is accepted and changes
nothing. `unsigned` is no longer sticky in any way a caller can see: the only second compose that succeeds
is one that changes nothing.

The same refusal covers a first compose of a type that already has instances, to another width or
signedness than the type has: boxes and attribute slots that exist would be read through the new width.
The type knows it has instances by decision 1's flag.

How a type knows it has been composed is the builder's proposal, reviewed before the code: a field added to
the two REPR data structs is allowed (it is a header change in a fix commit; the Zig layout checks follow).

Stop rule: Rakudo's `NativeHOW` and nqp's `NQPNativeHOW` each compose a native type once (they guard with
`is_composed` and `$!composed`; read 2026-12-06), so no refusal is expected from them. Other callers of
`composetype` on a native type were not searched; task 1 does. If the nqp build, the Rakudo build, either
suite or the spectest meets the new refusal, the task stops and the call site comes to the owner.

### Area E. A 1-, 2- or 4-bit integer attribute has one byte in a P6opaque object (OB28, D1)

P6int stores such a value as one byte. `P6opaque.c` computes an attribute's room as `bits / 8`, which is 0,
in three places (compose 1021 and 1064, `deserialize_repr_data` 1290), so the byte lands on the next
attribute or past the object. After the fix the three places call one function, and it gives a sub-byte
integer one byte. Objects of a class with such attributes grow.

This is a C commit in `P6opaque.c` only; P6int does not change. Not in this area and recorded for the next
campaign: the same division in `CStruct.c` 353-355 and in `nativecall.c` 874 (D12).

### Area F. P6str describes its reference (C9)

P6str gets a `describe_refs` that reports the string its body holds, so a heap snapshot shows it. The table
dump the tests pin changes by that one slot.

### Area G. VMArray: compose (OB11)

*Amended after task 1: row 31b was already fixed at the branch's start; only OB11 remains.*

- Row 31b: an element type with no box primitive means an object array. A recompose of a native array with
  such a type is a change of kind and is refused by #2081's rule; today it leaves the array native and
  changes only the element type.
- OB11: a first compose of a type that already has instances, to anything but an object array, is refused.
  The type knows it has been instantiated by decision 1's flag.

### Area H. VMArray: copying elements between arrays (row 22c): dropped

*Dropped by the owner after task 1: the bug was already fixed at the branch's start. The text below is
kept as what the draft said.*

- A source that is not a VMArray no longer dereferences a null: its elements are asked for with the target's
  register kind, so the source's own REPR converts or refuses as it does for any read.
- Two arrays of different kinds: within one class (integer kinds of any width and signedness; the two num
  kinds) the copy goes through the 64-bit register as today, narrowing as a bind does. Across classes
  (integer, num, string, object) it throws (decision 2); today it reinterprets the bits.

### Kept, by the owner's ruling

C2 (`integer` without `bits` resets P6int to 64 bits; Rakudo relies on it when only `unsigned` is set), D2,
C5, C7, D6, D8, D10.

## Order and shape of the work

1. **Records and controls.** Branch; the builds of the branch's start (default, `-Dzig-reprs=VMArray`,
   `-Dzig-reprs=false`); the base readings (differential, unit tests, nqp and Rakudo suites, one spectest
   run); a reproduction program and an expected-differences list per area; the survey for decision 1 (every
   way an object of these REPRs is allocated) and for area D's stop rule (who calls `composetype` on a
   native type, in nqp and Rakudo).
2. **P6int and P6num:** areas A, B, C, then D. C commits, then Zig.
3. **P6str and P6opaque's layout:** areas F and E.
4. **VMArray:** areas G and H.
5. **Evidence and close:** the gates below at the tip; the register and the two difference records updated
   per entry; the docs where they describe a kept behaviour that is now gone (`docs/zig-build.md`, "Fidelity
   to the C array" and the P6 section); Outcome; ledger and review preserved.

Each of tasks 2 to 4 is reviewed (Opus) before the next starts. A whole-branch review closes task 5.

## Acceptance

- `diff.sh --programs=all` between the C-REPR build and the default build exits 0, both settings, at the tip;
  the same for `-Dzig-reprs=VMArray` against the default.
- The comparison of the start's default build with the tip's differs in exactly the lines of the expected-
  differences lists.
- Every reproduction program prints the bug on both builds of the start and the fixed behaviour on both
  builds of the tip.
- Unit tests pass in the three selections and in the safety-checked build; the exported symbols are equal
  between the builds (their number may change by what a fix adds, and the record says by what).
- nqp's suite and Rakudo's `make test`: the same names and verdicts as at the start, except what a list
  names.
- Spectest, latest roast, one run a side (start, tip): the same files and verdicts. A file that differs is
  run three more times a side before it is called a difference.
- Full-cleanup runs as in the P6 family; a crash with OB13's signature is counted against the control's
  rate and is not a failure (OB13 is upstream's, `cfix-open-bugs.md`, status 2026-12-06).
- The boxing benchmark's instruction counts per kind, start against tip, recorded; no bar.

## Decisions, ruled by the owner on 2026-12-06

Put to the owner with the draft; the answers are quoted.

1. **How a type knows it has instances (OB11, and the same hole in area D): "use the proposed flag".** A
   first compose after instances exist can only be refused if the type records that it was instantiated.
   Objects of these REPRs are allocated in three ways: through the REPR's own `allocate`; by specialised
   code (`sp_fastcreate` and the fast box instructions), which does not call the REPR; and by
   deoptimisation, which rebuilds objects specialised code had replaced. The flag is in the REPR data, set
   by the REPR's `allocate` and set when the specialiser first emits a fast allocation for the type, so a
   compose after either is refused, even if no instance is alive. That needs a few lines in the
   specialiser's allocation rewrite, outside the P6 and VMArray files; this is the one exception to the
   non-goal above. The mechanism is confirmed against task 1's survey of the allocation paths before any
   code; a path the flag cannot cover cheaply comes back to the owner.
2. **Copying between arrays of different classes (row 22c): "throw".**
3. **`unsigned` as 0 or 1 (C3), any non-zero value meaning unsigned: "approved".**
4. **The width message prints the given value (D11): "approved".**
5. **One spectest run a side, with repeats only for a file that differs: "approved".**

## Amendments after task 1 (2026-12-06)

Task 1's surveys and their review (`traces/llm/bench/pb-survey.md`, `pb-mechanism.md`) showed three things
the flag of decision 1 could not see where the draft put it, and two areas that described bugs the branch
no longer has. Put to the owner; the answers are quoted.

1. **The flag is a byte of `MVMSTable`, not of the REPR data: "put the flag in MVMSTable as mentioned".**
   It takes one of the six bytes of padding at the struct's end, so the size does not change. It means
   "this type has been used": set
   - by the `allocate` of P6int, P6num and VMArray (each gets a function of its own; today the slot is
     `MVM_gc_allocate_object` itself), which also covers an object allocated while its STable is still a
     stub read from a precompiled file;
   - where a fast allocation of the type is emitted: the REPRs' own `spesh` functions, and
     `src/spesh/args.c` for the slurpy array;
   - by P6opaque when it lays an attribute slot out from the type (compose and `deserialize_repr_data`),
     so a class that holds the type inline counts as a use although no object of the type exists;
   - when the type's REPR data is read from a precompiled file (amendment 2).
   The byte is tested before it is stored, so a type in use is not written on every allocation. The
   "composed" marker of area D stays in the REPR data of P6int and P6num; VMArray's is `elem_type` being
   set, as #2081's rule has it. The files touched outside the REPRs are therefore `src/6model/6model.h`,
   `src/spesh/args.c` and `src/6model/reprs/P6opaque.c`.
2. **A type read from a precompiled file counts as composed and as used: "yes".** The file may hold
   objects of it that the process has not asked for, and the marker is not in the file (the format does
   not change). What this refuses that passes today: a type written without a compose and composed for the
   first time in the reader, to something other than what it is. No caller in task 1's run does it.
3. **Area H is dropped: "drop the area".** At the branch's start a source that is not a VMArray is
   refused before anything is copied (`MVMArray: Can only splice from a VMArray, got a %s`, from #2079),
   and every pair of element classes throws except string into object, which stays allowed: a string is
   an object, nothing is reinterpreted. Decision 2 of the first rulings has nothing left to apply to.
4. **Area G is OB11 alone ("sounds great"):** row 31b was already fixed.
5. **The refusals are not airtight between threads: "record in the bug register as a known limit".** A
   compose can read the byte as clear while another thread allocates the type's first object, and the
   specialiser can emit a fast box while a compose changes the width. Closing that needs a lock or an
   atomic state on every allocation. It is entered in `cfix-open-bugs.md` with the windows named, and not
   closed here.

Settled by the controller, stated to the owner with the questions and not overruled:

- OB11's message is `MVMArray: Type %s already has instances and cannot be composed with another element
  kind`; the existing refusal of a sub-byte element type runs first.
- Area D: a second compose that leaves `unsigned` out keeps the type's signedness, so with the same width
  it is the same result and accepted.
- Area A: the deserializer reads any non-zero `unsigned` as 1, as compose does by decision 3.
- Area A's dead arms: `get_storage_spec`'s test for missing REPR data is reached through stub STables and
  stays; the half for a width of 0 goes once no path can store 0.
- The unit tests that require the `allocate` slot to be `MVM_gc_allocate_object` itself
  (`repr_ops_test.zig`, `p6int_test.zig`, `p6num_test.zig`) change on purpose, with the reason in the
  record: the deserializer's direct allocations of boot types stay right because those types are in use
  from VM start.

## Amendment after the hand-back (2026-12-07)

The final review found that area D's refusal says "already composed" of a type that was never composed and
has only been used. Put to the owner with the hand-back; the owner, 2026-12-07: "reword the exception (or
if possible, add a separate exception for the never composed case)". A separate text is possible, so:

- A type that **has been composed** with its key (in this process, or read from a precompiled file, which
  counts as composed) keeps area D's text: `MVMP6int: Type %s is already composed with another width or
  signedness`, `MVMP6num: Type %s is already composed with another width`. A type that is both composed
  and used gets this text.
- A type that **was never composed and is in use** (an object of it was allocated, a fast allocation of it
  was emitted, an attribute slot or an array was laid out from it) gets a text of its own:
  `MVMP6int: Type %s is already in use and cannot be composed with another width or signedness`,
  `MVMP6num: Type %s is already in use and cannot be composed with another width`. `<anon>` for a type
  without a name, as before.
- Nothing else changes: when a compose is refused, what it leaves, and the order of the checks are as
  they were. The array's two texts stay as they are.

**The array's text for a type in use, the same day.** The owner, 2026-12-07, after seeing the new wording
of P6int and P6num: "align the array's texts too". The controller's reading, which is the definition (and
which overrides the last sentence of the bullet above for one of the array's two texts):

- `MVMArray: Type %s already has instances and cannot be composed with another element kind` becomes
  `MVMArray: Type %s is already in use and cannot be composed with another element kind` (C: `compose` in
  `src/6model/reprs/VMArray.c`; Zig: `src/zig/6model/reprs/vmarray/serial.zig`).
- `MVMArray: Type %s is already composed with another element kind` is not touched: it is already parallel
  to the "already composed" text of P6int and P6num, and it is the text of the owner's open upstream PR
  #2081.
- Nothing else about the array changes: when it refuses, the order of its checks (the refusal of an element
  type narrower than 8 bits first, then #2081's rule, then this one), and what a refused compose leaves.

## Left to the builder

The marker of area D; the name and place of area E's function; the text of the reproduction programs; the
order of commits within an area; whether areas A's deserializer half and C share a commit.
