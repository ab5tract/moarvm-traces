# Ported-bugs interlude: the C commits that could be offered upstream

Written 2026-12-07 (Task 5 of the plan `traces/llm/plans/2026-12-06-ported-bugs-interlude.md`). **A list
only.** Nothing here was offered, pushed, posted or asked of anyone: delivery upstream is a later step and
needs the owner's say for each interaction (spec, "Non-goals"). No GitHub request of any kind was made for
this file; what it says about upstream is read from the local clone (`origin/main` at `fcbdd7ab7`, the commit
the port was rebased onto on 2026-12-02; not fetched for this file) and from `prt-record.md` (the state of the open pull requests on 2026-12-03).
A pull request listed as open below may have been merged, changed or closed since.

## 1. What there is to offer

The branch `zig-ported-bugs` has ten commits that change C the upstream tree has (`git log
ba905bb5a..2b8dab957` over `src/6model`, `src/spesh`), and one comments-only commit:

| commit | subject | C files | what else it carries |
|---|---|---|---|
| `06da51ea0` | Check P6int and P6num widths before storing them, at their full width | `P6int.c`, `P6num.c` | - |
| `d9d291a3b` | Make P6num's deserializer accept the widths its compose accepts | `P6num.c` | - |
| `43a7c6fa0` | Record that a type has been used, and that P6int and P6num types are composed | `6model.h`, `P6int.c`, `P6int.h`, `P6num.c`, `P6num.h`, `P6opaque.c` | 18 lines of `src/zig/6model/reprs/p6/int.zig` and `num.zig` (the port's layout checks, so that the port builds): dropped for upstream |
| `58f1ce770` | Refuse to compose a P6int or P6num type to another width once it is in use | `P6int.c`, `P6num.c` | - |
| `344b517a2` | Describe the string of a P6str box to the heap snapshot | `P6str.c` | one line of `src/zig/6model/test/p6str_vtable_c.tsv` (the port's pinned table dump): dropped |
| `bacb2bd5e` | Give P6opaque one function for the bytes an attribute takes | `P6opaque.c` | - |
| `3431d45ce` | Give a 1-, 2- or 4-bit integer attribute one byte in a P6opaque object | `P6opaque.c` | - |
| `74d00ce0b` | Record that a VMArray type has been used | `VMArray.c`, `src/spesh/args.c` | - |
| `d437a4618` | Refuse a first compose of a VMArray type in use to another element kind | `VMArray.c` | - |
| `de0fa8faa` | Mark the element type a VMArray type takes its kind from as used | `VMArray.c` | - |
| `2b8dab957` | Name every setter of the type's "used" byte in its two doc comments | `6model.h` (a comment) | the same comment in `src/zig/6model/reprs/p6/shared.zig`: dropped |

Every other commit of the branch is the port's (Zig, the port's unit tests, the differential programs,
records, docs).

**Added 2026-12-07 (Task 7, after the hand-back; the spec's "Amendment after the hand-back").** Two more C
commits, each only the text of a refusal:

| commit | subject | C files | belongs to |
|---|---|---|---|
| `cb2293623` | P6int, P6num: say "already in use" when a refused compose meets a type that was never composed | `P6int.c`, `P6num.c` | PR 4 |
| `ef863ae07` | VMArray: say "is already in use" when a first compose is refused for a type in use | `VMArray.c` | PR 5 |

Both apply to `origin/main` `fcbdd7ab7` on top of their stacks, and neither without the refusal it rewords
(`pb-evidence-raw/task7/apply-check.sh`, `apply-check.txt`; a temporary index, nothing fetched). For
offering they could as well be folded into `58f1ce770` and `d437a4618`.

**How far the port's C is from upstream's in these files.** At the branch's start (`ba905bb5a`) `P6int.c`,
`P6int.h`, `P6num.c`, `P6num.h`, `P6str.c`, `P6opaque.c`, `src/spesh/args.c` and `6model.h` are
byte-identical to `origin/main` `fcbdd7ab7` (`git diff --stat origin/main ba905bb5a -- <those files>` is
empty). `VMArray.c` is not: the port carries 18 commits upstream does not have (the open #2077, #2080 and
#2081, and the port's own fixes of 2026-11-24).

**Whether each commit's C part applies to upstream** was tried mechanically in a temporary index
(`pb-evidence-raw/upstream/apply-check.sh`, output `apply-check.txt`; `git apply --cached --check` of each
commit's diff of the nine C files, in order, on `origin/main`'s tree; no working tree, branch or ref was
touched). **It is a textual check: none of the resulting trees was compiled or run.** Results:

- the seven commits of P6int, P6num, P6str and P6opaque apply to `origin/main` in the branch's order;
- `344b517a2` alone, `bacb2bd5e` + `3431d45ce` alone, and `06da51ea0` + `d9d291a3b` alone each apply to
  `origin/main`;
- `43a7c6fa0` and `58f1ce770` do **not** apply without `06da51ea0` (they change the `compose` and the
  deserializer that commit rewrote); `58f1ce770` needs `d9d291a3b` as well (the final review tried it:
  with `06da51ea0` and `43a7c6fa0` only it fails at `P6num.c:125`), so PR 4 needs the whole of PR 1;
- `74d00ce0b` applies after `43a7c6fa0` to upstream's `VMArray.c` as it is (its five hunks do not meet the
  port's other array commits);
- `d437a4618` and `de0fa8faa` do **not** apply without #2081's change, and do apply once it is there (tried
  with the port's `6745ffde3` and `607f68f2d`, which are #2081's amended commit by patch-id:
  `prt-record.md`, stage 2).

## 2. The pull requests they would make

Five, in an order that respects what each needs. The grouping is a proposal; the owner decides whether to
offer any of it, and in which shape.

### PR 1. P6int and P6num: check a width before storing it

- **Commits:** `06da51ea0`, then `d9d291a3b` (two root causes, one commit each; the second rewrites lines
  the first has just rewritten, so one pull request with two commits is less work to review than two that
  conflict).
- **Fixes** (`p6-differences.md`, `cfix-open-bugs.md`): `compose` narrowed `bits` to the REPR data's 16-bit
  field, stored it and only then checked it, so a width of 65544 was accepted as 8, and a compose that
  threw left the rejected width in the type with the old storage spec beside it (C1, D4, D13); `unsigned`
  was stored at 16 bits in the REPR data and 8 in the spec (C3); the deserializers narrowed the same way
  (D14) and accepted other widths than compose (D7); the message printed the narrowed value (D11); after a
  failed compose P6opaque's spesh hook and P6int's functions disagreed about an attribute's width (D15,
  OB30); the deserializers allocated the REPR data before reading and leaked it when a read threw (OB36);
  the arms for a width of 0 (C6, C8) go because no type can have it any more. Second commit: P6num's
  deserializer accepted the integer widths and said "int size" (C4).
- **What changes for a caller:** the text of `Unsupported int size` / `Unsupported num size` prints the value
  given, at 64 bits; `unsigned` is 0 or 1; a compose without the REPR's key does nothing (it used to remake
  the spec); a stored width outside the accepted ones is refused when a type is read.
