# p6 boxing benchmark at eed2b308b: the per-kind bar is missed by four kinds, in the run and in the re-run, with the same instruction counts

```
p6 boxing benchmark record (P6 family plan, Task 5 Step 8; Global Constraints, "Gate" and "Boxing benchmark")
Date:          2026-12-05, 10:04:16-13:38 CET
MoarVM:        zig-p6-family at eed2b308b; both prefixes built there (p6-prefixes.md, "Task 5, Step 1")
Sides:         control p6-c-base: -Dzig-reprs=VMArray (P6int, P6num, P6str in C)
               head    p6-n-base: the defaults (all four REPRs in Zig)
Program:       tools/bench/repr/p6-box-bench.nqp, 30 kinds (p6-bench-control.md section 2)
Runner:        .superpowers/p6/runner (nqp-m); the side is chosen by LD_LIBRARY_PATH=<prefix>/lib
Machine:       AMD Ryzen 9 5900X, 32 GB; every run pinned to CPU 1, under systemd-run MemoryMax=10G, one job at a
               time, 1-minute load under 2.0 before every run
Raw:           p6-bench-raw/ (the directories and scripts named in section 1)
```

**Result.** The gate reading of this step **misses**. Without the specialiser the head is slower than the
control by more than the bar in four kinds, in the run and again in the one re-run the plan allows:
`attr_n32_bind` 1.050 and 1.047 (bar 2.00 percent), `attr_n64_bind` 1.024 and 1.045 (bar 2.03 percent),
`attr_s_bind` 1.100 and 1.106 (bar 5.22 percent), `attr_s_read` 1.074 and 1.097 (bar 3.99 percent). The other
26 kinds are within their bars in the run, and 25 of them in the re-run (`attr_u64_bind` is above its bar
there, 1.027 against 2.54 percent; `attr_i8_bind` is below its bar both times, the head faster by 4 percent).

The four kinds execute the same number of instructions on both sides (head/control 1.00001 to 1.00145), so
the head does not do more work in them: the same instructions take more cycles. What that is was looked at
as far as the two builds of record allow (section 6) and is **not established**. By the plan's Step 9 and
the controller's ruling the task stops here for a report: no code was changed, no per-REPR build was made.

## 1. What was run

| What | When | Command | Runs | Load before the runs | Raw |
|---|---|---|---|---|---|
| The run (both settings) | 10:04:16-12:04:06; without the specialiser to 11:19:21, with it after | `p6-bench-driver.sh p6-c-base p6-n-base 7` (a stage of `p6-evidence-raw/master.sh`) | 7 rounds of 5 runs a side per setting: 140 runs, each exit 0 with 30 lines | 1.00-1.27 and 1.00-1.38 | `p6-c-base-p6-n-base/` |
| The one re-run, without the specialiser | 12:19:39-13:34:25 | `SETTINGS=nospesh p6-bench-driver.sh p6-c-base p6-n-base 7`: the whole setting, all 30 kinds in each process as in the run, not only the kinds that missed | 70 runs, each exit 0 with 30 lines | 1.00-1.67 | `p6-c-base-p6-n-base-rerun/` |
| Instruction counts | 12:04:06-12:15:45 | `p6-bench-instructions.sh <dir> p6-c-base p6-n-base 3`: one process per kind under `perf stat -e instructions:u,cycles:u`, and `nqp-m -e ''` as `startup` | 3 runs a side per kind and setting: 372 runs, each exit 0 | 1.01-1.42 | `instructions/` |
| More counters for eight kinds | 13:34:37-13:37:59 | `counters.sh <dir> p6-c-base p6-n-base 5 <kinds>`: one process per kind, without the specialiser, seven events | 5 runs a side per kind: 80 runs, each exit 0 | 0.91-1.10 | `counters/` |
| The box functions' machine code | read, not run | `shape/shape.sh`: `objdump -d` and `readelf -r` of the two stripped libraries | | | `shape/` |

