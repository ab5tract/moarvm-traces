#!/usr/bin/env python3
"""The throw sites of P6opaque.c that the p6opaque programs reach.

    sites.py P6OPAQUE_C OUTPUT...

Each MVM_exception_throw_adhoc(_free) call of P6OPAQUE_C becomes a pattern
(its format string: %s any text, the integer conversions digits); a site is
reached by a program when a `DIED` line of the program's output carries a
message the pattern matches in full. Prints one line per site:
    <line>\t<programs, or "-">\t<first case that reached it>\t<format>
Two sites with the same format string cannot be told apart by their
message; they are printed with "(same text as <line>)".
"""
import re
import sys


def site_formats(source_text):
    sites = []
    for match in re.finditer(r'MVM_exception_throw_adhoc(?:_free)?\(\s*tc,\s*(?:waste,\s*)?((?:"(?:[^"\\]|\\.)*"\s*(?:PRI[du]64\s*)?)+)', source_text):
        line = source_text.count("\n", 0, match.start()) + 1
        pieces = re.findall(r'"((?:[^"\\]|\\.)*)"|(PRI[du]64)', match.group(1))
        format_text = "".join("lld" if macro else text for text, macro in pieces)
        sites.append((line, format_text))
    return sites


def pattern_of(format_text):
    out = []
    position = 0
    for match in re.finditer(r'%(?:ll)?[sdu]|%(?=lld)', format_text):
        out.append(re.escape(format_text[position:match.start()]))
        out.append(".*?" if match.group(0) == "%s" else "-?[0-9]+")
        position = match.end()
    out.append(re.escape(format_text[position:]))
    text = "".join(out).replace("\\%", "%")
    return re.compile("^" + text + "$")


def main():
    source_text = open(sys.argv[1]).read()
    sites = site_formats(source_text)
    died = []
    for output in sys.argv[2:]:
        program = output.split("/")[-1].split(".")[0]
        for raw in open(output, encoding="utf-8", errors="replace"):
            line = raw.rstrip("\n")
            at = line.find(": DIED ")
            if at < 0:
                continue
            died.append((program, line[:at], line[at + len(": DIED "):]))
    first_line_of_format = {}
    for line, format_text in sites:
        pattern = pattern_of(format_text)
        programs = []
        first_case = ""
        for program, case, message in died:
            if pattern.match(message):
                if program not in programs:
                    programs.append(program)
                if not first_case:
                    first_case = program + " " + case
        same = ""
        if format_text in first_line_of_format:
            same = " (same text as %d)" % first_line_of_format[format_text]
        else:
            first_line_of_format[format_text] = line
        print("%d\t%s\t%s\t%s%s" % (line, ",".join(programs) or "-", first_case or "-", format_text, same))


main()
