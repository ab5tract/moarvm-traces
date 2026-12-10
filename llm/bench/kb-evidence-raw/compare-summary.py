#!/usr/bin/env python3
"""compare-summary.py REFERENCE.tsv NEW.tsv [--prefixes=c4,zz,...]: compares two
summary files of the reproduction scripts (run.sh, run-part2.sh, run-raku.sh,
run-fix.sh, PB-run.sh's verdicts.tsv, ...) whose first line is a header with a
column named "prefix" and whose last two columns are the exit status and the
output (or verdict). A prefix is matched by its last two letters (kbt-c4 with
kbz-c4 or pb2-c4), and every prefix name inside the output is written P-<last
two letters> on both sides, so that a path through the prefix compares equal.
The key of a row is every column but the last two; a key met twice is kept
apart by its count. Prints the counts, then each changed row (key, exit and
output before and after, the output cut to 400 characters), then the rows
only in NEW and the rows only in REFERENCE (among the prefixes of NEW).
With --prefixes only the rows of those prefixes (last two letters) are read
from both files. Exit 0 when no row changed and none is missing, 1 otherwise."""
import re, sys

PREFIX_NAME = re.compile(r'\b(?:kb[a-z0-9]*|pb[0-9])-(?:v)?(c4|c3|zz|a4|az|d4|nm|nb|sf|cs|zs|gs)\b')

def load(path, keep):
    rows = {}
    lines = open(path, errors='replace').read().split('\n')
    header = None
    for line in lines:
        if not line.strip():
            continue
        fields = line.split('\t')
        if header is None:
            header = fields
            prefix_column = header.index('prefix')
            continue
        if len(fields) < len(header):
            fields += [''] * (len(header) - len(fields))
        prefix = fields[prefix_column][-2:]
        if keep and prefix not in keep:
            continue
        fields = [PREFIX_NAME.sub(lambda match: 'P-' + match.group(1), field) for field in fields]
        fields[prefix_column] = prefix
        key = tuple(fields[:-2])
        count = 0
        while key + (count,) in rows:
            count += 1
        rows[key + (count,)] = (fields[-2], fields[-1].rstrip())
    return rows, header

keep = set()
arguments = []
for argument in sys.argv[1:]:
    if argument.startswith('--prefixes='):
        keep = set(argument.split('=', 1)[1].split(','))
    else:
        arguments.append(argument)
reference, reference_header = load(arguments[0], keep)
new, new_header = load(arguments[1], keep)
common = [key for key in new if key in reference]
changed = [key for key in common if new[key] != reference[key]]
only_new = [key for key in new if key not in reference]
new_prefixes = {key[reference_header.index('prefix')] for key in new}
only_reference = [key for key in reference if key not in new and key[reference_header.index('prefix')] in new_prefixes]
print('reference: %s (%d rows)\nnew:       %s (%d rows)' % (arguments[0], len(reference), arguments[1], len(new)))
print('in both: %d; the same: %d; changed: %d; only new: %d; only reference (prefixes of new): %d' % (
    len(common), len(common) - len(changed), len(changed), len(only_new), len(only_reference)))
def show(key):
    return ' / '.join(str(part) for part in key[:-1]) + ('' if key[-1] == 0 else ' (#%d)' % (key[-1] + 1))
for key in changed:
    print('\nCHANGED %s' % show(key))
    print('  reference: exit %s: %s' % (reference[key][0], reference[key][1][:400]))
    print('  new:       exit %s: %s' % (new[key][0], new[key][1][:400]))
for key in only_new:
    print('\nONLY NEW %s\n  exit %s: %s' % (show(key), new[key][0], new[key][1][:400]))
for key in only_reference:
    print('\nONLY REFERENCE %s\n  exit %s: %s' % (show(key), reference[key][0], reference[key][1][:400]))
sys.exit(0 if not changed and not only_reference else 1)
