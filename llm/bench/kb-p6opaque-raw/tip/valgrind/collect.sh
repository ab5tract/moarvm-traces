#!/bin/bash
# Copy the kbx outputs into traces (kb-p6opaque-raw/tip/valgrind/), the home
# directory written <home>; summarise and compare each set.
set -u
moarvm=<home>/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
work=$moarvm/.superpowers/kbv/work
raw=$moarvm/traces/llm/bench/kb-valgrind-raw
rows=$moarvm/traces/llm/bench/kb-p6opaque-raw/tip/rows
dest=$moarvm/traces/llm/bench/kb-p6opaque-raw/tip/valgrind
mkdir -p "$dest"
scrub() { sed -e "s|$HOME|<home>|g" "$1" > "$2"; }

# set name, source directory, reference summary (or "none"), prefix map
copy_set() {
    set_name=$1; source_dir=$2; reference=$3; shift 3
    mkdir -p "$dest/$set_name"
    for file in "$source_dir"/*.txt "$source_dir"/summary.tsv "$source_dir"/times.tsv "$source_dir"/load.log "$source_dir"/kbv-*.log; do
        [ -f "$file" ] && scrub "$file" "$dest/$set_name/$(basename "$file")"
    done
    # KB3-p6opaque/run.sh writes valgrind's "==<pid>==" as "==PID==" and
    # long addresses as ADDRESS: for kbv-summarise.py the marker is put back
    # as "==0==" and each replaced frame address gets a made-up one of its
    # own (frames inlined at one address are then listed one by one).
    adapted_dir=$(mktemp -d)
    for file in "$source_dir"/*.spesh.txt "$source_dir"/*.nospesh.txt; do
        python3 -I -c '
import re, sys
for number, line in enumerate(open(sys.argv[1], errors="replace")):
    line = re.sub(r"^==PID==", "==0==", line)
    line = re.sub(r"^(==0==\s+(?:at|by) )ADDRESS[0-9A-F]*:", lambda m: "%s0xF%07X:" % (m.group(1), number), line)
    sys.stdout.write(line)
' "$file" > "$adapted_dir/$(basename "$file")"
    done
    python3 -I "$raw/kbv-summarise.py" "$adapted_dir"/*.spesh.txt "$adapted_dir"/*.nospesh.txt | sed -e "s|$HOME|<home>|g" > "$dest/$set_name/reports.tsv"
    rm -rf "$adapted_dir"
    if [ "$reference" != none ]; then
        python3 -I "$raw/kbv-rows-compare.py" --without-valgrind "$reference" "$source_dir/summary.tsv" "$@" \
            | sed -e "s|$HOME|<home>|g" > "$dest/$set_name/compare.txt"
    fi
}
copy_set kb2              "$work/kb2/kbx"                      "$rows/kb2-rows.summary.tsv"  kbx-zz=kb5-zz kbx-c4=kb5-c4
copy_set kb2-blocking     "$work/kb2/kbx-blocking"             "$rows/kb2-rows.summary.tsv"  kbx-zz=kb5-zz kbx-c4=kb5-c4
copy_set part2            "$work/rows/kbx-part2"               "$rows/kb2-part2.summary.tsv" kbx-zz=kb5-zz kbx-c4=kb5-c4
copy_set part2-blocking   "$work/rows/kbx-part2-blocking"      "$rows/kb2-part2.summary.tsv" kbx-zz=kb5-zz kbx-c4=kb5-c4
copy_set kb3              "$work/rows/kbx-kb3"                 "$rows/kb3.summary.tsv"       kbx-zz=kb5-zz kbx-c4=kb5-c4
copy_set kb3-blocking     "$work/rows/kbx-kb3-blocking"        "$rows/kb3.summary.tsv"       kbx-zz=kb5-zz kbx-c4=kb5-c4
copy_set kb3-big-long     "$work/rows/kbx-kb3-big-long"        "$rows/kb3.summary.tsv"       kbx-zz=kb5-zz kbx-c4=kb5-c4
copy_set kb3-big-long-blocking "$work/rows/kbx-kb3-big-long-blocking" "$rows/kb3.summary.tsv" kbx-zz=kb5-zz kbx-c4=kb5-c4
copy_set kbw-part2        "$work/rows/kbw-part2"               "$rows/kb2-part2.summary.tsv" kbw-zz=kb5-zz kbw-c4=kb5-c4
copy_set kbw-kb3-big-long "$work/rows/kbw-kb3-big-long"        "$rows/kb3.summary.tsv"       kbw-zz=kb5-zz kbw-c4=kb5-c4
mkdir -p "$dest/big-4200-whole"
for file in "$work/rows/kbx-big4200-whole"/*.txt; do scrub "$file" "$dest/big-4200-whole/$(basename "$file")"; done
grep -h -e kbx-zz -e kbx-c4 "$moarvm/.superpowers/kbv/builds/builds.tsv" | sed -e "s|$HOME|<home>|g" > "$dest/builds.tsv"
for file in build.sh build.out runs.sh runs.out runs2.sh runs2.out runs2.failed-start.out runs3.sh runs3.out collect.sh; do scrub "$work/kbx/$file" "$dest/$file"; done
