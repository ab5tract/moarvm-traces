#!/bin/sh
# build-all.sh: build every layout of plan.tsv, one at a time, with
# p6-bench-hunt-raw/stage2-build.sh (which adds the pads to the working
# tree, builds under MemoryMax=10G with the load under 2, and puts the
# files back), and check each. One line per build in builds-check.tsv:
#   prefix, build exit, exports (count and checksum of the names and types;
#   the control's must be repeated), .text bytes minus the unpadded build's
#   of the same side, the sum of the pads' bytes (the two are to be equal:
#   a pad in a file that is not compiled would be missing), what
#   `nqp-m -e 'say("boots")'` prints with the library, and
#   `git status --short -- src build build.zig` after the build (empty is
#   right, printed as "clean").
# Stops at the first build that fails. With prefixes as arguments it builds
# only those and adds their lines (the first call read the plan's lines with
# a tab as the shell's field separator, which swallows the head's empty
# options field: the head's first build was given its pads as options and
# stopped before building; the control's eight were done and are kept).
moarvm_dir=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
raw_dir=$moarvm_dir/traces/llm/bench/p6-bench-layouts-raw
prefix_root=$moarvm_dir/.superpowers/p6
nqp=/tmp/claude-1000/tune-zig-prefix/bin/nqp-m
cd "$moarvm_dir" || exit 1
mkdir -p "$raw_dir/build-logs"
text_bytes() { size -A "$prefix_root/$1/lib/libmoar.so" | awk '$1 == ".text" { print $2 }'; }
exports() { nm -D --defined-only "$prefix_root/$1/lib/libmoar.so" | awk '{ print $2, $3 }' | sort; }
if [ $# -eq 0 ]; then
    printf 'prefix\tbuild_exit\texports\texports_md5\ttext_minus_unpadded\tpad_bytes\tboot\ttree\n' > "$raw_dir/builds-check.tsv"
    for unpadded in p6-c-base p6-n-base; do
        printf '%s\t-\t%s\t%s\t0\t0\t%s\t-\n' "$unpadded" "$(exports $unpadded | wc -l)" "$(exports $unpadded | md5sum | cut -c1-32)" \
            "$(cd "$moarvm_dir" && env -u MVM_SPESH_DISABLE LD_LIBRARY_PATH=$prefix_root/$unpadded/lib $nqp -e 'say("boots")' 2>&1 | tr '\n' ' ')" >> "$raw_dir/builds-check.tsv"
    done
fi
while read -r plan_line; do
    prefix=$(printf '%s\n' "$plan_line" | cut -f1); side=$(printf '%s\n' "$plan_line" | cut -f2)
    options=$(printf '%s\n' "$plan_line" | cut -f3); pads=$(printf '%s\n' "$plan_line" | cut -f4)
    if [ $# -gt 0 ]; then case " $* " in *" $prefix "*) ;; *) continue ;; esac; fi
    # shellcheck disable=SC2086
    sh traces/llm/bench/p6-bench-hunt-raw/stage2-build.sh "$prefix" "$pads" $options > "$raw_dir/build-logs/$prefix.out" 2>&1 < /dev/null
    build_exit=$?
    case $side in control) unpadded=p6-c-base ;; *) unpadded=p6-n-base ;; esac
    pad_bytes=0; for pad in $pads; do rest=${pad#*:}; pad_bytes=$(( pad_bytes + ${rest%%:*} )); done
    tree=$(git status --short -- src build build.zig); [ -z "$tree" ] && tree=clean
    printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n' "$prefix" "$build_exit" "$(exports "$prefix" | wc -l)" "$(exports "$prefix" | md5sum | cut -c1-32)" \
        "$(( $(text_bytes "$prefix") - $(text_bytes $unpadded) ))" "$pad_bytes" \
        "$(env -u MVM_SPESH_DISABLE LD_LIBRARY_PATH=$prefix_root/$prefix/lib $nqp -e 'say("boots")' 2>&1 | tr '\n' ' ')" "$tree" >> "$raw_dir/builds-check.tsv"
    [ "$build_exit" = 0 ] || exit 1
done < "$raw_dir/plan.tsv"
