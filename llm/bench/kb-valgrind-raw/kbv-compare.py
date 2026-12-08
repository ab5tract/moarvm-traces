#!/usr/bin/env python3
"""kbv-compare.py ORDINARY_SUMMARY ASAN_TSV VALGRIND_TSV [VALGRIND_BLOCKING_TSV]:
the reproductions of ob-repro/KB2-repossession under AddressSanitizer and
under valgrind, side by side (record: kb-valgrind.md).

  ORDINARY_SUMMARY       summary.tsv that run.sh wrote for the ordinary
                         builds (prefixes kb1-c4, kb1-zz): the exit statuses
  ASAN_TSV               output of kb-asan-raw/summarise-reports.py for the
                         AddressSanitizer builds (kba-c4, kba-zz)
  VALGRIND_TSV           output of kbv-summarise.py for the valgrind builds
                         (kbv-c4, kbv-zz), specialiser on and off
  VALGRIND_BLOCKING_TSV  the same for the run with MVM_SPESH_BLOCKING=1
                         (only its rows with the specialiser on are used)

A case is compared per build (c4: the four REPRs in C; zz: in Zig) and
setting (spesh, nospesh). An instrument "reports" a case when its
summary has an error for it; a valgrind report includes the fault it
prints for a segmentation fault, as an AddressSanitizer SEGV report does.

Standard output, markdown: one table row per case. A cell names what the
instrument said first and where; builds and settings that agree are
written once. The last column: "both", "neither", "valgrind only",
"AddressSanitizer only", or the builds and settings where they differ.
With --tsv as the first argument: one line per case, build and setting
instead (case, build, setting, ordinary exit, AddressSanitizer exit and
report, valgrind exit and report, who reports).
"""
import re
import sys

BUILDS = ['c4', 'zz']
SETTINGS = ['spesh', 'nospesh']


def case_key(case_text):
    """'width: ...: A=1 use-width.nqp' -> 'width: ...' (the name run.sh gave)."""
    return re.sub(r': [^:]*$', '', case_text)


def read_tsv(path):
    with open(path, errors='replace') as tsv_file:
        header = tsv_file.readline().rstrip('\n').split('\t')
        return [dict(zip(header, line.rstrip('\n').split('\t'))) for line in tsv_file]


def build_and_setting(file_name):
    match = re.match(r'^k\w+-(c4|zz)\.(spesh|nospesh)\.txt$', file_name)
    return (match.group(1), match.group(2)) if match else (None, None)


def first_frame(frames_text):
    frame = frames_text.split(' < ')[0]
    frame = re.sub(r'^(\S+) src/', r'\1 ', frame)
    frame = re.sub(r'(:\d+):\d+$', r'\1', frame)
    return frame


def asan_cell(row):
    if row is None:
        return None
    if row['kind'] == '-':
        return 'exit %s, no report' % row['exit']
    text = row['kind']
    if row['kind'] == 'SEGV':
        text = 'SEGV (%s)' % row['access'].replace(' memory access', '')
    elif row['access'] != '-':
        text = '%s, %s' % (row['kind'], row['access'])
        if row['address'] != '-':
            text = '%s, %s' % (text, row['address'])
    text = '%s in `%s`' % (text, first_frame(row['frames']))
    if row['freed by'] != '-':
        text = '%s, freed by `%s`' % (text, first_frame(row['freed by']))
    return 'exit %s: %s' % (row['exit'], text)


def valgrind_cell(row):
    if row is None:
        return None
    if row['output'].startswith('not run'):
        return None
    if row['first'] == '-':
        note = ''
        if not row['errors'].startswith('0 '):
            note = ' (%s)' % row['kinds']
        return 'exit %s, no report%s' % (row['exit'], note)
    text = '%s in `%s`' % (row['first'], first_frame(row['frames']))
    if row['address'] != '-':
        address = re.sub(r': (.*)$', lambda match: ' by `%s`' % first_frame(match.group(1)), row['address'])
        text = '%s, address %s' % (text, address)
    return 'exit %s: %s' % (row['exit'], text)


def reports(cell_text):
    return cell_text is not None and 'no report' not in cell_text


