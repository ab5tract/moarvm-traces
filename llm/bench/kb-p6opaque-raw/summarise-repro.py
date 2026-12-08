#!/usr/bin/env python3
# summarise-repro.py compare SUMMARY.tsv PREFIX_A PREFIX_B
#   the rows of a summary of ob-repro/KB3-p6opaque/run.sh whose exit status
#   or output differs between two prefixes, and the number of rows compared.
#   Left out of the comparison is the line of shadow memory that an
#   AddressSanitizer report prints ("=>ADDRESS: fa fa 00 ..."): it shows the
#   neighbouring blocks of the heap, which differ from build to build
# summarise-repro.py leaks SUMMARY.tsv
#   per row whose case begins with "leak": the exit status and what
#   LeakSanitizer reported, as "<bytes> byte(s) in <blocks> object(s)" per
#   place, direct and indirect. The place is the innermost frame of the
#   allocation's stack that is in P6opaque.c ("in <function>
#   P6opaque.c:<line>": the allocating line itself for P6opaque's own
#   MVM_malloc and MVM_calloc calls, or the line of a call into the reader
#   that allocated further down), or "elsewhere" when no frame is in
#   P6opaque.c
import collections
import re
import sys

mode, summary_path = sys.argv[1], sys.argv[2]
rows = [line.rstrip('\n').split('\t') for line in open(summary_path)][1:]
if mode == 'compare':
    prefix_a, prefix_b = sys.argv[3], sys.argv[4]
    by_prefix = {prefix_a: {}, prefix_b: {}}
    for prefix_name, setting, case_name, exit_status, output in rows:
        if prefix_name in by_prefix:
            output = ' | '.join(part for part in output.split(' | ') if not part.startswith('=>ADDRESS:'))
            by_prefix[prefix_name][(setting, case_name)] = (exit_status, output)
    differing = 0
    for key, row_a in by_prefix[prefix_a].items():
        row_b = by_prefix[prefix_b].get(key)
        if row_a != row_b:
            differing += 1
            print('%s, %s' % key)
            print('    %s: exit %s: %s' % (prefix_a, row_a[0], row_a[1][:300]))
            if row_b:
                print('    %s: exit %s: %s' % (prefix_b, row_b[0], row_b[1][:300]))
            else:
                print('    %s: no such row' % prefix_b)
    print('%d rows of %s compared with %s: %d differ' % (len(by_prefix[prefix_a]), prefix_a, prefix_b, differing))
elif mode == 'leaks':
    for prefix_name, setting, case_name, exit_status, output in rows:
        if not case_name.startswith('leak '):
            continue
        parts = output.split(' | ')
        places = collections.OrderedDict()
        index = 0
        while index < len(parts):
            match = re.match(r'(Direct|Indirect) leak of (\d+) byte\(s\) in (\d+) object\(s\) allocated from:', parts[index])
            if match:
                place = 'elsewhere'
                if index + 1 < len(parts) and parts[index + 1].startswith('    in '):
                    place = parts[index + 1].strip()
                key = (match.group(1), place)
                bytes_and_blocks = places.setdefault(key, [0, 0])
                bytes_and_blocks[0] += int(match.group(2))
                bytes_and_blocks[1] += int(match.group(3))
            index += 1
        short_case = re.sub(r' ASAN_OPTIONS=\S+', '', case_name)
        print('%s %s, %s: exit %s' % (prefix_name, setting, short_case, exit_status))
        if not places:
            print('    no leak reported')
        for (kind, place), (byte_count, block_count) in places.items():
            print('    %s: %d byte(s) in %d object(s), %s' % (kind, byte_count, block_count, place))
else:
    sys.exit('unknown mode ' + mode)
