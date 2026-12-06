#!/usr/bin/env python3
# PB-C-run.py NQP_BIN LIBMOAR_DIR [LOADS]: the leak of area C (OB36), measured
# from the allocator's own statistics.
#
# Runs PB-C-deserialize-leak.nqp four times against the libmoar of
# LIBMOAR_DIR (P6int and P6num, each with the blob whose read throws after
# the REPR data is allocated, `in`, and with the one whose read throws before
# it, `before`), LOADS failing loads each (default 100000), with
# MIMALLOC_SHOW_STATS=1 (mimalloc, which libmoar is built with, then prints
# at exit, per size class, the bytes still allocated) and MVM_SPESH_DISABLE=1
# (so that the two runs of a pair do the same work and differ only in the
# blob).
#
# Prints the program's own lines of each run, then per REPR the size classes
# whose bytes still allocated differ between `in` and `before` by more than
# 2 bytes per load, the sum of the differences over all size classes per
# load, and the verdict: "verdict: BUG in N of 2 checks" when a REPR keeps 8
# bytes per load or more (the REPR data is 16 bytes for P6int and 14 for
# P6num, a 16-byte block each), else "verdict: fixed (2 checks)".
# The statistics are printed rounded (to 0.1 KiB or 0.1 MiB), so the figure
# per load is good to about 1 byte at 100000 loads.
# Exit 0 always; 64 on misuse.
import os, re, subprocess, sys

UNITS = {'B': 1, 'KiB': 1024, 'MiB': 1024 ** 2, 'GiB': 1024 ** 3}
PROGRAM = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'PB-C-deserialize-leak.nqp')

def quantities(words):
    """The numbers of a statistics line, each scaled by the unit after it."""
    values, index = [], 0
    while index < len(words):
        try:
            value = float(words[index])
        except ValueError:
            break
        index += 1
        if index < len(words) and words[index] in UNITS:
            value *= UNITS[words[index]]
            index += 1
        values.append(value)
    return values

def run_once(nqp_bin, libmoar_dir, loads, repr_name, variant):
    """The program's lines and {block size: bytes still allocated}."""
    environment = {name: value for name, value in os.environ.items()
                   if not re.match(r'MVM_|NQP_|RAKU|PERL6|MIMALLOC_|LD_PRELOAD', name)}
    environment.update(LD_LIBRARY_PATH=libmoar_dir, MIMALLOC_SHOW_STATS='1', MVM_SPESH_DISABLE='1')
    finished = subprocess.run([nqp_bin, PROGRAM, str(loads), repr_name, variant], env=environment,
                              stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, timeout=1200)
    program_lines, still_allocated = [], {}
    in_statistics = False
    for line in finished.stdout.splitlines():
        if line.startswith('subproc ') or line.lstrip().startswith('blocks '):
            in_statistics = True
        bin_line = re.match(r'\s*bin \w\s+\d+\s*:\s*(.*)', line)
        if bin_line:
            values = quantities(bin_line.group(1).split())
            # peak, total, current, block size, number of allocations
            if len(values) >= 4:
                still_allocated[int(values[3])] = values[2]
        elif not in_statistics:
            program_lines.append(line)
    if finished.returncode != 0:
        program_lines.append('exit status %d' % finished.returncode)
    return program_lines, still_allocated

def main():
    if len(sys.argv) not in (3, 4):
        print('usage: PB-C-run.py NQP_BIN LIBMOAR_DIR [LOADS]', file=sys.stderr)
        sys.exit(64)
    nqp_bin, libmoar_dir = sys.argv[1], sys.argv[2]
    loads = int(sys.argv[3]) if len(sys.argv) == 4 else 100000
    checks = bugs = 0
    for repr_name in ('P6int', 'P6num'):
        allocated = {}
        for variant in ('in', 'before'):
            program_lines, allocated[variant] = run_once(nqp_bin, libmoar_dir, loads, repr_name, variant)
            for line in program_lines:
                print('run %s %s: %s' % (repr_name, variant, line))
        if not allocated['in'] or not allocated['before']:
            print('%s: no allocator statistics were printed (is libmoar built with mimalloc?)' % repr_name)
            checks += 1
            bugs += 1
            continue
        difference_sum = 0.0
        for block_size in sorted(set(allocated['in']) | set(allocated['before'])):
            difference = allocated['in'].get(block_size, 0.0) - allocated['before'].get(block_size, 0.0)
            difference_sum += difference
            if abs(difference) > 2 * loads:
                print('%s: blocks of %d bytes: %.0f bytes still allocated after `in`, %.0f after `before`: %.1f bytes per load'
                      % (repr_name, block_size, allocated['in'].get(block_size, 0.0), allocated['before'].get(block_size, 0.0), difference / loads))
        per_load = difference_sum / loads
        checks += 1
        mark = 'as fixed'
        if per_load >= 8:
            bugs += 1
            mark = 'BUG'
        print('%s: %d failing loads whose read throws after the REPR data is allocated keep %.1f bytes per load more than %d whose read throws before it [fixed: under 8] %s'
              % (repr_name, loads, per_load, loads, mark))
    print('verdict: BUG in %d of %d checks' % (bugs, checks) if bugs else 'verdict: fixed (%d checks)' % checks)

main()
