# The other known bugs, OB15c: an AddressSanitizer build of the port, and valgrind

```
Date:      2026-12-08
Branch:    zig-known-bugs (MoarVM); the option is 69e71d642, on 1223981c6
Register:  cfix-open-bugs.md, OB15c (closed for the C by this task; the Zig side stays open, section 9);
           new entries OB56 and OB57, found by the runs here and not fixed (section 8)
Builds:    <MoarVM>/.superpowers/pb/  kba-c4  -Dasan=true -Dzig-reprs=false   (69e71d642)
                                      kba-zz  -Dasan=true                     (69e71d642), with the
                                              checkout's nqp (0a9a097f8) and Rakudo (96e42c25eb)
                                              installed in it, both built against it
           the ordinary builds of the same code that the rows are compared with: kb1-c4, kb1-zz
Raw files: kb-asan-raw/ (this task's scripts and outputs), ob-repro/KB2-repossession/out-asan/
Machine:   zig 0.17.1 (its clang 22.1.8); system clang 23.1.5, gcc 16.2.1, valgrind 3.25.1; glibc 2.44
```

Marks: **[ran]** was run in this task, with the file that holds the output; **[read]** is from reading
code or output and was not run. The home directory is written `<home>` in the raw output files.

## 1. In short

- `zig build -Dasan=true` builds libmoar and `moar` with every C file instrumented by AddressSanitizer and
  mimalloc off. Without the option the build is what it was: same compile commands, byte-identical
  `libmoar.so` and `moar`. **[ran]**
- Zig 0.17.1 instruments C and has no AddressSanitizer runtime. The build links the system clang's shared
  runtime (`libclang_rt.asan.so` of clang 23.1.5). **[ran]**
- **The Zig code is not instrumented.** The same defect is reported as a precise error where the code is
  C and as a segmentation fault where it is Zig: OB23 on `kba-c4` is `WRITE of size 9007199254740993` in
  `zero_slots`, on `kba-zz` a SEGV in zig's `memset` under the Zig array's `setSize`. **[ran]**
- On the reproductions of the repossession defects the instrument reports 15 of the 35 rows, on both
  builds, with the specialiser on and off. Three kinds of row gain from it: one that ends with exit 0 on
  the ordinary builds and is a heap overflow (the class stubbed in the window, then a mixin: 48 bytes
  written into a block of 32); two that end with an unrelated nqp error and are a read of freed REPR
  data; three that are a bare exit 139 and are a read of freed REPR data, with the line that freed it.
  The other nine it reports are segmentation faults with a stack. The rows that end with exit 0 and
  wrong values and that it does not report read memory that is valid under a wrong layout, or memory
  inside the collector's own heap; it cannot see either. **[ran]**; the reasons **[read]**.
- nqp and Rakudo build against `kba-zz` and their `make test` gives the verdict lists of the ordinary
  builds: nqp 150 files pass; Rakudo 600 files, one fails, `t/04-nativecall/02-simple-args.t` (OB15a).
  The runtime wrote **no report** in the two builds, the two installs and the two suites. The same two
  suites with the `kba-c4` library: nqp the same; Rakudo has one more failing file,
  `t/02-rakudo/26-channel-closed-promise-race.t`, stopped by a report. **[ran]**
- **Two new register entries, neither fixed** (section 8). OB56: that report, a segmentation fault in
  `run_handler` (exceptions.c 401) when several threads throw the same exception object; 19 of 20 repeats
  on the two instrumented builds, 0 of 20 on the ordinary builds; it is in C that the port shares with
  upstream. OB57: with leak detection turned on for a trial, two of nqp's 150 test files end with a
  LeakSanitizer report (MultiDimArray's storage; the argument arrays of `MVM_nativecall_build`); not
  triaged.
- **Valgrind does not start on this machine**, for any program: the dynamic linker of the installed glibc
  is stripped and the configured debuginfod server does not have its debug symbols. The recipe is written
  down and was not run (section 10).

## 2. Where the runtime comes from

`kb-asan-raw/toolchain-probe.sh` (output `toolchain-probe.txt`) **[ran]**:

| step | printed |
|---|---|
| `zig cc -g -O1 -fsanitize=address use-after-free.c -o ...` | `ld.lld: error: undefined symbol: __asan_report_load1`, `__asan_init`, `__asan_version_mismatch_check_v8`, `__asan_register_elf_globals`, `__asan_unregister_elf_globals`; exit 1 |
| the same with `-c` | exit 0; the object has the calls (`nm`: `U __asan_init`, `U __asan_report_load1`, `U __asan_version_mismatch_check_v8`, ...) |
| `ls /usr/lib/zig` | `libtsan`, `ubsan_rt.zig`, `compiler_rt`; nothing for AddressSanitizer |
| `clang -print-file-name=libclang_rt.asan.so` | `/usr/lib/clang/23/lib/x86_64-pc-linux-gnu/libclang_rt.asan.so` |
| `nm -D` of that file and of gcc's `/usr/lib/libasan.so.8` | both export `__asan_version_mismatch_check_v8` |
| zig's object, linked by `zig cc` with clang's shared runtime and an rpath to its directory | runs: `ERROR: AddressSanitizer: heap-use-after-free ... READ of size 1`, `#0 ... in main .../use-after-free.c:7:20`, with the "freed by" and "previously allocated by" stacks; exit 1 |
| zig's object, linked with gcc's `libasan.so.8` | runs: the same error (no column numbers); exit 1 |
| zig's object, linked with clang's static runtime (`libclang_rt.asan.a`, whole archive) | `ld.lld: error: undefined symbol: _Unwind_Backtrace`, `_Unwind_GetIP`, ...; not pursued |
| a lost block (`leak.c`) with clang's shared runtime | `ERROR: LeakSanitizer: detected memory leaks ... Direct leak of 100 byte(s)`; exit 1 |

So: zig supplies the instrumentation and no runtime; the instrumented objects ask the runtime for interface
version 8, which clang 23's runtime (one major version ahead of zig's clang) and gcc 16's both have. The
build links the shared runtime of the system clang. Three ways were weighed:

