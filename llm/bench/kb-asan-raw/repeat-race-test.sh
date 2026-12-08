#!/bin/sh
# repeat-race-test.sh OUT_DIR COUNT PREFIX...: Rakudo's
# t/02-rakudo/26-channel-closed-promise-race.t COUNT times on each prefix
# <MoarVM>/.superpowers/pb/PREFIX, one run at a time (record: kb-asan.md,
# section 8; the register's OB56).
# kba-* (AddressSanitizer): the rakudo-m installed in kba-zz, LD_LIBRARY_PATH
# at the prefix's libmoar,
# ASAN_OPTIONS=detect_leaks=0:allocator_may_return_null=1:exitcode=66.
# Any other prefix: ./rakudo-m -Ilib of the Rakudo checkout (built against
# /tmp/claude-1000/tune-zig-prefix; -Ilib as the checkout's harness gives
# it, for Test), LD_LIBRARY_PATH the same way, core dumps off.
# Each run: timeout 600 s, MemoryMax=4G. Writes OUT_DIR/<prefix>.<n>.txt for
# every run that does not exit 0 (the whole output), and a line per run to
# OUT_DIR/runs.tsv: prefix, run, exit status, seconds, the plan's "ok" count,
# the first line of an AddressSanitizer report.
moarvm_dir=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
rakudo_checkout=/home/longwalker/code/raku/x.core/zmoarz/rakudo
prefix_root=$moarvm_dir/.superpowers/pb
test_file=$rakudo_checkout/t/02-rakudo/26-channel-closed-promise-race.t
out_dir=$1; count=$2
[ $# -ge 3 ] || { echo "usage: repeat-race-test.sh OUT_DIR COUNT PREFIX..." >&2; exit 64; }
shift 2
mkdir -p "$out_dir" || exit 64
out_dir=$(cd "$out_dir" && pwd)
scrub_options="-u LD_PRELOAD -u RAKULIB"
for variable_name in $(env | sed -n 's/^\(MVM_[A-Za-z0-9_]*\|NQP_[A-Za-z0-9_]*\|RAKU[A-Za-z0-9_]*\|PERL6[A-Za-z0-9_]*\|ASAN_[A-Za-z0-9_]*\)=.*/\1/p'); do
    scrub_options="$scrub_options -u $variable_name"
done
[ -e "$out_dir/runs.tsv" ] || printf 'prefix\trun\texit\tseconds\tok lines\treport\n' > "$out_dir/runs.tsv"
for prefix_name in "$@"; do
    library_dir=$prefix_root/$prefix_name/lib
    [ -f "$library_dir/libmoar.so" ] || { echo "no $library_dir/libmoar.so" >&2; exit 64; }
    case $prefix_name in
        kba-*) runner=$prefix_root/kba-zz/bin/rakudo-m; sanitizer_options="ASAN_OPTIONS=detect_leaks=0:allocator_may_return_null=1:exitcode=66" ;;
        *) runner="$rakudo_checkout/rakudo-m -Ilib"; sanitizer_options= ;;
    esac
    run_number=1
    while [ "$run_number" -le "$count" ]; do
        until awk '{ exit !($1 < 2.0) }' /proc/loadavg; do timeout 20 tail -f /dev/null; done
        run_output=$out_dir/$prefix_name.$run_number.txt
        start_seconds=$(date +%s)
        # shellcheck disable=SC2086
        { ( cd "$rakudo_checkout" && ulimit -c 0 && env $scrub_options $sanitizer_options LD_LIBRARY_PATH="$library_dir" \
            timeout -k 5 600 systemd-run --user --scope -q -p MemoryMax=4G $runner "$test_file" ) > "$run_output" 2>&1; } 2>/dev/null
        exit_status=$?
        printf '%s\t%s\t%s\t%s\t%s\t%s\n' "$prefix_name" "$run_number" "$exit_status" "$(( $(date +%s) - start_seconds ))" \
            "$(grep -c '^ok ' "$run_output")" "$(grep -m1 'ERROR: AddressSanitizer' "$run_output" | sed 's/^==[0-9]*==//' | cut -c1-120)" >> "$out_dir/runs.tsv"
        [ "$exit_status" = 0 ] && rm -f "$run_output"
        run_number=$((run_number + 1))
    done
done