In each directory: the program's lines per run (`.out`), `load.log`, `settings.log` (the arguments, the pin,
the two libraries' checksums), `summary.tsv` (the driver's table), `bar.tsv` (`bar.py` against the control's
run of Task 2, `p6-c-base-p6-c-base/`), `group-spread.tsv` (`group-spread.py`), `driver.out`. `table.py`
prints the two tables below from these files; `rounds.py` made `rounds-both-runs.tsv` and
`rounds-control.tsv`.

Two things ran beside timed runs and are named for that reason. During the first two runs of the re-run
(12:19:39-12:21:13) the core dumps of the day were listed and read with `coredumpctl` for `p6-cleanup.md`
and `p6-spectest.txt`; during the rest of the re-run records were written (an editor's worth of work, no
build, no test). While the counters' first runs ran, the re-run's files were copied and summarised. All of
it on other CPUs than the pinned one; the round medians of the re-run's first round do not stand out from
its other six.

## 2. The bar

Per kind, without the specialiser: head/control (the ratio of the two sides' medians of round medians)
outside the larger of the control's spread and 2 percent, after one re-run, stops the campaign. The
control's spread is the larger of its two sides' spreads in the control against itself
(`p6-bench-control.md`, `p6-c-base-p6-c-base/summary.tsv`); `bar.py` computes the bar and the verdict
(`within`, `above`: the head slower by more than the bar, `below`: faster by more than it). With the
specialiser there is no bar; section 7 reports it.

The control's spread is that of another binary than this task's control. The control against itself is
Task 2's run, on the `p6-c-base` built at 5d2d09091 (library sha256 `c14143a5...`,
`p6-c-base-p6-c-base/settings.log`); the `p6-c-base` the head is compared with here was rebuilt at eed2b308b
(`fbf9531a...`, `p6-c-base-p6-n-base/settings.log`). Both are the control's options on the control's code of
their commit; the bar was not measured again on the second.

## 3. Without the specialiser, per kind

Seconds are the control's median of round medians in the run. "Rounds head above control" counts, over the
14 rounds of the run and the re-run together, the rounds in which the head's median of 5 runs is above the
control's; "sets apart" means that every one of the head's 14 round medians is above every one of the
control's. In the control against itself the same count is between 1 and 5 of 7 for every kind, and no
kind's two sets are apart (`rounds-control.tsv`). The last column is from section 5.

