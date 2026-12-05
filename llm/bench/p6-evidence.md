# p6 evidence: the index of Task 5, with its Step 0

```
p6 evidence record (P6 family plan, Task 5: evidence, gate, cost record and docs)
MoarVM:   branch zig-p6-family; Step 0 is 6af1bf7e1, on 65b902292 (the tip after Task 4)
Raw:      p6-evidence-raw/ (step0/ here; the other records of the task keep their own raw directories)
```

This file holds Step 0 of the task (five minor findings of Task 4's review, closed before anything was
measured) and, once the task is done, the list of its records, its departures from the plan and what it
removed from disk.

## 1. Step 0: five minor findings of Task 4's review

Code and comments only; no function of a REPR does anything else than before.

### Item 1. The usage example in `shared.typeObjectFor`'s doc comment

`src/zig/6model/reprs/p6/shared.zig` 113-118 (the doc comment of `typeObjectFor`). The example read `pub const type_object_for =
Hooks.typeObjectFor(&table);`, a wrapper of `int.zig` that Task 4 removed. It now gives the call the three
declarations make: `shared.typeObjectFor(&table, Instance, Hooks.newReprData)` in P6int's and P6num's
(`p6/int.zig` 473, `p6/num.zig` 422), and the same with `null` as the last argument in P6str's (`p6/str.zig`
212).

### Item 2. The callers of P6str's `gc_mark`, and the sentence about alignment

Every call through a `gc_mark` slot, by `grep -rnE '(->|\.)gc_mark\b' src` (14 lines in 8 files), read at
each site:

| Site | What it passes | Reaches a P6str |
|---|---|---|
| `src/zig/gc/collect.zig` 632-633 | `moar.objectBody(obj)` of an object the collector has just copied or is scanning | yes: **the caller in the default build** |
| `src/gc/collect.c` 411-412 | `OBJECT_BODY(new_addr_obj)` | yes, with `-Dzig-gc=false` |
| `src/profiler/heapsnapshot.c` 476-477 | `OBJECT_BODY(obj)`, for a REPR without `describe_refs` | yes: P6str has none (p6-differences.md C9) |
| `src/6model/reprs/P6opaque.c` 126 | `(char *)data + offset` of a flattened attribute | yes, a `str` attribute |
| `src/6model/reprs/P6opaque.c` 873, 1275 | nothing: they test whether the slot is set | |
| `src/6model/reprs/MVMAsyncTask.c` 36-37, `MVMOSHandle.c` 40-41 | `ops->gc_mark` of the async-task and I/O tables, another struct | no |
| `src/zig/6model/test/p6str_test.zig` 154, `vmarray_elements_test.zig` 739 | unit tests reading or setting the slot | |

`p6-num-str.md` named `collect.c` 412 and `P6opaque.c` 126 only. Section 9 there now lists the four, the
"Read, not run" paragraph of its section 1 says the list was two and is four, and the "Pointers" paragraph of
`p6/str.zig` names the four with their lines. Three of the four pass an object's body and one a flattened
attribute; all are aligned, as before.

The sentence of section 10 that called the cast in `gcMark` "the one place where the Zig asserts an alignment
in a safe build" is removed, with a note of what was wrong: `moar.worklistAdd` (`src/zig/moar.zig` 176-177)
casts the slot's address with `@alignCast` itself, and `shared.reprDataOf` (`p6/shared.zig` 69-70),
`gcFreeReprData` (182) and `storageSpecGetter` (202) do so on `st->REPR_data` (line numbers at the commit of
this step). What is true, and is what
`str.zig` now says, is that `gcMark` is the one P6 function that takes its `data` pointer as aligned.

### Item 3. D4, D5 and D6 in `p6/num.zig`

`p6-differences.md` D4 (what a throw in the middle of compose leaves), D5 (compose can be repeated and
existing boxes are read through the new width) and D6 (the C type codes) apply to P6num and were not named
in its code. The doc comment of `c_type_codes` now names D6 (the three codes, and that any other negative
value goes to the width check and is in the message with its sign); the doc comment of `compose` has two
more items, D4 (P6num has one key, so a throw while it is read comes before anything is stored) and D5.

