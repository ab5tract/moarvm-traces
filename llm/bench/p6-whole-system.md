# p6 whole-system check at eed2b308b: an nqp build's 45 .moarvm files, byte-identical under the C box REPRs twice and under the Zig ones

```
p6 whole-system record (P6 family plan, Task 5 Step 3; spec 7 item 3)
Date:          2026-12-05 08:57:01-08:57:56 CET (p6-evidence-raw/master.sh, stage whole-system; master.log)
MoarVM:        libmoar of zig-p6-family eed2b308b on both sides: p6-c-base (-Dzig-reprs=VMArray: P6int, P6num and
               P6str in C) and p6-n-base (the defaults: all four REPRs in Zig), built there (p6-prefixes.md)
nqp:           the checkout at 0a9a097f8 (zig-hash-strategies), `git status --short` empty
Driver:        p6-whole-system-raw/build-nqp.sh NAME PREFIX WORK_DIR, run as c1 and c2 (p6-c-base) and n1
               (p6-n-base), in that order; p6-whole-system-raw/compare.sh WORK_DIR A B for the three pairs
Raw:           p6-whole-system-raw/{c1,c2,n1}/ (info.txt: prefix, libmoar SHA-256 of source and copy, moar
               --version, nqp commit, make start/end and load; probe.txt; configure.log; make.log; sha256.txt of
               every .moarvm), cmp-c1-c2.txt, cmp-c1-n1.txt, cmp-c2-n1.txt (one line per file), driver.log.
               In the copies the work directory's path is written `<work>`
```

## Verdict

| Pair | Same | Differ | In one only | Result |
|---|---:|---:|---:|---|
| c1 against c2 (the control twice) | 45 | 0 | 0 | **the control repeats byte for byte**, so the check counts |
| c1 against n1 (control against head) | 45 | 0 | 0 | pass |
| c2 against n1 | 45 | 0 | 0 | pass |

The nqp compiler built by a moar with the Zig P6int, P6num and P6str is, file for file and byte for byte, the
one built by a moar with the C ones: its own bytecode and every serialized object in it, which is where the
REPR data of every native type (`bits`, `is_unsigned`) and every boxed constant of the compiler is written.

## How each build was made

The method of `va-whole-system.md`. One build at a time, at the same two paths, so that nothing that embeds a
path can differ between builds; `WORK_DIR` is a directory of the session's scratch space, outside every git
repository:

1. `WORK_DIR/moar`: a `cp -a` copy of the side's prefix. The copy's `libmoar.so` has the source's SHA-256
   (`info.txt`: fbf9531a... for `p6-c-base`, e186c0ed... for `p6-n-base`).
2. `WORK_DIR/nqp`: a `cp -a` copy of every top-level entry of the nqp checkout except `MoarVM` and `.git`, so
   no git command can touch the checkout or a remote.
3. In the copy, with `MVM_*`, `NQP_*`, `RAKUDO_*`, `RAKU_*`, `PERL6*`, `RAKULIB` and `LD_LIBRARY_PATH` removed
   from the environment: `perl Configure.pl --backends=moar --with-moar=WORK_DIR/moar/bin/moar
   --prefix=WORK_DIR/moar` ("Found ... moar version 2026.11-437-geed2b308b, which is new enough"), `make
   clean`, then, at a 1-minute load under 2.0, `systemd-run --user --scope -q -p MemoryMax=10G make`: a full
   stage 1 and stage 2 build, no `make install`.
4. Probe: the built `./nqp-m` prints the `libmoar.so` it maps: `WORK_DIR/moar/lib/libmoar.so` in all three
   builds, the copy of that build's side (`probe.txt`).
5. Every `.moarvm` under the copy is kept with its relative path and hashed.

| build | side | make start | load before (1/5/15 min) | make | .moarvm files |
|---|---|---|---|---|---:|
| c1 | `p6-c-base` (C box REPRs) | 08:57:02 | 1.00 2.50 2.90 | exit 0, 17 s | 45 |
| c2 | `p6-c-base` | 08:57:20 | 1.16 2.46 2.88 | exit 0, 17 s | 45 |
| n1 | `p6-n-base` (Zig box REPRs) | 08:57:38 | 1.32 2.41 2.85 | exit 0, 17 s | 45 |

The 45 files: 11 in `gen/moar/stage1`, 11 in `gen/moar/stage2`, 12 at the top (11 copies of the stage 2 files
and `NQPP5QRegex.moarvm`) and the 11 bootstrap files of `src/vm/moar/stage0`, which are inputs. 34 distinct
contents; the three `sha256.txt` files are the same file (`cmp` exit 0).

## What it does and does not show

- The control repeats, so the spec's condition is met: a difference between c and n would have been the
  REPRs'. There is none.
- One repeat of the control and one build of the head. A build takes 17 s; the comparison is exact, not
  statistical, so more builds would add little.
- It is nqp only. Rakudo's CORE setting (which composes the sized native types `int8` to `uint64`, `num32`,
  `num64` and serializes them) was not built three times; the per-case comparison of `p6-serial.nqp`
  (`p6-oracle.md`: identical bytes for types of every width and boxed values, each side reading the other's)
  stands for those. In Rakudo's suite and the spectest both sides also deserialize the one CORE setting that
  the runner's build wrote, and each side writes and reads its own precompiled modules.
- The nqp checkout was not written to: its status was empty before each build (`info.txt`, "status lines 0").
