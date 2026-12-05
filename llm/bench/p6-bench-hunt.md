# The boxing benchmark's miss: the hunt (ruling R16)

2026-12-05, 13:50 to 18:54 CET for the runs. Diagnostic only: no REPR change, no committed code change; the
working-tree changes made for the diagnostic builds were put back after each build (section 7). The verdict of the gate is
not touched by this record: the benchmark row of the plan's Outcome stays MISS (`p6-bench.md`).

Corrected the same day after the record's review (ruling R19); what changed is listed in section 9. The
question the review left open, how much the REPRs themselves can cost below what a layout moves a kind, has
a record of its own: `p6-bench-layouts.md` (eight layouts a side).

What `p6-bench.md` left open: without the specialiser, four kinds of the boxing benchmark (`attr_n32_bind`,
`attr_n64_bind`, `attr_s_bind`, `attr_s_read`) are 2.4 to 11 percent slower on the head (`p6-n-base`, the three
P6 REPRs in Zig) than on the control (`p6-c-base`, the same commit with the C REPRs), in the run and in the
re-run, while both execute the same number of instructions. This record says what that difference is.

Raw files: `p6-bench-hunt-raw/` (its scripts carry their own descriptions at the top). `runs/<name>/` is one
trial of `modes.py`: one process per run of one kind, without the specialiser, pinned to CPU 1 as the driver
pins, the sides alternating; `runs.tsv` in it has one line per process. `runs-index.tsv` lists every trial with
its times, loads and the lowest value of perf's coverage field.

## 1. What is established, what is not, what was not run

**Established, by runs:**

1. **Layout alone reproduces a miss of this size on these four kinds, and a layout of the head exists that
   misses on nothing.** (The inference from that, not a finding: the miss does not by itself count against
   the three REPRs.) A build of the control's own
   code, C REPRs and all, with its C code from `MVM_intcache_get` on at the head's addresses (`p6-q-base`)
   is above the bar on the same four kinds (1.033, 1.036, 1.055, 1.046; above the control in 7 rounds of 7)
   and on five more. The head itself, not one instruction of the REPRs changed, with 0x30 bytes of padding
   in two places so that the same C code is back on the control's place within its 64-byte lines
   (`p6-r-base`), is above the bar on no kind; the four read 0.969, 0.961, 0.968, 0.993 (section 4).
   That is what these builds show, and it is less than "the REPRs cost nothing": with two builds of the head's code (`p6-n-base`, `p6-r-base`) and three of the
   control's (`p6-c-base`, `p6-p-base`, `p6-q-base`), a
   cost of the REPRs below about 5 percent per kind is neither shown nor excluded here (the last item of
   "Not established"). The bound is in `p6-bench-layouts.md`: over eight layouts a side the head's code
   over the control's reads 0.995 on the four kinds together without the specialiser, with a 95 percent
   interval of 0.958 to 1.031, and each kind's interval includes 1 (0.075 to 0.091 wide).
2. **The gate fails a build that is the control.** Two builds of the control's code that differ from it only
   in layout miss the bar on 9 kinds and on 4 kinds (`p6-q-base`; `p6-p-base`, every function moved by the
   same 0x1d80). The bar is the spread of one file against itself; it does not hold what a change of layout
   does, which is 2 to 5.5 percent on several kinds for the control's code and up to 14 percent for the
   head's (4.3, 4.4, 6).
3. **What the head moved.** The three REPRs' code left the C part in two places and went to the Zig object,
   which is linked before the C files. The interpreter and the C code before `P6str.c` moved by 0x1d80, a multiple of 64;
   the 1,555 exported functions behind it (P6opaque, the specialiser, the strings) moved by 0x1810 or 0x210
   and now start 16 bytes further into their 64-byte lines (4.1).
4. **On the two builds of record the work is the same and the extra cycles are in the front end** (section
   3). Instructions, mispredicted branches, data-cache misses, TLB misses and the dispatch stalls are equal.
   For `attr_s_read` the head has 13.7 more overrides of the first-level branch target buffer per iteration
   against 17 to 20 more cycles; for `attr_n32_bind` it has more cycles with the queue of decoded operations
   empty. Of the 0.169 seconds a process of `attr_s_read` takes longer on the head, 0.163 are in three C
   functions that are the same instructions in both libraries at addresses 0x210 apart (`MVM_string_equal`,
   `MVM_string_substrings_equal_nocheck`, `MVM_spesh_osr_poll_for_result`); `MVMP6str_get_str`, the REPR's
   own function, takes 0.0589 seconds in C and 0.0590 in Zig.
5. **Transparent huge pages are not it**, nor the data TLB: with huge pages off for the process the sides
   differ as before (1.094 and 1.054 on cycles; 3.2).
6. **Neither build has one speed, and the head is in a slow state more often.** Over 200 processes a side:
   `attr_s_read` at 255 cycles per iteration or more in 111 processes of the head and 1 of the control;
   `attr_n32_bind` at 390 or more in 142 of the head and 37 of the control (3.1). The state of a process does
   not depend on address randomisation, on the size of the environment or on huge pages (3.2, 3.5).

**What the placement reading covers.** Everything Stage 2 says is for the setting without the specialiser.
No diagnostic build was run with it, where the four kinds read 1.07 to 1.17 on the builds of record
(`p6-bench.md` 7). `p6-bench-layouts.md` has both settings: with the specialiser, over eight layouts a side,
the four kinds together read 0.990 (0.953 to 1.026).

**Not established:**

- Through which structure of the processor the placement acts. The counters point at branch prediction in
  the front end; that a 16-byte shift within the line changes how branches share predictor entries is a
  reading (section 8), and `p6-p-base` shows that the place within the line is not all of it.
- What puts a process of one build into its fast or its slow state (3.5).
- Why the head reads higher on the two string kinds than `p6-q-base` in the driver (1.10 against 1.05). The
  two differ in the Zig object, in where libuv and the library's `memcmp` are, and in where the data is
  (4.2). `p6-r-base` shows it is not a floor of the head's code. The gap is the driver's: with `attr_s_read`
  alone in a process the two builds are equally slow (4.5).