- **Depends on:** nothing. The files are upstream's.
- **Open upstream PRs it touches or follows:** none. No open PR changes `P6int.c` or `P6num.c`.
- **Shown by:** `ob-repro/PB-A-compose-width.nqp` (24 checks), `PB-B-p6num-deserialize-widths.nqp` (10),
  `PB-C-deserialize-leak.nqp` with `PB-C-run.py`, `OB30-attribute-width-spec-against-repr-data.nqp`; record
  `pb-p6.md` sections 2.1 to 2.3.

### PR 2. P6str: describe the boxed string to a heap snapshot

- **Commit:** `344b517a2` (the `P6str.c` part).
- **Fixes:** C9. P6str marks its string and had no `describe_refs`, so a heap snapshot recorded the
  reference with kind "unknown".
- **Depends on:** nothing.
- **Open upstream PRs it touches or follows:** none textually. #2070 ("Mark dispatch resumption init args
  in heap snapshots too") is in the same area (what a heap snapshot sees) and in another file
  (`src/gc/roots.c`); the two do not depend on each other.
- **Shown by:** `ob-repro/PB-F-p6str-describe-refs.nqp` with `PB-F-heap-snapshot-refs.py` (40 references of
  kind unknown before, 40 named "Boxed string" after); record `pb-layout.md` section 2, which also has what
  the lookup of the name costs per box in a snapshot.

