# p6 differentials and collector oracle at eed2b308b: `diff.sh --programs=all` exit 0, identical; oracle 8 of 8

```
p6 differential and oracle record (P6 family plan, Task 5 Step 2; spec 7 items 2, 3 (bytes and cross-read), 4, 5)
Date:          2026-12-05 08:08:01-08:30:54 CET, one stage after the other (p6-evidence-raw/master.sh, stages
               diff-all and oracle; p6-evidence-raw/master.log)
MoarVM:        zig-p6-family at eed2b308b; every prefix built there (p6-prefixes.md, "Task 5, Step 1")
Sides:         control p6-c-base / p6-c-orcl: -Dzig-reprs=VMArray (the array in Zig; P6int, P6num, P6str in C)
               head    p6-n-base / p6-n-orcl: the defaults (all four in Zig)
               -orcl adds -Dgc-debug=1. Prefix paths of equal length within each pair
Runner:        /tmp/claude-1000/tune-zig-prefix (a link to .superpowers/p6/runner); a side is its libmoar.so,
               through LD_LIBRARY_PATH
Raw:           p6-oracle-raw/ (diff-all.log, diff-all-load.log, diff-all-libmoar.log, diff-all-sha256.txt,
               diff-all-stderr.txt; oracle/)
```

## Verdict

| Gate | Reading | Result |
|---|---|---|
| Differential programs, the three P6 programs, the Raku half and the four VMArray programs | every output of the head byte-identical to the control's, with the specialiser and without it; the control repeats itself over three runs, the head too | pass |
| Serialization: bytes and cross-read | `serial` and `p6-serial` print the same hex on both sides, and each side reads the other's blobs as the writer does, in both settings | pass |
| What the specialiser is given | the spesh census of the four P6 programs identical between the sides | pass |
| Collector oracle, group a | 8 of 8 cells exit 0, raw logs byte-identical | pass |

No output differs. Nothing here stops the campaign.

## 1. The differentials

```
Command:       sh tools/bench/repr/diff.sh --programs=all --base=<p6-c-base> --head=<p6-n-base> --out=<root>/diff-all
               (three runs a side of each of the nine programs, with the specialiser and with
               MVM_SPESH_DISABLE=1; then the cross-read of the two serialization programs; then the census)
When:          08:08:01-08:15:07, 426 s; exit 0
Load:          1-minute load before each of the 116 runs: 0.54 to 1.27 (diff-all-load.log)
```

`diff.sh`'s last line (`diff-all.log`):

    diff.sh: identical (3 runs a side; lines: diff-nqp/spesh 11106 diff-nqp/nospesh 11106 diff-raku/spesh 2497
    diff-raku/nospesh 2497 serial/spesh 196 serial/nospesh 196 devirt/spesh 10 devirt/nospesh 10 p6int/spesh 2541
    p6int/nospesh 2541 p6num/spesh 528 p6num/nospesh 528 p6str/spesh 195 p6str/nospesh 195 p6-raku/spesh 956
    p6-raku/nospesh 956 p6-serial/spesh 106 p6-serial/nospesh 106; cross-read identical; spesh census identical,
    lines: p6int 1519 p6num 178 p6str 133 p6-raku 490; the two settings print the same lines)

| Program | What it covers | Lines, each setting |
|---|---|---:|
| `p6int-diff.nqp` | P6int: compose of every width and C type code, the errors, box, unbox and decont at the boundary values, the int cache, attributes of every width | 2,541 |
| `p6num-diff.nqp` | P6num: the same for 32 and 64 bits | 528 |
| `p6str-diff.nqp` | P6str: box, unbox, the null string, the write barriers and the mark through collections | 195 |
| `p6-diff.raku` | the Raku half: native attributes, CStruct members, native calls | 956 |
| `p6-serial.nqp` | types of every width and boxed values serialized; the cross-read | 106 |
| `vmarray-diff.nqp`, `vmarray-diff.raku` | the array, whose native kinds take their element spec from these REPRs (spec 7 item 4) | 11,106 and 2,497 |
| `vmarray-serial.nqp`, `vmarray-devirt.nqp` | the array's serialization and its devirtualised reads | 196 and 10 |