1. **The system clang's shared runtime under zig's objects** (taken). The build stays zig's: same
   compiler, same flags, same LTO link. The version check is the runtime's own.
2. gcc's shared runtime. A `moar` linked with it starts and runs nqp's stage 0, but of the unit tests'
   four libmoar-linked roots one fails: six tests of the collector that start a thread end inside the
   runtime with `AddressSanitizer failed to deallocate 0x40000 (262144) bytes at address ... (error code:
   22)` (`unit-test/unit-test-zz-gcc-runtime.trimmed.out`). **[ran]** With clang's runtime the same tests
   pass. `-Dasan-runtime=/usr/lib/libasan.so.8` is possible and not recommended.
3. Compiling the C with the system clang or gcc instead of `zig cc`: not tried. It would be another
   compiler for every object, so another build than the one the port ships.

The static runtime was not pursued: it has to be in the executable, and nqp's and Rakudo's runners are
executables of their own.

## 3. What the option does

Commit 69e71d642, `build/zig/options.zig`, `thirdparty.zig`, `moar.zig`, `zigimpl.zig`, `config.zig`
(156 lines added, 16 removed). No change under `src/`. **[read]**, and each line below **[ran]** on
`kba-c4` and `kba-zz` unless it says otherwise.

- `-Dasan=true`: every C file of libmoar, of libuv, libtommath, dyncall, sha1 and cmp, and of `moar`
  (`main.c`), is compiled with `-fsanitize=address -fno-omit-frame-pointer -g` behind its usual flags
  (`-O3` with the default `-Doptimize=fast`). The host tools of the build and the Zig object are
  compiled as before.
- mimalloc is off (`use_mimalloc` 0): AddressSanitizer has to own `malloc`. `-Dasan=true -Dmimalloc=true`
  is a configure error.
- Symbols stay (`-Dstrip` forced to false) and frame pointers stay, in the C and in the Zig object, so a
  report names function, file and line also for Zig frames (section 6 has such stacks).
- LTO stays on. `libmoar.so` is 56 MB (with debug info).
- `-Dasan-runtime=<absolute path>` names the shared runtime; the default is what `clang
  -print-file-name=libclang_rt.asan.so` prints, then `libclang_rt.asan-<arch>.so`. libmoar, `moar` and
  the libmoar-linked test and benchmark binaries link it; in executables it comes before libmoar, because
  the runtime refuses to start unless it is the first library the executable names. Its directory is the
  last RUNPATH entry. (`readelf -d kba-zz/bin/moar`: `NEEDED libclang_rt.asan.so, libmoar.so, libc.so.6`;
  `RUNPATH $ORIGIN/../lib:<prefix>/lib:/usr/lib/clang/23/lib/x86_64-pc-linux-gnu`.)
- The backend config (`nqp::backendconfig`): `cflags` ends with the three flags; `ldflags` starts with
  the runtime's path; `ldrpath` is the prefix's rpath followed by the runtime's directory; `config` ends
  with ` -Dasan=true`. nqp and Rakudo compile their runners with `cflags` and link them with `zig cc` and
  `ldflags`, so their runners are instrumented and link the runtime first (`runner-link-order.txt`:
  `kba-zz/bin/nqp-m` has `NEEDED libclang_rt.asan.so, libmoar.so, libc.so.6`).
- Refusals (`option-refusals.txt`): `-Dasan=true -Dmimalloc=true`; `-Dasan-runtime` without `-Dasan`;
  a relative `-Dasan-runtime`; `-Dasan=true -Dstatic=true` ("has not been tried").

One thing the first form of the option got wrong, found by the gcc trial and fixed before the commit: the
runtime's directory was the *first* RUNPATH entry. gcc's runtime lives in `/usr/lib`, this machine has a
`/usr/lib/libmoar.so` of 2025, and the freshly built `moar` loaded that one (`LD_DEBUG=libs`: `trying
file=/usr/lib/libmoar.so`). The directory is now last in `moar`, in the test binaries and in `ldrpath`
(nqp and Rakudo take `ldrpath` out of `ldflags` and put it back as one piece, so its inner order is what
their runners get). With clang's runtime the directory holds compiler-rt only. **[ran]**

### 3.1 Without the option nothing changes

`zig build install --prefix <scratch> --verbose` at 1223981c6 and again with the change, to the same
prefix (`default-build/`) **[ran]**:

- the 15 `zig build-lib` / `build-exe` / `build-obj` commands, sorted: `cmp before.cmds after.cmds` exit 0;
- `libmoar.so` sha256 `6fc2966c...372e0d` both times, `moar` `365bef82...33fe4` both times (`identity.txt`);
- `zig build test` of the default build after the change: 107 of 107 steps, 311 of 323 tests passed, 12
  skipped (`zig-build-test.out`), the counts of the campaign's ledger for the start of the task.

## 4. What it watches, and what it does not

- **Watched** **[read]**, with the runs of section 6 as examples: every load and store of the
  instrumented C against heap blocks (the runtime replaces `malloc`, `calloc`, `realloc`, `free` for the
  whole process, so blocks the Zig code allocates have red zones and a quarantine too), C stack frames
  and C globals; `memcpy`, `memmove`, `memset` called from C (they become `__asan_memcpy` and siblings:
  `nm -D libmoar.so`); the C library's string functions libmoar imports (`strcmp`, `strcpy`, `strncpy`,
  `strchr`, `strdup`, `memchr`, `memmem`, ...). A segmentation fault anywhere is reported with a stack.
- **Not watched: the Zig code's loads and stores** (the hash engine, the collector, the Zig REPRs, the
  shims). Its `memcpy`, `memmove`, `memset` and `strlen` are zig's own, linked into libmoar as local
  symbols (`nm libmoar.so`: `t memcpy`, `t memmove`, `t memset`, `t strlen`) **[ran]**; so `strlen` called
  from C is not intercepted either. Nor is C's `memcmp` (added by the review of 2026-12-08, **[ran]** by
  the reviewer): zig's `bcmp` is a local symbol too (`t bcmp`), libmoar has no `memcmp` symbol at all, and
  45 call sites of the instrumented C call that local `bcmp` (among them
  `MVM_string_substrings_equal_nocheck`, `MVM_bytecode_unpack`, `find_interned_callsite`, libuv). An
  over-read by a C `memcmp` is therefore not reported. With the default REPRs an overrun inside `VMArray`, `P6int`, `P6num`
  or `P6str` is seen only when it faults or when C touches the damage. `kba-c4` puts those four REPRs back
  in C, where they are watched: that is what the second prefix is for. Valgrind would be the instrument
  for the Zig side (section 10).