- Whether, at equal layout, the Zig REPRs are faster or slower than the C ones by less than a layout moves
  a kind. This benchmark cannot say at that size with two builds of the head's code and three of the control's (bounded since, not
  measured below a layout's size, with eight a side: `p6-bench-layouts.md`). The instruction counts of
  `p6-bench.md` are the layout-free measure there is (equal, bar one instruction per `set_str` of P6str),
  and one counter goes with the REPRs and not the layout: 2 to 3.5 more switches between the
  decoded-operation cache and the decoder per iteration of `attr_n32_bind` in both builds with the Zig
  REPRs, one of which is the fastest of the five (4.5).

**Not run:** Stage 3 (the per-REPR heads, the rebuild of `p6-i-base`, the comparison of unstripped builds):
Stage 2 decided the question it was for. The driver with huge pages off: huge pages were ruled out before it.
A counter for the data cache's way predictor: perf offers none on this CPU. The specialiser's setting on the
diagnostic builds. Any build with another function alignment (6).

## 2. What was run

Machine rules as in Task 5: one job at a time, every process and build under `MemoryMax=10G`, the 1-minute
load under 2 before every run and build (waited for by the scripts), CPU 1 for every timed process.

| what | when (CET) | command | runs | load before | raw |
|---|---|---|---|---|---|
| survey | 13:51-13:56 | `modes.py <dir> <kind> 24 <cycles, instructions, page-faults, three data-TLB events> --smaps`, per kind | 24 processes a side per kind, all exit 0 | 0.16-1.20 | `runs/a-s-read`, `runs/a-n32-bind` (and `runs/smoke`, 1 a side, the script's test) |
| huge pages off | 13:56-14:00 | `stage1-groups.sh <dir> thp-off` | 24 a side per kind, all exit 0 | 0.67-1.18 | `runs/thp-off-*` |
| a counter group of six hardware events | 14:00-14:02 | the first form of `stage1-groups.sh` | stopped by PID after 37 processes: coverage 83.00 | 1.04-1.17 | `runs/mux-storeload-attr_s_read` |
| counter groups and profiles | 14:02-14:25 | `stage1-groups.sh <dir> groups-attr_s_read record-attr_s_read record-attr_n32_bind groups-attr_n32_bind` | 8 groups of 16 a side per kind; `perf record` 8 a side per kind; all exit 0, coverage 100.00 | 0.61-1.45 | `runs/g-*`, `runs/record-*` |
| address trials | 14:25-14:34 | `stage1-addresses.sh <dir>` | 3 trials of 16 a side per kind, all exit 0 | 1.03-1.76 | `runs/noaslr-*`, `runs/pad1000-*`, `runs/pad3000-*` |
| eight builds | 14:34-14:41, 16:09-16:10 | `stage2-build.sh` (4.2) | each exit 0, 34 to 45 s | 0.58-1.41 | `builds-rows.tsv`, `build-<prefix>.out`, `first-attempt/` |
| four builds, the two kinds alone | 14:41-14:45 | `modes.py` with `--sides=` the control, the head, `p6-q-base`, `p6-p-base` | 10 a build per kind, all exit 0 | 0.56-1.16 | `runs/preview-*` |
| differentials | 14:46-14:54, 16:11-16:15 | `stage2-run.sh diff <prefix>`: `diff.sh --programs=p6` against `p6-c-base` | `p6-p-base`, `p6-q-base`, `p6-r-base`: exit 0 (234, 235, 233 s) | | `diff-<prefix>.log`, `stage2-run.log` |
| driver, `p6-q-base` | 14:53:55-16:09:14 | `stage2-run.sh bench p6-q-base` | 7 rounds of 5 a side, exit 0, 4,519 s | 1.00-1.20 | `p6-c-base-p6-q-base/` |
| driver, `p6-r-base` | 16:14:54-17:28:47 | `stage2-run.sh bench p6-r-base` | the same, exit 0, 4,433 s | 1.00-1.64 | `p6-c-base-p6-r-base/` |
| driver, `p6-p-base` | 17:28:47-18:43:48 | `stage2-run.sh bench p6-p-base` | the same, exit 0, 4,501 s | 1.01-1.58 | `p6-c-base-p6-p-base/` |
| five builds, the two kinds alone | 18:44-18:54 | `stage2-counters.sh <dir>` | 2 groups of 12 a build per kind, all exit 0, coverage 100.00 | 0.89-1.29 | `runs/five-*` |

About five hours of machine time of the six the ruling allowed. `runs-index.tsv` has one line per trial of
`modes.py` (36 trials, 1,287 processes; none exited other than 0).

## 3. Stage 1: the mechanism, on the two builds of record

### 3.1 The processes of one build are not alike, and the head's sit higher

Each process runs one kind; its cycles divided by the kind's iterations is "cycles per iteration" below
(`attr_s_read` 50,000,000 iterations, `attr_n32_bind` 29,000,000). Over 200 processes a side (the survey, the
eight counter groups, the trial without address randomisation and the two with a larger environment, which
3.5 shows to be no different; `histogram-attr_s_read.tsv`, `histogram-attr_n32_bind.tsv`):

| | control | head | head / control |
|---|---:|---:|---:|
| `attr_s_read`, median cycles per iteration | 239.6 | 256.8 | 1.072 |
| lowest, highest | 205.8, 373.5 (one process; the next is below 255) | 227.2, 274.2 | |
| processes at 255 or more | 1 of 200 | 111 of 200 | |
| processes below 250 | 189 of 200 | 67 of 200 | |
| `attr_n32_bind`, median cycles per iteration | 381.0 | 395.0 | 1.037 |
| lowest, highest | 350.8, 403.4 | 350.4, 404.2 | |
| processes at 390 or more | 37 of 200 | 142 of 200 | |
| processes below 385 | 129 of 200 | 37 of 200 | |

The instructions per iteration are the same in every process of both sides (756.93 for `attr_s_read`, 1,183.25
for `attr_n32_bind`; the trials' medians differ by at most 0.02: `runs.tsv` of each).

So neither build has one speed. For `attr_s_read` the control's processes lie in one lump around 240 cycles per
iteration; the head's lie in two: a third of them where the control's are (below 250) and more than half in a
range the control does not reach (255 to 275). For `attr_n32_bind` both sides range over the same 350 to 404,
and the head is in the upper part (390 or more) in 71 percent of its processes against the control's 18.5
percent. The head is therefore not "always slower": it is in a slow state more often, and for `attr_s_read` in
a slow state the control does not have.

### 3.2 Transparent huge pages are not it

The hypothesis to test first. The system has huge pages on for every mapping (`enabled` `[always]`, `defrag`
`[madvise]`; read, not changed). `thp.tsv`:

| trial | side | AnonHugePages, kB: lowest, median, highest | page faults: lowest, median, highest | rank correlation of AnonHugePages with cycles |
|---|---|---|---|---:|
| survey, `attr_s_read` | control | 47,104 / 49,152 / 51,200 | 1,638 / 2,150 / 2,665 | -0.06 |
| | head | 43,008 / 47,104 / 53,248 | 1,129 / 2,661 / 3,687 | 0.11 |
| survey, `attr_n32_bind` | control | 26,624 / 32,768 / 36,864 | 1,117 / 2,144 / 3,681 | 0.31 |
| | head | 26,624 / 32,768 / 36,864 | 1,121 / 2,145 / 3,680 | -0.29 |
| huge pages off, `attr_s_read` | both | 0 in all 48 | 14,211 to 14,326 | |
| huge pages off, `attr_n32_bind` | both | 0 in all 48 | 10,121 to 10,232 | |

The amount of memory in huge pages differs from process to process, on both sides alike, and does not go with
a process's time. With huge pages turned off for the process (`prctl(PR_SET_THP_DISABLE, 1)` before the exec;
`THP_enabled: 0` in all 96 `status` files, `AnonHugePages` 0 in all 96) the difference between the sides is
still there, and so is the spread within each side (24 processes a side; `runs/thp-off-*`):

| kind, huge pages off | control: median cycles per iteration (lowest to highest) | head | head / control |
|---|---|---|---:|
| `attr_s_read` | 236.3 (212 to 253) | 258.5 (236 to 269) | 1.094 |
| `attr_n32_bind` | 376.3 (353 to 391) | 396.5 (357 to 405) | 1.054 |

The ruling's follow-up for the case that huge pages are it (the driver's setting with huge pages off) was
therefore not run.

The data TLB is not it either. Per iteration, in the survey: 0.018 first-level data-TLB misses, 0.008
second-level misses and 0.013 page walks for `attr_s_read`, 0.029, 0.013 and 0.022 for `attr_n32_bind`, the
same on both sides to the third decimal (`ls_l1_d_tlb_miss.all`, `l2_dtlb_misses`, `ls_tablewalker.dside`;
`runs/a-s-read`, `runs/a-n32-bind`).

### 3.3 The counters: equal work, more front-end cycles

Eight groups per kind, 16 processes a side per group. Each group is cycles, instructions and three more
hardware events: five at once is what this machine counts without multiplexing (the survey's five hardware
events read 100.00 in perf's coverage field, and a first group with six read 83.00, was stopped and is kept
only as `runs/mux-storeload-attr_s_read`). Every process of every group below reads 100.00
(`runs-index.tsv`). The event names are perf's for this CPU (Ryzen 9 5900X, Zen 3; perf 7.3.4), each with
`:u`; what perf says each counts is in `perf-list-events.txt`. perf offers no event for the first-level data
cache's way predictor on this CPU, so that one item of the ruling's list was not counted.

Counts per iteration, medians over a group's 16 processes; "rho, head" is the rank correlation of the event
with cycles among the head's 16 processes of that group (`groups-attr_s_read.tsv`, `groups-attr_n32_bind.tsv`,
which also have the control's; the table is `counters-table.md`):

| event | `attr_s_read`: control | head | head - control | rho, head | `attr_n32_bind`: control | head | head - control | rho, head |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| cycles:u (median of the 8 groups) | 239.3 | 258.9 | +19.6 |  | 381.3 | 394.4 | +13.1 |  |
| `ex_ret_brn_misp` | 0.14 | 0.14 | +0.0002 | -0.02 | 0.25 | 0.24 | -0.0034 | 0.05 |
| `bp_l2_btb_correct` | 0.32 | 0.34 | +0.02 | 0.37 | 0.54 | 0.58 | +0.04 | 0.05 |
| `bp_l1_btb_correct` | 125.3 | 139.0 | +13.7 | 0.80 | 215.3 | 208.5 | -6.7 | 0.23 |
| `L1-dcache-load-misses` | 0.52 | 0.53 | +0.0046 | -0.64 | 0.86 | 0.88 | +0.01 | 0.32 |
| `ls_dmnd_fills_from_sys.lcl_l2` | 0.42 | 0.43 | +0.01 | -0.54 | 0.70 | 0.72 | +0.02 | 0.36 |
| `ls_dmnd_fills_from_sys.int_cache` | 0.0780 | 0.0735 | -0.0045 | -0.59 | 0.13 | 0.13 | -0.0016 | 0.38 |
| `ic_fetch_stall.ic_stall_any` | 63.6 | 65.5 | +1.9 | 0.59 | 92.0 | 93.4 | +1.4 | 0.76 |
| `ic_oc_mode_switch.ic_oc_mode_switch` | 0.58 | 0.64 | +0.06 | 0.35 | 0.97 | 4.42 | +3.4 | 0.69 |
| `de_dis_uop_queue_empty_di0` | 8.53 | 10.7 | +2.2 | 0.53 | 15.8 | 25.0 | +9.3 | 0.70 |
| `bp_dyn_ind_pred` | 12.8 | 13.8 | +1.0 | 0.82 | 21.2 | 21.3 | +0.08 | 0.58 |
| `ex_ret_brn_ind_misp` | 0.12 | 0.12 | +0.0003 | 0.19 | 0.21 | 0.21 | -0.0013 | -0.12 |
| `bp_de_redirect` | 0.0032 | 0.0034 | +0.0002 | -0.38 | 0.0057 | 0.0058 | +0.0001 | 0.15 |
| `bp_l1_tlb_miss_l2_tlb_hit` | 0.0292 | 0.0276 | -0.0016 | 0.02 | 0.0494 | 0.0447 | -0.0047 | 0.39 |
| `bp_l1_tlb_miss_l2_tlb_miss` | 0.0001 | 0.0001 | +0.0000 | 0.09 | 0.0001 | 0.0001 | +0.0000 | 0.25 |
| `ic_tag_hit_miss.instruction_cache_miss` | 0.61 | 0.70 | +0.09 | 0.38 | 1.05 | 1.20 | +0.14 | -0.05 |
| `de_dis_dispatch_token_stalls1.int_phy_reg_file_rsrc_stall` | 0.0005 | 0.0005 | +0.0000 | 0.04 | 0.0006 | 0.0007 | +0.0001 | 0.13 |
| `ic_oc_mode_switch.oc_ic_mode_switch` | 0.56 | 0.62 | +0.07 | -0.48 | 0.94 | 4.38 | +3.4 | 0.71 |
| `ls_dmnd_fills_from_sys.mem_io_local` | 0.0018 | 0.0019 | +0.0001 | -0.19 | 0.0016 | 0.0016 | +0.0000 | 0.26 |
| `de_dis_dispatch_token_stalls1.load_queue_rsrc_stall` | 0.38 | 0.34 | -0.04 | -0.37 | 0.64 | 0.64 | +0.01 | -0.08 |
| `de_dis_dispatch_token_stalls1.store_queue_rsrc_stall` | 0.0772 | 0.0723 | -0.0049 | -0.14 | 0.0907 | 0.0956 | +0.0049 | -0.12 |
| `de_dis_dispatch_token_stalls2.retire_token_stall` | 0.30 | 0.32 | +0.02 | -0.44 | 0.39 | 0.37 | -0.02 | -0.08 |
| `ls_stlf` | 2.02 | 2.01 | -0.02 | -0.14 | 4.93 | 6.80 | +1.9 | 0.64 |
| `ls_bad_status2.stli_other` | 3.48 | 2.59 | -0.89 | 0.19 | 4.52 | 4.44 | -0.08 | 0.15 |
| `ls_misal_loads.ma64` | 0.0236 | 0.0244 | +0.0008 | -0.32 | 0.0752 | 0.0410 | -0.03 | 0.38 |

What the groups say:

- **The work is the same.** Instructions are equal (3.1). Mispredicted branches (`ex_ret_brn_misp`, and the
  indirect ones), first-level data-cache misses, fills from the second level and from further out, the
  instruction TLB and the dispatch stalls on the load queue, the store queue and the register file are the
  same on both sides to within a few percent of small numbers, and none of them rises with a process's cycles
  in both kinds (the rho columns).
- **`attr_s_read`: the head's extra cycles are counted in the front end.** The head has 13.7 more
  `bp_l1_btb_correct` per iteration (125.3 to 139.0) against 17 to 20 more cycles; perf describes the event as
  "L1 Branch Prediction Overrides Existing Prediction (speculative)": the first-level branch target buffer
  correcting a faster, earlier prediction, which costs the front end a cycle each time. It is also the event
  that goes with the cycles among the head's own processes (rho 0.80), together with the predictions made by
  the indirect-branch predictor (`bp_dyn_ind_pred`, 12.8 to 13.8, rho 0.82). The cycles in which the queue of
  decoded operations was empty (`de_dis_uop_queue_empty_di0`) rise from 8.5 to 10.7.
- **`attr_n32_bind`: a different front-end signature.** Here the head has fewer `bp_l1_btb_correct` (215.3 to
  208.5) and 3.4 more switches per iteration between the decoded-operation cache and the decoder, in each
  direction (`ic_oc_mode_switch.*`, 0.97 to 4.42 and 0.94 to 4.38), and 9.3 more cycles with the queue of
  decoded operations empty (15.8 to 25.0) against 13 to 16 more cycles. It also forwards 1.9 more stores to
  loads per iteration (`ls_stlf`, 4.93 to 6.80). The five builds of 4.5 sort these two: the forwarding count
  moves with the layout (it is highest in a build that has the C REPRs), and the switches are there in both
  builds that have the Zig REPRs and in none that has the C ones.
- **Store-to-load interlocks are not it.** `ls_bad_status2.stli_other` is lower on the head for `attr_s_read`
  (3.48 to 2.59) and equal for `attr_n32_bind`; loads that cross a cache line (`ls_misal_loads.ma64`) are
  rare and not higher.

### 3.4 Where the cycles go: into C functions that are the same instructions at other addresses

`perf record -e cycles:u`, 8 processes a side per kind (`runs/record-*`; per address in
`<side>-<run>.samples.tsv`; `profile-attr_s_read.tsv`, `profile-attr_n32_bind.tsv`). The libraries are
stripped, so a sample is charged to the nearest exported symbol below it; a row can therefore include the
static functions that follow the symbol. Seconds per process (samples / 4,000), mean of the 8:

| `attr_s_read` | control | head | head - control |
|---|---:|---:|---:|
| the kind's own timer (`runs.tsv`, the seconds the program prints for the kind; not the whole process) | 2.269 | 2.438 | +0.169 |
| `MVM_string_equal` | 0.584 | 0.669 | +0.085 |
| `MVM_string_substrings_equal_nocheck` | 0.210 | 0.271 | +0.060 |
| `MVM_spesh_osr_poll_for_result` | 0.127 | 0.145 | +0.018 |
| `MVM_interp_run` | 0.904 | 0.915 | +0.011 |
| `MVMP6opaque_initialize` and the static functions after it | 0.417 | 0.423 | +0.005 |
| `MVMP6str_get_str` (the REPR's own function: C in the control, Zig in the head) | 0.0589 | 0.0590 | +0.0001 |

| `attr_n32_bind` | control | head | head - control |
|---|---:|---:|---:|
| the kind's own timer | 2.127 | 2.195 | +0.068 |
| `MVMP6opaque_initialize` and the static functions after it | 0.311 | 0.372 | +0.061 |
| `MVM_spesh_osr_poll_for_result` | 0.072 | 0.099 | +0.028 |
| `MVM_string_substrings_equal_nocheck` | 0.728 | 0.753 | +0.025 |
| `MVM_string_equal` | 0.330 | 0.328 | -0.002 |
| `MVM_interp_run` | 0.613 | 0.583 | -0.030 |
| the byte loop at `uv_exepath`+0xb0 (the library's own `memcmp`, called by the string comparison) | 0.147 | 0.136 | -0.012 |
| `MVMP6num_initialize` and what follows it (the REPR's own code, C or Zig) | 0.0122 | 0.0102 | -0.002 |

For `attr_s_read`, 0.163 of the 0.169 seconds are in three functions of the C library that the port did not
touch: the two string comparisons that P6opaque's lookup of an attribute by name calls, and the poll for
on-stack replacement that the interpreter makes in the benchmark's loop. The REPR's own function takes the
same time in C and in Zig.
For `attr_n32_bind` the extra time is in P6opaque's own code, the same poll and the string comparison, and the
interpreter takes less.

Those three functions are the same instructions in both libraries: their listings differ only in addresses
and in the displacements of `%rip`-relative operands (`listings/`, `listings/compare.sh`,
`listings/compare.txt`: 43, 720 and 177 lines, "same instructions"). What differs is where they are:

| function | control | head | moved by |
|---|---|---|---|
| `MVM_string_equal` | 0x90de10 | 0x90e020 | 0x210 |
| `MVM_string_substrings_equal_nocheck` | 0x906840 | 0x906a50 | 0x210 |
| `MVM_spesh_osr_poll_for_result` | 0x8db120 | 0x8db330 | 0x210 |
| `MVMP6opaque_initialize` | 0x84f870 | 0x851080 | 0x1810 |
| `MVM_interp_run` | 0x7e19a0 | 0x7e3720 | 0x1d80 |

0x1d80 is a multiple of 64; 0x210 and 0x1810 are not (both are 16 more than one). So in the head the
interpreter starts at the same place within a 64-byte line as in the control, and P6opaque's code, the string
code and the specialiser's code start 16 bytes further into their lines. The whole map is in section 4.1.

Which instructions (`offsets-attr_s_read-<function>.tsv`: samples per process at each offset of the function,
both sides; the offsets are comparable because the instructions are the same): in `MVM_string_equal` the head
has 414 more samples per process (0.10 s) at offset 0xa, the conditional jump fused with the function's first
load (`testb $0x1,0xc(%rsi)`; `jne`), 85 more at the jump before it, and 157 fewer at offset 0x23. In
`MVM_string_substrings_equal_nocheck` the extra samples sit behind the load of the jump table's entry (offset
0x45), behind the return of the call of the byte comparison (0x1e8), behind a load from the stack (0x22e) and
at the second `pop` of the epilogue (0xb62, +144). In the poll they sit on the second and third load of its
opening chain (0x18, 0x1c). Most of these are the first instructions after a call, a return or a jump; some
are loads. With `cycles:u` sampling an instruction is charged the time it waits to retire, which includes the
time the core waits for it to arrive, so cycles lost by the front end after a branch would show there. That
fits the counters of 3.3; it is a reading, not a measurement.

### 3.5 What the state of a process depends on: not on the addresses the kernel randomises

16 processes a side per kind and trial; median cycles per iteration, lowest to highest
(`runs/noaslr-*`, `runs/pad1000-*`, `runs/pad3000-*`; the survey's rows are 24 a side):

| trial | `attr_s_read` control | head | `attr_n32_bind` control | head |
|---|---|---|---|---|
| survey (normal settings) | 241.3 (218 to 255) | 256.5 (230 to 270) | 379.6 (360 to 400) | 397.8 (350 to 404) |
| address randomisation off (`setarch -R`) | 238.2 (224 to 250) | 254.8 (237 to 268) | 388.0 (355 to 393) | 398.5 (379 to 401) |
| environment 1,000 bytes larger | 240.2 (233 to 250) | 254.1 (228 to 265) | 380.9 (359 to 396) | 388.2 (368 to 403) |
| environment 3,000 bytes larger | 240.9 (217 to 250) | 259.5 (237 to 267) | 384.5 (357 to 401) | 395.8 (367 to 403) |

With address randomisation off, every mapping of the 16 processes of a side is at the same address (the
library at 0x7ffff7400000, the heap, the stack) except one: the allocator's 1 GiB arena
(`[anon:mimalloc]`), which mimalloc places with its own random numbers at a multiple of 256 MiB. The spread
within each side and the head's two lumps are still there. So the state of a process does not come from where
the kernel puts the library, the stack or the heap, nor from the size of the environment. No single bit of the
arena's address goes with it either: over the 200 processes a side, the median cycles of the processes with a
bit set and with it clear differ by at most 1.6 percent for `attr_s_read` and 0.8 percent for
`attr_n32_bind`, for each of the bits 28 to 39 (`arena-attr_s_read.tsv`, `arena-attr_n32_bind.tsv`), against a
spread of 15 percent.

In every process the library is mapped at an address that is a multiple of 2 MiB (all `maps` files), so the
place of every function within its 4 KiB page and within its 64-byte line is fixed by the build and is the
same in every process of that build. That is what makes the side difference persistent: it is a property of
the file, sampled once per build, not once per process.

What decides between the fast and the slow state of one build was not found. Candidates that were not tested:
the physical pages a process gets, the higher bits of the arena's address in combination, the VM's own
per-process randomness (its hash seed), and what else runs on the core's other hardware thread (CPU 13).

## 4. Stage 2: what layout alone does

### 4.1 What the head moved

How far each exported function of the head sits from the same function of the control (`deltas.sh`;
`deltas-p6-c-base-p6-n-base.txt`), in the control's address order:

| functions (control's addresses) | what it is | moved by | within a 64-byte line |
|---|---|---|---|
| 0x777b00 to 0x7a1b30 (769) | libuv | +0xd0 | 16 further |
| 0x7a4de0 to 0x7d4c70 (122) | the Zig object: the collector's allocation, VMArray, the hash tables | between -0x28130 and +0x7df0, most by +0x14b0 | changed (0x14b0 is 48 more than a multiple of 64) |
| 0x7d4ce0 to 0x84ef70 (557) | the end of the Zig object, then the C files from `callsite.c` to `KnowHOWAttributeREPR.c`, the interpreter among them | +0x1d80 | the same |
| 0x84f2a0 to 0x84f310 (3) | `P6str.c`'s functions | gone to the Zig object | |
| 0x84f810 to 0x85b570 (14) | `P6opaque.c` to `MVMStaticFrame.c` | +0x1810 | 16 further |
| 0x85b630 to 0x85c2a0 (5) | `P6int.c`'s and `P6num.c`'s functions | gone to the Zig object | |
| 0x85cc30 to 0x9b41d0 (1,541) | `Uninstantiable.c` to the end: the rest of the REPRs, the specialiser, the strings, the JIT, everything else | +0x210 | 16 further |

The three REPRs' code left three places in the C part and arrived in the Zig object, which is linked before
the C files. The C code before `P6str.c` moved up by 0x1d80, a multiple of 64; the C code behind `P6str.c`
moved up by 0x570 less, and the code behind `P6num.c` by a further 0x1600 less, and neither of those is a
multiple of 64. So 1,555 of the library's 3,011 exported functions, the ones the
benchmark's attribute kinds spend their time in among them (3.4), start 16 bytes further into their 64-byte
lines than in the control, with every branch in them 16 bytes further too.

### 4.2 The builds

Three diagnostic builds from the tip (MoarVM b61b1d002, whose difference from the commit of the two builds of
record, eed2b308b, is in `docs/`, `tools/bench/repr/README.md` and the traces pointer). The first two are the
ruling's controls with the C REPRs. The third is the head itself with a changed layout; the ruling does not
list it, and it was built because the second control left a question that only it answers (4.4). Each is
the tree plus one line added to one to three C files and removed again after the build (`stage2-build.sh`;
the lines are in `build-<prefix>.out`, with `git status --short -- src build build.zig` after the build,
empty each time).
Two kinds of added line were needed, because of two things found by building (`first-attempt/`):

- A kept, never-called function of N bytes at the top of a C file moves that file's code and all C code
  behind it by N, as wanted, but it also adds a frame description to `.eh_frame`, which sits before `.text`,
  so every function in the library moves by a further 0x10 or 0x20 per function added: 0x20 for each of
  `p6-q-base`'s two (its libuv is at +0x40), 0x10 for `p6-r-base`'s one (its libuv is at +0x10 against the
  head). What it came to is read off libuv's shift in `deltas-*.txt` after each build.
- A file-scope assembly statement that puts N bytes in a section of their own (flagged "retain"; in plain
  `.text` the linker's garbage collection drops them) adds nothing to `.eh_frame`, but the linker puts such
  sections together between libuv's code and the Zig object's, whichever file they come from: everything
  behind libuv moves by N.

| prefix | options | lines added | where its functions are (`deltas-*.txt`) |
|---|---|---|---|
| `p6-p-base` | `-Dzig-reprs=VMArray` (the C REPRs) | one section of 0x1d80 bytes | against the control: libuv +0, everything behind it +0x1d80. Every function keeps its place within its 64-byte line and changes its place within its 4 KiB page: the ruling's "multiple of 64 and not of 4096" |
| `p6-q-base` | `-Dzig-reprs=VMArray` (the C REPRs) | one section of 0x1d40 bytes; a function of 0xfa90 bytes at the top of `P6opaque.c`; a function of 0xea00 bytes at the top of `Uninstantiable.c` | against the control: libuv +0x40; the Zig object and the C code up to `P6str.c` +0x1d80; `P6opaque.c` to `P6num.c` +0x11810; the rest +0x20210. Against the head: every C function from `MVM_intcache_get` to `KnowHOWAttributeREPR.c` at the same address, `P6opaque.c` to `MVMStaticFrame.c` 0x10000 higher, everything behind `P6num.c` 0x20000 higher. That is: **the control's code with the C code from `MVM_intcache_get` on at the head's place within its 64 KiB**, hence within its page and its line. Not libuv: its 769 exported functions, and the library's `memcmp` right behind them, are at the control's +0x40, the control's place within the 64-byte line, where the head has them at +0xd0, 16 bytes further in. And not the data (below) |
| `p6-r-base` | none (the head's: the three REPRs in Zig) | one section of 0x30 bytes; a function of 0x30 bytes at the top of `P6opaque.c` | against the head: libuv +0x10, the Zig object and the C code up to `KnowHOWAttributeREPR.c` +0x40, everything from `P6opaque.c` on +0x70. Against the control: the C code up to `KnowHOWAttributeREPR.c` +0x1dc0, `P6opaque.c` to `MVMStaticFrame.c` +0x1880, everything behind `P6num.c` +0x280, all three multiples of 64. That is: **the head with the C code from `MVM_intcache_get` on back at the control's place within its 64-byte line**; its Zig object keeps the head's places within the line. libuv and `memcmp` are at a third place: the control's +0xe0, which is 32 bytes further into the line than in the control and 16 further than in the head |

`p6-q-base` cannot copy the head's Zig object (the head's has the three REPRs in it and its other functions
at other places); in `p6-q-base` the Zig object is the control's, moved by 0x1d80. Eight builds were made in
all (`builds-rows.tsv`); the five that showed the two things above or missed the wanted addresses by 0x10 to
0x60 were replaced, and their logs and address maps are in `first-attempt/`.

**The data moved too, and no build holds it still.** A pad makes `.text` longer, and every section behind
`.text` (`.data.rel.ro`, `.got`, `.data`, `.bss`) moves up with its end; `.rodata` lies before `.text` and
stays. In the head those sections are 0x200 above the control's, and `.rodata` is at the control's address
and 64 bytes longer (`p6-bench-layouts-raw/sections-p6-c-base-p6-n-base.txt`). The three diagnostic builds
were not mapped section by section before their prefixes were removed. By the last function's shift their
data is about 0x1d80 above the control's in `p6-p-base`, about 0x20210 above it in `p6-q-base` and about 0x70
above the head's in `p6-r-base`; a build made the same way and mapped
(`p6-bench-layouts-raw/sections-p6-c-base-p6-c-lay1.txt`) has every section from `.data.rel.ro` on moved by
the last function's shift rounded up by 0x20. So "layout" in this record is the layout of code and data
together. `p6-q-base` has the head's code addresses within 64 KiB from `MVM_intcache_get` on; its data
addresses are neither the control's nor the head's, and no run here separates what the code's place does from
what the data's place does.

**What libuv's place says about `memcmp`.** The library's own `memcmp`, a byte loop that the string
comparison calls (3.4), is the first code behind libuv and moves with it (it is at `uv_exepath`+0xb0 in the
control, in the head and in a padded build). Its place within its 64-byte line is the control's in
`p6-p-base` and `p6-q-base`, 16 bytes further in the head, 32 further in `p6-r-base`. `p6-q-base` is above
the bar on the two string kinds with `memcmp` on the control's place, so the head's place of `memcmp` is not
needed for a miss of that size; `p6-r-base` reads fast with `memcmp` at a third place, so it did not get
there by putting `memcmp` back. Whether those 16 bytes add to what the head reads on the string kinds is
not separated: the head is the one build that has `memcmp` there.

Checks (`exports-cmp.txt`, `diff-<prefix>.log`, `stage2-run.log`): the three libraries export the same 3,037
names with the same types as the control and the head (one checksum); `diff.sh --programs=p6` against
`p6-c-base` exits 0 for each (`identical`, 3 runs a side).

### 4.3 The driver's no-specialiser setting, the control against each build

`SETTINGS=nospesh p6-bench-driver.sh p6-c-base <prefix> 7` (`stage2-run.sh`): as in the run of record, 7
rounds of 5 runs a side, all 30 kinds in each process, pinned to CPU 1, the sides alternating. Raw:
`p6-c-base-<prefix>/`; verdicts by the gate's own script in `bar-<prefix>.tsv`; rounds in
`rounds-<prefix>.tsv`. The ratio is the build's median over the control's; the bar is the gate's (the larger
of 2 percent and the spread of the control against itself); `^` is above the bar, `v` below it. The first two
columns are the head's two readings from `p6-bench.md`. The table is `stage2-table.md`.

| kind | bar | head, run | head, re-run | p6-q-base | p6-r-base | p6-p-base |
|---|---:|---:|---:|---:|---:|---:|
| `box_i` | 0.0391 | 0.9901 | 1.0030 | 1.0048 | 0.9876 | 0.9805 |
| `unbox_i` | 0.0331 | 0.9930 | 0.9891 | 1.0179 | 0.9935 | 1.0026 |
| `box_u` | 0.0386 | 1.0011 | 0.9828 | 1.0068 | 1.0123 | 0.9900 |
| `unbox_u` | 0.0344 | 1.0049 | 0.9995 | 1.0018 | 1.0191 | 1.0429 ^ |
| `box_n` | 0.0369 | 1.0130 | 1.0011 | 1.0132 | 1.0274 | 1.0209 |
| `unbox_n` | 0.0724 | 1.0117 | 0.9816 | 0.9980 | 1.0149 | 1.0011 |
| `box_s` | 0.0234 | 1.0067 | 0.9890 | 0.9930 | 0.9904 | 0.9964 |
| `unbox_s` | 0.0567 | 1.0031 | 1.0029 | 0.9944 | 0.9855 | 0.9981 |
| `attr_i8_bind` | 0.0301 | 0.9582 v | 0.9613 v | 0.9864 | 0.9648 v | 0.9949 |
| `attr_i8_read` | 0.0552 | 0.9800 | 0.9936 | 1.0156 | 0.9997 | 1.0329 |
| `attr_i16_bind` | 0.0344 | 0.9708 | 0.9959 | 0.9867 | 0.9690 | 1.0041 |
| `attr_i16_read` | 0.0431 | 0.9916 | 0.9883 | 0.9998 | 0.9930 | 1.0253 |
| `attr_i32_bind` | 0.0296 | 0.9969 | 1.0046 | 0.9975 | 0.9769 | 1.0006 |
| `attr_i32_read` | 0.0452 | 0.9928 | 0.9884 | 1.0531 ^ | 0.9991 | 1.0145 |
| `attr_i64_bind` | 0.0200 | 0.9972 | 1.0022 | 0.9957 | 0.9691 v | 1.0110 |
| `attr_i64_read` | 0.0605 | 0.9959 | 0.9890 | 1.0539 | 1.0009 | 1.0255 |
| `attr_u8_bind` | 0.0342 | 1.0133 | 1.0217 | 1.0355 ^ | 0.9969 | 1.0217 |
| `attr_u8_read` | 0.0307 | 1.0162 | 1.0189 | 1.0171 | 0.9935 | 1.0150 |
| `attr_u16_bind` | 0.0315 | 1.0232 | 1.0238 | 1.0417 ^ | 0.9718 | 1.0235 |
| `attr_u16_read` | 0.0200 | 1.0058 | 1.0155 | 1.0150 | 0.9793 v | 1.0242 ^ |
| `attr_u32_bind` | 0.0277 | 1.0142 | 1.0227 | 1.0416 ^ | 0.9661 v | 1.0266 |
| `attr_u32_read` | 0.0247 | 1.0035 | 1.0146 | 1.0151 | 0.9682 v | 1.0193 |
| `attr_u64_bind` | 0.0254 | 1.0134 | 1.0270 ^ | 1.0364 ^ | 0.9451 v | 1.0123 |
| `attr_u64_read` | 0.0214 | 1.0027 | 1.0096 | 1.0068 | 0.9620 v | 1.0203 |
| `attr_n32_bind` | 0.0200 | 1.0501 ^ | 1.0472 ^ | 1.0333 ^ | 0.9693 v | 1.0326 ^ |
| `attr_n32_read` | 0.0200 | 0.9972 | 1.0053 | 1.0101 | 0.9527 v | 1.0238 ^ |
| `attr_n64_bind` | 0.0203 | 1.0242 ^ | 1.0447 ^ | 1.0362 ^ | 0.9608 v | 1.0130 |
| `attr_n64_read` | 0.0280 | 0.9935 | 1.0020 | 0.9962 | 0.9519 v | 1.0102 |
| `attr_s_bind` | 0.0522 | 1.0995 ^ | 1.1064 ^ | 1.0550 ^ | 0.9677 | 1.0192 |
| `attr_s_read` | 0.0399 | 1.0742 ^ | 1.0974 ^ | 1.0460 ^ | 0.9929 | 1.0130 |
| kinds above the bar | | 4 | 5 | 9 | 0 | 4 |
| kinds below the bar | | 1 | 1 | 0 | 11 | 0 |
| largest ratio | | 1.0995 | 1.1064 | 1.0550 | 1.0274 | 1.0429 |
| smallest ratio | | 0.9582 | 0.9613 | 0.9864 | 0.9451 | 0.9805 |

### 4.4 What the builds say

**The control's own code in the head's places misses the bar on the same four kinds.** `p6-q-base` has the C
REPRs and not one instruction of the port's; it differs from the control only in where its functions are. It
is above the bar on nine kinds, the head's four among them: `attr_n32_bind` 1.033, `attr_n64_bind` 1.036,
`attr_s_bind` 1.055, `attr_s_read` 1.046, each with the build's round median above the control's in 7 rounds
of 7 and the two sets of round medians apart (`rounds-p6-q-base.tsv`). For the two number kinds that is about
what the head read (1.033 against 1.050 and 1.047; 1.036 against 1.024 and 1.045); for the two string kinds
it is about half of what the head read (1.100 and 1.106; 1.074 and 1.097). The five other kinds it puts above the bar (`attr_i32_read` 1.053,
`attr_u8_bind` 1.036, `attr_u16_bind` 1.042, `attr_u32_bind` 1.042, `attr_u64_bind` 1.036) are kinds the head
is not above, bar `attr_u64_bind` in the re-run: the build copies the places of the head's C functions, not
of its Zig object, and is a layout of its own.

**The head with its C code back on the control's lines does not miss on any kind.** `p6-r-base` is the head,
every instruction of the three Zig REPRs included, with 0x30 bytes of padding in two places. It is above the
bar on no kind. The four kinds read `attr_n32_bind` 0.969, `attr_n64_bind` 0.961, `attr_s_bind` 0.968,
`attr_s_read` 0.993; the head's round median is above the control's in 0, 0, 1 and 2 rounds of 7
(`rounds-p6-r-base.tsv`). It is below the bar, the head faster than the control by more than the bar, on
eleven kinds, by 2.1 to 5.5 percent.

**The control's own code, every function moved by the same 0x1d80, misses the bar too.** `p6-p-base` keeps
every function on its place within its 64-byte line and keeps every distance between two functions behind
libuv; only the place within the 4 KiB page changes. It is above the bar on four kinds: `unbox_u` 1.043,
`attr_u16_read` 1.024, `attr_n32_bind` 1.033, `attr_n32_read` 1.024, each above the control in 7 rounds of 7
(`rounds-p6-p-base.tsv`), and below it on none. The two string kinds stay inside their bars (1.019, 1.013).

So, for the four kinds:

- A miss of this size appears when the C REPRs are given the head's code layout, and none appears when the
  head, unchanged, is given another layout. The inference: the head's miss does not by itself count
  against the REPRs. It does not count for them either, below what a layout moves a kind: two builds of
  the head's code and three of the control's do not bound that (`p6-bench-layouts.md` does, with eight
  of each).
- `attr_n32_bind` is above the bar in both builds of the control's code (1.033 in each) as it is in the head
  (1.050, 1.047), and below it in `p6-r-base` (0.969). For this kind the control file sits at a fast place
  among the layouts of its own code, and the head's code has layouts on both sides of it.
- In these three builds the two string kinds go with the 16 bytes (a reading from three builds, not a
  rule): inside the bar when the functions keep their place in the line
  (`p6-p-base`), above it when the C code is 16 bytes further in (`p6-q-base`, the head), back inside when
  the head's C code is put back (`p6-r-base`). The head reads higher on them than `p6-q-base` does (1.10 and
  1.07 to 1.10 against 1.055 and 1.046); the two differ in the Zig object, and no build separates how much of
  that is the Zig object's layout and how much is anything else.

**What the gate does with a build that is the control.** Two of the three builds are the control's code and
nothing else. By the gate's own script they miss the bar on 9 kinds and on 4 kinds. A build of the head's
code misses on none. The bar, taken from one file run against itself, does not hold the difference between
two layouts of one program, and that difference is of the size of the head's miss.

**The group sums** say the same in fewer numbers. A group's value in a run is the sum of its kinds' seconds;
the ratio is the build's median of round medians over the control's (`p6-bench-raw/group-spread.py` on each
driver directory; `group-sums.tsv`, which also has each side's spread). The control against itself spreads
by 1.46 percent on all 30 kinds, 2.00 on the binds and 2.59 on P6str's kinds (`p6-bench.md` 4).

| build against the control | all 30 kinds | the 11 attribute binds | the 11 attribute reads | the 8 box and unbox kinds | P6str's kinds |
|---|---:|---:|---:|---:|---:|
| the head, run | 1.0095 | 1.0229 | 1.0033 | 1.0035 | 1.0541 |
| the head, re-run | 1.0117 | 1.0231 | 1.0132 | 0.9943 | 1.0528 |
| `p6-p-base` (control's code) | 1.0146 | 1.0203 | 1.0142 | 0.9990 | 1.0018 |
| `p6-q-base` (control's code) | 1.0219 | 1.0204 | 1.0188 | 1.0070 | 1.0239 |
| `p6-r-base` (head's code) | 0.9815 | 0.9698 | 0.9845 | 1.0040 | 0.9763 |

On all 30 kinds the two layouts of the control's code read 1.015 and 1.022, above the head's 1.010 and
1.012; on the attribute binds they read 1.020 each, beside the head's 1.023; and the head's code in another
layout reads 0.982 and 0.970.

**What the eleven kinds below the bar do not show.** They do not show that the Zig REPRs are faster. Between
`p6-n-base` and `p6-r-base`, two builds of the same head code, `attr_s_bind` goes from 1.100 to 0.968 and
`attr_n64_bind` from 1.024 or 1.045 to 0.961; between `p6-c-base` and `p6-q-base`, two builds of the same
control code, nine kinds move by 3 to 5.5 percent. A kind of this benchmark moves by that much with the
layout alone, in either direction, and each build is one draw. Seven of the eight box and unbox kinds, the
ones that do nothing but call the REPRs' functions, are within the bar in every build; the eighth, `unbox_u`,
is above it in `p6-p-base` alone, which has the C REPRs.

### 4.5 The two kinds alone on all five builds, with counters

One process per kind, 12 processes a build and group, the five builds taking turns, two groups of counters
per kind (`stage2-counters.sh`; `runs/five-*`; `five-attr_s_read.tsv`, `five-attr_n32_bind.tsv`; coverage
100.00). Per iteration, medians; the two cycles figures are the two groups. An earlier pass of the same
kind with four builds and 10 processes each is `runs/preview-*`.

| build | `attr_s_read`: cycles | `bp_l1_btb_correct` | `bp_dyn_ind_pred` | `attr_n32_bind`: cycles | `bp_l1_btb_correct` | `ic_oc_mode_switch`, IC to OC | `de_dis_uop_queue_empty_di0` | `ls_stlf` |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| `p6-c-base` (control) | 242.6, 230.7 | 130.9 | 11.0 | 383.4, 381.3 | 215.8 | 0.97 | 15.6 | 5.00 |
| `p6-n-base` (head) | 259.2, 250.7 | 139.5 | 13.3 | 395.8, 397.6 | 209.7 | 4.44 | 25.9 | 6.80 |
| `p6-q-base` (control's code, head's places) | 256.9, 257.2 | 136.2 | 14.4 | 402.0, 401.8 | 223.4 | 1.11 | 16.2 | 7.30 |
| `p6-r-base` (head's code, control's lines) | 225.8, 234.8 | 113.2 | 12.7 | 368.1, 369.9 | 192.7 | 3.04 | 19.4 | 4.72 |
| `p6-p-base` (control's code, all moved 0x1d80) | 236.1, 232.2 | 125.7 | 11.8 | 389.0, 385.9 | 215.9 | 1.00 | 16.5 | 5.15 |

- The order of the builds is the driver's: the head and `p6-q-base` are the slow two; `p6-r-base` is the
  fastest for `attr_n32_bind` and at the control's level or below it for `attr_s_read`; `p6-p-base` is
  beside the control.
- The overrides of the first-level branch target buffer go with the cycles from build to build: for
  `attr_s_read` 113 in `p6-r-base`, 126 to 131 in `p6-p-base` and the control, 136 to 140 in the two slow
  ones; for `attr_n32_bind` 193 in the fastest build and 223 in the slowest.
- The switches between the decoded-operation cache and the decoder are the one count that goes with the
  REPRs and not with the layout: 4.4 and 3.0 per iteration of `attr_n32_bind` in the two builds with the Zig
  REPRs, 1.0 to 1.1 in the three with the C REPRs. They do not decide the time: the build that is fastest of
  the five has them.
- Stores forwarded to loads move with the layout: most in `p6-q-base`, which has the C REPRs.
- **The gap between the head and `p6-q-base` on `attr_s_read` is not here.** In the driver the head reads
  1.074 and 1.097 on this kind and `p6-q-base` 1.046 (4.3). In these single-kind processes `p6-q-base` is as
  slow as the head: 256.9 and 257.2 cycles per iteration against 259.2 and 250.7; over the control's 242.6
  and 230.7 that is 1.059 and 1.115 for `p6-q-base`, 1.068 and 1.087 for the head. So that gap belongs to the driver's processes, which run the 30 kinds
  one after the other, and does not reproduce when the kind runs alone. (`attr_s_bind` was not run alone.)

## 5. Stage 3: not run

Stage 3 was conditional in the ruling. The controller's dispatch message has it as: "**Stage 3: which REPR
(builds).** Only if Stage 2 does not explain the four kinds." Stage 2 was taken to explain them: a miss of
the same size on the same four kinds appears without any of the three Zig REPRs (`p6-q-base`), and no miss
appears with all three in place (`p6-r-base`). That was this record's judgment of the condition, made by the
implementer and not put to the controller before the stage was skipped. No per-REPR head was built,
`p6-i-base` was not rebuilt, and the plan's Step 9 comparison of unstripped builds was not made. What Stage 2
does not give, a bound on what the REPRs themselves cost, is section 1's last "not established" item and the
subject of `p6-bench-layouts.md`.

## 6. What could be changed, described and not made

Nothing in the three REPRs: no build of this record points at their code. (None clears it below the size
a layout moves a kind either; see section 1 and `p6-bench-layouts.md`.)

Nothing was found in the port's build that would make the miss go away for good. Two things were looked at:

1. **Where the Zig functions are placed.** The three REPRs' code is in the Zig object, before the C files,
   and its going there moved 1,555 functions off their lines (4.1). `p6-r-base` shows that 0x30 bytes of
   padding in two places put them back and that the four kinds then read 0.96 to 0.99. Those two pads are
   not a fix: they compensate one state of the tree, and the next commit that changes the size of a C
   function before `P6opaque.c` undoes them.
2. **Aligning every function to 64 bytes** (for the C sources `-falign-functions=64`, the Zig object's
   functions likewise) would make the place of each function within its line independent of what is linked
   before it, in the control and the head alike. It would cost about 5 percent of `.text` (about 4,750
   functions by the size of `.eh_frame_hdr`, 24 bytes more padding each on average, 114 KB on 2,360 KB;
   an estimate, no such build was made). But `p6-p-base` says it would not be enough: there every function
   keeps its place in its line and four kinds are above the bar all the same.

What can be changed is the measurement, and that is for a ruling, since the bar is the user's:

3. **What the bar is measured against.** It is the spread of the control against itself: one file on both
   sides. It holds the noise of one layout from round to round and none of the difference between two
   layouts, which by this record is 2 to 5.5 percent on several kinds for the control's code and up to 14
   percent for the head's (`attr_s_bind`, 1.100 and 1.106 for `p6-n-base` against 0.968 for `p6-r-base`). A
   head that moves any code takes a new draw from that range, whatever its own code does. A bar that is to
   say something about the code would have to be taken from controls in more than one layout (the three
   builds here are a start: `stage2-build.sh` makes one in 35 seconds), or the comparison made over several
   layouts a side.

Seen on the way, in both libraries alike and no part of the miss: the library's own `memcmp` is a byte loop
(the first code after `uv_exepath`: Zig's runtime, linked into the control and the head), and
`MVM_string_substrings_equal_nocheck` calls it; in `attr_n32_bind` it takes 0.15 of 2.1 seconds in both
builds (3.4).

## 7. The tree, the prefixes, the scratch

- Every diagnostic build put its source lines back (`stage2-build.sh` copies each file before it adds the
  line and copies it back after the build): `git status --short -- src build build.zig` is empty after each
  of the eight builds (the last lines of `build-<prefix>.out` and of the logs in `first-attempt/`) and at the
  end, after the last run and the removal of the prefixes (checked at 18:57; the command prints nothing).
- No system-wide setting was written: nothing under `/sys` or `/proc/sys`. Huge pages were turned off per
  process (`prctl`), address randomisation per process (`setarch -R`).
- One job was stopped by PID (the first counter group, when its coverage read 83 percent: its shell and its
  Python process; 3.3). Nothing else was killed.
- Prefixes made: `p6-p-base`, `p6-q-base`, `p6-r-base` under `.superpowers/p6/`. All three were removed after
  the last run; none is needed for a next step that is known. Each is rebuilt in about 35 seconds:
  `stage2-build.sh p6-p-base "src/core/callsite.c:7552:section" -Dzig-reprs=VMArray`;
  `stage2-build.sh p6-q-base "src/core/callsite.c:7488:section src/6model/reprs/P6opaque.c:64144:function src/6model/reprs/Uninstantiable.c:59904:function" -Dzig-reprs=VMArray`;
  `stage2-build.sh p6-r-base "src/core/callsite.c:48:section src/6model/reprs/P6opaque.c:48:function"`.
  The pad sizes belong to the tree at b61b1d002; after any change of a C file, `deltas.sh` has to confirm
  the addresses. The libraries' checksums are in each `p6-c-base-<prefix>/settings.log`.
- The scratch directory `.superpowers/p6/hunt` (the trials, 13 MB of `perf.data` among them) was copied into
  `p6-bench-hunt-raw/` by `collect.sh` (what it leaves out is at its top) and then removed. The seven prefixes
  of Task 5 and `p6-i-base` are as they were.

## 8. What this record rests on

On runs made for it, each traceable to a file named beside the number: everything in sections 3 and 4.3, the
address maps of 4.1 and 4.2, the exports and the differentials.

On reading, not on a run: that an L1 branch-target-buffer override costs a cycle and that samples pile up
behind taken branches because of it (3.3, 3.4: the counters and the profile agree with it; no experiment
isolated it); that the place of a branch within its 64-byte line is what the predictor's and the
decoded-operation cache's structures key on, which is the usual account of why this processor family is
sensitive to a 16-byte shift (the builds show that the shift matters; they do not show through which
structure); the estimate in 6.

From `p6-bench.md` and not measured again: the head's two readings (the first two columns of 4.3), the bar,
the instruction counts of all 30 kinds.

## 9. Corrections after the review (ruling R19)

The review of this record supported "layout alone produces a miss of this size, and one layout of the head
misses on nothing" and did not support "not the REPRs" as a statement of fact. Changed, with no new run for
this record (the new runs are `p6-bench-layouts.md`'s):

- Section 1, item 1, and the first bullet of 4.4 said that the miss is "a matter of where the code sits in
  the library, not of the three REPRs" and that it "follows where the code is, not what the REPRs are". Both
  now say what the builds show, and that a cost of the REPRs below what a layout moves a kind is not
  excluded by them. The group sums of the three diagnostic builds are added to 4.4 (`group-sums.tsv`).
- 4.2 described `p6-q-base` as having "every C function at the head's place" and `p6-r-base` as having
  "every C function back at the control's place". That is true from `MVM_intcache_get` on and not for libuv
  (at the control's +0x40 in `p6-q-base` where the head has +0xd0; at the control's +0xe0 in `p6-r-base`).
  The descriptions are corrected, and 4.2 now says that the data sections moved too and were not mapped,
  and what libuv's place says about `memcmp`.
- Section 5 quotes the condition under which Stage 3 was to run and says who judged it met.
- Section 1 says that the placement reading covers the setting without the specialiser only.
- 4.2: the frame description of a function pad moves `.text` by 0x10 or 0x20, not always 0x20. 3.4: the
  first row of each table is the kind's own timer, not the whole process. 4.4: `p6-q-base`'s two number
  kinds are "about what the head read", with the figures. 4.5: with `attr_s_read` alone in a process
  `p6-q-base` is as slow as the head, so the driver's gap between the two does not reproduce there.

**After the scoped re-review (ruling R22),** four wordings more: the inference "does not by itself count
against the REPRs" is taken out of the bold "established" line of section 1 and marked as an inference
there and in 4.4; the count of builds is given as it is in both places (two of the head's code, three of
the control's); "measured since" is "bounded since"; the string kinds' 16 bytes are marked as a reading
from three builds.
