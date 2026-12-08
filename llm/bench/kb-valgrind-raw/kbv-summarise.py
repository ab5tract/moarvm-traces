#!/usr/bin/env python3
"""kbv-summarise.py REPORT_FILE...: one row per case of the report files that
ob-repro/KB2-repossession/run.sh writes (<prefix>.<setting>.txt), for runs
under valgrind (kbv-kb2.sh; record: kb-valgrind.md). The counterpart of
kb-asan-raw/summarise-reports.py.

A case is the text from a line "--- <case>: ..." to its line "exit: <n>".
A valgrind error is a block of lines "==<pid>== ..." that ends with an empty
"==<pid>==" line; "Thread <n>:" lines are not part of it.

Per case, tab-separated on standard output:
  file, case, exit status,
  errors: how many error blocks valgrind printed, and how many of them are
      of a kind in NOISE_KINDS (see there),
  first: the first error that is not noise ("-" when there is none): its
      first line ("Invalid read of size 8", "Process terminating with
      default action of signal 11 (SIGSEGV)"),
  frames: the first FRAME_COUNT frames of its stack that are not valgrind's
      own replacement functions (function and file:line; frames inlined
      into one address are joined by "/"),
  address: what valgrind says the address is ("0 bytes inside a block of
      size 112 free'd"), then the first frame of the stack that follows it
      (where the block was freed or allocated),
  kinds: every kind of error in the case with its count, noise included,
  output: the program's own lines, joined by " | ".
With --noise-is-error nothing is treated as noise.
"""
import re
import sys

FRAME_COUNT = 5
# Kinds that are reported on programs without a defect (kb-valgrind.md,
# "The noise"); they are counted and never chosen as a case's first error.
NOISE_KINDS = ['realloc() with size 0']

line_pattern = re.compile(r'^==(\d+)== ?(.*)$')
frame_pattern = re.compile(r'^\s+(?:at|by) (0x[0-9A-Fa-f]+): (.*)$')
replacement_marker = 'vgpreload_'


def short_frame(frame_text):
    match = re.match(r'^(.*) \((in )?([^()]*)\)$', frame_text)
    if not match:
        return frame_text
    function_name, location_text = match.group(1), match.group(3)
    location_text = re.sub(r'^.*/\.superpowers/kbv/', '', location_text)
    location_text = re.sub(r'^src/zig/', '', location_text)
    location_text = re.sub(r'^o/[0-9a-f]{32}/', '', location_text)
    if function_name.startswith('6model.reprs.') or function_name.startswith('core.') or function_name.startswith('gc.'):
        # a Zig generic's full name; its last component is the function
        function_name = re.sub(r'\(.*\)', '', function_name).split('.')[-1]
    return '%s %s' % (function_name, location_text)


def frames_of(block_lines):
    """The stack that starts at block_lines[0]: a list of frames, each the
    functions inlined at one address joined by '/'."""
    frames = []
    previous_address = None
    for block_line in block_lines:
        match = frame_pattern.match(block_line)
        if not match:
            break
        frame_address, frame_text = match.group(1), match.group(2)
        if replacement_marker in frame_text:
            continue
        if frame_address == previous_address and frames:
            frames[-1] = '%s / %s' % (frames[-1], short_frame(frame_text))
        else:
            frames.append(short_frame(frame_text))
        previous_address = frame_address
    return frames


def kind_of(first_line):
    for noise_kind in NOISE_KINDS:
        if first_line.startswith(noise_kind):
            return noise_kind
    return first_line


def summarise_case(case_lines, noise_kinds):
    own_output = []
    blocks = []
    current_block = None
    for line in case_lines:
        match = line_pattern.match(line)
        if not match:
            if line.strip():
                own_output.append(line.strip())
            continue
        text = match.group(2)
        if not text.strip():
            current_block = None
            continue
        if re.match(r'^Thread \d+.*:$', text):
            continue
        if current_block is None:
            current_block = []
            blocks.append(current_block)
        current_block.append(text)

    kind_counts = {}
    first_block = None
    noise_count = 0
    for block in blocks:
        block_kind = kind_of(block[0])
        kind_counts[block_kind] = kind_counts.get(block_kind, 0) + 1
        if block_kind in noise_kinds:
            noise_count += 1
        elif first_block is None:
            first_block = block
    first = frames = address = '-'
    if first_block is not None:
        first = first_block[0]
        stack_start = 1
        # "Process terminating" is followed by an indented line before its stack.
        while stack_start < len(first_block) and not frame_pattern.match(first_block[stack_start]):
            if first == first_block[0] and first.startswith('Process terminating'):
                first = '%s: %s' % (first_block[0], first_block[stack_start].strip())
            stack_start += 1
        frames = ' < '.join(frames_of(first_block[stack_start:])[:FRAME_COUNT]) or '-'
        for line_index in range(1, len(first_block)):
            block_line = first_block[line_index]
            if re.match(r'^ (Address|Block was|Uninitialised value was)', block_line):
                address = re.sub(r'^Address 0x[0-9A-Fa-f]+ is ', '', block_line.strip())
                following_frames = frames_of(first_block[line_index + 1:])
                if following_frames:
                    address = '%s: %s' % (address, ' < '.join(following_frames[:2]))
                break
    kinds = '; '.join('%d x %s' % (count, kind) for kind, count in kind_counts.items()) or '-'
    return [
        '%d (%d noise)' % (len(blocks), noise_count), first, frames, address, kinds, ' | '.join(own_output),
    ]


def main():
    arguments = sys.argv[1:]
    noise_kinds = NOISE_KINDS
    if arguments and arguments[0] == '--noise-is-error':
        noise_kinds = []
        arguments = arguments[1:]
    print('\t'.join(['file', 'case', 'exit', 'errors', 'first', 'frames', 'address', 'kinds', 'output']))
    for report_path in arguments:
        report_name = report_path.rsplit('/', 1)[-1]
        case_name = None
        case_lines = []
        with open(report_path, errors='replace') as report_file:
            for line in report_file:
                line = line.rstrip('\n')
                if line.startswith('--- '):
                    case_name = line[4:]
                    case_lines = []
                elif line.startswith('exit: ') and case_name is not None:
                    row = [report_name, case_name, line[6:]] + summarise_case(case_lines, noise_kinds)
                    print('\t'.join(row))
                    case_name = None
                elif case_name is not None:
                    case_lines.append(line)


if __name__ == '__main__':
    main()