- **Not watched: memory inside MoarVM's own blocks** **[read]**. The nursery is one block, generation 2
  is pages carved into size classes: an overrun from one object into the next, or a read of a dead
  object, stays inside a live block. The same holds for the call-stack regions (`callstack.h`: the `work`
  and `env` registers of frames and the argument buffers of stack frames) and the specialiser's region
  allocator (`src/core/regionalloc.c`): a register index out of range in the interpreter lands inside a
  live block (added by the review of 2026-12-08, **[read]**). The C has no poisoning hooks (`grep -rn "ASAN\|VALGRIND" src/`
  finds hooks in `src/memdebug.h` only: valgrind's mempool macros, defined empty, which no file uses;
  `Configure.pl --valgrind` only sets `-DMVM_VALGRIND_SUPPORT`). So there was nothing for the option to switch on. What is allocated on
  its own with `MVM_malloc` is watched: REPR data, an array's slots, a P6opaque's replaced body.
- **Not watched**: machine code of the JIT, dyncall's assembly. Not instrumented at all:
  uninitialised reads (AddressSanitizer does not look for them; valgrind and MemorySanitizer do).

## 5. Options at run time

Every run of this record used `ASAN_OPTIONS=detect_leaks=0:allocator_may_return_null=1`, the reproductions
and the suites with `exitcode=66` added, the suites with `log_path=<dir>/report` added; the exceptions are
the trials of section 8 that say which options they changed. **[ran]**

- `detect_leaks=0`. Leak detection works here (section 2, last row) and is on by default. It was turned
  off as the task says; section 8 has what one trial with it on shows.
- `allocator_may_return_null=1`. Without it the runtime ends the process on a request it cannot serve
  (`AddressSanitizer: requested allocation size 0x8000000000000000 ... exceeds maximum supported size`);
  with it `malloc` returns NULL and MoarVM's own "Memory allocation failed" panic follows, which is what
  the ordinary builds do and what tests of refused sizes look for.
- `exitcode=66`. The default is 1, which is also an uncaught nqp exception's.
- `log_path`. A test may capture or close the standard error of a process; with `log_path` each report is
  a file `report.<pid>`. Checked with a program that the instrument stops (`log-path-check.txt`): exit
  66, nothing on standard error, one `report.<pid>` with the error.

## 6. The reproductions

### 6.1 The repossession of an STable (`ob-repro/KB2-repossession/`)

`run.sh` has a new optional setting, `KB2_NQP_BIN`, the runner to use. A runner that is not linked with
the runtime cannot map an AddressSanitizer libmoar (`runner-link-order.txt`: `ASan runtime does not come
first in initial library list; you should either link runtime to your application or manually preload it
with LD_PRELOAD`, exit 1), so the runner is the `nqp-m` installed in `kba-zz`, with `LD_LIBRARY_PATH` at
the prefix's library as before (the same file shows it maps `kba-c4/lib/libmoar.so` that way). **[ran]**

    KB2_NQP_BIN=<MoarVM>/.superpowers/pb/kba-zz/bin/nqp-m \
    ASAN_OPTIONS=detect_leaks=0:allocator_may_return_null=1:exitcode=66 \
    sh ob-repro/KB2-repossession/run.sh ob-repro/KB2-repossession/out-asan kba-c4 kba-zz

Outputs: `out-asan/kba-c4.spesh.txt`, `kba-c4.nospesh.txt`, `kba-zz.spesh.txt`, `kba-zz.nospesh.txt`
(every report whole), `summary.tsv`; one line per case and run in `kb-asan-raw/repossession-reports.tsv`
(`summarise-reports.py`: kind of error, access, the first frames that are not the runtime's, what the
address is, the first frame of the "freed by" and "allocated by" stacks). 35 cases, 4 runs each; exit 66
is the runtime's. The ordinary builds' column is `exit-statuses.tsv` (spesh/nospesh for `kb1-c4`, then
for `kb1-zz`). **[ran]**

