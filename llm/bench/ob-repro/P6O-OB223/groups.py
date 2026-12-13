#!/usr/bin/env python3
# P6O-OB223/groups.py OUT_DIR: the cases of OUT_DIR/summary.tsv that did
# the same thing, one line per prefix, array and outcome (exit status, the
# first line of the output without the case's label or, for a report of
# AddressSanitizer, the kind of access and the first three frames, and
# whether the list after the type object was as made after two
# collections), with the settings that gave it and the ops.
import collections
import csv
import re
import sys

out_dir = sys.argv[1]
rows = list(csv.reader(open(f'{out_dir}/summary.tsv'), delimiter='\t', quoting=csv.QUOTE_NONE))[1:]
groups = collections.OrderedDict()
for prefix_name, setting, case_label, exit_status, output in rows:
    name_parts = case_label.split(':')[0].split()
    output_lines = output.split(' | ')
    if len(name_parts) == 2:
        key = (prefix_name, 'concrete', f'exit {exit_status}, {len(output_lines)} lines of output')
        groups.setdefault(key, {}).setdefault(setting, []).append('all')
        continue
    is_hot = name_parts[1] == 'hot'
    op_name, array_kind = (name_parts[2], name_parts[3] + ', 1000 times') if is_hot else (name_parts[1], name_parts[2])
    first_line = re.sub(r'^[a-z0-9_]+, [a-z]+ type object(, \d+ times)?: ', r'\1: ', output_lines[0]).lstrip(':, ')
    if is_hot and len(output_lines) > 1 and ' times: ' in output_lines[1]:
        first_line += ' (and other outcomes)'
    if 'AddressSanitizer' in output:
        frames = re.findall(r'#[0-3] (?:ADDRESS in )?([A-Za-z_0-9.()]+)', output)
        access = 'WRITE' if 'WRITE memory' in output else ('READ' if 'READ memory' in output else 'unknown access')
        first_line = f'AddressSanitizer SEGV, {access}: ' + ' < '.join(frame.split('.')[-1] for frame in frames[:3])
    list_state = 'list as made' if output.endswith('after two collections: 3 (7 8 9) | end') else 'did not reach the end'
    key = (prefix_name, array_kind, f'exit {exit_status}: {first_line} [{list_state}]')
    groups.setdefault(key, {}).setdefault(setting, []).append(op_name)
for (prefix_name, array_kind, outcome), by_setting in groups.items():
    settings = list(by_setting)
    for setting in settings:
        same_settings = [other for other in settings if by_setting[other] == by_setting[setting]]
        if same_settings[0] != setting:
            continue
        print(f'{prefix_name}\t{array_kind}\t{"+".join(same_settings)}\t{outcome}\t{" ".join(by_setting[setting])}')
