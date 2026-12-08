#!/usr/bin/env python3
# short-report.py: a case's output on standard input, shortened so that two
# runs and two commits can be compared. A backtrace's lines (they name files
# of the runner) and the shell's note of a core dump are dropped. From the
# first line of a report of AddressSanitizer or LeakSanitizer on, one line a
# block is kept and nothing else: for a leak its kind, bytes and objects,
# for another report its first line without the process number and
# addresses; each with the first frame that is in MoarVM's own sources and
# is not one of its allocation wrappers (function and file, no line number).
import re
import sys

frame = re.compile(r'^\s+#\d+ 0x[0-9a-f]+ in (\S+) (\S+)')
own_source = re.compile(r'/MoarVM/(\./)?src/')
allocation_wrappers = ('MVM_malloc', 'MVM_calloc', 'MVM_realloc', 'MVM_recalloc')
lines = sys.stdin.read().split('\n')
out = []
in_report = False
index = 0
while index < len(lines):
    line = lines[index]
    index += 1
    if re.match(r'^ *(at|from) ', line) or line.startswith('timeout: the monitored command dumped core'):
        continue
    if line.startswith('AddressSanitizer:DEADLYSIGNAL') or re.match(r'^=+$', line) and len(line) > 20:
        in_report = True
        continue
    leak = re.match(r'^(Direct|Indirect) leak of (\d+) byte\(s\) in (\d+) object\(s\)', line)
    report = re.match(r'^==\d+==ERROR: (\S+): (.*)', line)
    if leak or report:
        in_report = True
        where = 'elsewhere'
        while index < len(lines) and lines[index].strip():
            found = frame.match(lines[index])
            if found and where == 'elsewhere' and own_source.search(found.group(2)) and found.group(1) not in allocation_wrappers:
                # A local function's name can carry a number of the build.
                function_name = re.sub(r'\.\d+$', '', found.group(1))
                where = 'in %s %s' % (function_name, found.group(2).split('/')[-1].split(':')[0])
            index += 1
        if leak:
            out.append('LeakSanitizer: %s, %s byte(s) in %s object(s), %s' % (leak.group(1), leak.group(2), leak.group(3), where))
        elif report.group(1) != 'LeakSanitizer':
            what = re.sub(r' \(pc .*\)$', '', re.sub(r'0x[0-9a-f]+', 'ADDRESS', report.group(2)))
            out.append('%s: %s, %s' % (report.group(1), what, where))
        continue
    if not in_report:
        out.append(line)
while out and out[-1] == '':
    out.pop()
print('\n'.join(out))
