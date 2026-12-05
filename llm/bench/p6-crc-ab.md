# p6 crc-getter A/B at eed2b308b: Zig box REPRs / C box REPRs wall 1.004 and 1.007, RSS 1.001 and 1.005, every reading inside the control's range

```
p6 crc-getter record (P6 family plan, Task 5 Step 7; spec 8.2)
Date:          2026-12-05 09:46:41-10:04:16 CET (p6-evidence-raw/master.sh, stage crc-ab; master.log)
MoarVM:        zig-p6-family at eed2b308b; both prefixes built there (p6-prefixes.md, "Task 5, Step 1")
Sides:         control p6-c-base: -Dzig-reprs=VMArray (P6int, P6num, P6str in C)
               head    p6-n-base: the defaults (all four REPRs in Zig)
Program:       tools/bench/gc/crc-getter.raku, spesh and precompilation on
Command:       sh traces/llm/bench/p6-crc-ab-driver.sh <root>/crc-ab p6-c-base p6-n-base; per setting
               systemd-run --user --scope -q -p MemoryMax=10G sh tools/bench/gc/ab.sh --base=<p6-c-base>/lib
                   --head=<p6-n-base>/lib --rounds=7 --runs=5 --volume=100000 [--bad-packages] --out=...
               one untimed warm-up per side; side order rotated per round; load < 2.0 before every run
When:          plain 09:46:41-09:55:20, --bad-packages 09:55:20-10:04:16
Load:          1-minute load before each timed run (load.log): plain 1.03-1.97, --bad-packages 1.00-1.19. The plain
               setting began two minutes after the spectest's last run; its first rounds have the higher loads
Raw:           p6-crc-ab-raw/{plain,bad}/ (<side>-r<round>-<run>.time, .out, load.log, summary.md),
               {plain,bad}.stderr, runs.log (ab.sh's exit: 0, 0), crc-ab-driver.out. All 140 timed runs exit 0
               and print "RUN 5"
```

Cells: median of the 7 round medians [min-max of the round medians]; each round median over 5 runs. Spread =
(max - min of the round medians) / their median. "Within the spread" is read as in `p6-base.md`, `va-crc-ab.md`
and `ngc-crc-ab.md`: the head's median of round medians lies inside the control's min-max of round medians.

| setting | side | wall s | peak RSS kB |
|---|---|---:|---:|
| plain | control `p6-c-base` | 7.21 [7.20-7.31] | 303380 [301900-305924] |
| plain | head `p6-n-base` | 7.24 [7.21-7.34] | 303660 [301884-305608] |
| --bad-packages | control `p6-c-base` | 7.58 [7.54-7.66] | 304220 [303468-306164] |
| --bad-packages | head `p6-n-base` | 7.63 [7.59-7.73] | 305848 [304176-306628] |

| setting | head/control wall | control's wall spread | in range | head/control RSS | control's RSS spread | in range |
|---|---:|---:|---|---:|---:|---|
| plain | 1.004 | 0.0153 | yes: 7.24 in 7.20-7.31 | 1.001 | 0.0133 | yes: 303660 in 301900-305924 |
| --bad-packages | 1.007 | 0.0158 | yes: 7.63 in 7.54-7.66 | 1.005 | 0.0089 | yes: 305848 in 303468-306164 |

Round medians, wall s (`summary.md`):

| setting | side | r1 | r2 | r3 | r4 | r5 | r6 | r7 |
|---|---|---:|---:|---:|---:|---:|---:|---:|
| plain | control | 7.31 | 7.21 | 7.20 | 7.20 | 7.23 | 7.25 | 7.21 |
| plain | head | 7.21 | 7.34 | 7.24 | 7.25 | 7.24 | 7.28 | 7.23 |
| --bad-packages | control | 7.54 | 7.57 | 7.58 | 7.62 | 7.66 | 7.55 | 7.61 |
| --bad-packages | head | 7.63 | 7.63 | 7.63 | 7.61 | 7.73 | 7.59 | 7.67 |

## Gate

The stop rule: a wall or RSS ratio outside the control's spread after one re-run of that setting. All four
readings are inside the control's range, so **the gate passes** and no re-run was taken.

What the readings are and are not:

- **The head's wall is a little above the control's, with the same sign nearly everywhere.** The medians
  differ by 0.03 s and 0.05 s (0.4 and 0.7 percent), which is 0.27 and 0.42 of the control's own spread (1.5
  and 1.6 percent), so the bar does not see it. But the head's round median is the higher one in 6 of 7
  rounds of each setting, 12 of 14 in all (the side order is rotated per round). If the two builds did not
  differ, 12 or more of 14 on one side would happen about 6 or 7 times in a thousand. So this is probably a
  real difference of about half a percent on this program, below what the gate was built to stop. It is
  reported to the controller as such, not as a miss. For scale, the same program read 0.996 and 0.992 for
  the whole port against the C collector at the branch base (`p6-base.md`).
- It points the other way from the spectest, where the head was 2.2 percent faster in all three of its runs
  (`p6-spectest.txt`). Neither is claimed. The two programs do different work: the spectest is mostly
  compilation and startup over 1,365 files, the crc-getter one long specialised loop over objects and
  native calls; and both differences are small beside what a run of either moves by itself.
- RSS: 1.001 and 1.005, inside the range; the head's `--bad-packages` median is 1,628 kB above the control's
  and 316 kB below the control's highest round.

The gate's rule is met; the half percent of wall is the one thing in this record that is not noise by its
sign. Where it could come from is looked at with the instruction counts (`p6-bench.md`, `p6-cost.md`).