### Item 4. OB35: `_Alignof` on 32-bit x86, and `offsetof`

The review of Task 4 said, from memory, that `_Alignof(long long)` on i386 gave 8 in GCC before version 8
(GCC bug 52023). Looked up on 2026-12-05, read-only:

| Source | What it says |
|---|---|
| GCC's `gcc/c/ChangeLog` (the mirror's master; the entry is `step0/gcc-c-ChangeLog-pr52023.txt`) | 2013-12-04, Joseph Myers, `PR c/52023`: `c_parser_alignof_expression` uses `c_sizeof_or_alignof_type` "with min_alignof parameter depending on alignof spelling used" |
| gcc.gnu.org/releases.html | GCC 4.8.0 2013-03-22, 4.8.2 2013-10-16, 4.9.0 2014-04-22, 8.1 2018-05-02 |
| gcc.gnu.org/gcc-8/changes.html, C++ | "The value of the C++11 alignof operator has been corrected to match C _Alignof (minimum alignment) rather than GNU __alignof__ (preferred alignment); on ia32 targets this means that alignof(double) is now 4 rather than 8." |
| A gcc-bugs message of 2014-01-14 | the bug's title: "[C11] _Alignof (double) yields wrong value on x86" |

So the bug number is right and the version is not: for **C's `_Alignof`** the fix went in on 2013-12-04 and
GCC 4.9.0 is the first major release after that date; **version 8** is when C++'s `alignof` followed. Not
confirmed: that `long long` behaved as `double` did (the sources name `double`; the i386 ABI gives the two
the same pair of alignments, 4 in a struct and 8 preferred, so it is expected), and whether a 4.8 point
release has the fix. The bug's own page could not be read (the tracker refused the request, twice). No old
GCC was run. Both records (`cfix-open-bugs.md` OB35, `p6-int.md` section 9) now say this, and say that
`offsetof` is the form that holds on every compiler.

### Item 5. Hand-written expectations for the spec in P6num's compose test

`src/zig/6model/test/p6num_test.zig`, "compose leaves the REPR data the library's compose leaves". The test
compared the Zig compose with the linked library's, which in the default build is the same Zig function, and
pinned by hand only `bits`, and that only on some rows. Now every step of every row states the `bits` it
must leave (`expected_bits` is no longer optional; two rows that had none were given 32), and after each step
the six fields of the storage spec are compared with values written in the test: `inlineable`
`MVM_STORAGE_SPEC_INLINED`, `bits` 32 or 64, `align` 4 for 32 and 8 for 64, `boxed_primitive`
`MVM_STORAGE_SPEC_BP_NUM`, `can_box` `MVM_STORAGE_SPEC_CAN_BOX_NUM`, `is_unsigned` 0. No test was added, so
the counts do not move.

That the new expectations can fail: with the table's alignment for 32 bits changed to 8, by hand, the test
fails at its first step, "expected 8, found 4" (`step0/unit-planted-expectation.log`: repr-test 118 pass, 1
fail). The change was put back before the commit; the two runs below are of the committed text.

### The runs

Each after `rm -f src/gen/config.h src/gen/config.c src/gen/config.o`, under `systemd-run --user --scope -q -p
MemoryMax=10G` (`step0/loads.txt`):

| Command | Result | Time | Load before |
|---|---|---|---|
| `zig build unit-test --summary all` | exit 0, 93 of 93 steps, 297 of 309 tests passed, 12 skipped; repr-test 119 pass, shim-test 13 pass (`step0/unit-default.log`) | 62 s | 0.30 |
| `zig build unit-test --summary all -Dzig-reprs=VMArray` | exit 0, the same counts (`step0/unit-vmarray.log`); here the library's P6num is the C file, so the hand-written spec values hold for the C compose as well | 62 s | 1.58 |
| the planted table (above) | exit 1, 118 of 119 in repr-test | | 1.56 |
| `zig fmt --check src/zig build.zig build/zig tools/zig` | exit 0, run before the unit tests and again after the planted change was put back | | |

Not run for Step 0: the safe build's unit tests, the differentials, nqp's suite. Step 1 of the task rebuilds
every prefix at the commit of Step 0 and the later steps run all of them there.
