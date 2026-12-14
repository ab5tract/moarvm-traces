# P6opaque in Zig: the dump, `-Ddebug-helpers` and the Perl pass-through (Task 6)

```
Date:      2026-12-14
Campaign:  P6opaque in Zig, Task 6 "The dump, -Ddebug-helpers and the Perl pass-through" (plan
           traces/llm/plans/2026-12-11-zig-p6opaque-repr.md; spec
           traces/llm/specs/2026-12-11-zig-p6opaque-repr-design.md, section 3.10 and the rulings R10, R12)
Measured:  MoarVM c1324b6d9 + the held-back line (branch zig-p6opaque); then 6c3b391cb + the held-back line,
           which changes a help text and comments (section 4, the last table)
C reference: dump_p6opaque and MVM_dump_p6opaque, P6opaque.c 2971-3112 of f9f1f6178 (the file is unchanged
           since f95602a80; the three names it leaked are freed since b0fb57c93, the interlude's fix)
Commits:   MoarVM 781b57a8d (the tests), 11c4e1901 (dump.zig), fcf2d15e0 (the option), c1324b6d9
           (Configure.pl), 6c3b391cb (the gdb call's cast, in the help and the comments), all on f9f1f6178
Prefixes:  .superpowers/pb/po-c-base  -Dzig-reprs=VMArray,P6int,P6num,P6str            (the control)
           .superpowers/pb/po-o-base  -Dzig-reprs=VMArray,P6int,P6num,P6str,P6opaque   (the head)
           .superpowers/pb/po-o-dbgh  the head's options and -Ddebug-helpers=true
           all three built at c1324b6d9 + the held-back line (po-raw/builds.tsv, rows of 2026-12-14 21:32
           to 21:33) and again at 6c3b391cb + the held-back line (the last three rows); a fourth, po-c-dbgh
           (the control's options and -Ddebug-helpers=true, 21:34), was built for one comparison and removed
Scratch:   two Perl builds of the checkout, each made, used and removed in this task: `perl Configure.pl
           --debug` at f9f1f6178 (the C's dump, section 2) and `perl Configure.pl --debug --zig=/usr/bin/zig`
           at c1324b6d9 + the held-back line (section 4)
Raw:       traces/llm/bench/po-raw/dump-gdb/ (the harness, the gdb scripts, the sessions: out/ the C's,
           out-zig/ the Zig one's, out-zig-plain-call/ the call gdb refuses), po-raw/dump-red/,
           po-raw/dump-red-stub/, po-raw/dump-c1324b6d9/, po-raw/dump-6c3b391cb/
```

## 1. Result

Every check of Step 3 passes, the last one with two things to rule on.

- The Zig dump prints, for a mixed-in object with an attribute of every kind, a nested object and two
  cycles, the bytes the C's dump prints: 1952 of 1952, the C's taken under gdb on a `Configure.pl --debug`
  build (section 2).
- `-Ddebug-helpers=true` adds exactly one exported symbol to the head, `MVM_dump_p6opaque` (section 4).
- The unit tests pass in the four selections without the option, in the four with it, and on the safe
  build with it (section 4).
- A Perl `--debug --zig` build of the tree has `-Ddebug-helpers=true` in its zig flags and its `libmoar.so`
  exports the symbol (section 4). Two things about that build:
  - **Its `moar` does not link**, with or without this task's option: the Debug Zig object has an undefined
    `__assert_single_arg`. Older than the task; OB232. The executable was linked for the session with
    `-Wl,--allow-shlib-undefined` on make's command line.
  - **gdb refuses the plain call of the Zig dump.** `call MVM_dump_p6opaque(tc, obj)`, which the C's dump
    answers, gets "has unknown return type; cast the call to its declared return type" from gdb 18.1.
    With the cast, `call (void)MVM_dump_p6opaque(tc, obj)`, the Zig dump prints the 1952 bytes the unit
    test expects, on that session's own addresses. The help and the comments say so since 6c3b391cb
    (section 6).

