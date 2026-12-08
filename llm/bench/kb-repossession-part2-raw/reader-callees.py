#!/usr/bin/env python3
# reader-callees.py FILE: the functions that the reader half of
# src/6model/serialization.c calls and that are defined elsewhere, for the
# list of calls that can throw (kb-repossession-part2.md, section 5).
# The reader half: from the definition of fail_deserialize to the end of
# the file. Comments, string and character literals are removed; an
# identifier followed by "(" is a call (or a macro), and "->name(" or
# ".name(" a call through a function pointer. Printed: the identifiers that
# the file does not define itself, C's keywords left out, one a line with
# the number of calls; then the names called through a pointer.
import re
import sys

text = open(sys.argv[1]).read()
text = re.sub(r'/\*.*?\*/', lambda found: '\n' * found.group(0).count('\n'), text, flags=re.S)
text = re.sub(r'//[^\n]*', '', text)
text = re.sub(r'"(\\.|[^"\\])*"', '""', text)
text = re.sub(r"'(\\.|[^'\\])'", "' '", text)
defined_here = set(re.findall(r'^(?:[A-Za-z_][A-Za-z0-9_ \*]*?)\b([A-Za-z_][A-Za-z0-9_]*)\s*\([^;{]*\)\s*(?:MVM_NO_RETURN_ATTRIBUTE[^;{]*)?\{', text, flags=re.M))
reader_half = text[text.index('static void fail_deserialize'):]
keywords = {'if', 'for', 'while', 'switch', 'return', 'sizeof', 'defined'}
direct = {}
through_pointer = {}
for found in re.finditer(r'(->|\.)?\s*\b([A-Za-z_][A-Za-z0-9_]*)\s*\(', reader_half):
    name = found.group(2)
    if found.group(1):
        through_pointer[name] = through_pointer.get(name, 0) + 1
    elif name not in keywords and name not in defined_here:
        direct[name] = direct.get(name, 0) + 1
print('# defined elsewhere, called directly: %d names' % len(direct))
for name in sorted(direct):
    print('%s\t%d' % (name, direct[name]))
print('# called through a pointer: %d names' % len(through_pointer))
for name in sorted(through_pointer):
    print('%s\t%d' % (name, through_pointer[name]))