| kind | control s | bar | run: head/control | re-run: head/control | rounds head above control, of 14 | instructions head/control |
|---|---:|---:|---|---|---:|---:|
| `box_i` | 1.9821 | 3.91 % | 0.9901 within | 1.0030 within | 7 | 0.99998 |
| `unbox_i` | 1.9381 | 3.31 % | 0.9930 within | 0.9891 within | 2 | 0.99988 |
| `box_u` | 1.7647 | 3.86 % | 1.0011 within | 0.9828 within | 5 | 1.00000 |
| `unbox_u` | 2.3060 | 3.44 % | 1.0049 within | 0.9995 within | 9 | 1.00000 |
| `box_n` | 2.2165 | 3.69 % | 1.0130 within | 1.0011 within | 12 | 1.00000 |
| `unbox_n` | 1.8571 | 7.24 % | 1.0117 within | 0.9816 within | 3 | 1.00000 |
| `box_s` | 2.2298 | 2.34 % | 1.0067 within | 0.9890 within | 8 | 1.00292 |
| `unbox_s` | 2.0477 | 5.67 % | 1.0031 within | 1.0029 within | 9 | 0.99999 |
| `attr_i8_bind` | 2.3896 | 3.01 % | **0.9582 below** | **0.9613 below** | 0 | 1.00002 |
| `attr_i8_read` | 2.1968 | 5.52 % | 0.9800 within | 0.9936 within | 3 | 1.00000 |
| `attr_i16_bind` | 2.1202 | 3.44 % | 0.9708 within | 0.9959 within | 2 | 1.00001 |
| `attr_i16_read` | 1.9552 | 4.31 % | 0.9916 within | 0.9883 within | 2 | 1.00001 |
| `attr_i32_bind` | 2.3494 | 2.96 % | 0.9969 within | 1.0046 within | 6 | 1.00000 |
| `attr_i32_read` | 2.1715 | 4.52 % | 0.9928 within | 0.9884 within | 3 | 1.00001 |
| `attr_i64_bind` | 2.1176 | 2.00 % | 0.9972 within | 1.0022 within | 5 | 0.99999 |
| `attr_i64_read` | 1.9842 | 6.05 % | 0.9959 within | 0.9890 within | 4 | 1.00002 |
| `attr_u8_bind` | 2.1861 | 3.42 % | 1.0133 within | 1.0217 within | 13 | 1.00009 |
| `attr_u8_read` | 2.1969 | 3.07 % | 1.0162 within | 1.0189 within | 14 | 1.00000 |
| `attr_u16_bind` | 2.1592 | 3.15 % | 1.0232 within | 1.0238 within | 13 | 1.00001 |
| `attr_u16_read` | 2.1788 | 2.00 % | 1.0058 within | 1.0155 within | 10 | 1.00001 |
| `attr_u32_bind` | 1.9846 | 2.77 % | 1.0142 within | 1.0227 within | 12 | 1.00000 |
| `attr_u32_read` | 2.0028 | 2.47 % | 1.0035 within | 1.0146 within | 11 | 1.00003 |
| `attr_u64_bind` | 2.1414 | 2.54 % | 1.0134 within | **1.0270 above** | 13 | 1.00000 |
| `attr_u64_read` | 2.1615 | 2.14 % | 1.0027 within | 1.0096 within | 8 | 1.00000 |
| `attr_n32_bind` | 2.0478 | 2.00 % | **1.0501 above** | **1.0472 above** | 14 (sets apart) | 1.00009 |
| `attr_n32_read` | 1.9824 | 2.00 % | 0.9972 within | 1.0053 within | 9 | 1.00000 |
| `attr_n64_bind` | 2.1952 | 2.03 % | **1.0242 above** | **1.0447 above** | 14 (sets apart) | 1.00007 |
| `attr_n64_read` | 2.0906 | 2.80 % | 0.9935 within | 1.0020 within | 5 | 1.00001 |
| `attr_s_bind` | 2.3189 | 5.22 % | **1.0995 above** | **1.1064 above** | 14 (sets apart) | 1.00145 |
| `attr_s_read` | 2.4368 | 3.99 % | **1.0742 above** | **1.0974 above** | 14 (sets apart) | 1.00001 |

Read as the gate reads it:

- **Above the bar in both readings: four kinds,** `attr_n32_bind`, `attr_n64_bind`, `attr_s_bind`,
  `attr_s_read`. For each, the head's round median is above the control's in 14 rounds of 14 and the two
  sets of round medians do not touch. This is not spread. Per iteration it is 1.9 to 4.9 ns: `attr_s_bind`
  0.231 and 0.243 s over 50,000,000 binds, `attr_s_read` 0.181 and 0.232 s over 50,000,000 reads,
  `attr_n32_bind` 0.103 and 0.096 s over 29,000,000, `attr_n64_bind` 0.053 and 0.096 s over 28,000,000.
- **Above the bar in the re-run only: `attr_u64_bind`,** 1.013 then 1.027 against 2.54 percent.
- **Below the bar in both: `attr_i8_bind`,** 0.958 and 0.961: the head is faster, in 14 rounds of 14.

