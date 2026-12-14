#!/usr/bin/env python3
"""P6opaque campaign (po), Task 6: the text the dump's unit test expects
against what the C printed under gdb, byte for byte.

    compare.py <p6opaque_test.zig> <out dir of run.sh>

The expected text is `expected_object_line` of the test file, its string
pieces joined, with `<list>`, `<code>`, `<anonymous>` replaced by the
addresses the harness printed (main.stdout) and `<256 x>` by 256 times x,
as the test does; then the test's five dumps: the line twice, `(Mixin)`,
`Stub`, `(Base)`. The actual text is main.stderr. Exit 0 when the two are
the same bytes.
"""
import re
import sys

test_path, out_dir = sys.argv[1], sys.argv[2]
test_source = open(test_path, encoding="utf-8").read()
declaration = re.search(r"const expected_object_line =\n(.*?);\n", test_source, re.S).group(1)
pieces = []
for source_line in declaration.splitlines():
    piece = re.fullmatch(r'\s*"(.*)"(?: \+\+)?', source_line)
    assert piece, source_line
    pieces.append(piece.group(1))
template = "".join(pieces)
assert template.count("\\") == 1 and template.endswith("\\n"), "one escape: the newline at the end"
template = template[:-2] + "\n"

addresses = dict(line.split("=", 1) for line in open(f"{out_dir}/main.stdout").read().splitlines() if "=" in line)
line = template
for placeholder, key in (("<list>", "list"), ("<code>", "code"), ("<anonymous>", "anonymous")):
    assert line.count(placeholder) == 1, placeholder
    line = line.replace(placeholder, addresses[key])
assert line.count("<256 x>") == 1
line = line.replace("<256 x>", "x" * 256)
expected = (line * 2 + "(Mixin)\nStub\n(Base)\n").encode()
actual = open(f"{out_dir}/main.stderr", "rb").read()

print(f"expected: {len(expected)} bytes (the object's line: {len(line)} bytes, twice; then (Mixin), Stub, (Base))")
print(f"actual:   {len(actual)} bytes (main.stderr)")
if expected == actual:
    print("identical")
    sys.exit(0)
first_difference = next((index for index, (a, b) in enumerate(zip(expected, actual)) if a != b), min(len(expected), len(actual)))
print(f"different at byte {first_difference}:")
print(f"  expected: {expected[first_difference - 40:first_difference + 40]!r}")
print(f"  actual:   {actual[first_difference - 40:first_difference + 40]!r}")
sys.exit(1)