| case | `kb1-c4`, `kb1-zz` (exit, spesh/nospesh) | `kba-c4` | `kba-zz` |
|---|---|---|---|
| width: process int 8 num 32, repossession int 8 num 32 | 0/0, 0/0 | exit 0, no report | the same |
| width: process int 8 num 32, repossession int 16 num 64 | 139/139, 139/139 | spesh: exit 66: SEGV (READ) in `MVM_spesh_log_type src/spesh/log.c:154:71`; nospesh: exit 66: SEGV (READ) in `MVM_interp_run src/core/interp.c:2873:38` | the same |
| width: process int 8 num 32, repossession int 32 num 64 | 139/139, 139/139 | spesh: exit 66: SEGV (READ) in `MVM_spesh_log_type src/spesh/log.c:154:71`; nospesh: exit 66: SEGV (READ) in `MVM_interp_run src/core/interp.c:2873:38` | the same |
| width: process int 8 num 32, repossession int 64 num 64 | 139/139, 139/139 | spesh: exit 66: SEGV (READ) in `MVM_spesh_log_type src/spesh/log.c:154:75`; nospesh: exit 66: SEGV (READ) in `MVM_interp_run src/core/interp.c:2873:54` | the same |
| width: process int 64 num 64, repossession int 8 num 32 | 0/0, 0/0 | exit 0, no report | the same |
| kind: process int8, repossession int8 | 0/0, 0/0 | exit 0, no report | the same |
| kind: process int64, repossession int8 | 0/0, 0/0 | exit 0, no report | the same |
| kind: process obj, repossession int8 | 0/0, 0/0 | exit 0, no report | the same |
| kind: process str, repossession int8 | 0/0, 0/0 | exit 0, no report | the same |
| kind: process int8, repossession int64 | 0/0, 0/0 | exit 0, no report | the same |
| kind: process int8, repossession obj | 139/139, 139/139 | exit 66: SEGV (READ) in `MVM_interp_run src/core/interp.c:2873:38` | the same |
| kind: process num, repossession obj | 139/139, 139/139 | exit 66: SEGV (READ) in `MVM_interp_run src/core/interp.c:2873:21` | the same |
| layout: process 2 attributes, repossession 2 | 0/0, 0/0 | exit 0, no report | the same |
| layout: process 4 attributes, repossession 1 | 0/0, 0/0 | exit 0, no report | the same |
| layout: process 1 attributes, repossession 4 | 139/139, 139/139 | spesh: exit 66: SEGV (READ) in `MVM_spesh_log_type src/spesh/log.c:154:71`; nospesh: exit 66: SEGV (READ) in `MVM_interp_run src/core/interp.c:2873:21` | the same |
| window: an object of the class is read in the window | 139/139, 139/139 | exit 66: heap-use-after-free, READ of size 2, 0 bytes inside of 112-byte region in `deserialize src/6model/reprs/P6opaque.c:1349:43`, freed by `deserialize_stable src/6model/serialization.c:2537:13` | the same |
| window: control, the object is read before | 0/0, 0/0 | exit 0, no report | the same |
| window: a class stubbed in the window of a narrow type, then a mixin | 0/0, 0/0 | exit 66: heap-buffer-overflow, WRITE of size 48, 0 bytes after 32-byte region in `allocate_replaced_body src/6model/reprs/P6opaque.c:1334:5` | the same |
| window: a class stubbed in the window of a narrow type, no mixin | 0/0, 0/0 | exit 0, no report | the same |
| throw: control, the file undamaged, then attributes | 0/0, 0/0 | exit 0, no report | the same |
| throw: control, the file undamaged, then typecheck | 0/0, 0/0 | exit 0, no report | the same |
| throw: control, the file undamaged, then collect | 0/0, 0/0 | exit 0, no report | the same |
| throw: class, damage who, then attributes | 1/1, 1/1 | exit 66: heap-use-after-free, READ of size 2, 0 bytes inside of 112-byte region in `get_attribute src/6model/reprs/P6opaque.c:279:43`, freed by `deserialize_stable src/6model/serialization.c:2537:13` | the same |
| throw: class, damage who, then typecheck | 0/0, 0/0 | exit 0, no report | the same |
| throw: class, damage who, then collect | 139/139, 139/139 | exit 66: heap-use-after-free, READ of size 2, 16 bytes inside of 112-byte region in `gc_mark src/6model/reprs/P6opaque.c:131:32`, freed by `deserialize_stable src/6model/serialization.c:2537:13` | the same |
| throw: class, damage attributes, then attributes | 1/1, 1/1 | exit 66: heap-use-after-free, READ of size 2, 0 bytes inside of 112-byte region in `get_attribute src/6model/reprs/P6opaque.c:279:43`, freed by `deserialize_stable src/6model/serialization.c:2537:13` | the same |
| throw: class, damage attributes, then typecheck | 0/0, 0/0 | exit 0, no report | the same |
| throw: class, damage attributes, then collect | 139/139, 139/139 | exit 66: heap-use-after-free, READ of size 2, 16 bytes inside of 112-byte region in `gc_mark src/6model/reprs/P6opaque.c:131:32`, freed by `deserialize_stable src/6model/serialization.c:2537:13` | the same |
| throw: control, the file undamaged, P6int, then width | 0/0, 0/0 | exit 0, no report | the same |
| throw: control, the file undamaged, P6int, then collect | 0/0, 0/0 | exit 0, no report | the same |
| throw: P6int, damage who, then width | 139/139, 139/139 | exit 66: SEGV (READ) in `MVMP6int_get_int src/6model/reprs/P6int.c:99:24` | exit 66: SEGV (READ) in `MVMP6int_get_int src/zig/6model/reprs/p6/int.zig:246:95` |
| throw: P6int, damage who, then collect | 139/139, 139/139 | exit 66: SEGV (READ) in `moar.worklistAdd src/zig/moar.zig:198:9` | the same |
| throw: P6int, damage repr-data, then width | 139/139, 139/139 | exit 66: SEGV (READ) in `MVMP6int_get_int src/6model/reprs/P6int.c:99:24` | exit 66: SEGV (READ) in `MVMP6int_get_int src/zig/6model/reprs/p6/int.zig:246:95` |
| throw: P6int, damage repr-data, then collect | 0/0, 0/0 | exit 0, no report | the same |
| body: an object repossessed again as a mixin | 0/0, 0/0 | exit 0, no report | the same |

What the table says:

- **Reported, 15 rows, the same on both builds and both settings** except for the frame where a row
  faults (the specialiser's log or the interpreter; `P6int.c` or `p6/int.zig`).
- **A row that is silent on the ordinary builds and is a heap overflow**: "a class stubbed in the window
  of a narrow type, then a mixin" (review finding M4 of Task 1). Exit 0 on `kb1-*`; here
  `heap-buffer-overflow`, `WRITE of size 48`, "0 bytes after 32-byte region", `allocate_replaced_body
  P6opaque.c:1334` under `change_type P6opaque.c:1437`, the block from `MVM_calloc` in the same function.
  Until now only a build with the C library's allocator showed it ("malloc(): invalid size (unsorted)",
  exit 134; the register, OB47), and a scratch build that prints the two sizes.
