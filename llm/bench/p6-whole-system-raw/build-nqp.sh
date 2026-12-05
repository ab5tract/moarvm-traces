#!/bin/sh
# P6 family, Task 5 Step 3 (spec 7 item 3, the whole-system check;
# va-whole-system-raw/build-nqp.sh with the work directory as an argument):
# build nqp from a plain copy of the nqp checkout against a copy of one moar
# prefix, and keep every .moarvm file it leaves.
# Usage: build-nqp.sh NAME PREFIX WORK_DIR
#   NAME      the result's name (c1, c2, n1)
#   PREFIX    the moar prefix to copy (<MoarVM>/.superpowers/p6/p6-c-base or
#             p6-n-base)
#   WORK_DIR  an absolute directory outside every git repository
# Every build uses the same two paths, so nothing that embeds a path can
# differ between builds:
#   WORK_DIR/moar  the prefix copy (cp -a)
#   WORK_DIR/nqp   the nqp copy (cp -a of every top-level entry but MoarVM
#                  and .git: no git command can touch the checkout or a
#                  remote)
# Neither the prefix nor the nqp checkout is written to. Results go to
# WORK_DIR/out/NAME/: the .moarvm files at their relative paths under files/,
# sha256.txt, configure.log, make.log, probe.txt, info.txt.
result_name=$1; source_prefix=$2; work_dir=$3
nqp_checkout=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp
{ [ -n "$result_name" ] && [ -x "$source_prefix/bin/moar" ]; } || { echo "usage: build-nqp.sh NAME PREFIX WORK_DIR" >&2; exit 64; }
case $work_dir in /*) ;; *) echo "WORK_DIR must be an absolute path" >&2; exit 64 ;; esac
result_dir=$work_dir/out/$result_name
rm -rf "$work_dir/moar" "$work_dir/nqp" "$result_dir"; mkdir -p "$work_dir/nqp" "$result_dir"
command cp -a "$source_prefix" "$work_dir/moar"
for entry in "$nqp_checkout"/* "$nqp_checkout"/.[!.]*; do
  case "$(basename "$entry")" in MoarVM|.git) continue ;; esac
  command cp -a "$entry" "$work_dir/nqp/"
done
scrub="-u LD_LIBRARY_PATH -u RAKULIB"
for variable in $(env | sed -n 's/^\(MVM_[A-Za-z0-9_]*\|RAKUDO_[A-Za-z0-9_]*\|NQP_[A-Za-z0-9_]*\|RAKU_[A-Za-z0-9_]*\|PERL6[A-Za-z0-9_]*\)=.*/\1/p'); do scrub="$scrub -u $variable"; done
{
  echo "name $result_name"; echo "prefix copied from $source_prefix"
  echo "source libmoar $(sha256sum "$source_prefix/lib/libmoar.so")"
  echo "copied libmoar $(sha256sum "$work_dir/moar/lib/libmoar.so")"
  echo "moar --version: $("$work_dir/moar/bin/moar" --version)"
  echo "nqp checkout $(git -C "$nqp_checkout" rev-parse HEAD), status lines $(git -C "$nqp_checkout" status --short | wc -l)"
} > "$result_dir/info.txt"
cd "$work_dir/nqp" || exit 1
# The copied Makefile and config.status are the checkout's (configured for
# the runner's prefix); configure afresh, then clean, so everything is rebuilt.
# shellcheck disable=SC2086
env $scrub perl Configure.pl --backends=moar --with-moar="$work_dir/moar/bin/moar" --prefix="$work_dir/moar" > "$result_dir/configure.log" 2>&1 || { echo "configure failed" >> "$result_dir/info.txt"; exit 1; }
# shellcheck disable=SC2086
env $scrub make clean >> "$result_dir/configure.log" 2>&1
until awk '{ exit !($1 < 2.0) }' /proc/loadavg; do echo "load $(cut -d' ' -f1 /proc/loadavg), waiting" >> "$result_dir/info.txt"; timeout 60 tail -f /dev/null; done
echo "make start $(date '+%F %T %Z') load $(cut -d' ' -f1-3 /proc/loadavg)" >> "$result_dir/info.txt"
start_seconds=$(date +%s)
# shellcheck disable=SC2086
env $scrub systemd-run --user --scope -q -p MemoryMax=10G make > "$result_dir/make.log" 2>&1
exit_status=$?
echo "make exit $exit_status, $(( $(date +%s) - start_seconds )) s, end $(date '+%F %T %Z') load $(cut -d' ' -f1-3 /proc/loadavg)" >> "$result_dir/info.txt"
[ $exit_status = 0 ] || exit 1
# Which libmoar the built nqp maps: the moar the build used.
# shellcheck disable=SC2086
env $scrub ./nqp-m -e 'for nqp::split("\n", slurp("/proc/self/maps")) { if nqp::index($_, "libmoar") >= 0 { say(nqp::substr($_, nqp::index($_, "/"))); last } }' > "$result_dir/probe.txt" 2>&1
case "$(cat "$result_dir/probe.txt")" in "$work_dir/moar/lib/libmoar.so") ;; *) echo "probe maps $(cat "$result_dir/probe.txt")" >> "$result_dir/info.txt"; exit 4 ;; esac
find . -name '*.moarvm' | sort | while read -r file; do mkdir -p "$result_dir/files/$(dirname "$file")"; command cp -a "$file" "$result_dir/files/$file"; done
(cd "$result_dir/files" && find . -name '*.moarvm' | sort | xargs sha256sum) > "$result_dir/sha256.txt"
echo "moarvm files $(wc -l < "$result_dir/sha256.txt")" >> "$result_dir/info.txt"
