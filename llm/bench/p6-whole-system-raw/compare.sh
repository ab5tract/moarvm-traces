#!/bin/sh
# P6 family, Task 5 Step 3: compare the .moarvm files of two nqp builds made
# by build-nqp.sh. Usage: compare.sh WORK_DIR A B (names under WORK_DIR/out).
# Prints one line per file present in either: "same <size>", or "differs size
# A/B first-differing-offset N (0-based) differing-bytes K", or "only in A/B".
work_dir=$1; first_name=$2; second_name=$3
first_dir=$work_dir/out/$first_name/files; second_dir=$work_dir/out/$second_name/files
{ [ -d "$first_dir" ] && [ -d "$second_dir" ]; } || { echo "usage: compare.sh WORK_DIR A B" >&2; exit 64; }
{ (cd "$first_dir" && find . -name '*.moarvm'); (cd "$second_dir" && find . -name '*.moarvm'); } | sort -u | while read -r file; do
  if [ ! -f "$first_dir/$file" ] || [ ! -f "$second_dir/$file" ]; then echo "$file only in $( [ -f "$first_dir/$file" ] && echo "$first_name" || echo "$second_name" )"; continue; fi
  if cmp -s "$first_dir/$file" "$second_dir/$file"; then echo "$file same $(stat -c %s "$first_dir/$file")"; else
    first_difference=$(cmp "$first_dir/$file" "$second_dir/$file" 2>/dev/null | sed -n 's/.* byte \([0-9]*\),.*/\1/p')
    echo "$file differs size $(stat -c %s "$first_dir/$file")/$(stat -c %s "$second_dir/$file") first-differing-offset $((first_difference - 1)) differing-bytes $(cmp -l "$first_dir/$file" "$second_dir/$file" 2>/dev/null | wc -l)"
  fi
done
