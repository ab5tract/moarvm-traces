#!/usr/bin/env python3
# profile.py RECORD_DIR [--addresses=SIDE:LOW-HIGH]: where the samples of the
# `perf record -e cycles:u` runs of modes.py --record fall.
# For every <side>-<run>.data: `perf script -F ip,dso`; a sample inside
# libmoar.so is turned into the library's link-time address with the run's
# own .maps (address - start of the executable mapping + its file offset +
# 0x1000: .text's address is its file offset + 0x1000 in these libraries)
# and the counts per address are written to <side>-<run>.samples.tsv, which
# is what the record keeps (the .data files are not kept) and what a later
# call reads. A sample is charged to the nearest exported symbol at or below
# it (`nm -D`; the libraries are stripped, so a static function is charged
# to the exported one before it). perf samples at 4000 a second, so samples / 4000 is
# seconds.
# Prints, tab-separated: per side the runs with their seconds and sample
# counts; then per symbol the mean seconds a run of each side spends there
# and head minus control, largest differences first (the first side of
# runs.tsv is the control). With --addresses, instead: for that side, the
# mean samples per run at each address in the range (link-time, hex), for
# reading beside objdump. With --offsets=SYMBOL, instead: for every offset
# from the exported SYMBOL (up to the next exported symbol) that has
# samples, the mean samples per run on each side and head minus control;
# this lines the two libraries up when the code between the two symbols is
# the same instructions (listings/compare.sh).
import collections, csv, os, subprocess, sys, bisect

moarvm_dir = '/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM'
record_dir = sys.argv[1]
address_request = None
for option in sys.argv[2:]:
    if option.startswith('--addresses='):
        side_part, range_part = option[len('--addresses='):].split(':')
        low, high = [int(part, 16) for part in range_part.split('-')]
        address_request = (side_part, low, high)

def exported_symbols(side):
    listing = subprocess.run(['nm', '-D', '--defined-only', '%s/.superpowers/p6/%s/lib/libmoar.so' % (moarvm_dir, side)], capture_output=True, text=True).stdout
    symbols = sorted((int(fields[0], 16), fields[2]) for fields in (line.split() for line in listing.splitlines()) if len(fields) == 3 and fields[1] in 'Tt')
    return [address for address, name in symbols], [name for address, name in symbols]

def library_mapping(maps_path):
    for line in open(maps_path):
        fields = line.split()
        if len(fields) > 5 and fields[5].endswith('libmoar.so') and 'x' in fields[1]:
            start = int(fields[0].split('-')[0], 16)
            return start, int(fields[2], 16)
    raise SystemExit('no executable libmoar mapping in ' + maps_path)

with open(os.path.join(record_dir, 'runs.tsv')) as table:
    runs = [row for row in csv.DictReader(table, delimiter='\t') if row['seconds']]
sides = []
for row in runs:
    if row['side'] not in sides:
        sides.append(row['side'])
symbol_tables = {side: exported_symbols(side) for side in sides}
offsets_symbol = None
for option in sys.argv[2:]:
    if option.startswith('--offsets='):
        offsets_symbol = option[len('--offsets='):]
per_offset = {side: collections.Counter() for side in sides}
per_symbol = {side: collections.Counter() for side in sides}
per_address = collections.Counter()
other = {side: collections.Counter() for side in sides}
run_counts = collections.Counter()
run_lines = []
for row in runs:
    side, stem = row['side'], os.path.join(record_dir, '%s-%s' % (row['side'], row['run']))
    start, offset = library_mapping(stem + '.maps')
    addresses, names = symbol_tables[side]
    samples_path = stem + '.samples.tsv'
    if not os.path.exists(samples_path):
        script = subprocess.run(['perf', 'script', '-i', stem + '.data', '-F', 'ip,dso'], capture_output=True, text=True).stdout
        counts = collections.Counter()
        for line in script.splitlines():
            fields = line.split()
            if not fields:
                continue
            ip = int(fields[0], 16)
            dso = os.path.basename(fields[1].strip('()')) if len(fields) > 1 else ''
            counts[('libmoar.so', ip - start + offset + 0x1000) if dso == 'libmoar.so' else (dso, 0)] += 1
        with open(samples_path, 'w') as samples_file:
            samples_file.write('object\tlink_address\tsamples\n')
            for (dso, link_address), count in sorted(counts.items()):
                samples_file.write('%s\t%x\t%d\n' % (dso, link_address, count))
    total = inside = 0
    for sample_row in csv.DictReader(open(samples_path), delimiter='\t'):
        count = int(sample_row['samples'])
        total += count
        if sample_row['object'] == 'libmoar.so':
            inside += count
            link_address = int(sample_row['link_address'], 16)
            index = bisect.bisect_right(addresses, link_address) - 1
            per_symbol[side][names[index] if index >= 0 else '(before the first symbol)'] += count
            if index >= 0 and names[index] == offsets_symbol:
                per_offset[side][link_address - addresses[index]] += count
            if address_request and side == address_request[0] and address_request[1] <= link_address < address_request[2]:
                per_address[link_address] += count
        else:
            other[side][sample_row['object']] += count
    run_counts[side] += 1
    run_lines.append('\t'.join([side, row['run'], row['seconds'], str(total), str(inside)]))
if address_request:
    print('address\tmean_samples_per_run')
    for address in sorted(per_address):
        print('%x\t%.1f' % (address, per_address[address] / run_counts[address_request[0]]))
    sys.exit(0)
if offsets_symbol:
    control, head = sides[0], sides[1]
    print('offset\t%s_address\t%s_address\t%s_samples\t%s_samples\thead_minus_control' % (control, head, control, head))
    base_address = {side: symbol_tables[side][0][symbol_tables[side][1].index(offsets_symbol)] for side in sides}
    for offset in sorted(set(per_offset[control]) | set(per_offset[head])):
        control_mean, head_mean = per_offset[control][offset] / run_counts[control], per_offset[head][offset] / run_counts[head]
        print('+0x%x\t%x\t%x\t%.1f\t%.1f\t%+.1f' % (offset, base_address[control] + offset, base_address[head] + offset, control_mean, head_mean, head_mean - control_mean))
    sys.exit(0)
print('side\trun\tseconds\tsamples\tsamples_in_libmoar')
print('\n'.join(run_lines))
print()
control, head = sides[0], sides[1]
print('symbol\t%s_seconds\t%s_seconds\thead_minus_control_ms' % (control, head))
rows = []
for name in set(per_symbol[control]) | set(per_symbol[head]):
    control_seconds = per_symbol[control][name] / run_counts[control] / 4000
    head_seconds = per_symbol[head][name] / run_counts[head] / 4000
    rows.append((head_seconds - control_seconds, name, control_seconds, head_seconds))
for difference, name, control_seconds, head_seconds in sorted(rows, key=lambda item: -abs(item[0])):
    if control_seconds + head_seconds >= 0.002:
        print('%s\t%.4f\t%.4f\t%+.1f' % (name, control_seconds, head_seconds, 1000 * difference))
for side in sides:
    print('# outside libmoar, %s: %s' % (side, ', '.join('%s %.4f s' % (name, count / run_counts[side] / 4000) for name, count in other[side].most_common(6))))