### PR 3. P6opaque: an integer attribute of 1, 2 or 4 bits gets a byte

- **Commits:** `bacb2bd5e` (the three computations of an attribute's room become one function; no change of
  behaviour), then `3431d45ce` (the function rounds up).
- **Fixes:** OB28 (D1 of `p6-differences.md`). `bits / 8` is 0 for such an attribute while P6int stores one
  byte for it: the byte was the next attribute's first byte, or, for a class's last attribute, the first
  byte after the object (a one-byte write past a heap block).
- **What changes for a caller:** objects of a class with such attributes grow, and each narrow attribute
  keeps its own value. The serialization format does not change, and a precompiled file needs no rebuild:
  the reader lays the class out (`pb-layout.md` 3.5). No class of nqp or Rakudo has such an attribute
  (`pb-layout.md` 3.6: a run with an instrumented build, and a search).
- **Depends on:** nothing.
- **Open upstream PRs it touches or follows:** none. No open PR changes `P6opaque.c`.
- **Not in it, and worth saying in a description:** the same division in `CStruct.c`, `CPPStruct.c`,
  `CUnion.c` and `nativecall.c` (OB41, open); and OB44, a defect next to this code that the fix neither
  causes nor closes (a class read from a precompiled file with stub attribute types is laid out with eight
  bytes per native attribute, and a mixin made in the process from the real widths: a segfault).
- **Shown by:** `ob-repro/PB-E-subbyte-layout.nqp`, `PB-E-object-sizes.nqp` with
  `PB-E-heap-snapshot-sizes.py`, `OB28-subbyte-attribute.nqp`; record `pb-layout.md` section 3.

### PR 4. A type records that it has been used; P6int and P6num refuse a compose that would change a type in use

- **Commits:** `43a7c6fa0` (the C part), then `58f1ce770`; with the part of `2b8dab957`'s comment in
  `6model.h` that names the setters this PR has (the lines about the array belong to PR 5); then
  `cb2293623` (added 2026-12-07, Task 7: the second text).
- **Fixes:** D5 and what D3 made visible. A P6int or P6num type could be composed again to another width or
  signedness, and the boxes, attribute slots and specialised code made for the old width were then read and
  written through the new one.
- **What it adds:** one byte in `MVMSTable`, `type_has_been_used`, in the padding at the struct's end (the
  size stays 168 bytes), set through `MVM_6model_note_type_used` by the `allocate` of P6int and P6num (a
  function of their own instead of `MVM_gc_allocate_object` itself), by their box rewrites in `spesh`, by
  their `deserialize_repr_data`, and by P6opaque where it lays an attribute out inline from a type; and a
  byte `composed` in `MVMP6intREPRData` and `MVMP6numREPRData` (18 and 16 bytes, from 16 and 14). Then the
  refusal: `MVMP6int: Type %s is already composed with another width or signedness`, `MVMP6num: Type %s is
  already composed with another width`; a compose that says what the type already is is accepted.
  Since `cb2293623` (2026-12-07) those texts are for a type that is composed; a type that was never
  composed and is in use is refused with `MVMP6int: Type %s is already in use and cannot be composed with
  another width or signedness`, `MVMP6num: Type %s is already in use and cannot be composed with another
  width`.
- **What a maintainer has to rule on:** this is new behaviour, not only a repair. It refuses something that
  is accepted today; a type read from a precompiled file counts as composed and as used (the marker is not
  in the file; the format does not change); the refusal is not airtight between threads (OB37: no lock and
  no atomic operation was added to `MVMSTable`). In the port no caller meets the refusal: the nqp build, the
  Rakudo build, nqp's suite, Rakudo's `make test` and the spectest print none of its texts
  (`pb-evidence.md`), and the survey of who composes a native type is `pb-survey.md` section 2.
