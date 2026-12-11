#!/bin/sh
# P6opaque campaign, Task 2 Step 3 (po-interlude.md, section 3): a fix
# commit against its parent, the parent built as po-r-prnt and the fix as
# po-r-base (equal-length names; both under <MoarVM>/.superpowers/pb/, each
# by po-raw/build.sh at its commit):
#   tools/bench/repr/diff.sh --programs=all (three runs a side, both settings)
#   the KB2 rows (ob-repro/KB2-repossession/run.sh and run-part2.sh)
#   the KB3 rows (ob-repro/KB3-p6opaque/run.sh)
# each on both prefixes. The rows' reports of the two prefixes are compared
# line by line after the prefix names are replaced by PREFIX.
#   compare.sh <name>
# Work files under <MoarVM>/.superpowers/pb/po-t2/<name>/ (diff.sh's DIR
# must not exist); records under po-raw/t2/<name>/: diff.log, the rows'
# logs and summaries, rows-compare.txt (one line per report: differing
# lines, lines) and rows-differences.txt (the differing lines).
ulimit -c 0
moarvm_dir=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
prefix_root=$moarvm_dir/.superpowers/pb
repro_dir=$moarvm_dir/traces/llm/bench/ob-repro
name=$1
[ -n "$name" ] || { echo "usage: compare.sh <name>" >&2; exit 64; }
work_dir=$prefix_root/po-t2/$name
record_dir=$moarvm_dir/traces/llm/bench/po-raw/t2/$name
mkdir -p "$work_dir" "$record_dir" || exit 64
step() { echo "$(date '+%F %T') load $(cut -d' ' -f1 /proc/loadavg) $*" >> "$record_dir/steps.log"; }
for prefix_name in po-r-prnt po-r-base; do
    "$prefix_root/$prefix_name/bin/moar" --version >> "$record_dir/steps.log" 2>&1
done
step diff
rm -rf "$work_dir/diff"
sh "$moarvm_dir/tools/bench/repr/diff.sh" --programs=all --base="$prefix_root/po-r-prnt" --head="$prefix_root/po-r-base" --out="$work_dir/diff" > "$record_dir/diff.log" 2>&1
echo "diff.sh exit $?" >> "$record_dir/diff.log"
step kb2-rows
rm -rf "$work_dir/kb2-rows" "$work_dir/kb2-part2" "$work_dir/kb3"
sh "$repro_dir/KB2-repossession/run.sh" "$work_dir/kb2-rows" po-r-prnt po-r-base > "$record_dir/kb2-rows.log" 2>&1
step kb2-part2
sh "$repro_dir/KB2-repossession/run-part2.sh" "$work_dir/kb2-part2" po-r-prnt po-r-base > "$record_dir/kb2-part2.log" 2>&1
step kb3
sh "$repro_dir/KB3-p6opaque/run.sh" "$work_dir/kb3" po-r-prnt po-r-base > "$record_dir/kb3.log" 2>&1
step compare
: > "$record_dir/rows-compare.txt"
: > "$record_dir/rows-differences.txt"
for rows_name in kb2-rows kb2-part2 kb3; do
    cp -f "$work_dir/$rows_name/summary.tsv" "$record_dir/$rows_name-summary.tsv" 2>/dev/null
    for setting in spesh nospesh; do
        parent_report=$work_dir/$rows_name/po-r-prnt.$setting.txt
        fix_report=$work_dir/$rows_name/po-r-base.$setting.txt
        sed 's/po-r-prnt/PREFIX/g' "$parent_report" > "$work_dir/$rows_name/parent.$setting.cmp"
        sed 's/po-r-base/PREFIX/g' "$fix_report" > "$work_dir/$rows_name/fix.$setting.cmp"
        differing_lines=$(diff "$work_dir/$rows_name/parent.$setting.cmp" "$work_dir/$rows_name/fix.$setting.cmp" | grep -c '^[<>]')
        echo "$rows_name $setting: $differing_lines differing lines; $(wc -l < "$work_dir/$rows_name/parent.$setting.cmp") lines (parent), $(wc -l < "$work_dir/$rows_name/fix.$setting.cmp") (fix)" >> "$record_dir/rows-compare.txt"
        { echo "=== $rows_name $setting (< parent, > fix)"; diff "$work_dir/$rows_name/parent.$setting.cmp" "$work_dir/$rows_name/fix.$setting.cmp"; } >> "$record_dir/rows-differences.txt"
    done
done
step done
tail -1 "$record_dir/diff.log"
cat "$record_dir/rows-compare.txt"
