#!/bin/sh
# run-ob142.sh: OB142's probe (disclaim-object-hole.nqp) and its neighbour
# disclaim-hole.nqp (KB2-repossession/review-ewave) on a8fae9b6d's kbm2-c4
# and kbm2-zz: does OB198's fix close OB142 too? ob142.txt here.
ulimit -c 0
moarvm_dir=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
src=$moarvm_dir/traces/llm/bench/ob-repro/KB2-repossession/review-ewave
out=$moarvm_dir/traces/llm/bench/ob-repro/KB-final-review/ob197-review/ob142.txt
work=/tmp/claude-1000/kb-ob197-review/ob142
: > "$out"
for prefix in kbm2-c4 kbm2-zz; do
  for f in disclaim-object-hole.nqp disclaim-hole.nqp; do
    rm -rf "$work"; mkdir -p "$work"; command cp -f "$src/$f" "$work/"
    ( cd "$work" && env -u LD_PRELOAD LD_LIBRARY_PATH="$moarvm_dir/.superpowers/pb/$prefix/lib" timeout -k 5 60 /tmp/claude-1000/tune-zig-prefix/bin/nqp-m "$f" ) > "$work/o.txt" 2>&1 < /dev/null
    status=$?
    { echo "--- $prefix $f: exit $status"; head -5 "$work/o.txt"; } | sed -e "s|$HOME|<home>|g" >> "$out"
  done
done
cat "$out"
