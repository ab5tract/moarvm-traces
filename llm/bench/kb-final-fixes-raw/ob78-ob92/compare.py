#!/usr/bin/env python3
"""compare.py ROWS_DIR: the kbq rows (rows.sh) against the evidence's tip
rows (kb-evidence-raw/rows/<dir>/kbt-*) and the final fixes' rows
(kb-final-fixes-raw/rows/<dir>/kbr-*), where they exist. Before the
comparison every file is normalised: the MoarVM directory -> <MoarVM>, the
home directory -> <home>, the prefixes' names kbq-/kbr-/kbt- -> kbX-, the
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
        line = re.sub(r'<MoarVM>/\.superpowers/pb/(kbq-work/rows|kbr-work/rows|kbt/rows|kbt-work/rows)', '<rows>', line)
        line = re.sub(r'kb[qrt]-(zz|a4|c4|c3|az|d4)', r'kbX-\1', line)
        line = re.sub(r'==\d+==', '==PID==', line)
        line = re.sub(r'0x[0-9a-fA-F]{6,}', 'ADDRESS', line)
        out.append(line)
    return out
pairs = [('kb2-rows', 'zz'), ('kb2-part2', 'zz'), ('kb3', 'zz'), ('kb4-nqp', 'zz'), ('kb4-raku', 'zz'),
         ('kb2-rows-asan', 'a4'), ('kb2-part2-asan', 'a4'), ('kb3-asan', 'a4'), ('kb4-nqp-asan', 'a4'), ('kb4-raku-asan', 'a4')]
print('# ' + __doc__.splitlines()[0])
for directory, build in pairs:
    for setting in ('spesh', 'nospesh'):
        mine = f'{rows}/{directory}/kbq-{build}.{setting}.txt'
        if not os.path.exists(mine):
            continue
        for label, other in (('evidence kbt', f'{bench}/kb-evidence-raw/rows/{directory}/kbt-{build}.{setting}.txt'),
                             ('final fixes kbr', f'{bench}/kb-final-fixes-raw/rows/{directory}/kbr-{build}.{setting}.txt')):
            if not os.path.exists(other):
                continue
            a, b = norm(other), norm(mine)
            diff = [l for l in difflib.unified_diff(a, b, f'{label}', 'kbq', n=0) if not l.startswith(('---', '+++', '@@'))]
            print(f'{directory} kbq-{build} {setting} against {label}: {len(diff)} differing lines; {len(b)} lines')
            for l in diff:
                print('    ' + l.rstrip('\n'))
