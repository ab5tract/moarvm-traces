#!/usr/bin/env python3
# ob-profile-raw/sweep-summary.py SWEEP.TSV: per case and prefix of
# sweep.sh's output, cycles per round (cycles:u / 1e7, start-up included):
# min, quartiles, mean, max; then the runs split into fast (below the
# prefix's minimum + 4 %) and slow, with each group's mean cycles, stalled
# loads (ls_bad_status2.stli_other) and forwarded loads (ls_stlf) per
# round; then after/before (second prefix over first) for several measures.
import sys, collections, statistics as st
rows = [l.rstrip('\n').split('\t') for l in open(sys.argv[1])][1:]
d = collections.OrderedDict()
for r in rows: d.setdefault((r[1], r[0]), []).append([float(r[3])] + [float(x) / 1e7 for x in r[4:]])
q = lambda v, f: sorted(v)[int(f * (len(v) - 1))]
mean = lambda g, i: st.mean(x[i] for x in g) if g else float('nan')
cases = list(dict.fromkeys(k[0] for k in d)); prefixes = list(dict.fromkeys(k[1] for k in d))
for c in cases:
    for p in prefixes:
        v = d[c, p]; cy = [x[2] for x in v]; floor = min(cy)
        fast = [x for x in v if x[2] < floor * 1.04]; slow = [x for x in v if x[2] >= floor * 1.04]
        print(f"{c} {p} n {len(v)} cycles/round min {floor:.1f} p25 {q(cy, .25):.1f} median {st.median(cy):.1f} mean {st.mean(cy):.1f} p75 {q(cy, .75):.1f} max {max(cy):.1f}; seconds median {st.median(x[0] for x in v):.4f}")
        print(f"    fast n {len(fast)}: cycles {mean(fast, 2):.1f} stalled loads {mean(fast, 3):.1f} forwarded loads {mean(fast, 4):.1f}; slow n {len(slow)}: cycles {mean(slow, 2):.1f} stalled loads {mean(slow, 3):.1f} forwarded loads {mean(slow, 4):.1f}")
    b, a = d[c, prefixes[0]], d[c, prefixes[1]]
    fb = [x[2] for x in b if x[2] < min(y[2] for y in b) * 1.04]; fa = [x[2] for x in a if x[2] < min(y[2] for y in a) * 1.04]
    print(f"    {prefixes[1]}/{prefixes[0]}: seconds median {100 * (st.median(x[0] for x in a) / st.median(x[0] for x in b) - 1):+.2f}%, cycles median {100 * (st.median(x[2] for x in a) / st.median(x[2] for x in b) - 1):+.2f}%, mean {100 * (st.mean(x[2] for x in a) / st.mean(x[2] for x in b) - 1):+.2f}%, min {100 * (min(x[2] for x in a) / min(x[2] for x in b) - 1):+.2f}%, fast runs' mean {100 * (st.mean(fa) / st.mean(fb) - 1):+.2f}%")
