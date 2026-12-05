#!/bin/sh
# mutate.sh PLANT PREFIX_NAME OUT_DIR: the mutation check of the Zig P6str
# through the differential. Builds a head with the default options (all
# four REPRs in Zig) from a p6/str.zig that carries one plant of
# ../plant.py (a write barrier, or the mark, taken out), restores the file,
# and runs diff.sh --programs=p6 with the control p6-c-base as base and the
# mutant as head. A mutation is caught when diff.sh exits non-zero.
#
# It refuses to start when src/ or build/ is not clean, so no two plants
# are in the file together and nothing else is built into the mutant. The
# file is restored with `git checkout` straight after the build, whether
# the build worked or not, and the script stops (exit 2) if `git status
# --short` or `git diff --stat` then shows it. The plant as a diff is kept
# beside this script as <PLANT>.diff. The build goes through
# p6-prefixes-raw/build.sh (load under 2.0, MemoryMax=10G).
#   OUT_DIR/diff-<PLANT>      diff.sh's --out
#   OUT_DIR/diff-<PLANT>.log  its output and "exit=N after S s"
#   OUT_DIR/mutation.tsv      plant, build exit, boot, diff.sh exit, load before, restored
plant=$1; prefix_name=$2; out_dir=$3
[ -n "$out_dir" ] || { echo "usage: mutate.sh PLANT PREFIX_NAME OUT_DIR" >&2; exit 64; }
moarvm_dir=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
source_file=src/zig/6model/reprs/p6/str.zig
raw_dir=$(cd "$(dirname "$0")" && pwd)
prefix_root=$moarvm_dir/.superpowers/p6
mkdir -p "$out_dir"
cd "$moarvm_dir" || exit 1
if [ -n "$(git status --short -- src/ build/ build.zig)" ]; then
    echo "mutate.sh: the sources are not clean; not starting" >&2
    git status --short -- src/ build/ build.zig >&2
    exit 1
fi
if ! python3 "$raw_dir/../plant.py" "$plant" "$source_file"; then
    git checkout -- "$source_file"
    exit 1
fi
git diff -- "$source_file" > "$raw_dir/$plant.diff"
sh traces/llm/bench/p6-prefixes-raw/build.sh "$prefix_name" > "$out_dir/build-$plant.txt" 2>&1
build_status=$?
git checkout -- "$source_file"
if [ -n "$(git status --short -- "$source_file")" ] || [ -n "$(git diff --stat -- "$source_file")" ]; then
    echo "mutate.sh: $source_file IS STILL MODIFIED" >&2
    exit 2
fi
{ echo "after the build of $plant:"; echo "git status --short -- src/ build/ build.zig:"; git status --short -- src/ build/ build.zig; echo "git diff --stat:"; git diff --stat; echo "(end)"; } >> "$out_dir/restored.txt"
[ $build_status = 0 ] || { printf '%s\tbuild exit %s\n' "$plant" $build_status >> "$out_dir/mutation.tsv"; exit 1; }
until awk '{ exit !($1 < 2.0) }' /proc/loadavg; do timeout 60 tail -f /dev/null; done
load_before=$(cut -d' ' -f1 /proc/loadavg)
booted=$(LD_LIBRARY_PATH=$prefix_root/$prefix_name/lib /tmp/claude-1000/tune-zig-prefix/bin/nqp-m -e 'say(42)' 2>&1 | head -1)
start_seconds=$(date +%s)
sh tools/bench/repr/diff.sh --programs=p6 --base="$prefix_root/p6-c-base" --head="$prefix_root/$prefix_name" --out="$out_dir/diff-$plant" > "$out_dir/diff-$plant.log" 2>&1
diff_status=$?
echo "exit=$diff_status after $(( $(date +%s) - start_seconds )) s" >> "$out_dir/diff-$plant.log"
printf '%s\tbuild exit %s\tboot prints %s\tdiff.sh exit %s\tload before %s\tfile restored\t%s\n' "$plant" $build_status "$booted" $diff_status "$load_before" "$(date '+%F %T %Z')" >> "$out_dir/mutation.tsv"
