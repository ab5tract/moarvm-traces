# p6 full-cleanup runs at eed2b308b: plain 120 of 120; --stress control 299 of 300 (blocked.nqp run 86, OB13), head 300 of 300

```
p6 full-cleanup record (P6 family plan, Task 5 Step 10)
Date:          2026-12-05 12:15:45-12:19:14 CET (p6-evidence-raw/master.sh, stage cleanup, the last stage; master.log)
MoarVM:        zig-p6-family at eed2b308b; the four prefixes built there (p6-prefixes.md, "Task 5, Step 1")
Prefixes:      control p6-c-base, p6-c-strs: -Dzig-reprs=VMArray (P6int, P6num, P6str in C)
               head    p6-n-base, p6-n-strs: the defaults (all four REPRs in Zig)
               the two -strs prefixes add -Dgc-debug=1 -Dnursery-size=524288
Runner:        nqp of /tmp/claude-1000/tune-zig-prefix (.superpowers/p6/runner), share/nqp/lib
Command:       tools/bench/gc/cleanup.sh --prefix=<P> --runs=20 on the two base prefixes, then --stress --runs=100
               (each inner loop bound x20) on the two stress prefixes, in the order p6-c-base, p6-n-base,
               p6-c-strs, p6-n-strs; each run is systemd-run --user --scope -q -p MemoryMax=8G timeout 60
               <P>/bin/moar --full-cleanup --libpath=<nqp lib> <nqp lib>/nqp.moarvm <program>
Load:          1-minute load before each prefix 1.19, 1.23, 1.30, 1.48 (runs.tsv; cleanup.sh does not wait within
               a prefix). Nothing else ran
Raw:           p6-cleanup-raw/<prefix>.out (the script's per-run table and total), <prefix>.err, runs.tsv (exit,
               load, start, end, total per prefix), failing-p6-c-strs/blocked-86.out (the failing run's output),
               coredumps.txt (coredumpctl info of its core: signal, both threads' stacks)
```

| prefix | programs | running.nqp | blocked.nqp | three.nqp | total | exit |
|---|---|---:|---:|---:|---:|---:|
| `p6-c-base` (control) | plain | 20/20 | 20/20 | 20/20 | 60/60 | 0 |
| `p6-n-base` (head) | plain | 20/20 | 20/20 | 20/20 | 60/60 | 0 |
| `p6-c-strs` (control) | --stress | 100/100 | **99/100** (run 86) | 100/100 | 299/300 | 1 |
| `p6-n-strs` (head) | --stress | 100/100 | 100/100 | 100/100 | 300/300 | 0 |

A run passes when it exits 0 and its last line of output is `main returning`.
The plain runs meet the step's bar (all pass). The master's stage exits 1
because of the one stress failure; it is the only non-zero stage of the run
(`p6-evidence-raw/done`).

## The one failure

`blocked.nqp --stress`, run 86, on the **control** (`p6-c-strs`, the box REPRs
in C): the program prints its last line `main returning`, and the process then
dies of SIGSEGV during `--full-cleanup` (exit 139; the output file ends with
"timeout: the monitored command dumped core"). The core (`coredumps.txt`, PID
3229678, 12:17:13) has two threads:

- the crashing thread, not the main one, at an unmapped address (`n/a + 0x0`),
  called from `MVM_interp_run` (`libmoar.so + 0x7fb860`);
- the main thread in `MVM_disp_program_destroy`, four frames under
  `MVM_gc_global_destruction`, called from `MVM_vm_destroy_instance`.

That is the signature the plan names for OB13 (`cfix-open-bugs.md`): the
application-lifetime thread is still running interpreted code while global
destruction frees what it runs. It is counted here and not chased. It is on
the side that does not have the P6 REPRs in Zig, so it is not a finding
against the port; the head's 300 stress runs all pass.

The VMArray campaign saw the same failure at 2 of 120 and 3 of 120 stress
runs of `blocked.nqp` (`va-cleanup.md`); 1 of 100 and 0 of 100 here are of the
same order. The two sides do not differ by more than chance at these counts
(1 of 100 against 0 of 100).

## What this record rests on

Every count is from the four `.out` files (counted again with `grep -c` after
the run: 20/20/20, 20/20/20, 100/99/100, 100/100/100). The classification is
from one reading of `coredumpctl info` of the one core, whose stacks are named
by the nearest exported symbol because the builds are stripped; the core was
not opened in a debugger.
