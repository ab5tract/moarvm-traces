#!/usr/bin/env python3
"""compare-rows.py BEFORE.tsv AFTER.tsv: the rows of two summary files of
run.sh, run-raku.sh or the KB2 scripts, matched by the last two letters of
the prefix name, the setting and the case. Prints the counts and every case
whose output or exit status changed, once, with the number of (prefix,
setting) pairs it changed in and the pair's output before and after."""
import sys

def load(path):
    rows = {}
    for line in open(path):
        fields = line.rstrip('\n').split('\t')
        if fields[0] == 'prefix' or len(fields) < 5:
            continue
        rows[(fields[0][-2:], fields[1], fields[2])] = (fields[3], fields[4])
    return rows

before = load(sys.argv[1])
after = load(sys.argv[2])
common = [key for key in after if key in before]
changed = [key for key in common if after[key] != before[key]]
print('before: %s (%d rows)\nafter:  %s (%d rows)' % (sys.argv[1], len(before), sys.argv[2], len(after)))
print('in both: %d; the same: %d; changed: %d; only after: %d; only before, among the prefixes of after: %d' % (
    len(common), len(common) - len(changed), len(changed), len(after) - len(common),
    len([key for key in before if key not in after and key[0] in {k[0] for k in after}])))
cases_seen = set()
for key in changed:
    case_name = key[2]
    if case_name in cases_seen:
        continue
    cases_seen.add(case_name)
    pairs = [other for other in changed if other[2] == case_name]
    all_pairs = [other for other in common if other[2] == case_name]
    print('\n%s\n  changed in %d of %d (prefix, setting) pairs; shown: %s %s' % (case_name, len(pairs), len(all_pairs), key[0], key[1]))
    print('  before: exit %s: %s' % before[key])
    print('  after:  exit %s: %s' % after[key])
    other_afters = {after[other] for other in pairs}
    if len(other_afters) > 1:
        print('  (the pairs give %d different outputs after)' % len(other_afters))
new_cases = []
for key in after:
    if key not in before and key[2] not in new_cases:
        new_cases.append(key[2])
for case_name in new_cases:
    pairs = [key for key in after if key[2] == case_name]
    outputs = {after[key] for key in pairs}
    print('\nnew: %s\n  %d pairs, %d different outputs; one: exit %s: %s' % ((case_name, len(pairs), len(outputs)) + after[pairs[0]]))
