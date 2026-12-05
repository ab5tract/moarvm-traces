# table.py BENCH_RAW_DIR: the tables of p6-bench.md, in Markdown, from
#   p6-c-base-p6-n-base/bar.tsv         the run (both settings)
#   p6-c-base-p6-n-base-rerun/bar.tsv   the one re-run (nospesh)
#   rounds-both-runs.tsv                rounds.py over the two
#   instructions/counts.tsv             counts.py
# Prints the no-specialiser table (per kind: the bar, the two ratios and
# verdicts, in how many of the 14 rounds the head's round median is above the
# control's, head/control instructions), then the specialiser's table.
import csv, os, sys
raw_dir = sys.argv[1]
def rows_of(*parts):
    with open(os.path.join(raw_dir, *parts)) as table_file:
        return [row for row in csv.DictReader((line for line in table_file if not line.startswith('#')), delimiter='\t')]
first = {(row['setting'], row['kind']): row for row in rows_of('p6-c-base-p6-n-base', 'bar.tsv')}
second = {(row['setting'], row['kind']): row for row in rows_of('p6-c-base-p6-n-base-rerun', 'bar.tsv')}
rounds = {(row['setting'], row['kind']): row for row in rows_of('rounds-both-runs.tsv')}
counts = {(row['setting'], row['kind']): row for row in rows_of('instructions', 'counts.tsv')}
def marked(row):
    text = '%s %s' % (row['ratio'], row['verdict'])
    return '**%s**' % text if row['verdict'] != 'within' else text
print('| kind | control s | bar | run: head/control | re-run: head/control | rounds head above control, of 14 | instructions head/control |')
print('|---|---:|---:|---|---|---:|---:|')
for (setting, kind), row in first.items():
    if setting != 'nospesh':
        continue
    print('| `%s` | %s | %.2f %% | %s | %s | %s%s | %s |' % (kind, row['base_median'], 100 * float(row['bar']), marked(row), marked(second[(setting, kind)]),
          rounds[(setting, kind)]['head_above_base'], ' (sets apart)' if rounds[(setting, kind)]['sets_apart'] == 'yes' else '', counts[(setting, kind)]['instructions_ratio']))
print()
print('| kind | control s | head s | head/control | control\'s spread (itself, Task 2) | rounds head above control, of 7 | instructions head/control |')
print('|---|---:|---:|---:|---:|---:|---:|')
for (setting, kind), row in first.items():
    if setting != 'spesh':
        continue
    print('| `%s` | %s | %s | %s | %.2f %% | %s%s | %s |' % (kind, row['base_median'], row['head_median'], row['ratio'], 100 * float(row['control_spread']),
          rounds[(setting, kind)]['head_above_base'], ' (sets apart)' if rounds[(setting, kind)]['sets_apart'] == 'yes' else '', counts[(setting, kind)]['instructions_ratio']))
