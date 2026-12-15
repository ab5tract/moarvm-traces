#!/bin/sh
# P6opaque campaign, Task 2 Step 6 (po-interlude.md, "C reference"): the
# KB2 rows (ob-repro/KB2-repossession/run.sh and run-part2.sh) and the KB3
# rows (ob-repro/KB3-p6opaque/run.sh) on po-b-base (0db6c385c, the branch's
# start) and po-r-base (the C reference), equal-length names under
# <MoarVM>/.superpowers/pb/. po-raw/t2/compare.sh without diff.sh and with
# the two prefixes changed: the rows' reports of the two prefixes are
# compared line by line after the prefix names are replaced by PREFIX.
#   rows.sh [RECORD [HEAD]]   RECORD: the directory under po-raw/ (default
#   cref/rows; the second run of Step 6 used cref2/rows). HEAD: the head
#   prefix (default po-r-base; the fourth run used po-c-base, a name of the
#   same length, because the held-back line makes a default build P6opaque-Zig)
# Work files under <MoarVM>/.superpowers/pb/po-t2/cref/; records under
# po-raw/RECORD/: the rows' logs and summaries, rows-compare.txt (one
# line per report: differing lines, lines) and rows-differences.txt.
ulimit -c 0
moarvm_dir=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
prefix_root=$moarvm_dir/.superpowers/pb
repro_dir=$moarvm_dir/traces/llm/bench/ob-repro
base_name=po-b-base; head_name=${2:-po-r-base}
work_dir=$prefix_root/po-t2/cref
record_dir=$moarvm_dir/traces/llm/bench/po-raw/${1:-cref/rows}
mkdir -p "$work_dir" "$record_dir" || exit 64
step() { echo "$(date '+%F %T') load $(cut -d' ' -f1 /proc/loadavg) $*" >> "$record_dir/steps.log"; }
for prefix_name in $base_name $head_name; do
    echo "$prefix_name: $("$prefix_root/$prefix_name/bin/moar" --version 2>&1)" >> "$record_dir/steps.log"
done
rm -rf "$work_dir/kb2-rows" "$work_dir/kb2-part2" "$work_dir/kb3"
step kb2-rows
sh "$repro_dir/KB2-repossession/run.sh" "$work_dir/kb2-rows" $base_name $head_name > "$record_dir/kb2-rows.log" 2>&1
step kb2-part2
sh "$repro_dir/KB2-repossession/run-part2.sh" "$work_dir/kb2-part2" $base_name $head_name > "$record_dir/kb2-part2.log" 2>&1
step kb3
sh "$repro_dir/KB3-p6opaque/run.sh" "$work_dir/kb3" $base_name $head_name > "$record_dir/kb3.log" 2>&1
step compare
: > "$record_dir/rows-compare.txt"
: > "$record_dir/rows-differences.txt"
for rows_name in kb2-rows kb2-part2 kb3; do
    cp -f "$work_dir/$rows_name/summary.tsv" "$record_dir/$rows_name-summary.tsv" 2>/dev/null
    for setting in spesh nospesh; do
        base_report=$work_dir/$rows_name/$base_name.$setting.txt
        head_report=$work_dir/$rows_name/$head_name.$setting.txt
        cp -f "$base_report" "$head_report" "$record_dir/" 2>/dev/null
        mv -f "$record_dir/$base_name.$setting.txt" "$record_dir/$rows_name-$base_name.$setting.txt" 2>/dev/null
        mv -f "$record_dir/$head_name.$setting.txt" "$record_dir/$rows_name-$head_name.$setting.txt" 2>/dev/null
        sed "s/$base_name/PREFIX/g" "$base_report" > "$work_dir/$rows_name/base.$setting.cmp"
        sed "s/$head_name/PREFIX/g" "$head_report" > "$work_dir/$rows_name/head.$setting.cmp"
        differing_lines=$(diff "$work_dir/$rows_name/base.$setting.cmp" "$work_dir/$rows_name/head.$setting.cmp" | grep -c '^[<>]')
        echo "$rows_name $setting: $differing_lines differing lines; $(wc -l < "$work_dir/$rows_name/base.$setting.cmp") lines (base), $(wc -l < "$work_dir/$rows_name/head.$setting.cmp") (head)" >> "$record_dir/rows-compare.txt"
        { echo "=== $rows_name $setting (< $base_name, > $head_name)"; diff "$work_dir/$rows_name/base.$setting.cmp" "$work_dir/$rows_name/head.$setting.cmp"; } >> "$record_dir/rows-differences.txt"
    done
done
step done
cat "$record_dir/rows-compare.txt"
