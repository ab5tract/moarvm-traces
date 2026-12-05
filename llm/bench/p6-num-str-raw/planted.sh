#!/bin/sh
# planted.sh OUT_DIR: the planted runs of the Review Focus 4 unit tests. For
# each plant of plant.py (a write barrier or the mark taken out of the Zig
# P6str) the unit tests are run with -Dzig-reprs=VMArray,P6int,P6num, so the
# linked library's P6str is the C one and the only planted code is the copy
# of p6/str.zig the test binary links: the tests that make their types with
# `str.table` must fail. The file is put back after every plant and compared
# with the copy taken at the start. Before each run the 1-minute load must
# be under 2.0 (polled every 60 s). Run from the MoarVM checkout.
#   OUT_DIR/<plant>.log     the unit-test output of the planted run
#   OUT_DIR/<plant>.diff    the plant, as a diff of the file
#   OUT_DIR/planted.tsv     plant, exit code, load, repr-test line, how many
#                           tests of p6str_test failed
#   OUT_DIR/failed.txt      per plant, the names of the tests that failed
#                           and what they printed
out_dir=$1
[ -n "$out_dir" ] || { echo "usage: planted.sh OUT_DIR" >&2; exit 64; }
mkdir -p "$out_dir"
here=$(dirname "$0")
file=src/zig/6model/reprs/p6/str.zig
keep="$out_dir/str.zig.keep"
command cp "$file" "$keep"
: > "$out_dir/planted.tsv"
: > "$out_dir/failed.txt"
for plant in set_str copy_to deserialize gc_mark; do
  python3 "$here/plant.py" "$plant" "$file" || exit 1
  diff -u "$keep" "$file" > "$out_dir/$plant.diff"
  until awk '{ exit !($1 < 2.0) }' /proc/loadavg; do timeout 60 tail -f /dev/null; done
  load=$(cut -d' ' -f1 /proc/loadavg)
  rm -f src/gen/config.h src/gen/config.c src/gen/config.o
  systemd-run --user --scope -q -p MemoryMax=10G zig build unit-test --summary all -Dzig-reprs=VMArray,P6int,P6num > "$out_dir/$plant.log" 2>&1
  code=$?
  command cp "$keep" "$file"
  cmp -s "$keep" "$file" || { echo "planted.sh: $file not restored" >&2; exit 1; }
  printf '%s\texit %s\tload before %s\t%s\t%s\n' "$plant" "$code" "$load" \
    "$(grep -m1 'run test repr-test' "$out_dir/$plant.log" | sed 's/^[^r]*//; s/ *[0-9]*ms.*//')" \
    "$(grep -c "^error: 'test\.p6str_test" "$out_dir/$plant.log") failed tests of p6str_test" >> "$out_dir/planted.tsv"
  { echo "== $plant"; grep -A1 "^error: 'test" "$out_dir/$plant.log" | grep -v '^failed command\|^--$' | sed -E 's/0x[0-9a-f]+/0x.../'; } >> "$out_dir/failed.txt"
done
command rm -f "$keep"
echo done > "$out_dir/planted.done"