And beside the gate, because the table shows it: the attribute kinds move by family, each in one direction.
The eight kinds of a signed integer attribute are at 0.958 to 1.005 (the head's round median above the
control's in 0 to 6 rounds of 14); the eight of an unsigned one are at 1.003 to 1.027 (8 to 14 rounds of
14); the binds of a `num` attribute and both kinds of a `str` attribute are the four that miss; the reads
of a `num` attribute are at 0.994 to 1.005 (9 and 5 rounds). The eight box and unbox kinds are within 2
percent of 1 either way, with `box_n` above in 12 rounds and `unbox_i` and `unbox_n` in 2 and 3. None of
this is in the instruction counts.

## 4. The group sums beside the control's spread

A run's value for a group is the sum of its kinds' seconds; the rest as for a kind (`group-spread.py`). The
control's spread is the larger of its two sides' in the control against itself
(`p6-c-base-p6-c-base/group-spread.tsv`; at most 2.59 percent without the specialiser). Evidence, not a
stop rule.

| group (without the specialiser) | control's spread | run: control s, head s, ratio | re-run: control s, head s, ratio | outside the spread |
|---|---:|---|---|---|
| box and unbox (8 kinds) | 1.49 % | 16.320, 16.377, 1.0035 | 16.352, 16.258, 0.9943 | no |
| attribute binds (11) | 2.00 % | 23.878, 24.425, **1.0229** | 23.786, 24.336, **1.0231** | yes, both |
| attribute reads (11) | 2.43 % | 23.379, 23.456, 1.0033 | 23.209, 23.514, 1.0132 | no |
| P6int's kinds (20) | 1.27 % | 42.231, 42.249, 1.0004 | 42.075, 42.184, 1.0026 | no |
| P6num's kinds (6) | 1.75 % | 12.368, 12.579, 1.0171 | 12.332, 12.504, 1.0140 | no (by 0.04 and 0.35 points) |
| P6str's kinds (4) | 2.59 % | 8.975, 9.461, **1.0541** | 8.943, 9.415, **1.0528** | yes, both |
| all 30 | 1.46 % | 63.617, 64.222, 1.0095 | 63.431, 64.172, 1.0117 | no |

With the specialiser (the run only): box and unbox 1.0183 (control's spread 1.23 percent), binds 1.0294
(2.38), reads 1.0136 (4.48), P6int 1.0001 (4.29), P6num **1.0742** (3.90), P6str **1.0869** (1.60), all
1.0178 (3.60).

## 5. Instruction counts

`instructions/counts.tsv` (`counts.py` there; `instructions.tsv` is the driver's own table of the same
counts). Per kind, the whole process, medians of 3 runs a side; the last column of the tables of sections 3
and 7.

- **No kind rises by 2 percent**, or by a third of one percent. Head/control without the specialiser is
  0.99988 to 1.00292, with it 0.99998 to 1.00178; a side's three counts lie within 0.028 percent of each
  other at most.
- The two kinds outside 1 ± 0.0001 on the high side, `box_s` (1.00292, 1.00038) and `attr_s_bind`
  (1.00145, 1.00178), are one more instruction per call of `MVMP6str_set_str`: 100,012,673 more for
  100,000,000 boxes, 52,771,919 more for 50,000,000 binds. `p6-cost.md` section 7 has the two listings
  side by side and what the instruction is.
- `nqp-m -e ''`: 1.00018 and 1.00024, 116 and 155 million instructions, under the spread of the start's
  own three counts (0.05 to 0.15 percent).

The cycle counts of the same runs are in `counts.tsv` too. With three runs a side they spread by up to 16
percent within a side and decide nothing; for the record, the four kinds that miss are at 1.048, 1.028,
1.081 and 1.097 there, and `attr_i8_bind` at 0.923.

## 6. What the miss is, as far as it was looked at

Looked at on the two builds of record only. No build was made, no code changed.

**The same work.** In the four kinds the instruction count is the same to 0.01 percent (0.15 for
`attr_s_bind`, the one instruction above). In the counters run the branches are the same to 0.1 percent
and the mispredicted branches to 0.6 percent, about 7.0 million in a process on either side; so the head
does not mispredict a branch per iteration either (that would be 28 to 50 million more). The counters run
had seven events on a unit that counts five at a time: `perf` counted each for 71 percent of the time (5 of
7) and scaled it (`counters/*.txt`, the fifth field), so its figures are estimates. Its cycles for the eight kinds:
`attr_s_bind` 1.058, `attr_n32_bind` 1.051, `attr_n64_bind` 1.040, `attr_u64_bind` 1.032, `attr_i64_bind`
1.019, `attr_n64_read` 1.015, `attr_s_read` 1.010, `attr_i8_bind` 0.966.

**The same functions.** What these kinds call in the REPRs, read from the two libraries (`shape/`):

| Function | Kinds that call it | Control (C) | Head (Zig) |
|---|---|---|---|
| P6num `set_num` | `attr_n32_bind`, `attr_n64_bind`, `box_n` | at 0x85c410; 8 instructions | at 0x7d6190; the same 8 instructions |
| P6num `get_num` | `attr_n*_read`, `unbox_n` | at 0x85c430 | at 0x7d61b0; the same instructions |
| `MVMP6str_set_str` | `attr_s_bind`, `box_s` | at 0x84f2a0 | at 0x7a5000; one instruction more before the first branch, the rest the same |
| `MVMP6str_get_str` | `attr_s_read`, `unbox_s` | at 0x84f300: `mov (%rcx),%rax; ret` | at 0x7a5060: the same two |
| P6int `set_int`, `get_int`, `set_uint`, `get_uint` | the integer kinds | at 0x85b630, 0x85b660, 0x85b840, 0x85b870 | at 0x7abf60, 0x7abf90, 0x7abf60, 0x7abfc0: the same instructions; `set_uint` is `set_int`'s code at one address |

`attr_s_read` is the plain case: a read of a `str` attribute goes through P6opaque's `get_attribute` (C on
both sides, `src/6model/reprs/P6opaque.c` 300) to a function of two instructions that is the same two on
both sides, the process executes the same number of instructions, and the kind is 7 to 10 percent slower.

