#!/bin/sh
# collect-diff.sh RUN_DIR NAME DEST_DIR: copies what the record keeps of one
# diff.sh run whose --out was RUN_DIR/NAME and whose output was
# RUN_DIR/NAME.log:
#   DEST_DIR/NAME.log           diff.sh's own output and the "exit=" line
#   DEST_DIR/NAME-load.log      the 1-minute load before every run
#   DEST_DIR/NAME-libmoar.log   the libmoar.so each side's runners mapped
#   DEST_DIR/NAME-sha256.txt    the checksum of every output, census and
#                               cross-read expectation, by file name
#   DEST_DIR/NAME-stderr.txt    how many .err files there are and how many
#                               are not empty (none may be)
run_dir=$1; name=$2; dest_dir=$3
[ -d "$run_dir/$name" ] && [ -n "$dest_dir" ] || { echo "usage: collect-diff.sh RUN_DIR NAME DEST_DIR" >&2; exit 64; }
mkdir -p "$dest_dir"
command cp "$run_dir/$name.log" "$dest_dir/$name.log"
command cp "$run_dir/$name/load.log" "$dest_dir/$name-load.log"
command cp "$run_dir/$name/libmoar.log" "$dest_dir/$name-libmoar.log"
(cd "$run_dir/$name" && find . -maxdepth 1 -type f \( -name '*.out' -o -name '*.census' -o -name '*.expect' \) | sed 's|^\./||' | sort | xargs sha256sum) > "$dest_dir/$name-sha256.txt"
{
  printf 'err files: %s\n' "$(find "$run_dir/$name" -maxdepth 1 -name '*.err' | wc -l)"
  printf 'err files not empty: %s\n' "$(find "$run_dir/$name" -maxdepth 1 -name '*.err' -size +0c | wc -l)"
  printf 'spesh logs left: %s\n' "$(find "$run_dir/$name" -maxdepth 1 -name '*.spesh.log' | wc -l)"
  printf 'distinct checksums: %s of %s files\n' "$(cut -d' ' -f1 "$dest_dir/$name-sha256.txt" | sort -u | wc -l)" "$(wc -l < "$dest_dir/$name-sha256.txt")"
} > "$dest_dir/$name-stderr.txt"
