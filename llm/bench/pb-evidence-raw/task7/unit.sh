#!/bin/sh
# unit.sh OUT_DIR: zig build test in the three selections, one at a time
# (the "unit" stage of pb-evidence-raw/master.sh, without the safe build).
moarvm_dir=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
out_dir=$1; mkdir -p "$out_dir"; : > "$out_dir/unit.tsv"
cd "$moarvm_dir" || exit 1
git rev-parse --short HEAD > "$out_dir/commit.txt"; git status --short >> "$out_dir/commit.txt"
while read -r name build_options; do
    until awk '{ exit !($1 < 2.0) }' /proc/loadavg; do timeout 30 tail -f /dev/null; done
    load_before=$(cut -d' ' -f1 /proc/loadavg)
    rm -f src/gen/config.h src/gen/config.c src/gen/config.o
    start_seconds=$(date +%s)
    # shellcheck disable=SC2086
    systemd-run --user --scope -q -p MemoryMax=10G zig build test --summary all $build_options < /dev/null > "$out_dir/$name.log" 2>&1
    run_status=$?
    echo "exit $run_status" >> "$out_dir/$name.log"
    printf '%s\ttest\t%s\texit %s\t%ss\tload %s\t%s\t%s\t%s\n' "$name" "${build_options:-(none)}" $run_status $(( $(date +%s) - start_seconds )) "$load_before" \
        "$(grep -m1 'Build Summary' "$out_dir/$name.log")" "$(grep -m1 'run test repr-test' "$out_dir/$name.log" | sed 's/^[^r]*//')" "$(grep -m1 'run test shim-test' "$out_dir/$name.log" | sed 's/^[^r]*//')" >> "$out_dir/unit.tsv"
done <<LIST
test-default
test-vmarray -Dzig-reprs=VMArray
test-none -Dzig-reprs=false
LIST
zig fmt --check src/zig build.zig build/zig tools/zig > "$out_dir/fmt.txt" 2>&1
echo "zig fmt --check src/zig build.zig build/zig tools/zig: exit $?" >> "$out_dir/fmt.txt"
cat "$out_dir/unit.tsv"; tail -1 "$out_dir/fmt.txt"
