# ob-profile: where the C array's push/pop cost comes from (2026-11-24)

Follow-up to ob-fixes.md, "Decisions for the owner" 8 and 9: the C array's push/pop benchmark was 3-7 %
slower after the open-bugs campaign, cause unverified, "code layout" suspected. The owner asked for a profile
of an unstripped build.

```
Before:   282b04734 (the commit vf-c-base was built from)
After:    96a9a1a07 (the commit ob-c was built from; last src commit of the campaign)
Builds:   -Dzig-reprs=false (the C array), four libraries:
          vf-c-base, ob-c             stripped, the ones every earlier benchmark ran
          prof-c-before, prof-c-after -Dstrip=false, built for this (ob-profile-raw/build-unstripped.sh)
Machine:  Ryzen 9 5900X, performance governor, load below 2.0 before every run
Runner:   nqp-m of tune-zig-prefix, MVM_SPESH_BLOCKING=1, LD_LIBRARY_PATH picks the library
Raw:      ob-profile-raw/ (scripts, counter tables, disassembly)
```

## Result

1. **The campaign added work on the path; that part is not layout.** Every push runs exactly 6 more
   instructions and 3 more branches, a pop of an integer 1 more instruction (a jump), a pop of an object 2
   more. The counts are the same on the stripped and the unstripped pair and are reproduced to the instruction
   by reading the disassembly ("The added instructions").
2. **On runs without the slow mode below, that work costs about 2-2.5 % of the push/pop loop's time**
   (+3.8 % and +4.2 % instructions). On the two push10m cases it costs nothing measurable (-0.2 % to -1.9 %
   cycles for +4.4 % and +4.7 % instructions).
3. **The rest of the 3-7 % is a slow mode that the after build enters more often.** A process either runs the
   loop at its build's normal speed or about 5.5 % slower, for the same instruction count. With address
   randomisation off, 64 runs each: the before build was slow in 2 and 1 runs (int, obj), the after build in
   18 and 14. Slow runs have more loads stalled behind an earlier store and fewer loads forwarded from one.
   What puts a process into the slow mode was **not identified** ("The slow mode").

So "code layout is the likely cause" in ob-fixes.md was wrong as the whole explanation: there is a
deterministic part, and the variable part is tied to the after build, not to chance alone.

## The added instructions