- **Two rows that end with an unrelated error on the ordinary builds** (exit 1, "Cannot find method
  'find_method' on object of type NQPNativeHOW"): "throw: class, damage who / attributes, then
  attributes". Here `heap-use-after-free`, `READ of size 2`, 0 bytes inside a 112-byte region, in
  `get_attribute P6opaque.c:279`, freed by `deserialize_stable serialization.c:2537`, allocated by
  P6opaque's `deserialize_repr_data`: OB38 said in one report.
- **Three rows that are exit 139 on the ordinary builds and get a cause**: "an object of the class is
  read in the window" (OB47: `heap-use-after-free` in P6opaque's `deserialize P6opaque.c:1349` under
  `deserialize_object`, `work_loop`, `MVM_serialization_demand_object`; freed by `deserialize_stable
  serialization.c:2537`), and the two "throw: class, ..., then collect" rows (`heap-use-after-free` in
  P6opaque's `gc_mark P6opaque.c:131`, called from the Zig collector's `processWorklist
  collect.zig:557`).
- **Nine rows are a segmentation fault here as there**, with a stack instead of a bare exit 139: the
  three `width` rows and `layout` 1 to 4 (`MVM_spesh_log_type log.c:154` with the specialiser,
  `MVM_interp_run interp.c:2873` without), the two `kind` rows that read integers or nums as objects
  (`interp.c:2873`), the P6int rows after a throw (`MVMP6int_get_int`, address 0: the REPR data pointer
  is cleared since Task 1; in the collector `moar.worklistAdd moar.zig:198`, the type check cache of
  OB49).
- **Not reported, and the values are wrong (exit 0)**: `width` 64 to 8/32 ("x=not 1.5 y=not 2.5"); the
  four `kind` rows read as integers ("other values"); `layout` 4 to 1 ("no such attribute"); the two
  "then typecheck" rows (`istype: 0` for an object and its own class in the `who` row, OB49). These read
  and write memory the process owns, under another layout than it was written with: attributes inside
  the object's body, elements inside the slots block (the program stops comparing at the first wrong
  element, so it never reads past the block), a cache pointer that is null with a length left. No
  address is invalid, so there is nothing for the instrument to see. **[read]** from the outputs and from
  `kb-repossession-proposal.md` section 3; no run tells it apart from a miss.
- **Not reported, and it is an out-of-bounds read**: "body: an object repossessed again as a mixin"
  (OB52, row 6). `allocate_replaced_body` copies 56 bytes from the object's 24-byte body. The body is
  inside the collector's heap (section 4), where 32 bytes past an object are another object or free
  nursery: the instrument is blind there. **[ran]** that nothing is reported; the reason **[read]**.
  This row needs the scratch build's note or a fix to show; AddressSanitizer will not confirm its fix.
- "throw: P6int, damage repr-data, then collect" and "a class stubbed ..., no mixin" end with exit 0 and
  no report, as on the ordinary builds; the proposal says why they are harmless in themselves.

For Task 2 this means: 15 rows have a report that must be gone after the fix; the other rows are judged by
their output as before; row 6 by neither.

### 6.2 OB23 and OB22

`kb-asan-raw/run-other-reproductions.sh` (outputs `other-reproductions/`, one line per run in
`summary.tsv`): the two programs on `kb1-c4`, `kb1-zz` (runner of `/tmp/claude-1000/tune-zig-prefix`) and
on `kba-c4`, `kba-zz` (runner of `kba-zz`). **[ran]**

| entry | `kb1-c4`, `kb1-zz` | `kba-c4` | `kba-zz` |
|---|---|---|---|
| OB23 (`typeobj-bindpos-jit.nqp write`), specialiser on | exit 139 | exit 66: `AddressSanitizer: unknown-crash`, `WRITE of size 9007199254740993`, `__asan_memset` < `zero_slots VMArray.c` < `set_size_internal_with` < `set_size_internal VMArray.c:531` < `MVM_VMArray_bind_pos VMArray.c:614` < `MVM_repr_bind_pos_i reprconv.c:291` < JIT code; "a wild pointer inside of access range of size 0x20000000000001" | exit 66: `AddressSanitizer: SEGV`, WRITE, `memset compiler_rt.zig:657` < `Storage.setSize vmarray/storage.zig:119` < `bindIndex vmarray/elements.zig:170` < `MVM_VMArray_bind_pos vmarray/elements.zig:527` < `MVM_repr_bind_pos_i reprconv.c:291` < JIT code |
| OB23, `MVM_SPESH_DISABLE=1` | exit 0, "bindpos_i requires a concrete object" three times | the same, no report | the same, no report |
| OB22 (`oslice-delegate.nqp`), both settings | exit 1, "MoarVM panic: Memory allocation failed; could not allocate 2251765453946888 bytes" | exit 1: `WARNING: AddressSanitizer failed to allocate 0x7fff800000008 bytes`, then the same panic | the same |

OB23 still reproduces at the tip, and it is the plain picture of what the two prefixes are for: the C
array's `memset` of a wild range is stopped before the first byte and named; the Zig array's is zig's own
`memset`, which runs until it leaves mapped memory. The `kba-c4` report is the one upstream's
AddressSanitizer build gave for this entry (`cfix-open-bugs.md`, OB23). OB22 is not reported before its
panic: the delegate's `slice` reads a P6opaque body as an array body, inside the object, and asks for a
size no allocator has; the request itself is the first thing the runtime sees, and with
`allocator_may_return_null=1` it only warns.

## 7. The suites under the instrument

`kb-asan-raw/run-suites.sh` (log `suites/stages.log`, outputs and verdict lists `suites/`): nqp and Rakudo
are built in plain copies of the checkouts (nqp 0a9a097f8, Rakudo 96e42c25eb, roast 9d4a9873c),
configured `--prefix=<kba-zz>` with `--with-moar=<kba-zz>/bin/moar` and `--with-nqp=<kba-zz>/bin/nqp`,
then `make`, `make test` with `TEST_JOBS=4`, `make install`. Environment of every stage:
`ASAN_OPTIONS=detect_leaks=0:allocator_may_return_null=1:exitcode=66:log_path=<log>/asan/<stage>/report`;
no `LD_PRELOAD`, nothing else. Neither project's sources were edited; a copy's `VERSION` file is given
the checkout's `git describe --tags`, because a copy has no `.git` and Rakudo's `Configure.pl` refuses an
nqp that reports the bare `2026.11` (`suites/first-attempt-rakudo-build.configure.out`). **[ran]**

