# bar.py CONTROL_DIR RUN_DIR: the per-kind bar of the P6 family's boxing
# benchmark (plan, Global Constraints, "Gate"). CONTROL_DIR holds the
# summary.tsv of the control against itself (p6-c-base-p6-c-base), RUN_DIR
# that of the control against the head. Per setting and kind, tab-separated:
#   setting kind base_median head_median ratio control_spread bar verdict
#           base_spread head_spread
# control_spread is the larger of the two sides' spreads in CONTROL_DIR (both
# sides are the control there); bar is the larger of that and 0.02; verdict
# is "within" when |ratio - 1| <= bar, "above" when ratio > 1 + bar (the head
# is slower by more than the bar: a miss without the specialiser), "below"
# when ratio < 1 - bar (the head is faster by more than the bar). The bar
# binds only for nospesh; for spesh the columns are given for the record.
# The last lines count the verdicts per setting.
import csv, os, sys
control_dir, run_dir = sys.argv[1], sys.argv[2]
def rows_of(directory):
    with open(os.path.join(directory, 'summary.tsv')) as summary_file:
        return list(csv.DictReader(summary_file, delimiter='\t'))
control_spread = {}
for row in rows_of(control_dir):
    control_spread[(row['setting'], row['kind'])] = max(float(row['base_spread']), float(row['head_spread']))
print('\t'.join(['setting', 'kind', 'base_median', 'head_median', 'ratio', 'control_spread', 'bar', 'verdict', 'base_spread', 'head_spread']))
counts = {}
for row in rows_of(run_dir):
    key = (row['setting'], row['kind'])
    spread = control_spread[key]
    bar = max(spread, 0.02)
    ratio = float(row['ratio'])
    verdict = 'above' if ratio > 1 + bar else 'below' if ratio < 1 - bar else 'within'
    counts.setdefault(row['setting'], {}).setdefault(verdict, []).append(row['kind'])
    print('\t'.join([row['setting'], row['kind'], row['base_median'], row['head_median'], row['ratio'],
                     '%.4f' % spread, '%.4f' % bar, verdict, row['base_spread'], row['head_spread']]))
for setting, by_verdict in counts.items():
    for verdict in ('within', 'above', 'below'):
        kinds = by_verdict.get(verdict, [])
        print('# %s %s: %d %s' % (setting, verdict, len(kinds), ' '.join(kinds)))
