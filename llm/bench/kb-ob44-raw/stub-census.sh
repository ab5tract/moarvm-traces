#!/bin/sh
# stub-census.sh FIX_DIFF OUT_DIR: how many P6int and P6num STables a
# process stubs and how many it reads whole, without OB44's fix and with it.
# Two scratch builds of the default configuration with the uncommitted
# counter of census-instrumentation.py (beside this file):
#   kbs-new   the checked-out commit (the fix)
#   kbs-old   the same tree with FIX_DIFF applied in reverse (FIX_DIFF is
#             `git diff <tests commit> <Zig fix commit> -- src/6model/reprs
#             src/zig/6model/reprs`: the library without the fix)
# under <MoarVM>/.superpowers/pb/. The tree is put back afterwards (the
# diff applied forward again, the counter removed) and `git diff --quiet --
# src` must say so. Then, per build, each program in a process of its own
# with MVM_KB_STUB_CENSUS=OUT_DIR/<build>-<program>.txt (a line per process
# that exits, children included):
#   nqp-e        the runner's nqp-m -e ''
#   nqp-p6int    the runner's nqp-m tools/bench/repr/p6int-diff.nqp
#   raku-e       the Rakudo checkout's ./rakudo-m -e ''
#   raku-test    ./rakudo-m -I lib -e 'use Test; use NativeCall; ok 1; done-testing'
#   raku-p6diff  ./rakudo-m tools/bench/repr/p6-diff.raku, as diff.sh runs it
# Writes OUT_DIR/census.tsv: build, program, exit status, processes, and
# the summed counters. Exit 0 when the tree is back and every program
# exited 0. With SKIP_BUILDS=1 in the environment the two builds are taken
# as they are and the tree is not touched.
fix_diff=$1; out_dir=$2
[ $# -eq 2 ] || { echo "usage: stub-census.sh FIX_DIFF OUT_DIR" >&2; exit 64; }
moarvm_dir=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
bench_dir=$moarvm_dir/traces/llm/bench
prefix_root=$moarvm_dir/.superpowers/pb
rakudo_dir=/home/longwalker/code/raku/x.core/zmoarz/rakudo
mkdir -p "$out_dir"
out_dir=$(cd "$out_dir" && pwd)
cd "$moarvm_dir" || exit 1
git diff --quiet -- src || { echo "src/ has uncommitted changes" >&2; exit 1; }
exit_status=0
if [ -z "$SKIP_BUILDS" ]; then
python3 "$bench_dir/kb-ob44-raw/census-instrumentation.py" apply || exit 1
sh "$bench_dir/pb-base-raw/build.sh" "kbs-new" > "$out_dir/build-new.out" 2>&1 || exit_status=1
git apply -R "$fix_diff" || { echo "the fix's diff does not apply in reverse" >&2; exit 1; }
sh "$bench_dir/pb-base-raw/build.sh" "kbs-old" > "$out_dir/build-old.out" 2>&1 || exit_status=1
git apply "$fix_diff" || { echo "the fix's diff does not apply again" >&2; exit 1; }
python3 "$bench_dir/kb-ob44-raw/census-instrumentation.py" remove || exit 1
git diff --quiet -- src; echo "git diff --quiet -- src after the builds: exit $?" > "$out_dir/tree.txt"
git status --short >> "$out_dir/tree.txt"
git diff --quiet -- src || exit 1
fi
scrub=$(env | sed -n 's/^\(\(MVM_\|RAKUDO_\|NQP_\|RAKU_\|PERL6\)[A-Za-z0-9_]*\|RAKULIB\)=.*/-u \1/p')
printf 'build\tprogram\texit\tprocesses\tP6int stubbed\tP6int read\tP6int repossessed\tP6num stubbed\tP6num read\tP6num repossessed\tother stubbed\tother read\tother repossessed\n' > "$out_dir/census.tsv"
for build in kbs-old kbs-new; do
  for program in nqp-e nqp-p6int raku-e raku-test raku-p6diff; do
    until awk '{ exit !($1 < 2.0) }' /proc/loadavg; do timeout 30 tail -f /dev/null; done
    census_file=$out_dir/$build-$program.txt; rm -f "$census_file"
    # shellcheck disable=SC2086
    case $program in
      nqp-e)       env $scrub LD_LIBRARY_PATH="$prefix_root/$build/lib" MVM_KB_STUB_CENSUS="$census_file" systemd-run --user --scope -q -p MemoryMax=8G timeout 900 /tmp/claude-1000/tune-zig-prefix/bin/nqp-m -e '' ;;
      nqp-p6int)   env $scrub LD_LIBRARY_PATH="$prefix_root/$build/lib" MVM_KB_STUB_CENSUS="$census_file" MVM_SPESH_BLOCKING=1 systemd-run --user --scope -q -p MemoryMax=8G timeout 900 /tmp/claude-1000/tune-zig-prefix/bin/nqp-m tools/bench/repr/p6int-diff.nqp ;;
      raku-e)      (cd "$rakudo_dir" && env $scrub LD_LIBRARY_PATH="$prefix_root/$build/lib" MVM_KB_STUB_CENSUS="$census_file" systemd-run --user --scope -q -p MemoryMax=8G timeout 900 ./rakudo-m -e '') ;;
      raku-test)   (cd "$rakudo_dir" && env $scrub LD_LIBRARY_PATH="$prefix_root/$build/lib" MVM_KB_STUB_CENSUS="$census_file" systemd-run --user --scope -q -p MemoryMax=8G timeout 900 ./rakudo-m -I "$rakudo_dir/lib" -e 'use Test; use NativeCall; ok 1; done-testing') ;;
      raku-p6diff) (cd "$rakudo_dir" && env $scrub LD_LIBRARY_PATH="$prefix_root/$build/lib" MVM_KB_STUB_CENSUS="$census_file" RAKUDO_NO_PRECOMPILATION=1 MVM_SPESH_BLOCKING=1 systemd-run --user --scope -q -p MemoryMax=8G timeout 900 ./rakudo-m -I "$rakudo_dir/lib" "$moarvm_dir/tools/bench/repr/p6-diff.raku") ;;
    esac > "$out_dir/$build-$program.out" 2> "$out_dir/$build-$program.err"
    program_status=$?
    [ $program_status = 0 ] || exit_status=1
    awk -F'\t' -v build="$build" -v program="$program" -v status="$program_status" '
      { processes++; for (field = 2; field <= 4; field++) { split($field, words, " "); stubbed[field] += words[3]; read_whole[field] += words[5]; repossessed[field] += words[7] } }
      END { printf "%s\t%s\t%s\t%d", build, program, status, processes; for (field = 2; field <= 4; field++) printf "\t%d\t%d\t%d", stubbed[field], read_whole[field], repossessed[field]; printf "\n" }' "$census_file" >> "$out_dir/census.tsv"
  done
done
cat "$out_dir/census.tsv"
exit $exit_status