def collapse(cells):
    """cells: {(build, setting): text}. One text when all agree, otherwise
    per build (when its settings agree) or per build and setting."""
    present = {key: text for key, text in cells.items() if text is not None}
    if not present:
        return 'not run'
    if len(set(present.values())) == 1:
        return next(iter(present.values()))
    parts = []
    by_setting = {setting: {key: text for key, text in present.items() if key[1] == setting} for setting in SETTINGS}
    if all(len(set(texts.values())) == 1 for texts in by_setting.values() if texts):
        for setting in SETTINGS:
            if by_setting[setting]:
                parts.append('%s: %s' % (setting, next(iter(by_setting[setting].values()))))
        return '; '.join(parts)
    for build in BUILDS:
        build_cells = {key: text for key, text in present.items() if key[0] == build}
        if not build_cells:
            continue
        if len(set(build_cells.values())) == 1:
            parts.append('%s: %s' % (build, next(iter(build_cells.values()))))
        else:
            for setting in SETTINGS:
                if (build, setting) in build_cells:
                    parts.append('%s %s: %s' % (build, setting, build_cells[(build, setting)]))
    return '; '.join(parts)


def main():
    arguments = sys.argv[1:]
    as_tsv = bool(arguments) and arguments[0] == '--tsv'
    if as_tsv:
        arguments = arguments[1:]
    ordinary_path, asan_path, valgrind_path = arguments[:3]
    blocking_path = arguments[3] if len(arguments) > 3 else None

    ordinary = {}
    with open(ordinary_path, errors='replace') as summary_file:
        summary_file.readline()
        for line in summary_file:
            fields = line.rstrip('\n').split('\t')
            match = re.match(r'^kb1-(c4|zz)$', fields[0])
            if match:
                ordinary[(fields[2], match.group(1), fields[1])] = fields[3]

    def index_rows(path):
        indexed = {}
        case_order = []
        for row in read_tsv(path):
            build, setting = build_and_setting(row['file'])
            if build is None:
                continue
            key = case_key(row['case'])
            if key not in case_order:
                case_order.append(key)
            indexed[(key, build, setting)] = row
        return indexed, case_order

    asan_rows, _ = index_rows(asan_path)
    valgrind_rows, case_order = index_rows(valgrind_path)
    blocking_rows = index_rows(blocking_path)[0] if blocking_path else {}

    if as_tsv:
        print('\t'.join(['case', 'build', 'setting', 'ordinary exit', 'AddressSanitizer', 'valgrind', 'who reports']))
    else:
        columns = ['case', 'ordinary builds (exit, spesh/nospesh: c4, zz)', 'AddressSanitizer (`kba-c4`, `kba-zz`)', 'valgrind (`kbv-c4`, `kbv-zz`)']
        if blocking_path:
            columns.append('valgrind, specialiser on with `MVM_SPESH_BLOCKING=1`')
        columns.append('who reports')
        print('| %s |' % ' | '.join(columns))
        print('|%s|' % '|'.join(['---'] * len(columns)))
    totals = {}
    for key in case_order:
        asan_cells, valgrind_cells, blocking_cells, verdicts = {}, {}, {}, {}
        for build in BUILDS:
            for setting in SETTINGS:
                asan_text = asan_cell(asan_rows.get((key, build, setting)))
                valgrind_text = valgrind_cell(valgrind_rows.get((key, build, setting)))
                asan_cells[(build, setting)] = asan_text
                valgrind_cells[(build, setting)] = valgrind_text
                if setting == 'spesh':
                    blocking_cells[(build, setting)] = valgrind_cell(blocking_rows.get((key, build, setting)))
                if asan_text is None or valgrind_text is None:
                    verdict = 'not compared'
                elif reports(asan_text) and reports(valgrind_text):
                    verdict = 'both'
                elif reports(asan_text):
                    verdict = 'AddressSanitizer only'
                elif reports(valgrind_text):
                    verdict = 'valgrind only'
                else:
                    verdict = 'neither'
                verdicts[(build, setting)] = verdict
                totals[verdict] = totals.get(verdict, 0) + 1
                if as_tsv:
                    print('\t'.join([key, build, setting, ordinary.get((key, build, setting), '?'),
                                     asan_text or 'not run', valgrind_text or 'not run', verdict]))
        if as_tsv:
            continue
        ordinary_text = ', '.join('/'.join(ordinary.get((key, build, setting), '?') for setting in SETTINGS) for build in BUILDS)
        cells = [key, ordinary_text, collapse(asan_cells), collapse(valgrind_cells)]
        if blocking_path:
            cells.append(collapse(blocking_cells))
        cells.append(collapse(verdicts))
        print('| %s |' % ' | '.join(cells))
    print('', file=sys.stderr)
    for verdict, count in sorted(totals.items()):
        print('%s: %d of %d (case, build, setting)' % (verdict, count, sum(totals.values())), file=sys.stderr)


if __name__ == '__main__':
    main()