| stage | library | result | time | reports | verdict list against the base's (`pb-base-raw/suites/`) |
|---|---|---|---|---|---|
| nqp build | `kba-zz` | exit 0 | 47 s | 0 | - |
| nqp `make test` | `kba-zz` | Files=150, Tests=13746, PASS | 17 s | 0 | `cmp` exit 0 |
| nqp install | `kba-zz` | exit 0 | 1 s | 0 | - |
| Rakudo build | `kba-zz` | exit 0 | 474 s | 0 | - |
| Rakudo `make test` | `kba-zz` | Files=600, Tests=11182, FAIL: `t/04-nativecall/02-simple-args.t` tests 17-18 (OB15a) | 1566 s | 0 | `cmp` exit 0 |
| Rakudo install | `kba-zz` | exit 0 | 108 s | 0 | - |
| nqp `make test` | `kba-c4`, mapped into the `kba-zz` trees | Files=150, Tests=13746, PASS | 16 s | 0 | `cmp` exit 0 |
| Rakudo `make test` | `kba-c4`, the same way | Files=600, Tests=11176, FAIL: `02-simple-args.t` (OB15a) and `t/02-rakudo/26-channel-closed-promise-race.t` (exit 66 after 4 of its 10 tests) | 1461 s | 1 | one line differs: that file, `notok` for `ok` |

`kba-c4` was not given an nqp and a Rakudo of its own. Its two rows are `KBA_SWAP_LIBRARY=kba-c4`: the
trees built for `kba-zz`, with `LD_LIBRARY_PATH` at `kba-c4/lib`, so every `moar`, `nqp-m` and `rakudo-m`
of the test run maps the library with the four REPRs in C (the stage's probe prints the library it
mapped: `stages.log`). The bytecode was compiled by the `kba-zz` build; the two libraries read the same
files. **[ran]**

Each suite ran once. The one report (`suites/reports/rakudo-test-kba-c4.report.txt`) is section 8.1. That
the `kba-zz` run has no such report is the luck of one run: repeated on its own, the same file fails on
`kba-zz` nine times in ten (section 8.1).

