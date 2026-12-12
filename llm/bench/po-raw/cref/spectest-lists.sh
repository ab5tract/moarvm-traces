#!/bin/sh
# po-raw/cref/spectest-lists.sh RAW_DIR: one sorted per-file verdict list per
# spectest run that po-raw/spectest-driver.sh left in RAW_DIR
# (run<N>-<side>.log -> run<N>-<side>.list: the file, then ok, skipped or
# notok; the form of the earlier campaigns' lists), then a cmp of every list
# against run 1's and, per file whose verdict differs between runs, a line.
raw_dir=$1
[ -d "$raw_dir" ] || { echo "usage: spectest-lists.sh RAW_DIR" >&2; exit 64; }
for log in "$raw_dir"/run*-*.log; do
  list=${log%.log}.list
  grep -E '^t/spec/.* \.\.' "$log" | sed -E 's/ \.+ / /' | awk '{ verdict = ($2 == "ok" && NF == 2) ? "ok" : ($2 ~ /^skipped/ ? "skipped" : "notok"); print $1, verdict }' | sort > "$list"
done
first_list=$(ls "$raw_dir"/run1-*.list)
for list in "$raw_dir"/run*-*.list; do
  printf '%s: %s files, %s notok; ' "$(basename "$list")" "$(wc -l < "$list")" "$(grep -c ' notok$' "$list")"
  if cmp -s "$first_list" "$list"; then echo "identical to $(basename "$first_list")"; else echo "differs from $(basename "$first_list")"; fi
done
cat "$raw_dir"/run*-*.list | sort -u | awk '{ seen[$1] = seen[$1] " " $2; count[$1]++ } END { for (file in count) if (count[file] > 1) print "differs between runs:", file, seen[file] }'
