#!/usr/bin/env python3
"""grid-check-growth.py BEFORE AFTER: compares two outputs of
cfix-repro/B-buf-grid.nqp, BEFORE from a build with PR #2080's three commits
and AFTER from a build that also has "Grow VMArray write_buf by the elements
a write covers" (and the message commit).

The added commit changes one thing: a write that grows the array grows it to
offset + ceil(size / element size) elements, where it grew to offset + size.
So for every line of the grid this script requires:

  - a line that is not a write ("W ...") is identical in both outputs;
  - a write that printed "ok" and differs: BEFORE reports offset + size
    elements, AFTER reports offset + ceil(size / es) elements, and the
    elements AFTER prints are the first ones BEFORE printed (BEFORE's extra
    elements are all zero);
  - a write that died with "Unable to allocate an array of N elements" and
    differs: N is offset + size in BEFORE and offset + ceil(size / es) in
    AFTER;
  - a write that died with the old refusal text may differ only in the
    message, "requires an integer type" against "requires an integer or num
    type";
  - any other difference is a violation.

Prints counts per category and every violation; exit status 1 if there is
any violation.
"""
import re
import sys

ELEMENT_SIZE = {'int8': 1, 'uint8': 1, 'int16': 2, 'uint16': 2, 'int32': 4, 'uint32': 4,
                'int64': 8, 'uint64': 8, 'num32': 4, 'num64': 8}
CASE = re.compile(r'^W kind=(\w+) start=(-?\d+) elems=(-?\d+) off=(-?\d+) size=(-?\d+): (.*)$')
OK = re.compile(r'^ok, elems (\d+):(.*)$')
ALLOC = re.compile(r'^DIED Unable to allocate an array of (\d+) elements(.*)$')


def ceil_div(numerator, denominator):
    return numerator // denominator + (numerator % denominator != 0)


def main():
    before_lines = open(sys.argv[1]).read().splitlines()
    after_lines = open(sys.argv[2]).read().splitlines()
    counts = {}
    violations = []

    def count(category):
        counts[category] = counts.get(category, 0) + 1

    if len(before_lines) != len(after_lines):
        violations.append(f'line counts differ: {len(before_lines)} against {len(after_lines)}')
    for line_number, (before, after) in enumerate(zip(before_lines, after_lines), 1):
        if before == after:
            count('identical')
            continue
        before_case, after_case = CASE.match(before), CASE.match(after)
        if not before_case or not after_case or before_case.groups()[:5] != after_case.groups()[:5]:
            violations.append(f'{line_number}: differs and is not the same write case: {after[:100]}')
            continue
        kind, _start, _elems, offset, size = before_case.groups()[:5]
        offset, size = int(offset), int(size)
        element_size = ELEMENT_SIZE.get(kind)
        before_rest, after_rest = before_case.group(6), after_case.group(6)
        if element_size is None:
            violations.append(f'{line_number}: unknown kind {kind}')
            continue
        expected_before = offset + size
        expected_after = offset + ceil_div(size, element_size)

        before_ok, after_ok = OK.match(before_rest), OK.match(after_rest)
        if before_ok and after_ok:
            before_values, after_values = before_ok.group(2).split(), after_ok.group(2).split()
            problems = []
            if int(before_ok.group(1)) != expected_before:
                problems.append(f'before elems {before_ok.group(1)}, expected {expected_before}')
            if int(after_ok.group(1)) != expected_after:
                problems.append(f'after elems {after_ok.group(1)}, expected {expected_after}')
            if before_values[:len(after_values)] != after_values:
                problems.append('after is not a prefix of before')
            if any(float(value) != 0 for value in before_values[len(after_values):]):
                problems.append('before has non-zero elements past the after length')
            if problems:
                violations.append(f'{line_number}: {"; ".join(problems)}: {after[:100]}')
            else:
                count('W grows, fewer elements after')
            continue

        before_alloc, after_alloc = ALLOC.match(before_rest), ALLOC.match(after_rest)
        if before_alloc and after_alloc:
            if (int(before_alloc.group(1)) == expected_before and int(after_alloc.group(1)) == expected_after
                    and before_alloc.group(2) == after_alloc.group(2)):
                count('W refused allocation, smaller count after')
            else:
                violations.append(f'{line_number}: allocation counts {before_alloc.group(1)} / '
                                  f'{after_alloc.group(1)}, expected {expected_before} / {expected_after}')
            continue

        if before_rest.replace('requires an integer type', 'requires an integer or num type') == after_rest:
            count('W refused kind, message text only')
            continue
        violations.append(f'{line_number}: unexplained difference: {before[:90]} || {after[:90]}')

    for category in sorted(counts):
        print(f'{counts[category]:6d}  {category}')
    for violation in violations:
        print('VIOLATION', violation)
    print(f'violations: {len(violations)}')
    sys.exit(1 if violations else 0)


if __name__ == '__main__':
    main()