**What differs is where things are** (`shape/addresses.txt`, `shape/*-table.txt`). The Zig box functions
are in another part of `.text` than the C ones were: P6str's and P6int's at 0x7a5000 and 0x7abf60, among
the array's Zig code, and P6num's at 0x7d6190, against 0x84f2a0, 0x85b630 and 0x85c410 in the control,
where P6str's are directly before P6opaque's (0x84f810). Their tables are at other addresses in
`.data.rel.ro` (P6num's 0x9bfbf8 against 0x9cd160). And the code between has moved: the six functions
sampled from 0x7d6900 to 0x8485c0, the interpreter among them, by 0x1d80 bytes (`MVM_interp_run` 0x7e19a0
and 0x7e3720: the same offset in a 64-byte line, another offset in a page), `MVM_gc_write_barrier_hit` by
0x14b0, P6opaque's by 0x1810, the array's by 0x7de0. The counters show more
instruction-cache misses in the head for all eight kinds, the slower and the faster alike (1.24 to 1.30:
about 1.38 against 1.75 million in a process), and a few thousand instruction-TLB misses on either side;
at these numbers neither accounts for half a billion cycles. The stalled front-end cycles are 0.59 to
1.69 of the control's and follow no pattern in five runs.

**It is not the same in every process.** In the counters run, one process per kind, the head's five
`attr_n32_bind` runs are 2.155, 2.274, 2.272, 2.274 and 2.096 s against the control's 2.156 to 2.173, and
its five `attr_s_read` runs 2.591, 2.389, 2.621, 2.319 and 2.410 s against the control's 2.316 to 2.471:
some head processes are as fast as the control's and some are 5 to 10 percent slower, with the same
instruction count in each. A cost that a process either has or has not, at equal work, is what Task 2
found on the control alone (`p6-bench-control.md` section 4: counts equal to 0.02 percent, cycles 7 percent
apart from process to process, not removed by turning address randomisation off, cause not found). What is
new here is that it takes a side: in the driver's runs, 30 kinds to a process, the head's round median is
the slower one for these four kinds in every one of 14 rounds, and for `attr_i8_bind` the control's is.

**Not established:**

- which mechanism it is (the listing above rules out more work, more branches and more mispredictions, and
  nothing else);
- whether it belongs to where the Zig REPRs' code and tables are placed, which a build could change and a
  per-REPR build would show, or is what any change of the library's layout does to these kinds. The control's
  own spread says that a kind moves by 2 to 7 percent between rounds of one build; it does not say how far
  it moves between two layouts of the same code, and no such pair was built;
- which REPR. The signed and unsigned integer kinds move in opposite directions, and in the head they call
  the same code for a bind.

What would decide it, none of it done: the benchmark on per-REPR builds (`-Dzig-reprs=VMArray,P6num` and
so on; `p6-i-base`, with P6int alone in Zig, exists at Task 3's commit) and the comparison of unstripped
builds that Step 9 names; a control with the C REPRs and a changed layout, to measure what layout alone
does; `perf record` on unstripped builds to see which instructions the cycles are charged to.

**Looked at since (ruling R16, the same day): `p6-bench-hunt.md`.** Builds answer the three questions above
as far as this: a change of layout alone, with the C REPRs, produces a miss of this size on the same four
kinds, and a layout of the head exists that misses on no kind; so the miss is no evidence against the
REPRs. **And `p6-bench-layouts.md` (ruling R19):** the same comparison over eight layouts of each code. The
head's code over the control's on the four kinds together reads 0.995 without the specialiser (95 percent
interval 0.958 to 1.031) and 0.990 with it (0.953 to 1.026); every kind's interval includes 1, 0.075 to
0.098 wide, so a difference of a few percent per kind in either direction is not excluded. The verdict of
this record is not changed by either: the bar is per kind on the two builds of record.

**How much it is in a whole program.** The spectest, which the specialiser runs hot, reads 0.978 for the
head (`p6-spectest.txt`). The crc-getter reads 1.004 and 1.007, inside the control's range, with the head's
round median above the control's in 12 rounds of 14 (`p6-crc-ab.md`): a difference of about half a percent
in the same direction as this one, there too without a cause looked for.

## 7. With the specialiser (reported; no bar)

From the run (7 rounds). The control's spread is its own, against itself, in Task 2's run; it is given so
that a ratio can be read against it, not as a bar.

| kind | control s | head s | head/control | control's spread (itself, Task 2) | rounds head above control, of 7 | instructions head/control |
|---|---:|---:|---:|---:|---:|---:|
| `box_i` | 1.3026 | 1.3255 | 1.0176 | 1.12 % | 7 (sets apart) | 1.00000 |
| `unbox_i` | 1.4396 | 1.5029 | 1.0440 | 4.25 % | 7 (sets apart) | 1.00001 |
| `box_u` | 1.3938 | 1.3996 | 1.0042 | 1.99 % | 4 | 0.99999 |
| `unbox_u` | 1.4629 | 1.5004 | 1.0256 | 2.34 % | 5 | 0.99999 |
| `box_n` | 1.1769 | 1.1955 | 1.0158 | 0.77 % | 7 (sets apart) | 1.00000 |
| `unbox_n` | 0.4226 | 0.4220 | 0.9986 | 0.33 % | 2 | 1.00004 |
| `box_s` | 1.0458 | 1.0631 | 1.0165 | 4.02 % | 7 (sets apart) | 1.00038 |
| `unbox_s` | 0.4229 | 0.4227 | 0.9995 | 0.78 % | 1 | 1.00000 |
| `attr_i8_bind` | 0.9627 | 0.9088 | 0.9440 | 4.29 % | 0 | 0.99999 |
| `attr_i8_read` | 0.9883 | 0.9742 | 0.9857 | 9.86 % | 3 | 1.00000 |
| `attr_i16_bind` | 0.9948 | 0.9619 | 0.9669 | 8.68 % | 1 | 1.00001 |
| `attr_i16_read` | 0.9681 | 0.9162 | 0.9464 | 8.25 % | 0 | 0.99999 |
| `attr_i32_bind` | 1.3359 | 1.2493 | 0.9352 | 5.24 % | 0 | 0.99999 |
| `attr_i32_read` | 1.2258 | 1.2015 | 0.9802 | 6.73 % | 1 | 1.00001 |
| `attr_i64_bind` | 1.3025 | 1.2719 | 0.9765 | 8.51 % | 2 | 1.00000 |
| `attr_i64_read` | 1.2414 | 1.2173 | 0.9806 | 6.39 % | 0 | 1.00000 |
| `attr_u8_bind` | 1.2050 | 1.2770 | 1.0598 | 6.30 % | 7 | 0.99998 |
| `attr_u8_read` | 1.1749 | 1.2050 | 1.0256 | 8.42 % | 7 | 1.00002 |
| `attr_u16_bind` | 1.4020 | 1.4414 | 1.0281 | 3.57 % | 7 | 0.99999 |
| `attr_u16_read` | 1.3705 | 1.4020 | 1.0230 | 4.27 % | 5 | 1.00001 |
| `attr_u32_bind` | 1.3818 | 1.3998 | 1.0130 | 3.82 % | 5 | 1.00001 |
| `attr_u32_read` | 1.3859 | 1.3610 | 0.9820 | 7.37 % | 1 | 0.99998 |
| `attr_u64_bind` | 1.4887 | 1.4859 | 0.9981 | 6.56 % | 5 | 1.00000 |
| `attr_u64_read` | 1.5300 | 1.4915 | 0.9748 | 15.91 % | 2 | 1.00000 |
| `attr_n32_bind` | 1.5030 | 1.6105 | 1.0715 | 5.55 % | 7 (sets apart) | 1.00000 |
| `attr_n32_read` | 1.5181 | 1.5624 | 1.0292 | 9.46 % | 4 | 1.00001 |
| `attr_n64_bind` | 1.5544 | 1.7361 | 1.1169 | 7.51 % | 7 | 1.00002 |
| `attr_n64_read` | 1.5184 | 1.6569 | 1.0912 | 16.08 % | 7 | 0.99999 |
| `attr_s_bind` | 1.4014 | 1.6367 | 1.1679 | 3.70 % | 7 (sets apart) | 1.00178 |
| `attr_s_read` | 1.4193 | 1.5721 | 1.1077 | 4.67 % | 7 (sets apart) | 1.00000 |

Read against those spreads, the head is above in eight kinds (`box_i`, `unbox_i`, `unbox_u`, `box_n`,
`attr_n32_bind`, `attr_n64_bind`, `attr_s_bind`, `attr_s_read` by the control's spread alone; six of them
by `bar.py`'s rule with its floor of 2 percent, `bar.tsv`) and below in two (`attr_i8_bind`,
`attr_i32_bind`). The picture is the one of section 3 with larger numbers: the same families, the same
directions, the same instruction counts; `attr_s_bind` 1.168 and `attr_n64_bind` 1.117 are the largest. The
plan sets no bar here because the control's spread with the specialiser reaches 16 percent; the four kinds
that miss without it are four of the five highest with it (`attr_n64_read`, 1.091, is the other).

## 8. What this record rests on, and what was not done

Run by this task: the run, the one re-run, the instruction counts, the counters, the listings; every
figure above is from the files named, made by the scripts named. Read, not run: the P6opaque lines that
call the box functions; the addresses and instruction listings of the box functions, from the two stripped
libraries.

Not done: no second re-run (the plan allows one); no per-REPR build and no unstripped build (Step 9, which
waits for a ruling); no run with address randomisation off (Task 2 left it on, for the reason its section 4
gives); no `perf record`; no change to any code. The
counters ran once, five runs a side, with multiplexed events.