- The 116 standard-error files of the runs are all empty, and no spesh log is left behind
  (`diff-all-stderr.txt`).
- Every side's runners mapped that side's `libmoar.so` (`diff-all-libmoar.log`).
- The checksum of every output, census and cross-read expectation is in `diff-all-sha256.txt`: 148 files in
  30 groups that must each be one content (a program's output in one setting over the two sides and three
  runs; a census over the two sides and three runs; a cross-read, and its expectation, over the two sides).
  Each of the 30 groups has one checksum; there are 16 distinct checksums in all, since most programs print
  the same in both settings and a cross-read equals its expectation. The file equals the one Task 4 recorded
  for the same comparison at 9f4ea3b2c (`p6-num-str-raw/diff-all-sha256.txt`, `cmp` exit 0): the control and
  the head print today what they printed there, byte for byte, in every file.
- The line counts are those of Task 3's and Task 4's runs.
- The exit is 0, not the 3 of the VMArray campaign's last run: the undefined self-splice lines differ between
  the C array and the Zig array, and here both sides have the Zig array.

## 2. The collector's oracle

```
Environment:   MVM_SPESH_DISABLE=1 RAKUDO_NO_PRECOMPILATION=1 MVM_GC_LOG; tier 2 adds MVM_GC_DEBUG_RSS=104857600;
               each cell under systemd-run --user --scope -q -p MemoryMax=10G
Command:       sh traces/llm/bench/p6-oracle-driver.sh <root>/oracle p6-c-orcl p6-n-orcl; per cell
               tools/bench/gc/oracle.sh --base=B --head=H --volume=V [--bad-packages] --tier=T --out=... (three
               logged runs of crc-sequential.raku per side; each side repeatable, then base-1 against head-1)
When:          08:15:07-08:30:54; the driver exited 0
Raw:           p6-oracle-raw/oracle/matrix.tsv (group volume set tier exit seconds load lines raw_cmp),
               <cell>-{base,head}.log (base-1.log and head-1.log of each cell), <cell>.stderr (oracle.sh's
               verdict), oracle-driver.out
```

| group | volume | set | tier | exit | seconds | load before | log lines | raw cmp base-1/head-1 |
|---|---:|---|---:|---:|---:|---:|---:|---|
| a | 10000 | plain | 1 | 0 | 36 | 0.93 | 55 | same |
| a | 10000 | plain | 2 | 0 | 36 | 1.14 | 55 | same |
| a | 10000 | bad | 1 | 0 | 36 | 1.08 | 55 | same |
| a | 10000 | bad | 2 | 0 | 36 | 1.04 | 55 | same |
| a | 100000 | plain | 1 | 0 | 202 | 1.02 | 361 | same |
| a | 100000 | plain | 2 | 0 | 198 | 1.01 | 361 | same |
| a | 100000 | bad | 1 | 0 | 203 | 1.10 | 362 | same |
| a | 100000 | bad | 2 | 0 | 200 | 1.04 | 362 | same |

**8 of 8.** Every cell: `oracle.sh` exit 0 and "identical", each side repeatable over its three runs, and the
raw per-collection logs byte-identical between the sides, the tier-2 fields included. Beyond what the driver
checks, all three runs of each side were compared raw with the other side's run of the same number: 24 pairs,
none differs. With the three box REPRs in Zig the collector makes the collections it makes with them in C:
the same counts, the same promoted bytes, the same frees. P6str's mark is in every one of them (every string
box the program holds goes through it).

Only the two sides of one run are compared. The logs are not those of the base record (`p6-base-raw/oracle/`,
at 41a4d2b3d): another commit of the library, and nothing here rests on the two being alike.

## 3. What was not run

The whole-system check (nqp built with each moar, the `.moarvm` files compared) is `p6-whole-system.md`. The
safe build's differential is `p6-safe.md`.
