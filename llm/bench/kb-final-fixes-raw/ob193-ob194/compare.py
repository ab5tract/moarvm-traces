#!/usr/bin/env python3
"""compare.py ROWS_DIR: the kbn2 rows (rows.sh) against the evidence's tip
rows (kb-evidence-raw/rows/<dir>/kbt-*) and OB78's rows
(kb-final-fixes-raw/ob78-ob92/rows/<dir>/kbq-*), where they exist (ob78-ob92/compare.py
for "OB193 and OB194", without KB4). Before the
comparison every file is normalised: the MoarVM directory -> <MoarVM>, the
home directory -> <home>, the prefixes' names kbn2-/kbq-/kbt- -> kbX-, the
work directories of the rows -> <rows>, ASan PIDs -> PID, hexadecimal addresses of six digits or more ->
ADDRESS. Prints one line per pair and the differing lines (unified diff)."""
import difflib, os, re, sys
moarvm = '/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM'
bench = moarvm + '/traces/llm/bench'
home = os.environ['HOME']
rows = sys.argv[1]
def norm(path):
    out = []
    for line in open(path, errors='replace'):
        line = line.replace(moarvm, '<MoarVM>').replace(home, '<home>')
        line = line.replace('<home>' + moarvm[len(home):], '<MoarVM>')
        line = re.sub(r'<MoarVM>/\.superpowers/pb/(kbn2-work/rows|kbq-work/rows|kbr-work/rows|kbt/rows|kbt-work/rows)', '<rows>', line)
        line = re.sub(r'(kbn2|kb[qrt])-(zz|a4|c4|c3|az|d4)', r'kbX-\2', line)
        line = re.sub(r'==\d+==', '==PID==', line)
        line = re.sub(r'0x[0-9a-fA-F]{6,}', 'ADDRESS', line)
        out.append(line)
    return out
pairs = [('kb2-rows', 'zz'), ('kb2-part2', 'zz'), ('kb3', 'zz'),
         ('kb2-rows-asan', 'a4'), ('kb2-part2-asan', 'a4'), ('kb3-asan', 'a4')]
print('# ' + __doc__.splitlines()[0])
for directory, build in pairs:
    for setting in ('spesh', 'nospesh'):
        mine = f'{rows}/{directory}/kbn2-{build}.{setting}.txt'
        if not os.path.exists(mine):
            continue
        for label, other in (('evidence kbt', f'{bench}/kb-evidence-raw/rows/{directory}/kbt-{build}.{setting}.txt'),
                             ('OB78 kbq', f'{bench}/kb-final-fixes-raw/ob78-ob92/rows/{directory}/kbq-{build}.{setting}.txt')):
            if not os.path.exists(other):
                continue
            a, b = norm(other), norm(mine)
            diff = [l for l in difflib.unified_diff(a, b, f'{label}', 'kbn2', n=0) if not l.startswith(('---', '+++', '@@'))]
            print(f'{directory} kbn2-{build} {setting} against {label}: {len(diff)} differing lines; {len(b)} lines')
            for l in diff:
                print('    ' + l.rstrip('\n'))
