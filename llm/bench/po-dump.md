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
Fix wave:  after the review and the author's rulings of 2026-12-14 (section 8): MoarVM 6a13e4869, 1adadb866,
           d9ba7d382, a04c326bb (the C's dump, OB228 to OB231), 607172f42 and be0cf7b22 (OB232), 4c3ab3384,
           edc931716 (the review's items), 7eecc5948 (the gdb call's texts); measured at 7eecc5948 + the
           held-back line; raw po-raw/dump-fix/, po-raw/dump-fix-7eecc5948/, po-raw/dump-fix-edc931716/,
           po-raw/dump-gdb/out-c-fixed/, out-zig-fixed/, out-zig-fixed-plain-call/, void-call/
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

Sections 1 to 7 are the record as it was handed back. The author has ruled since: the four are bugs and are
fixed in the C too, OB232 is fixed, and the cast of the gdb call is enough. Section 8 has that fix wave, and
what the review corrected in this record is marked where it stands.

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

(Corrected by the fix wave, section 8.4: this is the debug info of Zig's own x86_64 backend, which made the
Debug object then and which this experiment used without saying so, `zig build-obj -ODebug` picking it by
default. LLVM's debug info has no such type, and since the Debug object is made by LLVM the plain call works
on a `--debug --zig` build. `void-call/out-first.txt` is the run this table was written from; `out.txt` now
has the three cases.)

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
- **The record is this file**, not a section of `po-spesh.md`, which is the file the plan names for Task 6
  (its line 285, "Modify: `traces/llm/bench/po-spesh.md`"). The task as it was given to the implementer
  allowed either. (Corrected after the review: this line said that the plan allows either.)
- **`P6opaque.zig` changed** by five comment lines: its header lists the files of `p6opaque/`, and says of
  `dump.zig` that the root does not import it. The plan's file list does not name the file.
- **The tests ask for the option in two steps.** The tests' commit (781b57a8d) is before the option's, so
  it asks with `@hasDecl(zig_options, "debug_helpers")`; the option's commit (fcf2d15e0) turns that into
  the plain field. fcf2d15e0 is the first commit at which the dump is built and its tests run.
  **781b57a8d is red as a commit** (corrected after the review: this paragraph said that nothing compiles
  the tests or `dump.zig` at 781b57a8d and 11c4e1901). Zig loads every file an `@import` names, in a branch
  that is taken or not, so the test file of 781b57a8d, which names `dump.zig` inside the namespace of the
  option, does not build without that file: the red run of section 2 shows the same error
  (`po-raw/dump-red/`), and section 8 has a run of the commit itself. 11c4e1901 adds the file and builds.
  History is not rewritten; fe93b36b6 of Task 5 is red as a commit too, on purpose.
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
  (The author: the documented cast is enough. Then OB232's fix changed the fact: section 8.4.)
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

## 8. Fix wave after the review (2026-12-14)

The review (Opus) found no critical issue. The author ruled the same day on what sections 5 and 6 left open,
and this section is what followed. Measured at 7eecc5948 + the held-back line; the whole set of checks was
also run two commits earlier, at edc931716 (8.6).

### 8.1 The rulings, the review's items, and the commits

| Item | Ruling or finding | Done | MoarVM |
|---|---|---|---|
| OB228 | a bug; fix the C's dump too | the body is read after the concreteness test | 6a13e4869 |
| OB229 | a bug; the Zig's fallback in the C | the code arm asks for a concrete object with a frame; the rest falls to `=%s (%s) %p` | 1adadb866 |
| OB230 | a bug | an unsigned type is read with `get_uint` and printed with `PRIu64` | d9ba7d382 |
| OB231 | a bug | both counts are `MVMuint32`; `++cur_attribute < num_attributes` | a04c326bb |
| OB232 | fix it now; a hidden definition in `root.zig`, or the `--debug` object in safe mode: pick the sound one | **neither works** (8.3); the Debug object is built by LLVM, without stack probes | 607172f42, be0cf7b22 |
| the gdb cast | the documented `call (void)` is enough, no change | no change was planned; OB232's fix then made the plain call work, and the three texts were corrected (8.4) | 7eecc5948 |
| the root import's dependence on the selection | the review: sound; reported to the author as a deviation | nothing | |
| I1 | 781b57a8d does not compile; do not rewrite history | section 6 corrected; "compiles" is "analyses" in `p6opaque_test.zig` and `dump.zig`; a run of the commit (8.5) | 4c3ab3384, edc931716 |
| M1 | the same free three times | one helper, `layout.freeBlock(allocator, block)` | 4c3ab3384 |
| M2 | "the four things the C gets wrong" | three show in the output; all of it reworded as what the C did before its fixes | 4c3ab3384, edc931716 |
| M3 | a broken line in the expected text's comment | reflowed | edc931716 |
| M4 | "the plan allows either" | section 6 corrected: the plan names `po-spesh.md` | (this record) |
| Siblings-M3 | `library_has_zig_p6opaque` repeats `support.libraryHasZig` | it is that helper's answer for P6opaque | edc931716 |

Commit order: the four C commits, one per OB; then the build (607172f42), the Zig files (4c3ab3384), the
tests (edc931716), the build again (be0cf7b22) and the texts (7eecc5948); then traces and the pointer.

### 8.2 The C's dump prints what the Zig dump prints

**The four fixes** are inside `#ifdef DEBUG_HELPERS` of `src/6model/reprs/P6opaque.c` (2971-3131 of the
fixed file), each written as the Zig has it.

**Under gdb** (`po-raw/dump-gdb/out-c-fixed/`): `perl Configure.pl --debug --prefix=<scratch>` and
`make -j12 install` of a copy of the source (`po-raw/dump-fix/source-copy.sh`: `git archive` of 015480b87 and
the fixed `P6opaque.c`, which is the file of a04c326bb), every REPR in C, `-DDEBUG_HELPERS` in `CFLAGS`;
then `dump-gdb/run.sh` with `call MVM_dump_p6opaque(tc, obj)` on the same harness and scenarios as section 2.

| Scenario | The C before the fixes (`out/`) | The fixed C (`out-c-fixed/`) | Against the Zig dump (`out-zig-fixed/`), addresses aside |
|---|---|---|---|
| main (the first test's object) | 1952 bytes, the expected text | 1952 bytes, the expected text (`compare.txt`: identical) | the same |
| code-type (OB229) | SIGSEGV in `MVM_string_check_arg` | `Holder.new(#`(from HolderKey) $!code_type=MVMCode (BOOTCode) <address>)` | the same |
| frameless (OB229) | SIGSEGV at `sf->body.name` | `Holder.new(#`(from HolderKey) $!frameless=MVMCode (BOOTCode) <address>)` | the same |
| unsigned (OB230) | `$!byte=-56, $!ushort=-5536, $!uword=-2147483648, $!unsigned=-9223372036854775803` | `$!byte=200, $!ushort=60000, $!uword=2147483648, $!unsigned=9223372036854775813, $!signed=-56` | the same |
| wide (OB231) | 163,868 bytes, no `, ` | 229,402 bytes, 32,767 times `, `, 32,768 attributes | the same |

`dump-gdb/compare-outs.sh out-c-fixed out-zig-fixed` holds the last column (exit 0); the same script on the
unfixed C's session (`out`) reports the four scenarios as different, so it does tell them apart. The unit
test's second object has the code type object and the frameless code object in one holder; the harness has
one holder for each.

**A build without `--debug` is untouched** (`po-raw/dump-fix/non-debug-object.sh`, `.txt`). The file
before the fixes and after each of the four, compiled with the Perl build's flags without `-DDEBUG_HELPERS`
and `-g3`: the preprocessed text (`-E -P`) is the same 17,123 lines five times (sha256 `db280a7025ec0815`)
and the object the same 101,760 bytes five times (`ffa7aa80a4faeb8d`). With `-DDEBUG_HELPERS` each of the
five compiles without a warning. The C reference's spectest was not repeated. po-c-base, whose P6opaque is
this file, was rebuilt, and its differential runs are in 8.6.

### 8.3 OB232: the Debug object is built by LLVM, without stack probes

**What was wrong.** In Debug Zig picks its own x86_64 backend for an object. That backend's debug info
refers, by a relocation in `.debug_info`, to the symbol of every function the object merely declares. One is
glibc's `__assert_single_arg` (translate-c gives each `assert` of a C inline function a
`@sizeOf(@TypeOf(__assert_single_arg(...)))`, which is not evaluated). `libmoar.so` was linked with the
symbol undefined; gcc's link of `moar` against it then failed. The zig build's own Debug `moar` did link
before the fix, with the same undefined symbol in its `libmoar.so` (`dump-fix/zig-debug-before.txt`).

**Neither shape the ruling named works**, and the record of each is kept:

| Tried | Result | Evidence |
|---|---|---|
| a definition in `root.zig`, Debug only, exported with `.visibility = .hidden` | defined, and **not hidden**: `GLOBAL DEFAULT` in the object, which has no hidden symbol at all. That backend does not make an export hidden (weak is not hidden either; internal is a compile error), so libmoar would export a name of glibc's | `dump-fix/hidden-definition-tried.txt`; `dump-fix/backend/out.txt` (a small case with each backend: LLVM hides the export and has no reference to begin with) |
| the `--debug` object in safe mode (`-Doptimize=safe -Dstrip=false`) | not built into a Perl prefix: a safe object without LTO, and LLVM's Debug object alike, leaves `__zig_probe_stack` undefined, which is in Zig's compiler-rt and which gcc's link has not. It would fail as the next row did | `dump-fix/object-undefined.txt` (what the object leaves undefined, per mode, at 7eecc5948: the safe object has `__zig_probe_stack`); the next row |
| the Debug object by LLVM, nothing else (607172f42 alone) | `__assert_single_arg` is gone from the object; the Perl build's `moar` then fails on `undefined reference to `__zig_probe_stack'` | `dump-fix-edc931716/perl-debug-zig-llvm-only/perl-debug-zig.txt` |

**The fix** (`build/zig/zigimpl.zig`): the object is built with `.use_llvm = true` in every mode, as the
test roots are since OB27, and in Debug its three modules (the translated C, `moar`, the root) are compiled
with `.stack_check = false`.

- LLVM's Debug object has no reference to a function that is only declared, so nothing is defined for
  the linker and no name of glibc's is exported.
- Without the stack check LLVM's Debug code does not ask for `__zig_probe_stack`. Zig's own backend emitted
  no probes either, so a Debug build is checked as it was. What the Debug object then leaves undefined is
  glibc's and libgcc's (`__divti3`, `__modti3`).
- The other modes used LLVM already and keep their default stack check: the fast object is byte for byte
  the same with and without the two commits (8.6).
- The first two of the three modules are also imported by the test roots, so in Debug the tests' copies of
  them have no probes either.

**Not taken:** bundling compiler-rt into the object (its 465 symbols are weak and hidden, `memcpy` and
`memset` among them: libmoar's C code would get Zig's); a default-visibility definition as the collector's
test root has (works with one line, and exports `__assert_single_arg` from a Debug libmoar: the review said
no); linking Zig's compiler-rt from the Perl Makefile. The definition in `gc_test.zig` (OB26) is untouched:
that root is built by LLVM since OB27 and may no longer need it; not tried.

**This is neither of the two shapes the ruling offered**, because neither links. It is the author's to
confirm; the two commits are small and separate from the rest.

### 8.4 The gdb call after OB232's fix

The author's ruling was that the documented `call (void)MVM_dump_p6opaque(tc, obj)` is enough. The reason
this record and 6c3b391cb gave for the cast was wrong in its generality: the unspecified `void` type is in
the debug info of Zig's own backend, which the Debug object had then; LLVM's debug info has `void` as a base
type. With the Debug object built by LLVM:

| Build | `call MVM_dump_p6opaque(tc, obj)` | `call (void)MVM_dump_p6opaque(tc, obj)` |
|---|---|---|
| `perl Configure.pl --debug --zig` before 607172f42 (`out-zig-plain-call/`, `out-zig/`) | refused | prints |
| the same after be0cf7b22 (`out-zig-fixed-plain-call/`, `out-zig-fixed/`) | **prints**, the bytes of the fixed C's session | prints, the same |
| a zig build without debug info (the default; `void-call/out.txt`, the third case, on four small functions) | refused, as gdb refuses any function it has no type for | prints |

So the spec's and the plan's `call MVM_dump_p6opaque(tc, obj)` holds on the build that has the debug
helpers by default, the Perl `--debug` one. 7eecc5948 corrects the three texts: the option's help and
`dump.zig`'s header keep the call with the cast and say that it is for a build without debug info;
Configure.pl's help gives the plain call. That goes one step past "no change": the texts stated a reason
that is no longer true. `void-call/run.sh` now runs the three cases and says which backend each is;
`out-first.txt` is the run section 4 was written from.

### 8.5 The review's items

- **I1, 781b57a8d is red as a commit.** Run in a copy made by `git archive`
  (`dump-fix/source-copy.sh <scratch> 781b57a8d`), `zig build unit-test --summary all` in the control
  selection (`dump-fix-7eecc5948/commit-781b57a8d-unit.log`): exit 1; the repr-test root does not compile,
  `src/zig/6model/reprs/p6opaque/dump.zig:1:1: error: unable to load "dump.zig": FileNotFound`; the other
  roots pass (90 of 93 steps, 395 of 411 tests, 16 skipped). The library builds: no file of it names
  `dump.zig` yet. The same run of 11c4e1901, which adds the file: exit 0, 93/93 steps, 624 of 640 tests,
  repr-test 229 pass (`commit-11c4e1901-unit.log`). So one commit of the branch is red, and section 6 and
  the two comments now say why.
- **M1.** `layout.freeBlock(allocator, block)` is the one free of the P6opaque files, inline;
  `Blocks(Source).free` calls it with its namespace's allocator, the hook and the dump with
  `moar.mvm_allocator`. `freeEncodedName` (spesh.zig) and `freeBlock` (dump.zig) are gone. The census of
  8.6 is the check that the hook and the REPR are as they were.
- **M2, M3, Siblings-M3, the wording of I1.** In `p6opaque_test.zig` and `dump.zig`, comments only but for
  `library_has_zig_p6opaque`, which is now `support.libraryHasZig("P6opaque")`.
- **M4.** Section 6.

### 8.6 The checks

At 7eecc5948 + the held-back line, one after the other (`po-raw/dump-fix/verify.sh`; records
`po-raw/dump-fix-7eecc5948/`, steps in `verify.log`). An earlier run of the script at edc931716, before
be0cf7b22 and 7eecc5948 and without the steps of the last three rows but one, passed every row it had but
the Perl build, which did not link there (8.3); `po-raw/dump-fix-edc931716/`.

| Check | Result | Raw |
|---|---|---|
| po-c-base, po-o-base, po-o-dbgh rebuilt with `build.sh` | exit 0, three times; `moar --version` names 7eecc5948 | `build.out`, `build.tsv` |
| exports | 3049, 3049, 3050; po-c-base and po-o-base the same list; po-o-dbgh has `MVM_dump_p6opaque` more; each list the one of 6c3b391cb; no `__assert_single_arg` in any | `exports-*.txt` |
| `diff.sh --programs=p6opaque --settings="spesh nospesh spesh-async nojit"`, po-c-base against po-o-base, 3 runs a side | exit 0: identical | `diff-p6opaque.log`, `diff-p6opaque/` |
| `diff.sh --programs=all`, the same settings and prefixes | exit 0: identical | `diff-all.log`, `diff-all/` |
| the spesh censuses of both runs | head against base: 27 files equal, 0 differ; against the record of 73015a25d (`siblings-73015a25d/`): 174 censuses and first outputs the same, 0 not; no stderr file with content | `census.txt` |
| `unit.sh`, the four selections, no option | exit 0, four times; 93/93 steps; 465 of 477 tests passed, 12 skipped, in each; repr-test 229 pass | `unit/` |
| `unit.sh -Ddebug-helpers=true`, the four selections | exit 0, four times; 93/93 steps; 469 of 481 passed, 12 skipped, in each; repr-test 233 pass | `unit-dbgh/` |
| `unit.sh -Ddebug-helpers=true -Doptimize=safe -Dstrip=false`, the four selections | exit 0, four times; 93/93 steps; 411 of 423 passed, 12 skipped, in each; repr-test 233 pass | `unit-dbgh-safe/` |
| nqp `make test` under po-o-base | PASS: 150 files, 13,746 tests (the probe before it maps `po-o-base/lib/libmoar.so`) | `maketest/` |
| the fast Zig object with and without OB232's fix (in a copy: `.use_llvm = true` taken out, the stack check left to the mode) | the same 882,228 bytes (sha256 `b355b26542423624`) | `perl-debug-zig/perl-debug-zig.txt`, part 1 |
| `perl Configure.pl --debug --zig=/usr/bin/zig --prefix=<scratch>` and `make -j12 install`, in a copy of the source, **nothing added to the link** | exit 0; `linking libmoar.so`, `linking moar`, no error; `ZIG_BUILD_FLAGS` ends with `-Ddebug-helpers=true`; no `__assert_single_arg` in the object or in `libmoar.so`; `T MVM_dump_p6opaque` exported; `moar --version` answers (2026.11: the copy has no git); nqp's stage0 says 42 | part 2 |
| gdb on that build, the call cast | 1952 bytes identical to the expected text; every scenario the same as the fixed C's session | part 3; `dump-gdb/out-zig-fixed/` |
| gdb on that build, the plain call | the same: 1952 bytes identical; every scenario the same as the fixed C's session | part 4; `dump-gdb/out-zig-fixed-plain-call/` |
| the zig build's own `-Doptimize=debug` `moar` (`build.sh`, a scratch prefix, removed) | exit 0; neither `__assert_single_arg` nor `__zig_probe_stack` in `libmoar.so`'s dynamic symbols; 3051 exported symbols, as before the fix; `nqp-m -e 'say(42)'` says 42 | `zig-debug.txt`; before the fix `dump-fix/zig-debug-before.txt` |
| what the Zig object leaves undefined, per mode | Debug: glibc's and libgcc's (`__assert_fail`, `__divti3`, `__modti3`, `__stack_chk_fail`, ...); safe: `__zig_probe_stack` among them; fast: none of Zig's | `dump-fix/object-undefined.txt` |
| 781b57a8d and 11c4e1901, each in a copy | red, and green (8.5) | `commit-*-unit.log` |
| `zig fmt --check src/zig build.zig build/zig tools/zig`; `perl -c Configure.pl`, `podchecker`; `sh -n` on the new scripts | clean | |

- The counts of tests differ from section 4's (465 and 469 against 627 and 631) by the small test roots
  that the build reports as cached; repr-test, gc-test (62 pass, 5 skipped), shim-test (13) and
  hash-str-test (103 pass, 7 skipped) ran in every row.
- The raw outputs of the two `diff.sh` runs are not kept: each directory has `sha256.txt`, `libmoar.log`
  and `load.log`.
- No scratch build was made in the checkout, and nothing in it was cleaned: the two Perl builds and the two
  runs of old commits were in copies under the scratch directory, which are removed with their prefixes.

### 8.7 State after the fix wave

- MoarVM `zig-p6opaque`: nine commits on 015480b87 (6a13e4869, 1adadb866, d9ba7d382, a04c326bb, 607172f42,
  4c3ab3384, edc931716, be0cf7b22, 7eecc5948) and the commit that points at this record. Nothing pushed,
  nothing merged.
- `git diff --stat`: `build/sources.list | 1 +`, the held-back line, in the working tree and in no commit.
- Prefixes under `.superpowers/pb/`: po-c-base, po-o-base and po-o-dbgh at 7eecc5948 + the held-back line.
  No scratch prefix and no copy of the source remains.
- `cfix-open-bugs.md`: OB228 to OB231 fixed in the C (and never in the Zig); OB232 fixed in the build.
- For the author: OB232's fix is neither of the two shapes the ruling named (8.3); Configure.pl's help now
  gives the plain gdb call, and the other two texts say when the cast is needed (8.4); 781b57a8d stays red
  as a commit (8.5); the four C commits are on this branch only, no upstream PR.