Memory: the plan's limits were 10G for builds and 24G for suites. On the day the owner's desktop held
about 20 GB of the machine's 32, `MemAvailable` was 9 GB, and there is no swap; `memory-guard.sh` lowered
every stage's limit to 7 GiB while it ran and would have killed a stage under 1.5 GB available. It never
had to: the largest use it logged was 4.25 GiB (Rakudo's tests), the lowest `MemAvailable` 4.9 GB
(`suites/memory-guard.log`, one line a minute).
Four test jobs fit. **[ran]**

Not run under the instrument: the spectest, the full-cleanup stress runs, `make test` with more jobs.

## 8. Findings

Two reports are outside the known open entries. Both are entered in the register, marked as run, and
**neither is fixed**. After them, what was seen that is not a defect of libmoar.

### 8.1 OB56: a segmentation fault in `run_handler` when several threads throw one exception object

**[ran]** Rakudo's `t/02-rakudo/26-channel-closed-promise-race.t`, in the suite with the `kba-c4` library:
exit 66 after test 4 of 10 (`suites/reports/rakudo-test-kba-c4.report.txt`):

    ERROR: AddressSanitizer: SEGV on unknown address 0x000000000012 (... T21)
    The signal is caused by a WRITE memory access.
        #0 run_handler            src/core/exceptions.c:401:39
        #1 MVM_exception_throwobj src/core/exceptions.c:812:5
        #2 MVM_interp_run         src/core/interp.c
        #3 start_thread           src/core/threads.c:101:5

Repeated on its own, one run at a time (`repeat-race-test.sh`, `race-test/runs.tsv`; the output of every
run that failed is kept) **[ran]**:

| build | runs | result |
|---|---|---|
| `kba-c4` | 10 | 10 times exit 66 after test 4, the same report |
| `kba-zz` | 10 | 9 times exit 66 after test 4, the same report; once exit 0, 10 of 10 |
| `kb1-c4` (ordinary) | 10 | 10 times exit 0, 10 of 10 |
| `kb1-zz` (ordinary) | 10 | 10 times exit 0, 10 of 10 |

All 19 reports have the same two top frames. So it is not tied to the four REPRs; the suite's run on
`kba-zz` was the one in ten.

What the report says **[read]**, with the disassembly **[ran]**:

- Line 401 is `extra->caller_info_needed = 1`, in the loop that walks from the exception's `origin` frame
  up the `caller` chain; `caller_info_needed` is at offset 18 (0x12) of `MVMFrameExtra`. The address is
  0x12: `MVM_frame_extra` returned NULL.
- `MVM_frame_extra` (frame.c 1750) is `if (!f->extra) f->extra = MVM_calloc(...); return f->extra;`.
  `MVM_calloc` does not return NULL (it panics). In the instrumented library the function tests
  `f->extra` and loads it again for the return value (`objdump -d` of `kba-c4/lib/libmoar.so`: `cmpq
  $0x0,(%rsi)` ... `mov (%rsi),%rax`). In one thread the two agree. They differ only if another thread
  stores NULL in between; `callstack.c` 614 does that when a frame is left (`returner->extra = NULL`,
  after `MVM_free_at_safepoint`).
- Test 5 of the file is the first where four threads call `receive` on the same failed channels: every
  `receive` throws the exception the channel was failed with, the same object. `origin` is set by the
  first throw only (exceptions.c 807-810), so a later thrower walks the frames of the thread that threw
  first while that thread leaves them.

So: a frame's `extra` (and its `caller`) is written by the frame's own thread without any lock, and
`run_handler` reads and writes it from another thread when an exception object is thrown a second time
there. **Which thread stored the NULL was not shown by a run**; it is the reading above. On the ordinary
builds the test passes 20 times in 20; what the race does there (one load instead of two would turn the
fault into a write into a block that is queued to be freed, or into a lost `calloc`) was not looked at.
The three files are the same as `origin/main`'s (`git diff --stat origin/main -- src/core/exceptions.c
src/core/callstack.c src/core/frame.c`: empty), so this is upstream's C, not the port's. Not run: an
upstream build, a thread sanitizer, the specialiser off.

For the suites this means: under the instrument, that file is a known failing file until OB56 is fixed.

### 8.2 OB57: two of nqp's test files end with a leak report when leak detection is on

Leak detection was off in every run above. One trial with it on **[ran]**: nqp's `make test` on `kba-zz`
with `KBA_ASAN_OPTIONS=detect_leaks=1:allocator_may_return_null=1:exitcode=66` (`KBA_RUN_LABEL=leaks`;
`suites/nqp-test-leaks.out`, `.list`, `suites/reports/nqp-test-leaks.report-*.txt`). Files=150,
Tests=13744, 19 s; 148 files as before, two end with exit 66 and a LeakSanitizer report:

| file | its tests | report |
|---|---|---|
| `t/nqp/102-multidim.t` | all 213 pass, then exit 66 | 192 bytes in 4 blocks: `set_dimensions MultiDimArray.c:700` (from `MVM_repr_set_dimensions` and from `set_elems`), `allocate MultiDimArray.c:62` |
| `t/nativecall/01-basic.t` | 1 of 3, then exit 66 | 11 bytes in 3 blocks: `MVM_nativecall_build nativecall.c:621`, `622`, and `MVM_string_utf8_c8_encode_C_string` from `nativecall.c:571` |

Not triaged. `moar` ends without freeing its heap, and 148 files end without a report, so what the
detector calls lost here is not simply "alive at exit"; whether the blocks belong to objects the collector
freed without their `gc_free`, or were replaced without a free, was not read. The second file ends
after its first test with the report; why the report comes there and not at the end was not looked at.
**[read]**

Is leak detection usable? For nqp's suite, nearly: two files. It was not tried on Rakudo's tests. The
unit tests fail under it for reasons of their own (8.3, item 1). It stays off in the recorded option
set.

### 8.3 Seen, and not defects of libmoar

1. **The unit tests with the runtime's default options** (`zig build test -Dasan=true`, no
   `ASAN_OPTIONS`, at 69e71d642; `unit-test/unit-test-zz-default-asan-options.out`) **[ran]**: three of
   the four libmoar-linked roots fail. Option by option:
   - Leak detection. `gc-test` ends with a LeakSanitizer report of 659,512 bytes in 14 blocks, all from
     one test's own thread context (`orchestrate_test.zig:72`, `registerThread`, in "global_destruction
     waits for the other threads to honour the suspend request"); `hash-str-test` with 208 bytes in 26
     blocks, 24 of them the keys the tests make (`test/keys.zig:13`) and do not free. Four P6int and
     P6num tests fail with "expected 0, found 1 / row 7, zig" (rows 5, 10, 4): they fork a child and
     check its exit status, and the child ends with its own reader block allocated
     (`p6int_test.zig:1703`, `p6num_test.zig:1159`), which the detector reports at the child's exit, 320
     bytes, 26 times (`unit-test/unit-test-zz-leak-reports.txt`; each fork also makes the runtime write
     "Running thread <n> was not suspended. False leaks are possible."). These are blocks of the tests,
     not of the library.
   - `allocator_may_return_null`. One test, "deserialize refuses a size it cannot allocate", expects
     MoarVM's "Memory allocation failed; could not allocate 9223372036854775808 bytes" and gets the
     runtime's `allocation-size-too-big`.
   - Each alone: with `detect_leaks=0` only, that one test fails (`unit-test-zz-only-detect-leaks-0.out`);
     with `allocator_may_return_null=1` only, the four fork tests fail
     (`unit-test-zz-only-allocator-may-return-null.out`).
   - With `ASAN_OPTIONS=detect_leaks=0:allocator_may_return_null=1` the step passes: 107 of 107 steps;
     the four roots 13, 103 (7 skipped), 62 (5 skipped) and 133, the default build's counts
     (`unit-test-zz-with-options.out`; its total is 366 of 378 where the default build's is 311 of 323,
     because the default run took four other roots from the cache and the summary does not count cached
     runs). `zig build test -Dasan=true -Dzig-reprs=false` with the two options: 107 of 107 steps, 311
     of 323, 12 skipped (`unit-test-c4-with-options.out`).
   - A trap: zig keeps a passing test run in its cache and does not look at `ASAN_OPTIONS`. After a run
     that passed, the same step with other options prints the cached result (`gc-test` and
     `hash-str-test` in the `allocator_may_return_null=1`-only run above are that).
2. **gcc's runtime and threads** (section 2, way 2).
3. **A stale system libmoar found through the RUNPATH** (section 3): a hazard of the first form of the
   option, fixed before the commit.

## 9. The register

OB15c: a dated note and the state table's row. The C side is closed: the build exists, it reports known
defects, the suites run under it. What stays open under the same entry is the Zig side: no instrument
watches the Zig code's own loads and stores (AddressSanitizer does not; valgrind does not start).

New: OB56 (section 8.1) and OB57 (section 8.2), each with a summary row, a state row and a section.
Whether either is a bug to fix, and where, is the owner's ruling; nothing was changed for them.

## 10. Valgrind

**[ran]** (`kb-asan-raw/valgrind-start.txt`): valgrind 3.25.1 does not start any program on this machine.

    $ valgrind --error-exitcode=99 /bin/true
    valgrind:  A must-be-redirected function
    valgrind:  whose name matches the pattern:      memcmp
    valgrind:  in an object with soname matching:   ld-linux-x86-64.so.2
    valgrind:  was not found whilst processing
    valgrind:  symbols from the object with soname: ld-linux-x86-64.so.2
    valgrind:
    valgrind:  Possible fixes: (1, short term): install glibc's debuginfo
    valgrind:  package on this machine.  (2, longer term): ask the packagers
    valgrind:  for your Linux distribution to please in future ship a non-
    valgrind:  stripped ld.so (or whatever the dynamic linker .so is called)
    valgrind:  that exports the above-named function using the standard
    valgrind:  calling conventions for this platform.  [...]
    valgrind:  Cannot continue -- exiting now.  Sorry.

    exit: 1

It asks for glibc's debug symbols. The machine's `DEBUGINFOD_URLS` is `https://debuginfod.archlinux.org`.
Valgrind asked it, and so did `debuginfod-find debuginfo <build id>` with an empty cache, for the dynamic
linker (build id `c609e8ec75de304410d3c69f79d96c7bd4d4fdf8`) and for `libc.so.6`
(`d320029ad1a23be2f4bce117fd321cbd23a2014b`): `HTTP/2 404` both times. The installed glibc is
`2.44+r50+g1848099f063e-1`, built 2026-09-27 by Arch's packager; the server evidently no longer has (or
never had) the debug package of that build. `pacman -Si glibc-debug`: "package 'glibc-debug' was not
found" in the configured repositories. Only the two build ids were sent to the server.

