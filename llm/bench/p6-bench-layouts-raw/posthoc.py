#!/usr/bin/env python3
"""Post hoc analysis of the many-layouts runs. NOT part of the method fixed before the data
(p6-bench-layouts.md section 1); written after the scoped re-review asked for a bound that does
not rest on the percentile bootstrap, which is too narrow with eight layouts a side.

Usage: posthoc.py runs-nospesh/runs.tsv runs-spesh/runs.tsv > posthoc.tsv

Per setting and kind (and the four missed kinds together, per build the geometric mean):
- t interval: on the natural log of each layout's median, two-sample pooled-variance t, 14 degrees
  of freedom (t 0.975 = 2.1448); printed as a ratio head/control (a ratio of geometric means);
- exact permutation test over the layout labels: all 12,870 ways to split the 16 layout values
  into eight and eight, two-sided, on |log(mean/mean)| (the fixed statistic's ratio);
- run noise: the standard deviation of a build's processes over its median, averaged over the 16
  builds, beside the standard deviation of the layout medians over their mean, per side.
Holm's adjustment of the permutation p values over the 16 per-kind tests is printed at the end.
"""
import csv
import itertools
import math
import statistics
import sys
from collections import defaultdict

KINDS = ["attr_n32_bind", "attr_n64_bind", "attr_s_bind", "attr_s_read",
         "attr_i8_bind", "attr_u64_bind", "box_s", "box_i"]
FOUR_MISSED = KINDS[:4]
CONTROL_BUILDS = ["p6-c-lay%d" % number for number in range(1, 9)]
HEAD_BUILDS = ["p6-n-lay%d" % number for number in range(1, 9)]
T_975_DF_14 = 2.1448


def t_interval(control_values, head_values):
    control_logs = [math.log(value) for value in control_values]
    head_logs = [math.log(value) for value in head_values]
    difference = statistics.mean(head_logs) - statistics.mean(control_logs)
    pooled_variance = (statistics.variance(control_logs) + statistics.variance(head_logs)) / 2
    half_width = T_975_DF_14 * math.sqrt(pooled_variance * 2 / 8)
    return math.exp(difference), math.exp(difference - half_width), math.exp(difference + half_width)


def permutation_p(control_values, head_values):
    observed = abs(math.log(statistics.mean(head_values) / statistics.mean(control_values)))
    pooled = control_values + head_values
    total = sum(pooled)
    at_least_as_far = 0
    splits = 0
    for chosen in itertools.combinations(range(16), 8):
        chosen_sum = sum(pooled[index] for index in chosen)
        splits += 1
        if abs(math.log(chosen_sum / (total - chosen_sum))) >= observed - 1e-12:
            at_least_as_far += 1
    return at_least_as_far / splits


def main():
    print("\t".join(["setting", "kind", "geomean_ratio", "t_low", "t_high", "perm_p",
                     "run_sd_over_median", "control_layout_sd", "head_layout_sd"]))
    per_kind_p = []
    for runs_path in sys.argv[1:]:
        seconds = defaultdict(list)
        setting = None
        for row in csv.DictReader(open(runs_path), delimiter="\t"):
            setting = row["setting"] if "setting" in row else runs_path.split("runs-")[1].split("/")[0]
            seconds[(row["kind"], row["build"])].append(float(row["seconds"]))
        medians = {key: statistics.median(values) for key, values in seconds.items()}
        rows = [(kind, [medians[(kind, build)] for build in CONTROL_BUILDS],
                 [medians[(kind, build)] for build in HEAD_BUILDS]) for kind in KINDS]
        rows.append(("four_missed",
                     [statistics.geometric_mean([medians[(kind, build)] for kind in FOUR_MISSED]) for build in CONTROL_BUILDS],
                     [statistics.geometric_mean([medians[(kind, build)] for kind in FOUR_MISSED]) for build in HEAD_BUILDS]))
        for kind, control_values, head_values in rows:
            ratio, low, high = t_interval(control_values, head_values)
            p_value = permutation_p(control_values, head_values)
            if kind in KINDS:
                per_kind_p.append((p_value, setting, kind))
                run_noise = statistics.mean(statistics.stdev(seconds[(kind, build)]) / medians[(kind, build)]
                                            for build in CONTROL_BUILDS + HEAD_BUILDS)
                run_noise_text = "%.4f" % run_noise
            else:
                run_noise_text = ""
            print("\t".join([setting, kind, "%.4f" % ratio, "%.4f" % low, "%.4f" % high, "%.4f" % p_value,
                             run_noise_text,
                             "%.4f" % (statistics.stdev(control_values) / statistics.mean(control_values)),
                             "%.4f" % (statistics.stdev(head_values) / statistics.mean(head_values))]))
    per_kind_p.sort()
    print("# Holm over the %d per-kind tests (smallest four):" % len(per_kind_p))
    for rank, (p_value, setting, kind) in enumerate(per_kind_p[:4]):
        print("# %s %s p %.4f adjusted %.3f" % (setting, kind, p_value, min(1.0, p_value * (len(per_kind_p) - rank))))


if __name__ == "__main__":
    main()