Four defects of the C's dump were found. The port has none of them; the C is as found. They are OB228 to
OB231 of `cfix-open-bugs.md`, and each waits for the author's ruling (section 5). The root import depends on
P6opaque's selection as well as on the option, which the spec's line did not say (section 6).

| What | Lines |
|---|---|
| `src/zig/6model/reprs/p6opaque/dump.zig` (new) | 283 |
| `src/zig/6model/test/p6opaque_test.zig`, the dump's four tests | +432 (5058) |
| `build/zig/options.zig` (the field, the default, the help, a test) | +30 |
| `build/zig/zigimpl.zig`, `build.zig` (the field in the two option modules) | +3, +3 |
| `src/zig/root.zig` (the import) | +7 |
| `src/zig/6model/reprs/P6opaque.zig` (the header names the file) | +5 |
| `Configure.pl` (the flag, the help) | +10, -1 |

No C file of the library changed. `src/zig/6model/repr.zig` did not change.

## 2. The steps

### Step 1: the test, failing first, and the C's text

**The object.** `makeDumped` of `p6opaque_test.zig`: an object of a type `Base` whose one class `Shared` has
25 attributes, changed to a mixin type `Mixin` of the classes `Added`, `Empty` and `Shared`, so that its body
is replaced and the dump reads the attributes from the replaced body.