- **Depends on:** PR 1, both commits, textually (it does not apply without `06da51ea0`, and `58f1ce770`
  not without `d9d291a3b`) and in substance (the refusal
  compares the 64-bit values PR 1's `compose` reads).
- **`MVMSTable`'s byte is the prerequisite of PR 5** and of anything later that marks a type as used (the
  open rows of OB39: CStruct, CPPStruct, CUnion, CArray, MultiDimArray).
- **Open upstream PRs it touches or follows:** none textually. No open PR changes `6model.h`, `P6int.c`,
  `P6num.c` or `P6opaque.c`. It takes #2081's refusal for the array as its model (the message's shape).
- **Shown by:** `ob-repro/PB-D-recompose.nqp` (22 checks), `PB-D-fast-emission.nqp` (the mark where the
  specialiser emits a fast box); record `pb-p6.md` section 2.4.

### PR 5. VMArray: a first compose of a type in use is refused

- **Commits:** `74d00ce0b`, `d437a4618`, `de0fa8faa`, and the array's lines of `2b8dab957`'s comment;
  then `ef863ae07` (added 2026-12-07, Task 7: the refusal's text, one string).
  `de0fa8faa` could also be a pull request of its own after this one: it is another root cause (OB39's row
  for the array), and it has an effect only with PR 4's refusal in place.
- **Fixes:** OB11. #2081 refuses a second compose of an array type to another element kind; a type that was
  never composed makes object arrays, and a first compose to `str` or a native kind after arrays existed
  reinterpreted their object slots (an object read as a string; pointers read as integers). `de0fa8faa`:
  an array type takes its slot kind from its element type's storage spec, so that type is marked as used
  and PR 4's rule then refuses it another width (otherwise a serialized array type is read back with the
  element type's new kind).
- **What it adds:** the array's `allocate` becomes a function of its own that sets the byte; the `create`
  arm of its `spesh` and `src/spesh/args.c` (the slurpy positional array) set it where they emit
  `sp_fastcreate`; `deserialize_repr_data` sets it; then the refusal `MVMArray: Type %s already has
  instances and cannot be composed with another element kind`, after #2081's. Since `ef863ae07`
  (2026-12-07, Task 7, by the owner's word) the text is `MVMArray: Type %s is already in use and cannot be
  composed with another element kind`; #2081's own text is not touched.
- **Depends on:** PR 4's first commit (the byte and `MVM_6model_note_type_used`); **and upstream #2081**
  (`d437a4618` and `de0fa8faa` change the `compose` #2081 writes and do not apply without it).
- **Open upstream PRs it touches or follows:**
  - **#2081** (vmarray-recompose, open): follows it. If #2081 is merged as it stands, PR 5 goes on top; if
    #2081 changes in review, `d437a4618`'s hunk has to follow.
  - **#2077** (vmarray-size-overflow) and **#2080** (vmarray-buf-bounds), both open: the same file, other
    functions (`set_size_internal`; `read_buf` and `write_buf`). The port's `VMArray.c` has all three and
    PR 5's commits beside them, and `74d00ce0b` applies to upstream's file without them, so no order is
    needed between them; a merge was not tried.
  - **#2079** (vmarray-splice-guards) is merged upstream (`2041fa1b6` on `origin/main`); PR 5 neither needs
    nor changes it. It is what closed row 22c of `va-kind-differences.md`.
  - **#2082** (the worklist's 64-bit counts; the branch is named vmarray-mark-presize) does not change
    `VMArray.c`; **#2086** changes `serialization.c`, which PR 5 leaves alone (the deserializer's direct
    allocations of `BOOTArray`, `BOOTIntArray` and `BOOTStrArray` stay right: `pb-vmarray.md` 2.2).
- **Not in it:** the port's refusal of element types narrower than 8 bits (`6f175b834`, from the port's
  open-bugs campaign of 2026-11-23/24; no upstream pull request is on record for it) runs before these
  refusals in the port. PR 5 does not need it.
- **Shown by:** `ob-repro/PB-G-vmarray-compose.nqp` (9 checks), `PB-G-fast-emission.nqp` (3; its check 2
  depends on when the specialiser runs, see its header); record `pb-vmarray.md`.

## 3. The open upstream pull requests, and what this list means for each

From `prt-record.md` (twelve open on 2026-12-03, all ready for review) and the files each local branch
changes (`git diff --name-only` against its merge base; the local branches of #2073, #2074, #2080, #2081,
#2084, #2085 and #2086 are the tips from before their last push, with the same files).

| PR | what | files | relation to this list |
|---|---|---|---|
| #2069 | Mark the SpeshOverviewEvent subscription type as a root | `src/gc/roots.c` | none |
| #2070 | Mark dispatch resumption init args in heap snapshots too | `src/gc/roots.c` | none (the area of PR 2, another file) |
| #2071 | Let a thread park on a suspend request without a debugserver | `src/gc/orchestrate.c` | none |
| #2073 | Ask the other threads, not ourselves, to suspend in global destruction | `src/gc/orchestrate.c` | none. (OB13, which this interlude's full-cleanup gate counts, is the defect #2073 and #2074 make rare and do not close; nothing in this list is about it.) |
| #2074 | Wait for the other threads to honour the suspend request in global destruction | `src/gc/orchestrate.c` | none; as #2073 |
| #2077 | Throw instead of wrapping when growing a VMArray to near 2**64 elements | `VMArray.c` | the same file as PR 5, other functions |
| #2080 | Fix the bounds checks of VMArray read_buf and write_buf | `VMArray.c` | the same file as PR 5, other functions |
| #2081 | Refuse recomposing a VMArray type to another element kind | `VMArray.c` | **PR 5 follows it**; PR 4's messages are modelled on it |
| #2082 | Make the GC worklist's item counts 64-bit | `src/gc/collect.c`, `roots.c`, `worklist.c`, `worklist.h` | none |
| #2084 | Fix how nqp::encode puts its bytes into an existing array | `src/strings/ops.c` | none |
| #2085 | Check spawnprocasync's buf_type when the process is spawned, and keep it | `src/io/procops.c` | none |
| #2086 | Root objects that deserialization holds only in C locals across read_ref | `src/6model/serialization.c` | none (PRs 1, 4 and 5 change the REPRs' `deserialize_repr_data`, not `serialization.c`) |

Merged before this branch and named in its records: #2072, #2076, #2078, #2079 and #2083.

## 4. What an upstream version would still need

- A build and a test run of each stack on upstream's tree with upstream's build (the port builds these
  files with `zig cc`; `apply-check.txt` is textual). The reproductions run on any nqp.
- Commit messages reread for an upstream reader: they name the port's records and rulings in places.
- For PR 4 and PR 5, the maintainers' view of the new refusals and of the byte in `MVMSTable` before the
  work of a pull request is spent; they are a design decision upstream has not been asked about.
- The mirror in the port is already there (each C commit has its Zig twin), so nothing comes back from an
  upstream merge except what review changes.

## 5. What rests on a run and what on reading

On a run: the applicability check of section 1. On reading: the relation to each open pull request (the
files a branch changes and the functions its hunks are in), the state of the pull requests (the records of
2026-12-03, not asked again), and the attribution of the fixes to the entries (from the task records
`pb-p6.md`, `pb-layout.md`, `pb-vmarray.md`).

## After the final review (2026-12-07)

- **PR 4's message, worth a second look before it is offered.** P6int and P6num print "Type %s is already
  composed with another width or signedness" also for a type that was never composed and has only been
  used (boxed, or taken as an array's element type); the array has a text of its own for that case
  ("already has instances and cannot be composed with another element kind"). The text is the one the
  interlude's spec gives, and the C and the Zig print the same.
  **Answered 2026-12-07 (Task 7).** The owner amended the spec ("Amendment after the hand-back"): a type
  that was never composed and is in use now has a text of its own in P6int and P6num (`cb2293623`, PR 4),
  and the array's text for the same case was aligned with it, "is already in use and cannot be composed
  with another element kind" (`ef863ae07`, PR 5). Zig twins `0d5e680cc`, `c0110e231`; evidence
  `pb-evidence.md` section 16.
- **PR 4's description** should not say that code specialised for a type is protected: fast allocations
  are, a folded `objprimspec` is not (`cfix-open-bugs.md` OB46).
- The review also applied the whole stack to `origin/main` textually: PR 2, PR 3, PR 1, PR 4, #2081's two
  commits, PR 5; and PR 3 before or after PR 1 and PR 4.
