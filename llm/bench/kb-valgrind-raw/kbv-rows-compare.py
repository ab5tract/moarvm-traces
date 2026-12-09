#!/usr/bin/env python3
"""kbv-rows-compare.py [--without-valgrind] REFERENCE_SUMMARY VALGRIND_SUMMARY PREFIX_MAP...: the
rows of a reproduction script's summary.tsv (prefix, setting, case, exit,
output) run under valgrind (kbv-kb2.sh, kbv-rows.sh) against the same
script's summary of an ordinary build (record: kb-valgrind.md; first used for
kb-p6opaque.md section 11.3).

  PREFIX_MAP  valgrind-prefix=reference-prefix, e.g. kbx-zz=kb5-zz

A row is "same" when the exit status and the output are equal. With
--without-valgrind (first argument) the output's lines of valgrind itself
("==<pid>==", or "==PID==" where the script replaced the number) and the
line "Segmentation fault (core dumped)" are left out of the valgrind side
first: the shim kb2-shims/nqp-under-valgrind starts valgrind as a child
when it times a case, so its shell reports a child's SIGSEGV in the case's
output, which the ordinary runner's does not. Rows of a
setting that was not run (the output "not run (KBV_KB2_SPESH_ONLY)") are
counted as not run and not compared. Prints one line per row that is not
the same, then one count line per prefix and setting. Exit 0.
"""
import re
import sys

valgrind_line = re.compile(r'^==(\d+|PID)==')


def read_summary(path):
    rows = {}
    with open(path, errors='replace') as summary_file:
        next(summary_file)
        for line in summary_file:
            fields = line.rstrip('\n').split('\t')
            while len(fields) < 5:
                fields.append('')
            rows[(fields[0], fields[1], fields[2])] = (fields[3], fields[4])
    return rows


def without_valgrind(output):
    return ' | '.join(field for field in output.split(' | ')
                      if not valgrind_line.match(field) and field != 'Segmentation fault (core dumped)')


def main():
    arguments = sys.argv[1:]
    strip_valgrind = arguments and arguments[0] == '--without-valgrind'
    if strip_valgrind:
        arguments = arguments[1:]
    reference_rows = read_summary(arguments[0])
    valgrind_rows = read_summary(arguments[1])
    prefix_map = dict(argument.split('=', 1) for argument in arguments[2:])
    counts = {}
    for (prefix, setting, case), (exit_status, output) in valgrind_rows.items():
        key = (prefix, setting)
        count = counts.setdefault(key, {'same': 0, 'differs': 0, 'not run': 0, 'no reference': 0})
        if output == 'not run (KBV_KB2_SPESH_ONLY)':
            count['not run'] += 1
            continue
        reference = reference_rows.get((prefix_map.get(prefix, prefix), setting, case))
        if reference is None:
            count['no reference'] += 1
            print('no reference\t%s\t%s\t%s\texit %s' % (prefix, setting, case, exit_status))
            continue
        if strip_valgrind:
            output = without_valgrind(output)
        if reference == (exit_status, output):
            count['same'] += 1
        else:
            count['differs'] += 1
            print('differs\t%s\t%s\t%s\tvalgrind exit %s: %s\treference exit %s: %s'
                  % (prefix, setting, case, exit_status, output, reference[0], reference[1]))
    for (prefix, setting), count in sorted(counts.items()):
        print('%s %s: %s' % (prefix, setting, ', '.join('%s %d' % (name, number) for name, number in count.items())))


main()
