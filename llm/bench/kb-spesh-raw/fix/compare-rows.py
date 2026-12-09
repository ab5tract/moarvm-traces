#!/usr/bin/env python3
"""compare-rows.py BEFORE_DIR AFTER_DIR: compares the summary files of
rows.sh's before and after runs (kb5/summary.tsv, kb5/summary-raku.tsv,
kb5-asan/..., kb3/summary.tsv, kb3/summary-raku.tsv), the prefixes matched
by their last two letters (kbs-c4 with kbj-c4, and so on). Prints, per
file, the number of rows on each side, the rows that are the same, and every
changed row: setting, case, exit before and after, output before and after
(cut to 300 characters)."""
import csv, sys, os
before_dir, after_dir = sys.argv[1], sys.argv[2]
def load(path):
    rows = {}
    if not os.path.exists(path):
        return rows
    with open(path) as f:
        reader = csv.reader(f, delimiter='\t', quoting=csv.QUOTE_NONE)
        header = next(reader, None)
        for r in reader:
            if len(r) < 4:
                continue
            key = (r[0][-2:],) + tuple(r[1:3]) if len(r) >= 5 else (r[0][-2:], r[1])
            # keep duplicates apart
            n = 0
            while key + (n,) in rows:
                n += 1
            rows[key + (n,)] = r
    return rows
for name in ['kb5/summary.tsv', 'kb5/summary-raku.tsv', 'kb5-asan/summary.tsv', 'kb5-asan/summary-raku.tsv',
             'kb3/summary.tsv', 'kb3/summary-raku.tsv']:
    b = load(os.path.join(before_dir, name)); a = load(os.path.join(after_dir, name))
    same = [k for k in b if k in a and b[k][3:] == a[k][3:]]
    changed = [k for k in b if k in a and b[k][3:] != a[k][3:]]
    only_b = [k for k in b if k not in a]; only_a = [k for k in a if k not in b]
    print(f'## {name}: before {len(b)} rows, after {len(a)}; same {len(same)}, changed {len(changed)}, only before {len(only_b)}, only after {len(only_a)}')
    for k in changed:
        rb, ra = b[k], a[k]
        print(f'- {k[0]} {rb[1]} | {rb[2]} | exit {rb[3]} -> {ra[3]}')
        print(f'    before: {rb[4][:300] if len(rb) > 4 else ""}')
        print(f'    after:  {ra[4][:300] if len(ra) > 4 else ""}')
    for k in only_b + only_a:
        print(f'- unmatched: {k}')
