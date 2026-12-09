#!/usr/bin/env python3
"""compare-kb6.py BEFORE.tsv AFTER.tsv: the rows of two summary files of
KB6-small's run.sh or fix/run-fix.sh (columns case, prefix, setting, exit,
result), matched by the case, the last two letters of the prefix name and
the setting. Prints the counts, then each pair: the same, or its exit and
result before and after."""
import sys

def load(path):
    rows = {}
    for line in open(path):
        fields = line.rstrip('\n').split('\t')
        if fields[0] == 'case' or len(fields) < 5:
            continue
        rows[(fields[0], fields[1][-2:], fields[2])] = (fields[3], fields[4])
    return rows

before = load(sys.argv[1])
after = load(sys.argv[2])
common = [key for key in after if key in before]
changed = [key for key in common if after[key] != before[key]]
print('before: %s (%d rows)\nafter:  %s (%d rows)' % (sys.argv[1], len(before), sys.argv[2], len(after)))
print('in both: %d; the same: %d; changed: %d; only after: %d' % (
    len(common), len(common) - len(changed), len(changed), len(after) - len(common)))
for key in common:
    if key in changed:
        print('CHANGED %s %s %s\n  before: exit %s: %s\n  after:  exit %s: %s' % (key + before[key] + after[key]))
    else:
        print('same    %s %s %s' % key)
for key in after:
    if key not in before:
        print('only after: %s %s %s' % key)
