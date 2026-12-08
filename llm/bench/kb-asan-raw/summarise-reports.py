#!/usr/bin/env python3
"""summarise-reports.py REPORT_FILE...: one row per case of the report files
that ob-repro/KB2-repossession/run.sh writes (<prefix>.<setting>.txt), for
runs on an AddressSanitizer build (record: kb-asan.md).

A case is the text from a line "--- <case>: ..." to its line "exit: <n>".
Per case, tab-separated on standard output:
  file, case, exit status, the kind of the first AddressSanitizer error
  ("-" when the runtime reported nothing), the access ("READ of size 8"),
  the first frames of the access's stack that are not the runtime's own
  (function and file:line, at most FRAME_COUNT), what the address is
  ("0 bytes inside of 16-byte region", "SEGV on unknown address ..."),
  the first such frame of the "freed by" stack and of the "allocated by"
  stack, and the program's own output lines (those before the report).
"""
import re
import sys

FRAME_COUNT = 4
frame_pattern = re.compile(r'^\s+#(\d+) 0x[0-9a-f]+ (?:in (\S+) )?(.*)$')
runtime_marker = 'compiler-rt/lib/'


def short_location(location_text):
    location_text = location_text.strip()
    location_text = re.sub(r'\s*\(BuildId: [0-9a-f]+\)', '', location_text)
    location_text = re.sub(r'^.*/MoarVM/(?:\./)?(src|3rdparty)/', r'\1/', location_text)
    location_text = re.sub(r'^/tmp/[^/]+/suites/(nqp|rakudo)/', r'\1/', location_text)
    location_text = re.sub(r'^\((.*)\)$', r'\1', location_text)
    location_text = re.sub(r'^.*/\.superpowers/pb/', '', location_text)
    return location_text


def frames_of(stack_lines):
    frames = []
    for stack_line in stack_lines:
        match = frame_pattern.match(stack_line)
        if not match:
            break
        function_name, location_text = match.group(2), match.group(3)
        if runtime_marker in location_text:
            continue
        frames.append('%s %s' % (function_name or '?', short_location(location_text)))
    return frames


def summarise_case(case_lines):
    kind = access = located = freed_by = allocated_by = '-'
    access_frames = []
    own_output = []
    seen_report = False
    for line_index, line in enumerate(case_lines):
        if 'ERROR: AddressSanitizer' in line or 'ERROR: LeakSanitizer' in line:
            if not seen_report:
                seen_report = True
                after_error = line.split('ERROR: ', 1)[1]
                kind_match = re.match(r'(AddressSanitizer|LeakSanitizer): (\S+)(.*)', after_error)
                kind = kind_match.group(2)
                if kind == 'SEGV':
                    located = ('SEGV' + kind_match.group(3)).split(' (pc ')[0]
                elif kind in ('requested', 'attempting', 'failed'):
                    kind = after_error.split(': ', 1)[1][:70]
                if not re.match(r'^(READ|WRITE) of size', case_lines[line_index + 1] if line_index + 1 < len(case_lines) else ''):
                    access_frames = frames_of(case_lines[line_index + 1:])
                    if not access_frames:
                        # A SEGV report: hint lines stand between the error and the stack.
                        for later_index in range(line_index + 1, min(line_index + 6, len(case_lines))):
                            if frame_pattern.match(case_lines[later_index]):
                                access_frames = frames_of(case_lines[later_index:])
                                break
            continue
        if not seen_report:
            if line.strip() and not line.startswith('====='):
                own_output.append(line.strip())
            continue
        if re.match(r'^(READ|WRITE) of size', line) and access == '-':
            access = line.split(' at 0x')[0]
            access_frames = frames_of(case_lines[line_index + 1:])
        elif 'The signal is caused by' in line and access == '-':
            access = line.split('caused by a ')[1].rstrip('.').strip()
        elif ' is located ' in line and (located == '-' or located.startswith('SEGV')):
            located = line.split(' is located ', 1)[1].strip()
            located = re.sub(r' \[0x[0-9a-f]+,0x[0-9a-f]+\)', '', located)
        elif line.startswith('freed by thread') and freed_by == '-':
            frames = frames_of(case_lines[line_index + 1:])
            freed_by = frames[0] if frames else '?'
        elif (line.startswith('previously allocated by thread') or line.startswith('allocated by thread')) and allocated_by == '-':
            frames = frames_of(case_lines[line_index + 1:])
            allocated_by = frames[0] if frames else '?'
    return kind, access, ' < '.join(access_frames[:FRAME_COUNT]) or '-', located, freed_by, allocated_by, ' | '.join(own_output) or '-'


def main():
    print('\t'.join(['file', 'case', 'exit', 'kind', 'access', 'frames', 'address', 'freed by', 'allocated by', 'output before the report']))
    for report_path in sys.argv[1:]:
        file_name = report_path.rsplit('/', 1)[-1]
        case_name = None
        case_lines = []
        with open(report_path, errors='replace') as report_file:
            for raw_line in report_file:
                line = raw_line.rstrip('\n')
                if line.startswith('--- '):
                    case_name = line[4:]
                    case_lines = []
                elif line.startswith('exit: ') and case_name is not None:
                    row = summarise_case(case_lines)
                    print('\t'.join((file_name, case_name, line[6:]) + row))
                    case_name = None
                elif case_name is not None:
                    case_lines.append(line)


if __name__ == '__main__':
    main()
