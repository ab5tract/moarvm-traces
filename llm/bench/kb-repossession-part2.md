# The other known bugs, Task 2, second part: a throw inside the reader, and a repossessed container spec

```
Date:      2026-12-08
Branch:    zig-known-bugs (MoarVM), from 6f6152cfe ("the tip" below)
Before:    kb-repossession.md (the first part: the read aside), kb-reviews.md (re-review, m3 and m5)
Register:  cfix-open-bugs.md: OB53, OB68 (fixed in the shared C by this part), OB54 (fixed in the shared C by
           this part); nine candidates for new entries in section 11 (the register ends at OB71 today)
Commits:   76fdc99f5  An exception puts back what the entries into the serialization reader changed  (OB53)
           9d4b3f891  A refused deserialization frees the reader's two work lists                    (OB68)
           39ab3df93  A reader that an exception leaves is whole for the collector
           17447ad80  Read a repossessed STable's container spec aside with the rest of its row      (OB54)
           6fb94279d  Unit tests of the serialization reader's unwinder
Builds:    <MoarVM>/.superpowers/pb/  kb3-c4 kb3-c3 kb3-zz kb3-a4 kb3-az   the tip (kb-repossession.md 13)
                                      kbt-c4 kbt-c3 kbt-zz kbt-a4 kbt-az   scratch, the four commits; removed
           c4: -Dzig-reprs=false, c3: -Dzig-reprs=VMArray, zz: the default, a4/az: -Dasan=true with c4/zz
Raw files: ob-repro/KB2-repossession/run-part2.sh, part2/ (the reproductions), out-part2-*/ (their outputs),
           kb-repossession-part2-raw/ (the list of callees, the P6opaque leak rows)
```

Marks: **[ran]** was run in this part, with the file that holds the output; **[read]** is from reading the
code and was not run. "Decided by me" marks a choice the implementer made without asking; section 9 holds
what was not decided and not written.

## 1. In short

- **OB53** is real and an ordinary program reaches every part of it with one caught exception [ran]. It is
  fixed: an exception now puts back what each open entry into the reader changed (section 4).
- **OB68** is real [ran] and fixed for the path that leaked: `fail_deserialize` frees the two work lists.
- **OB54** is real. The leak of `code_pair` is shown by LeakSanitizer [ran]. The zeroed block of
  `value_desc_cont` is shown with one thread, by a throw later in the row that leaves it in place: a decont
  of a container that existed before the load gives null afterwards [ran]. The window without a throw (a
  second thread reading in it) is from reading only. It is fixed: the container spec and its data are read
  aside and exchanged with the rest of the row (section 6).
- The row the re-review asked for (m3) exists and **crashes**, before and after: a program that catches the
  reader's refusal of a load and then asks the refused context for an object gets a segmentation fault,
  because the refusal removes the reader and a demand reads through it. The same crash needs no failed load
  at all: an empty slot of any context that has no reader does it. What the answer should be is a new
  exception text or a choice between meanings, so it is **not written** and is the first question of
  section 9.
- The 78 rows of the first part print on the fixed builds what `out-final/` holds, on all five builds and
  both settings, with no report of AddressSanitizer [ran].

## 2. What happens at the tip

Line numbers are those of `src/6model/serialization.c` at 6f6152cfe unless a file is named.

### 2.1 OB53: what an entry raises, and what a throw leaves

The reader is entered through four functions. Each changes state for the time of the call and puts it back
on the lines where it returns:

| entry | raises | puts back |
|---|---|---|
| `MVM_serialization_deserialize` 3485-3598 | `tc->allocate_in_gen2` 3526; `reader->working` to 1 at 3578 | 3597; 3580 |
| `MVM_serialization_demand_object` 3110-3199 | the context's mutex 3115; `working` 3179 (3139 in the repossession window); gen2 3180 (3140) | 3193-3195 (3144-3146) |
| `MVM_serialization_demand_stable` 3202-3256 | the mutex 3207; the STable's entry of `param_intern_st_lookup` cleared at 3216; `working` 3236; gen2 3237 | 3224; 3250-3252 |
| `MVM_serialization_demand_code` 3259-3292 | the mutex 3264; `working` 3273; gen2 3274 | 3286-3288 |

Inside them `read_param_intern` (2470-2507) points the reader's read position at a variable of its own
stack frame (2477) and raises gen2 for one call (2483, 2485); `deserialize_stable` raises gen2 for the
allocation of the second STable (2814, 2816); `deserialize_stable`, `deserialize_object`, the context and
closure readers move the read position and move it back on return.

An exception does not return. `MVM_exception_throw_adhoc_free_va` (`src/core/exceptions.c` 940-1023) finds
the handler, pops every temporary root (1018), releases the one mutex the thread asked it to (1019) and
jumps to the interpreter (1022). C has no handler for that jump, so nothing after the throwing call runs.

- The reader's own failures go through `fail_deserialize` (1500-1518). It takes the reader off the context
  (1510), frees it, lowers `allocate_in_gen2` **once** (1514) and throws. It does not release a demand's
  mutex, does not lower the count a second time when two entries are open (a demand inside a load), and at
  a count of zero the line is an oops ("Cannot leave gen2 allocation without entering it",
  `src/gc/allocation.h` 31-35): `read_param_intern` runs in a demand before the demand raises the count,
  and its `read_obj_ref` can fail [read].