| Attribute | Holds | The C prints |
|---|---|---|
| `$!unset` | nothing (NULL) | the name only |
| `$!nested` | an object of `Inner` whose `$!outer` is the outer object and whose `$!self` is itself | `=Inner.new(#`(from InnerKey) $!outer=<already seen>, $!depth=2, $!self=<already seen>)` |
| `$!type` | the type object `Base` | `=(Base)` |
| `$!again` | the same type object | `=<already seen>` |
| `$!uncomposed` | a P6opaque type that is not composed | `=Stub` |
| `$!list` | a `BOOTArray` | `=VMArray (BOOTArray) <address>` |
| `$!code` | a code object named `routine`, its frame `frame`, the frame's cuuid `12` | `=<address> routine (frame/cuuid 12)` |
| `$!anonymous` | a code object and a frame without names | `=<address> <null> (<null>/cuuid <null>)` |
| `$!text`, `$!empty`, `$!long` | "text", the null string, 300 times x | `='text'`, `='<null>'`, `='` 256 times x `'(...300 bytes)` |
| `$!count`, `$!narrow`, `$!short`, `$!word` | int64, int8, int16, int32, all negative | `=-1099511627779`, `=-8`, `=-30000`, `=-1073741824` |
| `$!unsigned`, `$!byte`, `$!ushort`, `$!uword` | uint64, uint8, uint16, uint32, each below its sign bit | `=1099511627783`, `=100`, `=30000`, `=1073741824` |
| `$!big`, `$!negative`, `$!small` | big integers: 2**40, -2**40, -42 | `=0x10000000000`, `=0x-10000000000`, `=-42 (small)` |
| `$!ratio`, `$!single`, `$!handle` | num64, num32, NativeCall (flattened types the dump only names) | `[152]=Num64`, `[160]=Num32`, `[168]=Handle` |
| `$!added` (class `Added`) | the object itself | `=<already seen>` |

The class `Empty` has no attribute and prints nothing. The test dumps the object twice (the second dump
must start with nothing seen), then three type objects: `Mixin` (`(Mixin)`), the uncomposed one (`Stub`)
and `Base` (`(Base)`, which inside the object's dump was `<already seen>` the second time).

**The expected text** is `expected_object_line` in the test: string pieces, one per attribute, written from
the C's format strings (the doc comment above it names each), with `<list>`, `<code>`, `<anonymous>` for
the three `%p` and `<256 x>` for the cut string; the test puts the addresses of its own objects in with the
C library's `%p`.

**The C's text, under gdb.** `po-raw/dump-gdb/`:

- `dump-harness.c` makes the same objects through the C API (the same names, kinds, values and order as the
  test's helpers; each function names the helper it mirrors) and calls `dump_here(tc, obj)` once per dump;
- `dump.gdb` breaks there and does `call MVM_dump_p6opaque(tc, obj)`;
- `run.sh <prefix>` checks the build, compiles the harness against the checkout's Perl configuration, and
  runs each scenario under `gdb -batch`, the dump's stderr to a file;
- `compare.py` joins the test's string pieces, puts in the addresses the harness printed, and compares
  with the stderr file byte for byte.

The build: `perl Configure.pl --debug --prefix=<scratch>` and `make -j12 install` of the tree at f9f1f6178
(under `MemoryMax=10G`): every REPR in C, `-DDEBUG_HELPERS` in the Makefile's `CFLAGS`, and the dynamic
symbols `MVM_dump_p6opaque`, `dump_p6opaque_seen`, `dump_p6opaque_seen_num` and `dump_p6opaque_seen_alloc`
in `libmoar.so` (`out/check.txt`; gdb 18.1). The session's result (`out/compare.txt`):

```
expected: 1952 bytes (the object's line: 966 bytes, twice; then (Mixin), Stub, (Base))
actual:   1952 bytes (main.stderr)
identical
compare.py exit 0
```

`out/main.stderr` is the C's text. `out/check.txt` was written before `run.sh` printed the Makefile's
`ZIG_BUILD_FLAGS` line, the harness's extra link flags and the gdb script's name, so it has none of the
three; the script was `dump.gdb`, there were no extra flags, and that Makefile had no Zig. The
scratch prefix is removed, and so are the build's files in the checkout (`make realclean`, then the
generated `src/gen/config.*` and the linked `moar` and `libmoar.so`; `git status` as before the build).

The same session ran four more scenarios, one per thing the first reading of the C had marked. Three show
a defect of the C (section 5).

**The red runs**, with the option's plumbing in the working tree, each in the control and the head selection
with `-Ddebug-helpers=true`:

| Run | dump.zig | Result |
|---|---|---|
| `po-raw/dump-red/` | not there | the build fails: `src/zig/6model/reprs/p6opaque/dump.zig:1:1: error: unable to load "dump.zig": FileNotFound` (the library's object, and with it every test root) |
| `po-raw/dump-red-stub/` | a function that prints nothing (`dump.zig.stub`) | repr-test: 229 pass, 4 fail of 233; the four are the dump's tests, each on its text |

So the four tests are compiled with the option (233 against the 229 without it) and fail when the dump
prints something else.

### Step 2: the port

`dump.zig` has `dumpObject` (the C's `dump_p6opaque`), `printReference` and `printFlattened` (its two arms
for a reference and for a flattened attribute), and `dumpP6opaque`, which it exports as `MVM_dump_p6opaque`.

- **Output** goes through the C library's `fprintf(stderr, ...)` with the C's format strings, one call per
  call of the C, so `%p`, `%lu`, `PRIi64` and `PRIi32` are the C library's.
- **Allocation.** The encoded names and strings are `MVM_string_utf8_encode_C_string`'s blocks, the VM's;
  they are freed through `moar.mvm_allocator`. The digits of a big integer come from `moar.allocZeroed`
  (the C: `MVM_calloc`) and go back the same way. The list of seen objects is a `std.ArrayList` over
  `moar.mvm_allocator`. No `MVM_malloc`, `MVM_calloc`, `MVM_realloc` or `MVM_free` call in the file.
- **The leak** of the three names of a code object (OB215) is not ported: they are freed, as in the fixed C.
- **The seen list** stays one list for the process, as the spec accepts. It is private to the file, so the
  library exports one symbol where the C exports four. A list that a dump left behind because a throw cut
  it short is freed when the next dump starts (the C overwrites the pointer).
- **The export** is in the file's own `comptime` block, protected under `-Dlto` as the other Zig exports.
  It is left out of a test binary: the unit test imports the file for the function and calls the library's
  symbol beside it.
- **The walk** of the name map is `layout.NameMapWalker`; the body is `layout.realData`, read once the
  object is known to be concrete.

### Step 3: the option and the pass-through

- `build/zig/options.zig`: `debug_helpers: bool`, `-Ddebug-helpers=<bool>`, default false; the default, the
  help text and `debugHelpers` beside the other options' helpers; the test "debug-helpers is off unless
  asked for, and its help says what it leaves out".
- `build/zig/zigimpl.zig`: the field in the object's `zig_options` module. `build.zig`: the field in the
  test roots' module.
- `src/zig/root.zig`:
  `if (zig_options.debug_helpers and reprSelected("P6opaque")) _ = @import("6model/reprs/p6opaque/dump.zig");`
  (section 6 has why the selection is in it).
- `Configure.pl`: `--debug` adds ` -Ddebug-helpers=true` to `zig_build_flags`; the `--zig` item of the help
  says so.

`zig build --help` shows:

```
  -Ddebug-helpers=[bool]       Compile the debugger helpers of the Zig implementations: libmoar exports
                               MVM_dump_p6opaque(tc, obj), which prints a P6opaque object to stderr (`call
                               (void)MVM_dump_p6opaque(tc, obj)` in gdb, which asks for the cast of a Zig
                               function that returns nothing), when -Dzig-reprs selects P6opaque; it
                               defines no DEBUG_HELPERS for the C files, so a build whose P6opaque is C has
                               no dump (default false)
```

(one line in the terminal; wrapped here).

## 3. The tests

Four, in the namespace `dump_tests` of `p6opaque_test.zig`, which is empty without the option. Each runs
on the Zig table's types and on the library's, and through each dumper the build has: the Zig function in
the test binary, and the library's exported symbol where the library has P6opaque in Zig. The dump runs in
a forked child (`childRun`) whose stderr the parent reads; the objects are made in the parent, so the
parent knows their addresses.

| Test | Holds the dump to |
|---|---|
| the dump prints a mixed-in object with an attribute of every kind, a nested object and a cycle as the C does | the C's text (section 2), the whole output compared |
| the dump prints a code type object and a code object without a frame as any other object | the port's answer to OB229 |
| the dump prints an unsigned native attribute as unsigned | the port's answer to OB230 |
| the dump separates the attributes of a type that has as many as a type can have | the port's answer to OB231 (the first 4096 bytes of the output) |

## 4. Verification

At c1324b6d9 + the held-back line, but for the last table.

**Unit tests** (`po-raw/unit.sh`: `zig build unit-test --summary all`, one selection after the other, each
under `MemoryMax=10G`; `po-raw/dump-c1324b6d9/unit*/unit.tsv`). The selections are `false` (every REPR C),
the control, the head, and P6opaque alone.

| Run | Options | Selections | Exit | Steps | Tests passed | repr-test |
|---|---|---|---|---|---|---|
| `unit` | none | the four | 0, four times | 93/93 | 627 of 643, 16 skipped, in each | 229 pass |
| `unit-dbgh` | `-Ddebug-helpers=true` | the four | 0, four times | 93/93 | 631 of 647, 16 skipped (`false`, P6opaque alone); 411 of 423, 12 skipped (control, head) | 233 pass |
| `unit-dbgh-safe` | `-Ddebug-helpers=true -Doptimize=safe -Dstrip=false` | control, head | 0, twice | 93/93 | 411 of 423, 12 skipped, in each | 233 pass |

- In every row: gc-test 62 pass and 5 skipped, shim-test 13 pass, hash-str-test 103 pass and 7 skipped.
- 233 against 229 is the dump's four tests.
- Where the count is 411 of 423, the build reports its 16 small test roots (220 tests)
  as cached and does not count them again; the four named roots ran.
- 627 without the option, against the 624 of the record before (po-spesh.md, section 9): the new options
  test is in the difference; the three were not broken down further.

**Exports** (`nm -D --defined-only <prefix>/lib/libmoar.so | awk '{print $3}' | sort`;
`po-raw/dump-c1324b6d9/exports-*.txt`):

| Comparison | Result |
|---|---|
| po-o-dbgh against po-o-base | 3050 against 3049 symbols; the one line of the diff is `> MVM_dump_p6opaque` |
| po-o-base against po-c-base | the same 3049 |
| po-o-base against its list at 73015a25d (`po-raw/siblings-73015a25d/exports-po-o-base.txt`) | the same |
| po-c-dbgh against po-c-base (the option where P6opaque is C) | the same 3049: no dump, as the help says |

po-c-base and po-o-base were rebuilt for this, because `root.zig` is library code and changed (one line
under an option that is off for them). `nqp-m -e 'say(42)'` prints 42 on po-c-base, po-o-base and po-o-dbgh.
po-c-dbgh was built for the last row only and is removed.

**The Perl `--debug --zig` build** (`po-raw/dump-c1324b6d9/perl-debug-zig/build.txt`):
`perl Configure.pl --debug --zig=/usr/bin/zig --prefix=<scratch>` and `make -j12 install` of the tree at
c1324b6d9 + the held-back line, under `MemoryMax=10G`.

| Check | Result |
|---|---|
| the Makefile's zig flags | `ZIG_BUILD_FLAGS = -Dconfig-h=src/gen/config.h -Dzstd=true -Doptimize=debug -Djit=true -Dlto=false -Ddebug-helpers=true` |
| the Makefile's `CFLAGS` | `-DDEBUG_HELPERS` is in them (for the C files; P6opaque.c is not one of them with the held-back line) |
| `make -j12 install` | exit 2. `libmoar.so` links; then `linking moar`: `/usr/bin/ld: ./libmoar.so: undefined reference to `__assert_single_arg'` (OB232, section 5) |
| the same Zig object built without `-Ddebug-helpers` | the same undefined symbol: the option does not bring it |
| `make install` again with `-Wl,--allow-shlib-undefined` added to `LDFLAGS` on its command line | exit 0; `moar --version`: `2026.11-733-gc1324b6d9 built with JIT support`; nqp's stage0 says 42 on it |
| `nm -D --defined-only <scratch>/lib/libmoar.so`, the names with `dump_p6opaque` | `T MVM_dump_p6opaque`, and no other (the C's three lists are not there: the dump is the Zig one) |

**gdb on that build** (`po-raw/dump-gdb/run.sh <scratch> <out dir>`, the harness and the scenarios of
section 2, gdb 18.1):

| Session | The call | Result |
|---|---|---|
| `out-zig-plain-call/` | `call MVM_dump_p6opaque(tc, obj)` (`dump.gdb`, as for the C) | refused in every scenario: `'6model.reprs.p6opaque.dump.dumpP6opaque' has unknown return type; cast the call to its declared return type`. Nothing is printed |
| `out-zig/` | `call (void)MVM_dump_p6opaque(tc, obj)` (`dump-void.gdb`) | `compare.txt`: expected 1952 bytes, actual 1952 bytes, identical, on that session's own addresses |

The other scenarios of `out-zig/`, which are the port's answers to OB229 to OB231 on a whole libmoar:

```
Holder.new(#`(from HolderKey) $!code_type=MVMCode (BOOTCode) 0x31921390218)
Holder.new(#`(from HolderKey) $!frameless=MVMCode (BOOTCode) 0x3c901505680)
Counters.new(#`(from CountersKey) $!byte=200, $!ushort=60000, $!uword=2147483648, $!unsigned=9223372036854775813, $!signed=-56)
wide.stderr: 229402 bytes, 32767 times ", ", 32768 times "$!a=0"
```

**Why gdb asks for the cast** (`po-raw/dump-gdb/void-call/`: a Zig file of four exported functions, compiled
with debug info, linked by gcc into a shared library, called from gdb in a C process; `out.txt`):

| Function | `call f(n)` | `call (void)f(n)` |
|---|---|---|
| returns nothing, `@export` under another name (as `dump.zig` does) | refused, the message above | runs |
| returns nothing, `@export` under its own name | refused | runs |
| returns nothing, `export fn` | refused | runs |
| returns `c_int`, `export fn` | runs, prints the value | |

Zig 0.17.1 gives a function that returns nothing a `DW_AT_type` that names a `DW_TAG_unspecified_type`
called `void`; gdb takes that for a return type it does not know. So it is every Zig function that returns
nothing, however it is exported, and a stripped build has no return types at all. Nothing in `dump.zig` can
change it short of returning a value. 6c3b391cb puts the cast in the option's help, in the header of
`dump.zig` and in Configure.pl's help.

**Cleaning up after the Perl builds.** Each was followed by `make realclean`, the removal of the linked
`moar` and `libmoar.so` and of `src/gen/config.c` and `config.h`, and the removal of the scratch prefix;
`git status` and `git submodule status` are as before the builds. One thing is not as before: the
`realclean` of a `--zig` Makefile removes `zig-out` and `.zig-cache` (its rule `clean`, Makefile 861), and
the checkout had both from earlier work: `zig-out/` (its `lib/` had a `libmoar.so` of 2026-12-09 and a
`libmoar.so-gdb.py` of 2026-11-01; what else it held was not listed before it went), and the local build
cache. Both are ignored build products; neither was restored. The cache is rebuilt by the next build (the builds and the
unit run at 6c3b391cb ran on a fresh one); nothing of the campaign's scripts reads `zig-out`. The
Makefile, `build/mk-moar-pc.pl` and `tools/check.mk` that Configure.pl writes are still in the checkout
(ignored), from the second build: its prefix no longer exists.

**At 6c3b391cb + the held-back line** (a help text and comments; `po-raw/dump-6c3b391cb/`):

| Check | Result |
|---|---|
| po-c-base, po-o-base, po-o-dbgh rebuilt (`build.out`; `builds.tsv`, the last three rows) | exit 0, three times; `moar --version` names 6c3b391cb |
| their exports against the lists at c1324b6d9 | the same three lists (3049, 3049, 3050); po-o-dbgh has the one more, `MVM_dump_p6opaque` |
| `nqp-m -e 'say(42)'` on the three | 42 |
| `unit.sh` with `-Ddebug-helpers=true`, the four selections (`unit-dbgh/`) | exit 0, four times; 93/93 steps; 631 of 647 tests passed, 16 skipped, in each; repr-test 233 pass |

The Perl build and the safe build were not repeated at 6c3b391cb.

**Hygiene.** `zig fmt --check src/zig build.zig build/zig tools/zig`: clean. `perl -c Configure.pl`: syntax
OK. `sh -n` on `dump-gdb/run.sh`, `python3 -m py_compile` on `dump-gdb/compare.py`: clean. `git diff --stat`
before each commit and each build of this section: `build/sources.list | 1 +`, the held-back line.

## 5. The standing rule: four defects of the C's dump, and a build item

Found while reading the C for the port, and three of them shown on the C in the gdb session of section 2
(`po-raw/dump-gdb/out/`). The port has none; the C is unchanged (no C file changes in a port commit). Each
is registered and waits for the author: whether it is a bug, and whether the C is fixed.

**OB228: the body of a type object is read.**

- *The C.* `MVMP6opaqueBody *data = MVM_p6opaque_real_data(tc, OBJECT_BODY(obj));` (2977) is before the
  `IS_CONCRETE` test (2983). For a type object, the outermost one or one in an attribute, the pointer to a
  replaced body is read from the 8 bytes after the type object's 24. The value is not used on that path.
- *Evidence.* Read. Nothing printed depends on the value, so a run does not show it, and no memory checker
  was run on a `--debug` build.
- *The port.* `dumpObject` reads the body after it has printed and returned for a type object.

**OB229: a code type object, or a code object without a frame, in an attribute.**

- *The C.* `else if (value != NULL && REPR(value)->ID == MVM_REPR_ID_MVMCode)` (3021) then reads
  `code->body.sf`, `code->body.name` and `sf->body.name` and `sf->body.cuuid`, without asking whether the
  value is concrete or `sf` is NULL.
- *Reproduced.* Scenario `code-type` (the attribute holds `BOOTCode`, a type object of 24 bytes): the dump
  prints `Holder.new(#`(from HolderKey) $!code_type` and the process gets SIGSEGV in `MVM_string_check_arg`
  with `s=0xffffffff00000001`, a word of the memory after the type object taken for the code object's name.
  Scenario `frameless` (the attribute holds `MVM_repr_alloc_init(tc, BOOTCode)`): SIGSEGV at P6opaque.c
  3026, `sf->body.name` through the NULL frame. `out/code-type.gdb`, `out/frameless.gdb`.
- *The port.* `printReference` takes the code arm for a concrete object of the code REPR whose frame is not
  NULL, and prints anything else of that REPR as it prints an object of any other REPR:
  `=MVMCode (BOOTCode) <address>`. The second test holds it.

**OB230: an unsigned native is printed signed.**

- *The C.* Every flattened P6int attribute is read with `get_int` and printed with `PRIi64` (3059-3062);
  `get_int` takes the attribute's bits as signed whatever the type (`MVMP6int_get_int`).
- *Reproduced.* Scenario `unsigned`: a uint8 of 200, a uint16 of 60000, a uint32 of 2147483648 and a uint64
  of 9223372036854775813 come out as
  `$!byte=-56, $!ushort=-5536, $!uword=-2147483648, $!unsigned=-9223372036854775803`
  (`out/unsigned.stderr`).
- *The port.* `printFlattened` asks the attribute type's storage spec; an unsigned type is read with
  `get_uint` and printed with `PRIu64`. The third test holds it. A signed type is read and printed as in
  the C. The first test's unsigned attributes are below their sign bit, where the two agree, so that the
  whole of its text is the C's.

**OB231: no `, ` for a type of 32,768 attributes.**

- *The C.* `MVMint16 const num_attributes = repr_data->num_attributes; MVMint16 cur_attribute = 0;`
  (2980-2981) and `if (cur_attribute++ < num_attributes - 1)` (3094). `num_attributes` is an `MVMuint16` in
  the REPR data and may be 32,768 (`MVM_P6OPAQUE_MAX_ATTRIBUTES`): narrowed, it is -32768, and the test is
  never true.
- *Reproduced.* Scenario `wide` (a type of 32,768 one-byte attributes): 163,868 bytes,
  `Wide.new(#`(from WideKey) $!a=0$!a=0$!a=0...`, with no `, ` in them (`out/check.txt`,
  `out/wide.stderr.head`, `.tail`).
- *The port.* `dumpObject` counts in 32 bits. The fourth test holds it.

**OB232: a Perl `--debug --zig` build does not link `moar`.** Not a defect of the dump, and older than
this task: `--debug` builds the Zig object with `-Doptimize=debug` (Configure.pl 870), and that object has
an undefined `__assert_single_arg`, the symbol of OB26. OB26's fix defines it in the collector's test root;
the library's object has no definition, so `libmoar.so` links with the symbol undefined and the executable's
link refuses it. Evidence in section 4. Not fixed here: it is outside the task's files, and the fix is the
author's to choose (a definition in the library's Zig root in Debug, as the test root has, would be the same
fix). Until then the one Perl build that has the Zig dump needs a linker flag by hand. The zig build's own
`-Doptimize=debug` link of `moar` was not tried.

**Seen and kept as the C has them** (not registered; the port does the same, by the same C library call or
the same logic; named here so that the author can rule otherwise):

- *A repeated reference is `<already seen>`, cycle or not.* The list is never shortened, and type objects
  are on it too, so the second attribute that holds one type object or one shared object prints
  `<already seen>` (`$!again` of the first test). It ends cycles, which is what it is for.
- *`%s` with a NULL debug name.* The arm for an object of another REPR prints `value->st->debug_name` as it
  is. For a type without a debug name that is NULL, which the C library prints as `(null)`; the helper
  `MVM_6model_get_stable_debug_name` would give an empty string. The port passes the same pointer to the
  same `fprintf`.
- *A long string is cut at 256 bytes*, which may be inside a character.
- *A negative big integer is `0x-...`*, which the C's own comment says.
- *The outermost object is taken for a P6opaque without a test*, and so is the REPR data of its type: the
  caller's duty, in a debugger.

## 6. Built differently from the spec or the plan

- **The root import also depends on P6opaque's selection.** The spec's line is
  `if (zig_options.debug_helpers) _ = @import(...)`. With that line a Perl `--debug --zig` build of any
  commit before the held-back line is committed would have the symbol twice: P6opaque is C there, its file
  is compiled with `DEBUG_HELPERS` and defines `MVM_dump_p6opaque`, and the Zig object would export it too.
  So the line is `if (zig_options.debug_helpers and reprSelected("P6opaque"))`. Consequence: in a zig build
  whose P6opaque is C, `-Ddebug-helpers=true` adds no symbol (the comparison of po-c-dbgh in section 4);
  the option's help and the field's comment say so. The dump's unit tests are compiled with the option in
  every selection: where the library's P6opaque is C they run the Zig function on the C's objects.
- **The record is this file**, not a section of `po-spesh.md` (the plan allows either).
- **`P6opaque.zig` changed** by five comment lines: its header lists the files of `p6opaque/`, and says of
  `dump.zig` that the root does not import it. The plan's file list does not name the file.
- **The tests ask for the option in two steps.** The tests' commit (781b57a8d) is before the option's, so
  it asks with `@hasDecl(zig_options, "debug_helpers")`; the option's commit (fcf2d15e0) turns that into
  the plain field. At 781b57a8d and 11c4e1901 nothing compiles the tests or `dump.zig`; fcf2d15e0 is the
  first commit at which the dump is built and its tests run.
- **Three tests beyond the plan's one**, for OB229 to OB231 (section 5).
- **A fourth prefix, po-c-dbgh,** built for the comparison of section 4 and removed.
- **The export is left out of a test binary** (`builtin.is_test`): the unit test imports `dump.zig` for
  the function and also calls the library's symbol of the same name, which the test binary must not define
  a second time.

- **gdb's call of the dump is `call (void)MVM_dump_p6opaque(tc, obj)`**, where the spec and the plan
  write `call MVM_dump_p6opaque(tc, obj)`. The plain call is what the C's dump answers and what gdb
  refuses for the Zig one (section 4). Nothing in the port can make the plain call work short of a return
  value, which the C's function does not have and which was not given to it. The help of the option, the
  header of `dump.zig` and Configure.pl's help give the call with the cast (6c3b391cb). Whether that is
  enough, or the helper should return something, or a gdb command should wrap it, is the author's to say.
- **The Perl `--debug --zig` build's executable was linked with a flag by hand** (OB232, section 5), on
  make's command line and for the session only; no file of the tree has the flag.
- **A fifth commit**, 6c3b391cb, after the four of the plan's order (tests, implementation, option,
  Configure.pl): the cast was found by the last check of Step 3, after they were made.

## 7. State at hand-back

- MoarVM `zig-p6opaque`: five commits on f9f1f6178 (781b57a8d, 11c4e1901, fcf2d15e0, c1324b6d9, 6c3b391cb)
  and the commit that points at this record. Nothing pushed, nothing merged.
- `git diff --stat`: `build/sources.list | 1 +`, the held-back line
  (`src/zig/6model/reprs/P6opaque.zig: src/6model/reprs/P6opaque.c`), in the working tree and in no commit
  (R11).
- Prefixes under `.superpowers/pb/`: po-c-base, po-o-base and po-o-dbgh, all at 6c3b391cb + the held-back
  line. po-c-dbgh and the two scratch Perl prefixes are removed.
- The checkout has no `zig-out` and no `.zig-cache` from before this task (section 4, cleaning up); the
  cache is the one the builds at 6c3b391cb made.
- Open for the author: OB228 to OB231 (is each a bug; is the C fixed), OB232 (the fix), the cast of the
  gdb call, and the root import's dependence on the selection (section 6).