What would make it start, both the owner's (root, or a choice of server): the `glibc-debug` package that
matches the installed glibc build put on the machine, or a debuginfod server that has that build. Nothing
was installed and no other server was asked. As the task says, valgrind stops here. The scratch prefix
`kbt-vg` was **not built**: there was nothing to run it under.

The recipe, **written down and not run**:

    sh traces/llm/bench/pb-base-raw/build.sh "kbt-vg -Dmimalloc=false -Dstrip=false"
    valgrind --smc-check=all-non-file --error-exitcode=99 --num-callers=30 \
        <MoarVM>/.superpowers/pb/kbt-vg/bin/moar \
        --libpath=<nqp prefix>/share/nqp/lib <nqp prefix>/share/nqp/lib/nqp.moarvm program.nqp

- `-Dmimalloc=false`: valgrind replaces the C library's `malloc`; mimalloc's own heap would be one block
  to it. `-Dstrip=false` keeps the symbol names (no line numbers: the build has no `-g` without
  `-Dhash-stats` or `-Doptimize=debug`). **[read]**
- `--smc-check=all-non-file`: the JIT writes code into anonymous memory. `MVM_JIT_DISABLE=1` and
  `MVM_SPESH_DISABLE=1` narrow a report down. **[read]**
- For a row of `KB2-repossession`: compile the row's units as `run.sh` does (with the ordinary runner and
  `LD_LIBRARY_PATH` at `kbt-vg/lib`), then start the row's program as above in the work directory, with
  the row's environment. The first candidates are the rows of section 6.1 that AddressSanitizer cannot
  see: "body: an object repossessed again as a mixin" will not show under valgrind either (the collector's
  heap is one block to it too, without the mempool macros that `src/memdebug.h` leaves empty); the Zig
  REPRs' rows on the default build are where valgrind adds something. **[read]**

## 11. Not run

- Valgrind: anything (section 10). `rr`: not touched (the Zen workaround is the owner's).
- `-Dasan` with `-Doptimize=debug` or `safe`, with `-Dlto=false`, with `-Djit=false`, with
  `-Dzig-gc=false` or `-Dzig-impl=false`, with `-Dzig-reprs=<a list>`; `-Dstatic=true` is refused.
- The benchmark executables (`hash-bench`, `uni-bench`) of an AddressSanitizer build: they link the
  runtime, they were not built or run.
- The spectest and the full-cleanup stress runs under the instrument (the campaign's final gate).
- gcc's runtime beyond the unit tests: no suite.
- The other sanitizers (`--ubsan`, `--tsan` of upstream's `Configure.pl` have no counterpart here).
- The Perl build (`Configure.pl --asan`) of the port.
- nqp and Rakudo built against `kba-c4` itself (only their tests, with its library mapped into the trees
  built for `kba-zz`). Each suite once; no repeat.
- For OB56: an upstream build, a thread sanitizer, the specialiser or the JIT off, more than 10 runs a
  build. For OB57: any triage; leak detection on Rakudo's tests.

## 12. Unsure

1. **Clang 22 instrumentation under clang 23's runtime.** The interface version is checked and agrees,
   the unit tests and both suites pass, the reports are sound where they could be compared (OB23 against
   upstream's). A mismatch in something the version number does not cover would show as a false report or
   a missed one; none was seen, and the pair is not one compiler-rt's authors test.
2. **The silent rows of section 6.1.** That they are valid accesses under a wrong layout is from reading
   the programs' output and the proposal, not from a run that could tell it from a miss.
3. **Zero reports in the suites** means the suites do not reach the open defects, with this instrument's
   blind spots (section 4). It does not mean the Zig REPRs are clean.
4. **The `ldrpath` entry** now holds two `-Wl,-rpath` flags under `-Dasan`. nqp's and Rakudo's
   `Configure.pl` handle it (their runners start); any other reader of that key was not looked for.
5. **OB56's cause.** The fault, its place and its rate are run. That the NULL comes from the frame's
   own thread leaving the frame is read from the code and from the two loads in the disassembly; no run
   shows the second thread. And "the suites on `kba-zz` give the ordinary verdict lists" is true of the
   one run: with the race test failing nine times in ten there, a second run would most likely differ
   in that file.
6. **OB57.** Two reports, not triaged; they may be one cause or two, real leaks or blocks the detector
   cannot reach.
7. **Memory.** Four jobs fit in 7 GiB today. The plan's 24G is not available while the desktop is in
   use; a spectest under the instrument will need its job count chosen on the day.

## 13. Files

- MoarVM: 69e71d642 (the option), the docs commit and the pointer commit after it.
- `kb-asan-raw/`: `toolchain-probe.sh`, `toolchain-probe.txt`; `option-refusals.txt`;
  `runner-link-order.txt`; `log-path-check.txt`; `default-build/`; `unit-test/`; `run-suites.sh`,
  `memory-guard.sh`, `suites/` (with `suites/reports/`); `summarise-reports.py`,
  `repossession-reports.tsv`; `run-other-reproductions.sh`, `other-reproductions/`;
  `repeat-race-test.sh`, `race-test/`; `valgrind-start.txt`.
- `ob-repro/KB2-repossession/run.sh` (`KB2_NQP_BIN`), `out-asan/`.
- On disk, not in git: `<MoarVM>/.superpowers/pb/kba-c4`, `kba-zz` (with nqp and Rakudo installed).