- Every other function that throws inside the reader cleans up nothing. A REPR's `deserialize_repr_data`
  (P6int's "Unsupported int size"), `MVM_sc_get_object` (a nested demand, or "Probable version skew"),
  `MVM_cu_string` (malformed UTF-8) are three of them; section 5 has the list.

What a program that catches such an exception goes on with [ran, section 3]:

1. `allocate_in_gen2` stays raised: every object the thread makes goes to the old generation, its nursery
   never fills, and it never starts a collection.
2. `reader->working` stays raised: `sc_working` (`src/6model/sc.c` 199-202) is true for good, so every
   `MVM_sc_get_object`, `_stable` and `_code` on that context asks the reader; the demand raises the count
   to 2 and runs the work loop only at 1, so it hands out a stub and never reads it.
3. After a demand: the context's mutex stays held by the thread. Another thread that touches the context
   waits for ever.
4. [read] The read position can point into the dead stack frame of `read_param_intern`; the lookup entry
   cleared at 3216 stays cleared.

### 2.2 OB68: the work lists

`worklist_add_index` (3011-3024) allocates the index array of `wl_objects` or `wl_stables` at the first
index, 128 entries of 4 bytes. `fail_deserialize` frees the reader's other blocks and the reader, not these
two. The collector's `gc_free` of the context does free them (`src/6model/reprs/SCRef.c` 139-140), so only
a refused load leaks them; a load that another function's throw ends keeps the reader, and the lists with
it.

### 2.3 OB54: the container spec of a repossessed STable

`deserialize_stable` (2779-2976) reads the REPR data, the type check cache, the boolification spec and the
debug name of a repossessed STable into a second STable and exchanges them when the row is whole (the first
part). The container spec is still read in place: 2878 calls the configurer's `set_container_spec` on the
STable in use, 2879 the spec's `deserialize`, and 2963-2964, after the exchange, its `post_deserialize`.
The `setcontspec` op refuses a type that has a spec (`src/core/interp.c` 2883-2899), so the reader is the
only caller that sets one twice.

- `value_desc_cont_set_container_spec` (`src/6model/containers.c` 405-411) frees the container data the
  STable has and stores a zeroed block. `value_desc_cont_deserialize` (315-324) fills the references;
  `value_desc_cont_post_deserialize` (327-330) computes the two attribute offsets from the type's REPR data
  (`calculate_attr_offsets` 201-206, through `st->WHAT`). Between 2878 and 2964 the block's offsets are 0
  and, until 2879 has run, its references are null. Everything the row holds behind the container spec is
  read in that time, the REPR data among it.
- `code_pair_set_container_spec` (140-146) allocates 16 bytes and stores them over the pointer to the old
  block.
- `native_ref_set_container_spec` sets the spec and has no data.

## 3. Confirmed by runs [ran]

`ob-repro/KB2-repossession/run-part2.sh` beside `run.sh` (whose 78 rows and outputs it does not touch): 12
rows, each on `kb3-c4`, `kb3-c3`, `kb3-zz` (`out-part2-before/`) and on `kb3-a4`, `kb3-az` once plain and
once with `detect_leaks=1` (`out-part2-before-asan/`), specialiser on and off. One output and one exit
status per row across the six ordinary runs, and across the four of each sanitizer form.

| row | at the tip |
|---|---|
| `demand: a REPR's throw inside a demand` (a type of the unit's own with a damaged P6int width; the throw comes at the first use, lazily) | `caught: MVMP6int: Unsupported int size (3bit)`, then `locks held 1`, `collections while 300,000 strings are made: none`, another class of that context: `caught: lang-meth-call cannot work out how to dispatch on type '(nul`, `the second thread did not finish in five seconds`; exit 3. The control prints `locks held 0`, `some`, `thing: seven`, `the second thread: other: other`; exit 0 |
| `load: a REPR's throw inside the load, then the context's slots` (the same throw inside `MVM_serialization_deserialize`) | `collections ...: none` after the catch; of the context's 36 object slots the one class meta-object is a stub: `1 class meta-objects, 0 of them read:`. The control: `some`, `1 of them read: KBP2LoadThing` |
| `load: the reader refuses a damaged row` / `another layout` | the program goes on: the type is whole, another unit loads, `collections: some`. Under LeakSanitizer: `Direct, 512 byte(s) in 1 object(s), in worklist_add_index serialization.c` (OB68) |
| the same two, `then the context's slots` (m3) | exit 139; AddressSanitizer: `SEGV on unknown address, in MVM_serialization_demand_object serialization.c` |
| `fresh: an empty slot of a context that was never read` (`nqp::createsc`, an object in slot 3, slot 1 asked for) | exit 139, the same report |
| `cont: the row damaged behind the container spec` (a `value_desc_cont` type repossessed; the throw comes while the REPR data is read) | a container made before the load: `after: iscont 1, the attribute kept`, `after: decont is null`. The control: `after: decont kept` |
| `pair: a code_pair container type is repossessed` | under LeakSanitizer: `Direct, 16 byte(s) in 1 object(s), in code_pair_set_container_spec containers.c` |

How each effect is observed: the mutex by `nqp::threadlockcount(nqp::currentthread())` and by a second
thread that the program waits five seconds for; the old-generation allocation by a count of the collector's
events (`nqp::vmeventsubscribe` with `gcevent`) while 300,000 strings are made, which is `some` on a thread
that allocates in the nursery and `none` on one that does not; the working count by what a later lookup in
the context returns.

Not shown by a run: OB54's window without a throw (a second thread would have to read in the microseconds
between 2878 and 2964); the two [read] items of 2.1.

*Corrected after the review (m5).* This paragraph also listed "the mutex left held by `fail_deserialize`
inside a demand" as not shown. The reviewer's probe shows it, and it is a row of `run-part2.sh` since the
wave of section 14: `demand: the reader's own refusal inside a demand` prints `locks held 1` on `kb3-c4`
and `locks held 0` on `kb4-c4`, and then ends in Q1's segmentation fault [ran, section 14].

The `cont` row under LeakSanitizer also reports 112 and 1,008 bytes `in deserialize_repr_data P6opaque.c`,
before and after: P6opaque's REPR data that its own function had not stored yet when it threw. That is
Task 3's (kb-p6opaque-proposal.md), not this part's.

## 4. The fix for OB53 (decided by me)

**Definition.** Whenever an exception leaves a call of one of the four entries, then for that call and
every entry call inside it, when the interpreter runs again:

- (a) `tc->allocate_in_gen2` has the value it had when the outermost of them was entered;
- (b) the mutex of every context whose demand was abandoned is released as many times as it was taken;
- (c) a reader that is still its context's reader has the `working` count and the read position it had
  when the entry was made, and no current object;
- (d) the lookup entry a demand of an STable cleared is back;
- (e) a reader that `fail_deserialize` freed is not touched.

Rows `demand` and `load: a REPR's throw` test (a), (b) and (c) on a program; the unit test tests (a) to (e)
on two entries one inside the other and on a freed reader.

**How.** Each entry leaves a record on its C stack and links it into a list in the thread context
(`MVMSerializationReaderEntry`, `src/6model/serialization.h` 141; `tc->serialization_reader_entries`,
`src/core/threadcontext.h` 274; `enter_reader` 3150 and `leave_reader` 3168 of the new
`serialization.c`). The record holds what the entry found: the count, the `working` value, the three
pointers of the read position, the context's body and reader, whether the entry holds the mutex, and the
lookup entry it cleared. `MVM_exception_throw_adhoc_free_va` calls
`MVM_serialization_unwind_reader_entries` (3189) directly before its `longjmp`, beside the two calls that
are there for the same reason. The unwinder walks the list innermost first and puts back (a) to (d),
skipping (c) when `sc->body->sr` is no longer the entry's reader. On the lines where an entry returns it
still lowers what it raised itself, and `leave_reader` unlinks the record and releases the mutex.

Three things changed with it:

- `fail_deserialize` no longer lowers `allocate_in_gen2`. The unwinder stores the exact value for every
  open entry, which is right for two entries and for the entry that had not raised the count yet, where
  the old line was an oops.
- The demands read `sc->body->sr` after they have the mutex. They read it before, so a thread that waited
  for the mutex while another thread's work on that context failed went on with a freed reader [read].
- `MVM_interp_run_nested` sets the list aside for the nested runloop and puts it back
  (`src/core/interp.c` 7114-7126), as it does with the mark of the temporary roots: an exception caught
  inside a nested runloop abandons the C stack down to that runloop only. No entry is below a nested
  runloop today; its three callers are the native callbacks, which the reader does not make [read].

**Why this restores the bookkeeping on every throwing path.** The claim does not rest on the list of
section 5. It rests on two facts that a grep checks:

1. There is one non-local exit in `src/`: `grep -rn 'longjmp' src` finds `src/core/exceptions.c` 1022 and
   nothing else outside comments (`setjmp` is at `src/core/interp.c` 194, through `MVM_setjmp`). Every
   function that "throws" from C ends in `MVM_exception_throw_adhoc_free_va`; on the specialiser's thread
   and the event loop's thread that function exits the process instead (940-957). The unwinder is on the
   one path.
2. Every line of the reader half that raises one of the four kinds of state is inside an entry, after its
   record is made: `grep -n 'MVM_gc_allocate_gen2_default_set\|MVM_reentrantmutex_lock\|->working'` over
   the reader half finds the entries themselves, `read_param_intern` and `deserialize_stable`; the last
   two are called from inside an entry only (`work_loop`, `MVM_serialization_force_stable`, the two
   demands after `enter_reader`).

The unwinder stores absolute values, so it also heals a count that a callee outside the reader raised and
left (section 11, N2).

**What it does not do, on purpose.** A reader that a throw of another function than `fail_deserialize`'s
leaves stays with its context, and with (c) it reads on at the next demand: the row
`load: a REPR's throw inside the load, then the context's slots` reads `KBP2LoadThing` afterwards, where
it had a stub. Whether such a reader should be removed instead is the second question of section 9. What
was being read when the exception came stays as far as it was read (kb-repossession.md 10.7).

## 5. The calls that can throw

Enumerated by `kb-repossession-part2-raw/reader-callees.py` over the tip's file from `fail_deserialize` to
the end: every identifier followed by `(` that the file does not define (98 names, macros among them) and
every call through a pointer (10 names); output in `reader-callees-6f6152cfe.txt` [ran]. Sorted by reading
each one's body for a call of `MVM_exception_throw_adhoc*` [read; one level deep for most, so a name
missing here is not proved unable to throw, which is why the fix does not rest on this list]:

- Through a pointer, all of them a REPR's or a container spec's function: `allocate`, `change_type`,
  `copy_to`, `deserialize` (a REPR's and a container spec's), `deserialize_repr_data`,
  `deserialize_stable_size`, `post_deserialize`, `set_container_spec`, `set_elems`. (`gc_free` does not
  throw.)
- `MVM_sc_get_object`, `MVM_sc_get_stable`, `MVM_sc_get_code` (the version-skew texts, and a nested
  demand with everything below it); `MVM_sc_set_object`, `MVM_sc_set_object_no_update`,
  `MVM_sc_set_stable` (a negative index).
- `MVM_repr_at_pos_o`, `_at_pos_s`, `_bind_pos_o`, `_push_o`, `_shift_o`, `_elems`, `_clone`, `_get_int`,
  `_set_num`, `_alloc_init`; `MVM_VMArray_bind_pos`, `MVM_VMArray_push`; `MVMHash_bind_key`;
  `MVMP6int_set_int`, `MVMP6str_set_str`.
- `MVM_cu_string` (an index past the string heap, malformed UTF-8), `MVM_string_equal`,
  `MVM_string_ascii_encode_any`, `MVM_string_utf8_encode`, `MVM_string_utf8_encode_C_string`,
  `MVM_string_utf8_c8_encode_C_string`.
- `MVM_repr_get_by_name`, `MVM_hll_get_config_for`, `MVM_6model_get_container_config`,
  `MVM_6model_parametric_try_find_parameterization`, `MVM_frame_lexical`, `MVM_frame_lexical_primspec`,
  `MVM_frame_create_context_only`, `MVM_reentrantmutex_unlock` (a thread that does not hold it).
- A panic, not an exception: `MVM_malloc`, `MVM_calloc`, `MVM_realloc`, the collector's allocation
  functions, `MVM_gc_root_temp_push`.

## 6. The fix for OB54 (decided by me)

**Definition.** While the row of a repossessed STable is read, and after any exception that ends the
read, the STable in use holds the container spec and the container data it held before, complete. When the
row is whole and its layout is accepted it holds the row's spec and data, complete, from one point on.
Nothing is freed while a container of the type can be in use, and nothing is leaked.

**How.** 2878-2879 of the tip now work on the STable that is read into (`read_into_st`, the second STable
for a repossession). `exchange_with_read_aside_stable` exchanges the spec and the data too, the data first;
it does so only when the row has a spec, so a row without one leaves the STable its spec, as at the tip.
The second STable takes the old data, and the collector frees it with that STable through the spec's
`gc_free_data` (`MVM_6model_stable_gc_free`): that is the free `code_pair` never made, and the free
`value_desc_cont` made too early. Neither `set_container_spec` function is changed: on a new STable
`value_desc_cont`'s finds no data to free. `src/6model/containers.c` is not touched.

**The hooks.** `post_deserialize` has to run before the exchange, or the STable in use would get data with
offsets of 0 for a moment. `value_desc_cont`'s handler reads the REPR data through `st->WHAT->st`
(`MVM_p6opaque_attr_offset` takes a type object), and the second STable has no type object. It is given
one of its own for the call (`MVM_gc_allocate_type_object`, new line 2992): the handler then computes the
offsets from the row's REPR data, which the second STable holds at that point and the STable in use holds
after the exchange. The type object dies with the second STable. The handler runs after the comparison of
the layouts, so a refused row does not reach it. `deserialize` reads its references into the second
STable's data with that STable's header for the barrier; the exchange already hits the barrier for both
STables.

**Alternatives, and why not.**
- *Free the old `code_pair` data in `code_pair_set_container_spec`.* Closes the leak and opens
  `value_desc_cont`'s defect for `code_pair`: a block freed under a type in use.
- *Keep the read in place and fill the block before it is stored* (build the data, then swap one pointer).
  Needs a new function in every container spec and still frees the old block while a thread may be in a
  fetch.
- *Lend the second STable the repossessed type's `WHAT` for the handler.* The handler would read the REPR
  data the type has now, not the row's. They agree once the comparison has passed for P6opaque, but only
  by that argument; the type object of its own needs none.
- *A variant of `MVM_p6opaque_attr_offset` that takes an STable.* Cleaner, and a change of an interface
  P6opaque exports and of `containers.c`, while Task 3 is rewriting P6opaque's side. Left for it.

**Not changed** (section 11, N8): a repossession that gives a type another kind of container spec than it
has is not refused.

## 7. Alternatives for OB53, and why not

- *A `setjmp` at each entry.* The entries would catch, clean up and throw again. `tc->interp_jump` is one
  buffer for the interpreter; a second target needs the save and restore `MVM_interp_run_nested` does, on
  the hot path of every lazy demand, and the handler has already been set up by the time of the jump.
- *A record on the VM's call stack* (a special-return or unwind record). Those are tied to a frame and run
  when the frame is left; a handler that is invoked keeps the throwing frame, and its records, alive while
  it runs, so the mutex would stay held through the handler.
- *Clean up before each throwing call.* That is `fail_deserialize`'s way and the reason for the bug: it
  needs the list of section 5 to be complete for ever, and most of the functions are not the reader's.
- *A generic mark for `allocate_in_gen2` only* (as `MVM_gc_root_temp_mark`). Covers one of four.
- *Remove the reader on every throw* (do what `fail_deserialize` does, in the unwinder). It changes what a
  program sees after a throw that leaves the reader today, and it turns every later lookup in that context
  into the crash of section 9. It is the second question there, to be taken after the first.

## 8. Before and after [ran]

### 8.1 The new rows

`out-part2-after/` (`kbt-c4`, `kbt-c3`, `kbt-zz`) and `out-part2-after-asan/` (`kbt-a4`, `kbt-az`, plain and
with `detect_leaks=1`), specialiser on and off. One output per row across the builds and settings, as
before. Rows not named are unchanged.

| row | before | after |
|---|---|---|
| `demand: a REPR's throw inside a demand` | exit 3: `locks held 1`, `collections: none`, `thing: caught: lang-meth-call cannot work out how to dispatch on type '(nul`, `the second thread did not finish in five seconds` | exit 0: the exception is caught as before, then `locks held 0`, `some`, `thing: seven`, `the second thread: other: other` |
| `load: a REPR's throw inside the load, then the context's slots` | `collections: none`; `1 class meta-objects, 0 of them read:` | `some`; `1 of them read: KBP2LoadThing` |
| `cont: the row damaged behind the container spec` | `after: decont is null` | `after: decont kept` |
| `leak pair` | `LeakSanitizer: Direct, 16 byte(s) ... in code_pair_set_container_spec` , exit 66 | no report, exit 0 |
| `leak load: the reader refuses a damaged row`, `... another layout` | `LeakSanitizer: Direct, 512 byte(s) ... in worklist_add_index`, exit 66 | no report, exit 0 |
| `leak cont: the row damaged ...` | the 512 bytes, and P6opaque's 112 and 1,008 | P6opaque's 112 and 1,008 (Task 3's) |
| the two `..., then the context's slots` rows of a refusal, and `fresh` | exit 139; SEGV `in MVM_serialization_demand_object` | exit 139; SEGV `in enter_reader` (the same null reader, read one function later). Section 9 |

The label "the context of the failed load" is printed by the control row too, where the load did not fail:
a wording of the program, not a finding.

### 8.2 The 78 rows of the first part

`run.sh` on the five scratch builds: `out-part2-rows78/` (468 runs) and `out-part2-rows78-asan/` (312).
Compared with `out-final/` and `out-final-asan/` by prefix kind, setting, case, exit status and output:
no difference in either. Exit 0 for 378 and 1 for 90 of the 468; 0 for 252 and 1 for 60 of the 312; no
line of a sanitizer in the 312.

### 8.3 The P6opaque leak rows (OB68's own reproduction)

The register names the `leak throw` rows of `ob-repro/KB3-p6opaque/run.sh` for OB68. Run with
`KB3_ONLY="leak throw"` on `kb3-a4`, `kb3-az` and on `kbt-a4`, `kbt-az`, 28 runs each:
`kb-repossession-part2-raw/kb3-leak-throw-before/` and `-after/`. Before: 24 blocks of 512 bytes in 16 of
the 28 runs (16 that the script's form shows without a frame of P6opaque, 8 under
`deserialize_stable_size P6opaque.c:1075`, which is where a read of the row asks for another object and
the demand queues it). After: none. Every other block is reported as often after as before (P6opaque's
own REPR data, from 20 runs: Task 3's), and the exit statuses are the same (8 of 0, 20 of 66).

### 8.4 The unit test

`src/zig/6model/test/serialization_unwind_test.zig`, in the `repr-test` root, three tests on a booted VM
that fill the records as `enter_reader` does and call the unwinder: two entries one inside the other (the
inner with the mutex and a cleared lookup entry, the count raised once more than the entries raise it);
an entry whose reader was taken off the context (the reader's block must be as the entry left it, the
count and the mutex put back, a lookup index past the end ignored); no entry.

`pb-evidence-raw/task7/unit.sh` at 6fb94279d (`kb-repossession-part2-raw/unit/`): `zig build test` exit 0
in the three selections, 314 of 326 tests passed and 12 skipped in each (the first part's record has 311
of 323 for two of the selections: three more), `repr-test` 136 of 136;
`zig fmt --check src/zig build.zig build/zig tools/zig` exit 0.

Failing first: with the unwinder changed in the working tree to write to a reader that is no longer its
context's and to store 0 in the lookup entry, the default selection ended with exit 1, `repr-test` 134
pass and 2 fail: the first two tests. The change was removed again (`git status` shows no line for the
file). That run's log is not kept.

### 8.5 The kept files

The outputs of `run-part2.sh` name the unit files without a directory. In `out-part2-rows78/`,
`out-part2-rows78-asan/` and `kb-repossession-part2-raw/` the home directory was replaced by `<home>`
after the comparisons of 8.2 and 8.3 were made.

### 8.6 What the scratch builds are

`kbt-c4`, `kbt-c3`, `kbt-zz`, `kbt-a4`, `kbt-az` were built by `pb-base-raw/build.sh` from the working tree
that became 17447ad80, before it was committed; the tree differed from that commit in one comment of
`deserialize_stable` (three words added afterwards). No warning in the five build logs. The three commits
before it were compiled with `gcc -fsyntax-only -Wall` each, not built or run on their own.

## 9. For the owner: two questions, nothing of them written

### Q1. What does a lookup answer for an empty slot of a context that has no reader?

Today: a segmentation fault, in the demand, through the null reader (`MVM_sc_get_object`,
`src/6model/sc.c` 216-222, sends every empty slot to the demand; likewise `_get_stable` 289-292 and
`_get_code` 348-357). Two programs reach it [ran]: one that caught the reader's refusal of a load and uses
what that context was to hold (re-review m3; any `wval` of the unit does it, so does `nqp::scgetobj`), and
one that asks for a hole of a context it made itself. It is a new exception text, or a choice between
meanings (an exception, or a null as `MVM_sc_try_get_object` gives), so it is the owner's.

Recommendation: an exception, from the three demands, after the mutex is taken and the slot is seen empty,
with the mutex released first. A null would let a `wval` of a refused unit hand a null to code that never
expects one. The existing text of `sc.c` ("Probable version skew in pre-compiled '%s' (cause: no object at
index %d)") covers an index past the end and would be wrong for a hole in a context that was never
compiled. Proposed texts, word for word (`%s` is the context's description, as in `sc.c`'s text):

```
No object at index %PRId64 of serialization context '%s': the slot is empty and the context has no reader (a load of it failed, or nothing was stored there)
No STable at index %PRId64 of serialization context '%s': the slot is empty and the context has no reader (a load of it failed, or nothing was stored there)
No code object at index %PRId64 of serialization context '%s': the slot is empty and the context has no reader (a load of it failed, or nothing was stored there)
```

**Ruled by the owner, 2026-12-09 ("E1-E4: yes", E1 being this Q1): an exception, from the three
demands, with the three texts above.**

### Q2. Should every exception that leaves the reader remove it, as the reader's own refusal does?

Today, and after this part: `fail_deserialize` removes the reader, so the context is dead (and Q1's case
from then on); any other function's throw leaves the reader, and after this part it reads on lazily. In
that state the steps of `MVM_serialization_deserialize` behind the throw have not run. What that means
for a repossession that was not reached [read; *corrected after the review (m1)*: this sentence said
"repossessions that were not reached are made at the demand of their slot", which is true of neither
kind]:

- *An object.* The reader stays in its repossession window, so a demand of the slot installs the original
  object there (`MVM_serialization_demand_object` calls the install half, `install_object_repos`). The
  other half is the repossession loop's, which does not run again: the object's body is not cleared, its
  type is not changed, and its slot is not put on the work list. The slot holds the original object with
  its **old** contents, and the row is never read into it.
- *An STable.* `MVM_serialization_demand_stable` has no repossession window. The slot is empty, so a demand
  stubs a new STable and reads the row into it, in place: the context then holds a **second** STable for
  the type, read fresh, beside the STable the type's objects use, which is never updated.

Neither is a crash; before this part the slot got a stub that was never read. The row whose read threw is
not read again (it was taken off the work list), and the unit's code believes the load failed. This is one
more reason for the recommendation below.

Removing the reader on every throw would make the two kinds of failure one: a load that throws is refused
whole. It changes what a program sees after such a throw (lookups in that context then meet Q1's answer
where they get objects today), so it is the owner's. Recommendation: yes, once Q1 has an answer; before
that it would trade stubs for crashes.

**Ruled by the owner, 2026-12-09 ("E1-E4: yes", E2 being this Q2): yes, every exception that leaves the
reader removes it, together with Q1's exception.**

## 10. Callers, the format, and reach from Raku

- **The serialization format is not touched**: no byte is read or written differently; the change is in
  what the reader does with its own state and into which STable it reads.
- **Callers in nqp and Rakudo** [read, by grep over `nqp/src` and `rakudo/src`]: the reader is reached
  through `nqp::deserialize` (emitted into every compiled unit's load code), `nqp::loadbytecode`,
  `loadbytecodebuffer`, `loadbytecodefh` (`nqp/src/vm/moar/ModuleLoader.nqp` 385, 477;
  `rakudo/src/Raku/ModuleLoader.nqp` 72, 374; `rakudo/src/core.c/CompUnit/Loader.rakumod` 34, 47, 50, 62)
  and every lazy lookup. Nothing in either tree looks at the reader's state. Rakudo's
  `CompUnit::PrecompilationRepository` catches a failed load only to put `GLOBAL` back and rethrow
  (`PrecompilationRepository.rakumod` 120-125). For them the change is: after an exception from a load or
  a lookup, the thread collects again, the context's mutex is free, and later lookups in that context
  read. `setcontspec` is called for `value_desc_cont` by Rakudo's bootstrap for `Scalar` and `ScalarVAR`
  (`rakudo/src/Raku/bootstrap.c/BOOTSTRAP.nqp` 2588-2589, 2695, 2709), for `code_pair` by
  `rakudo/src/Raku/Metamodel/ContainerSpecProtocol.nqp` 20, for `native_ref` at `BOOTSTRAP.nqp` 2722; none
  of them is affected, the op itself is unchanged.
- **Reach from a Raku program without `nqp::` ops** [read, not run]. OB53 needs a precompiled file whose
  load throws from a function that is not the reader's (a damaged or stale file), a `try` or `CATCH`
  around the `require` or `use`, and a program that goes on; then it allocates in the old generation for
  good, and when the throw came from a lazy lookup another thread that touches the unit hangs. OB54's
  leak needs a unit that repossesses a type with a `code_pair` spec; the zeroed block needs a second thread
  that uses a `Scalar` while a unit that repossesses `Scalar`'s STable is loaded, or the throw of the
  `cont` row. The register's row for OB54 says Rakudo's `CORE.c` repossesses `Scalar` at every start
  (Step 0); that was not checked again here, and how often a real load repossesses an STable that has a
  container spec was not counted (a census is listed in section 12).

## 11. What stays open, and candidates for the register

The register ends at OB71 today (OB69 to OB71 were added while this part ran), so these would be OB72 on.
The numbers N1 to N9 are this record's.

| | what | how known | touched by this part |
|---|---|---|---|
| N1 | A lookup of an empty slot of a context that has no reader dereferences the null reader: `MVM_serialization_demand_object`, `_stable`, `_code`. After any refused load, and for a hole in a context made with `nqp::createsc` | ran: exit 139 in three rows, SEGV under AddressSanitizer | the crash moved from the demand into `enter_reader`; not fixed, Q1 |
| N2 | `MVM_cu_obtain_string` (`src/core/compunit.c` about 249-256) raises `allocate_in_gen2` around `MVM_string_utf8_decode`, which can throw; the count stays raised | read | healed when the throw comes inside a reader entry (the unwinder stores the entry's value); outside one it stays |
| N3 | The serialization writer raises `allocate_in_gen2` (1388, lowered at 1450) and lowers it before each of its own throws; a throw of a function it calls leaves it raised | read | no |
| N4 | `fail_deserialize` lowered `allocate_in_gen2` at zero (an oops) when `read_param_intern` failed in a demand | read | removed by 76fdc99f5 |
| N5 | A reader half made is marked by the collector after another function's throw in `resolve_dependencies`: unwritten entries of `dependent_scs`, a null `contexts` with a count | read | closed by 39ab3df93 |
| N6 | `MVM_serialization_deserialize` sets `is_static` on every entry of the list of static code it is given, without checking that the entry is code (3515-3519) | read | no |
| N7 | A second `MVM_serialization_deserialize` on a context that has a reader stores the new reader over the old (3505): the old one leaks, with its blocks | read | no |
| N8 | A repossession that gives a type another kind of container spec than it has is not refused; containers that exist are then read by the new kind's functions | read | no (said in 17447ad80's message) |
| N9 | After another function's throw inside `MVM_serialization_force_stable` or the work loop, the index that was being read is off the work list and its STable or object stays half read and is never read again | read (kb-repossession.md 10.7 has the general case) | no; Q2 would make it moot |

Also open: what OB55 lists; P6opaque's leak in the `cont` row (Task 3's).

## 12. Runs for the evidence job

Not run in this part (the owner, 2026-12-08: shell monitoring is not implementer work). From MoarVM at the
commit that holds this record, with builds `kb4-c4` (`-Dzig-reprs=false`), `kb4-c3` (`-Dzig-reprs=VMArray`),
`kb4-zz`, `kb4-a4` (`-Dasan=true -Dzig-reprs=false`), `kb4-az` (`-Dasan=true`):

```
sh traces/llm/bench/pb-base-raw/build.sh "kb4-c4 -Dzig-reprs=false" "kb4-c3 -Dzig-reprs=VMArray" "kb4-zz" \
   "kb4-a4 -Dasan=true -Dzig-reprs=false" "kb4-az -Dasan=true"
cd traces/llm/bench/ob-repro/KB2-repossession
A=<MoarVM>/.superpowers/pb/kba-zz/bin/nqp-m
AO=detect_leaks=0:allocator_may_return_null=1:exitcode=66
LO=detect_leaks=1:allocator_may_return_null=1:exitcode=66
sh run.sh out-part2-final kb4-c4 kb4-c3 kb4-zz                       # compare with out-final/
KB2_NQP_BIN=$A ASAN_OPTIONS=$AO sh run.sh out-part2-final-asan kb4-a4 kb4-az    # with out-final-asan/
sh run-part2.sh out-part2-final-new kb4-c4 kb4-c3 kb4-zz             # compare with out-part2-after/
KB2_NQP_BIN=$A ASAN_OPTIONS=$AO KB2_LEAK_ASAN_OPTIONS=$LO sh run-part2.sh out-part2-final-new-asan kb4-a4 kb4-az
sh traces/llm/bench/pb-evidence-raw/task7/unit.sh <out>              # zig build test, three selections; zig fmt
```

and, as for the first part (`kb-repossession-raw/evidence-final.sh` with the names changed): nqp's suite
and Rakudo's `make test` on `kb4-c4` and `kb4-zz` against the base's verdict lists; nqp's build and suite
and Rakudo's build and `make test` under AddressSanitizer on `kb4-az`; the spectest A/B on the latest
roast; `diff.sh --programs=all` `kb4-c4` against `kb4-zz` and each against its `kb3-` twin; the 78 and the
12 rows under valgrind in the container (`kb-valgrind.md`); Task 1's reproductions
(`ob-repro/OB44-mixin-stub-layout/run.sh`); `ob-repro/KB3-p6opaque/run.sh` whole, with
`KB3_LEAK_ASAN_OPTIONS=$LO` on the two sanitizer builds (its `leak throw` rows lose the 512 bytes); Rakudo's
start, 60 runs a library, `kb3-zz` against `kb4-zz` (every exception now makes one more call, and every
demand that reaches the reader fills a record of 80 bytes on its stack); and a census with the instrumented build of
how many repossessed rows carry a container spec, by kind.

## 13. Not run, and unsure

Not run: everything in section 12; any Raku program; the three commits before the last on their own; a
second thread in OB54's window; a failure of `fail_deserialize` inside a demand as a row; the collector on
a half-made reader (N5). (*After the review:* the three commits were built, each on its own, and the
failure inside a demand is a row; section 14.)

Unsure:

- The reader that reads on after another function's throw (section 4, last paragraph) is what the
  definition of OB53 asks for (the count returns), and it is a change a program can see: lookups that gave
  stubs give objects. I took it as the fix itself and not as a new behaviour on input that works today,
  because the input is a load that threw. If the owner rules Q2 with "remove", it goes away.
- The type object the second STable gets for `post_deserialize` is the smallest change I found that needs
  no argument about which REPR data the handler reads. An STable-taking variant of
  `MVM_p6opaque_attr_offset` would be cleaner and belongs with Task 3's work on P6opaque.
- The exchange stores the container data and then the spec with plain stores, like the rest of the
  exchange; the limits the first part's comment names for the type check cache (a compiler or a CPU may
  reorder them, a reader with the old spec and the new data) hold here as well, and matter only for N8.
- The save and restore in `MVM_interp_run_nested` runs on no path today. It is there so that the list's
  meaning ("entries above the jump's target") holds if a callback ever runs under a reader.
- *Added after the review (m3).* That save and restore does not cover a throw from `initial_invoke`, which
  `MVM_interp_run_nested` reaches through `MVM_interp_run` before the nested runloop's `MVM_setjmp`
  (`src/core/interp.c` 184, 194): `tc->interp_jump` is still the outer runloop's then, the jump abandons
  `MVM_interp_run_nested`, and the list it set aside stays set aside, so entries below the nested runloop
  would never be unwound. Reachable in kind (dispatching the callback's frame resolves static lexicals
  through `MVM_sc_get_object`, which can throw); the same path skips every other restore of
  `MVM_interp_run_nested` already, and no reader entry is below a nested runloop today [read, the
  reviewer's finding; not run, no code written for it].

## 14. After the review: the wave of 2026-12-08

The review of this part (`kb-reviews.md`, "Task 2, the second part, reviewed 2026-12-08") has eight minor
findings. A later agent (the wave that also closed P9 of Task 3, `kb-p6opaque.md` section 10) took them;
this section is its record, and the corrections it made above are marked "after the review". OB72 (Q1's
segmentation fault) and Q2 are the owner's: no code was written for them.

| finding | what was done |
|---|---|
| m1 | the record corrected: section 9, Q2 says what a reader that reads on does for a repossession that was not reached, apart for an object and an STable [read: `serialization.c`, `MVM_serialization_demand_object` and `install_object_repos`, `MVM_serialization_demand_stable`] |
| m2 | `0bb1a6ef1`, comment only: the unwinder's comment says that the working count and the read position are stored as values and not counted back, that a demand makes its entry under the context's mutex and the entry of `MVM_serialization_deserialize` under none, and that a demand of the same context from another thread during a load is not supported, as before |
| m3 | the record: a line under "Unsure" in section 13 |
| m4 | nothing, as the review says |
| m5 | a row of `run-part2.sh`: `demand: the reader's own refusal inside a demand` (`part2/damage-own.py` got the mode `row-start`, the reviewer's damage); section 3's sentence corrected. Outputs below |
| m6 | `c51191956`, comment only: the comment "Call post deserialize handlerse." stood between the two branches; it is inside the `else if` now and names its branch ("Any other STable: call the post deserialize handler in place.") |
| m7 | each of `76fdc99f5`, `9d4b3f891`, `39ab3df93` built once on its own, below |
| m8 | nothing, as the review says |

### 14.1 The row of m5 [ran]

`kb-repossession-part2-raw/wave/m5-before/` (`kb3-c4`: the tip of this part's "before"; `kb4-c4`: this
part's four commits), specialiser on and off alike:

| prefix | exit | after the caught refusal |
|---|---|---|
| `kb3-c4` | 139 | `caught: Invalid dependencies table index encountered (index 24)`, `after : locks held 1, collections while 300,000 strings are made: some` |
| `kb4-c4` | 139 | the same refusal, `after : locks held 0, collections ...: some` |

The exit status 139 on both is OB72 (Q1): the refusal removed the reader, and the program's next lookup in
that context reads through the null reader. It is recorded as it is. On the wave's final builds (`e8c4fe554`;
`kb-repossession-part2-raw/wave/final/`): `kbt-c4`, `kbt-c3`, `kbt-zz` and the Debug build `kbt-d4` print
what `kb4-c4` prints, exit 139; `kbt-a4` and `kbt-az` print the same lines and then `AddressSanitizer:
SEGV on unknown address, in enter_reader serialization.c`, exit 66, in the plain pass and in the leak
pass alike.

The row makes `run-part2.sh` 13 rows. The kept outputs `out-part2-after*/` have 12: a comparison shows the
new row as an added one.

### 14.2 The three commits, each built on its own (m7) [ran]

Each commit was exported with `git archive` to `<MoarVM>/.superpowers/kbw/src/<commit>/MoarVM` (with the
`3rdparty` submodules at the commits it records, the checkout's `zig-pkg/`, and a `VERSION` file from `git
describe`), and built there with `zig build install` in the default selection and a prefix of its own
(`kb-repossession-part2-raw/wave/m7/m7-build.sh`, the outputs beside it; the directory was removed after):

| commit | exit | time | warnings | `moar --version` |
|---|---|---|---|---|
| `76fdc99f5` | 0 | 68 s | 0 | `2026.11-533-g76fdc99f5` |
| `9d4b3f891` | 0 | 54 s | 0 | `2026.11-534-g9d4b3f891` |
| `39ab3df93` | 0 | 54 s | 0 | `2026.11-535-g39ab3df93` |

"Warnings 0" is a count of the lines of the build's output that hold "warning". Not run on them: the unit
tests, any row, the other two selections (`-Dzig-reprs=false`, `-Dzig-reprs=VMArray`): the three commits
change C that every selection compiles, and none changes Zig.

### 14.3 The rows on the wave's final builds [ran]

`run-part2.sh` on scratch builds of `e8c4fe554` (`kbt-c4`, `kbt-c3`, `kbt-zz`; `kbt-a4`, `kbt-az` plain
and with `detect_leaks=1`; `kb-repossession-part2-raw/wave/final/`), compared with `compare-rows.py` of
`kb-p6opaque-raw/fix/`:

| builds | kept output | in both | changed | only in the new run |
|---|---|---|---|---|
| `kbt-c4` `kbt-c3` `kbt-zz` | `out-part2-after/` | 72 | 0 | 6: the row of m5 |
| `kbt-a4` `kbt-az` | `out-part2-after-asan/` | 96 | 4 | 8: the row of m5 and its `leak` form |
| `kbt-a4` `kbt-az` | `kb-p6opaque-raw/fix/kb2-part2-asan/` | 96 | 0 | 8 |

The four changed rows are `leak cont: the row damaged behind the container spec` on the four sanitizer
pairs: LeakSanitizer's 112 and 1,008 bytes `in deserialize_repr_data P6opaque.c` are gone, exit 0. That
is Task 3's fix (`51a0e1e26`, section 3's last paragraph here), which `out-part2-after-asan/` predates;
against the output Task 3's fix agent kept, nothing changed. The 13 rows on the Debug build `kbt-d4`
(`-Doptimize=debug -Dzig-reprs=false`) print what `kbt-c4` prints, all 26. The 78 rows of `run.sh` and
its three new ones: `kb-p6opaque.md` 10.6.

Not run in the wave: section 12's suites, the spectest, valgrind, cost. What the evidence job should run
for the wave is in `kb-p6opaque.md` 10.10.


## 15. Evidence at the tip (2026-12-09)

Run with Task 3's, one job at `240095695`: `kb-p6opaque.md` section 11, outputs `kb-p6opaque-raw/tip/`.
For this part: the 13 rows of `run-part2.sh` are the same as the kept outputs on the ordinary builds (78
of 78), the AddressSanitizer builds (104 of 104) and the Debug build (26 of 26); the unit tests pass; the
differentials at `777ad9baa` (`kb4` against `kb3`, and C against Zig) and at the tip are identical; the
suites give the base's verdicts but for OB56's file on the Debug build. Not run: valgrind on these rows.
Valgrind on these rows, run afterwards (2026-12-09, `kb-p6opaque.md` 11.3, `kbx-zz`/`kbx-c4` at `b367d1693`): 52 runs and 26 blocking, all with the ordinary build's exit and output; the only reports are OB72's four rows (24 runs, the null read in `enter_reader`), which report on `kbw-*` too; 0 errors elsewhere.