`perf stat`, user-space counters, one case per process (`one-case.nqp`: the benchmark's subs unchanged), 15
runs per library and case, start-up (the `none` case) subtracted; medians (stat2/medians.txt). Instructions and
branches repeat to within 0.01 per round between runs.

| case | per | instructions before | after | change | branches before | after | change |
|---|---|---:|---:|---:|---:|---:|---:|
| int.push10m | push | 129.10 | 135.10 | +6.00 (+4.65 %) | 19.61 | 22.62 | +3.00 (+15.3 %) |
| obj.push10m | push | 136.10 | 142.10 | +6.00 (+4.41 %) | 20.62 | 23.62 | +3.00 (+14.6 %) |
| int.pushpop8 | round (8 push, 8 pop) | 1488.1 | 1544.1 | +56.0 (+3.76 %) | 276.2 | 308.2 | +32.0 (+11.6 %) |
| obj.pushpop8 | round | 1536.0 | 1600.0 | +64.0 (+4.17 %) | 284.2 | 316.2 | +32.0 (+11.3 %) |

The stripped pair and the unstripped pair give the same numbers (to 0.03 per round), so the hot path is the
same code in both, although `-Dstrip=false` changes the library (its code section is 11 % larger, 2,647,669
bytes against 2,382,501; not looked into further, the Zig side with debug info is the likely part).

Where they are, counted on the path a push within the storage takes (ob-profile-raw/disasm/, unstripped pair):

| function, path | before | after | change | from |
|---|---|---|---|---|
| MVM_VMArray_push, int64 arm | 40 instr, 5 branches | 42, 7 | +2, +2 | the register kind checked from a table before the growth (981c4a8f2, b87b79815): 7 instructions with the bounds test, against 2 inside the arm; one more argument for the resize; one more jump to the shared exit; 4 fewer saves and restores |
| set_size_internal(_with), growth within the storage | 40, 5 | 44, 6 | +4, +1 | the zero-or-not flag is spilled to the stack, reloaded and tested (963665442); the old window's end is computed and spilled (591f3c20b, eb98fd0ba) |
| pop, int64 arm | | | +1, +1 | an unconditional jump: the object arm got its own block (bb0eda68f), so the shared load no longer falls through to the store |
| pop, object arm | | | +2, +1 | the test for a hole (bb0eda68f) |

8 x 6 + 8 x 1 = 56 and 8 x 6 + 8 x 2 = 64, as measured. pop does not call the resize function (it decrements
elems and tail-calls zero_slots), so it carries none of the resize function's cost.

Per-function sample counts (`perf record -e instructions:u`, record/) are in the raw directory but are not used
for the attribution: without precise sampling the samples skid between neighbouring functions (pop's share
went down although pop gained instructions).

## What it costs in time

Seconds are the case's own wall time, cycles are user-space and less the start-up; after against before.

| measurement | int.push10m | obj.push10m | int.pushpop8 | obj.pushpop8 |
|---|---:|---:|---:|---:|
| stripped pair, the benchmark as before (4 cases per process), 15 runs, seconds (bench-full) | +0.6 % | +2.1 % | +3.0 % | +6.6 % |
| stripped pair, one case per process, 15 runs, seconds (stat2) | -0.9 % | -1.4 % | +1.5 % | +1.5 % |
| the same, cycles | -1.9 % | -1.6 % | +1.0 % | +1.0 % |
| stripped pair, 64 runs, randomisation off, seconds median (sweep) | | | +3.2 % | +2.5 % |
| the same, cycles of the fast runs only | | | +2.2 % | +2.5 % |
| unstripped pair, 4 cases per process, 15 runs, seconds (bench-full) | +0.3 % | -0.3 % | +7.3 % | +1.2 % |
| unstripped pair, one case per process, 15 runs, seconds (stat2) | -0.6 % | -0.4 % | +8.0 % | +1.3 % |

The first row reproduces the campaign's figures (+3.4/+3.6 % and +5.4/+7.1 % in bench-t7 and bench-t7-gap), so
this session measures the same thing. The same instruction increase costs between +1 % and +8 % depending on
the library and on how the case is run, and the larger figure moves from the object case (stripped) to the
integer case (unstripped).

## The slow mode

Branch prediction is not it: no mispredictions, no second-level target-buffer corrections and no decoder
redirects per round, before or after (stat3-branch).

Runs of one library split into two groups. `sweep.sh`: `setarch -R`, the stack moved by 0 to 4032 bytes in
steps of 64 through an environment variable, 64 runs per library and case, cycles per round with the start-up
included (sweep/summary.txt):

| case | library | fast runs | cycles | stalled loads | forwarded loads | slow runs (4 % or more above the library's minimum) | cycles | stalled loads | forwarded loads |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|
| int.pushpop8 | vf-c-base | 62 | 443.6 | 18.9 | 101.8 | 2 | 455.3 | 24.7 | 101.6 |
| int.pushpop8 | ob-c | 46 | 453.4 | 16.7 | 100.5 | 18 | 477.8 | 22.9 | 96.7 |
| obj.pushpop8 | vf-c-base | 63 | 446.3 | 19.8 | 84.4 | 1 | 475.9 | 24.2 | 85.2 |
| obj.pushpop8 | ob-c | 50 | 457.4 | 16.4 | 83.2 | 14 | 483.4 | 20.9 | 78.8 |

(stalled loads: `ls_bad_status2.stli_other`, a load that could not complete because of an older store it could
not be forwarded from; forwarded loads: `ls_stlf`.)

- The fast runs differ by +2.2 % and +2.5 %: the price of the added instructions.
- A slow run costs about 5.5 % more than a fast run of the same library, with 4-6 more stalled loads and
  about 4 fewer forwarded loads per round.
- The after library is slow in 28 % and 22 % of the runs, the before library in 3 % and 2 %.
- The slow runs do not follow the stack offset (no pattern over the 64 positions), and they occur with
  randomisation off, so neither the stack's position within a page nor address randomisation selects them.
- Over the 40 randomised runs of stat4-frontend, cycles and stalled loads correlate at 0.81.

Not identified: what makes one process slow and the next one fast, and which load is the stalled one. The
after code has two candidates by reading, both in the resize function and both new: the flag stored to the
stack and read back as a byte, and the old window's end stored to the stack. Neither was tested.

This explains the earlier observations in ob-fixes.md: the two groups of runs seen in bench-t7-gap (eleven
from 0.808 to 0.833, four from 0.863 to 0.880), and medians of 15 that moved by several percent between
sessions and between builds with no source change on the path: a median lands in the slow group when more
than half of the runs do.

## What could be taken back (not done, not tried)

- The 4 instructions and the two stack stores in the resize function, if push gets a resize of its own
  without the flag (a second copy of the fast path, or the fast path inlined into push). This is also the
  only test of the two candidates for the stalled load that needs no new tool.
- 1-2 of push's 2: the bounds test before the table and the second one before the store are the same test.
- pop's object test is the fix itself (a hole pops as VMNull). pop's integer jump is the compiler's block
  placement.

## Not verified

- The slow mode's trigger and the stalled load's identity (above).
- The Zig array was not profiled; it was faster than before the campaign on all four cases (ob-fixes.md).
- One machine, one processor model. The instruction counts carry over to other x86-64 builds by this
  compiler; the cycle figures and the slow mode may not.
- The per-function sample counts are not exact (skid); the attribution rests on the totals and the
  disassembly, which agree.

## Files

```
ob-profile-raw/build-unstripped.sh   the two unstripped builds; build/builds.tsv, build/*.out
ob-profile-raw/one-case.nqp          one case of vmarray-push-bench.nqp per process, or the start-up alone
ob-profile-raw/stat.sh               perf stat per case and library; stat-medians.py summarises
ob-profile-raw/stat1, stat2          instructions, cycles, branches, mispredictions: 5 and 15 runs
ob-profile-raw/stat3-branch          branch predictor counters, 5 runs
ob-profile-raw/stat4-frontend        store forwarding and front-end counters, 5 runs
ob-profile-raw/sweep.sh, sweep/      the 64-position stack sweep; sweep-summary.py, sweep/summary.txt
ob-profile-raw/bench-full            ob-repro/run-bench.sh -n 15 on the four libraries
ob-profile-raw/disasm                push, pop and the resize function, before and after
ob-profile-raw/record                per-function instruction samples (approximate)
Prefixes kept: /tmp/claude-1000/prof-c-before, prof-c-after (and their -src copies)
```
