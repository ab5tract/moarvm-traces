#!/bin/sh
# P6opaque campaign, R30 (OB223; po-interlude.md, "R30: OB223"): what
# follows the fix's commit, one step after the other, po-r-prnt being the
# build of its parent:
#   po-r-base and po-r-asan (-Dasan=true) built at the commit (po-raw/build.sh)
#   compare.sh ob223: diff.sh --programs=all and the KB2/KB3 rows, po-r-prnt
#     against po-r-base
#   diff.sh --programs=p6opaque, the four settings, po-r-prnt against
#     po-r-base; the sha256 of the head's outputs beside those of Task 3's
#     baseline (po-raw/base/repeat-1-sha256.txt, the base side's)
#   cref/rows.sh t2/ob223/cref-rows: the KB2/KB3 rows, po-b-base (0db6c385c)
#     against po-r-base
#   maketest.sh: nqp make test on po-r-base
#   probe.sh OB223 ob223 po-r-base po-r-asan
#   probe.sh OB222 ob223 po-r-base po-r-asan: OB222's probe again, whose
#     cases plain and nd-store are OB223's (P6O-OB222/out-t2-ob223)
# Each step's start goes to po-raw/t2/ob223/verify.log.
# (ob222-verify.sh with the names changed, and the last step.)
ulimit -c 0
moarvm_dir=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
prefix_root=$moarvm_dir/.superpowers/pb
raw_dir=$moarvm_dir/traces/llm/bench/po-raw
record_dir=$raw_dir/t2/ob223
mkdir -p "$record_dir" || exit 1
log=$record_dir/verify.log
step() { echo "$(date '+%F %T') load $(cut -d' ' -f1 /proc/loadavg) $*" >> "$log"; }
cd "$moarvm_dir" || exit 1
step "build po-r-base and po-r-asan at $(git rev-parse --short HEAD)"
PB_BUILD_MAX_LOAD=12 sh "$raw_dir/build.sh" po-r-base "po-r-asan -Dasan=true" >> "$log" 2>&1 || { step "build failed"; exit 1; }
step "compare (diff.sh --programs=all, KB2/KB3 rows; po-r-prnt against po-r-base)"
sh "$raw_dir/t2/compare.sh" ob223 >> "$log" 2>&1
step "diff.sh --programs=p6opaque"
diff_dir=$prefix_root/po-t2/ob223/diff-p6opaque
rm -rf "$diff_dir"
systemd-run --user --scope -q -p MemoryMax=10G \
    sh tools/bench/repr/diff.sh --programs=p6opaque --settings="spesh nospesh spesh-async nojit" \
    --base="$prefix_root/po-r-prnt" --head="$prefix_root/po-r-base" --out="$diff_dir" > "$record_dir/diff-p6opaque.log" 2>&1
echo "diff.sh exit $?" >> "$record_dir/diff-p6opaque.log"
cp "$diff_dir/load.log" "$record_dir/diff-p6opaque-load.log"
cp "$diff_dir/libmoar.log" "$record_dir/diff-p6opaque-libmoar.log"
(cd "$diff_dir" && sha256sum $(ls | grep -v -e '^load.log$' -e '^libmoar.log$')) > "$record_dir/diff-p6opaque-sha256.txt"
# The head's outputs and censuses against Task 3's baseline record (the
# base side of its first run): the lines of one that the other lacks.
sed -n 's/  head-/  /p' "$record_dir/diff-p6opaque-sha256.txt" | sort > "$record_dir/diff-p6opaque-head.sums"
sed -n 's/  base-/  /p' "$raw_dir/base/repeat-1-sha256.txt" | sort > "$record_dir/diff-p6opaque-baseline.sums"
{ echo "head files: $(wc -l < "$record_dir/diff-p6opaque-head.sums"); baseline files: $(wc -l < "$record_dir/diff-p6opaque-baseline.sums")"
  echo "files whose sha256 differs from the baseline's, or that one side lacks:"
  diff "$record_dir/diff-p6opaque-baseline.sums" "$record_dir/diff-p6opaque-head.sums"
  echo "diff exit $?"; } > "$record_dir/diff-p6opaque-against-baseline.txt"
tail -2 "$record_dir/diff-p6opaque.log" | cut -c1-300 >> "$log"
tail -1 "$record_dir/diff-p6opaque-against-baseline.txt" >> "$log"
step "KB2/KB3 rows, po-b-base against po-r-base"
sh "$raw_dir/cref/rows.sh" t2/ob223/cref-rows >> "$log" 2>&1
step "nqp make test on po-r-base"
sh "$raw_dir/t2/maketest.sh" "$record_dir/maketest" >> "$log" 2>&1
cat "$record_dir/maketest/summary.tsv" >> "$log"
step "probe OB223 on po-r-base and po-r-asan"
sh "$raw_dir/t2/probe.sh" OB223 ob223 po-r-base po-r-asan > "$record_dir/probe-ob223.log" 2>&1
echo "probe rows: $(wc -l < "$record_dir/probe-ob223.log")" >> "$log"
step "probe OB222 again on po-r-base and po-r-asan"
sh "$raw_dir/t2/probe.sh" OB222 ob223 po-r-base po-r-asan > "$record_dir/probe-ob222.log" 2>&1
echo "probe rows: $(wc -l < "$record_dir/probe-ob222.log")" >> "$log"
step done
