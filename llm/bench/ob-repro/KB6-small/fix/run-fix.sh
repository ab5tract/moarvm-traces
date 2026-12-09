#!/bin/sh
# run-fix.sh OUT_DIR STAGE PREFIX...: the rows of Task 6's fix of "the
# other known bugs" (record: kb-small.md) on the prefixes
# <MoarVM>/.superpowers/pb/PREFIX. A script beside ../run.sh (Step 0's,
# whose prefix names are fixed); its runners, environment scrubbing, limits
# and output form are run.sh's.
#
# Stages:
#   rows     ../run.sh's ob25-nqp (specialiser on and off), ob25-raku,
#            ob42-snapshot and ob42-spesh-log, on each PREFIX; a prefix
#            whose name ends in -a4 or -az runs under the runners of kba-zz
#            with ASAN_OPTIONS=detect_leaks=0
#   ob121    ob121/: the units KB6RA, KB6RB, KB6RSB compiled by each
#            PREFIX's library (a work directory per prefix, removed after),
#            then use-young-object.nqp and use-young-stable.nqp with
#            KB6_WHEN=young and KB6_WHEN=old (see the programs)
#   shim     OB25 on a C library whose malloc(0) is NULL: null-for-zero.so
#            (built here from null-for-zero.c with cc) preloaded into nqp's
#            hello (say), ../ob25/strtocodes-empty.nqp and
#            ../ob25/empty-inputs.nqp, and Raku's ../ob25/strtocodes-empty.raku
#            (the shim's count printed at exit, NULL_FOR_ZERO_REPORT=1); for
#            prefixes built with -Dmimalloc=false
#
# Writes OUT_DIR/<case>.<prefix>.<setting>.txt and appends to
# OUT_DIR/summary.tsv (case, prefix, setting, exit status, result lines
# joined by " | "), as run.sh does. Exit 0 when every program ran; 64 on
# misuse.
script_dir=$(cd "$(dirname "$0")" && pwd)
kb6_dir=$(cd "$script_dir/.." && pwd)
moarvm_dir=$(cd "$script_dir/../../../../../.." && pwd)
rakudo_dir=$(cd "$moarvm_dir/../.." && pwd)
prefix_root=$moarvm_dir/.superpowers/pb
plain_nqp=/tmp/claude-1000/tune-zig-prefix/bin/nqp-m
plain_rakudo=$rakudo_dir/rakudo-m
asan_nqp=$prefix_root/kba-zz/bin/nqp-m
asan_rakudo=$prefix_root/kba-zz/bin/rakudo-m
snapshot_reader=$kb6_dir/../PB-F-heap-snapshot-refs.py
[ $# -ge 3 ] || { echo "usage: run-fix.sh OUT_DIR rows|ob121|shim PREFIX..." >&2; exit 64; }
out_dir=$1; stage=$2; shift 2
for prefix_name in "$@"; do
    [ -f "$prefix_root/$prefix_name/lib/libmoar.so" ] || { echo "run-fix.sh: no $prefix_root/$prefix_name/lib/libmoar.so" >&2; exit 64; }
done
for runner in "$plain_nqp" "$plain_rakudo" "$asan_nqp" "$asan_rakudo"; do
    [ -x "$runner" ] || { echo "run-fix.sh: no runner $runner" >&2; exit 64; }
done
mkdir -p "$out_dir" || exit 64
out_dir=$(cd "$out_dir" && pwd)
scrub_options="-u LD_PRELOAD"
for variable_name in $(env | sed -n 's/^\(MVM_[A-Za-z0-9_]*\|NQP_[A-Za-z0-9_]*\|RAKU[A-Za-z0-9_]*\|PERL6[A-Za-z0-9_]*\|MIMALLOC_[A-Za-z0-9_]*\|MALLOC_[A-Za-z0-9_]*\|ASAN_[A-Za-z0-9_]*\|KB6_[A-Za-z0-9_]*\|NULL_FOR_ZERO_[A-Za-z0-9_]*\)=.*/\1/p'); do
    scrub_options="$scrub_options -u $variable_name"
done
summary_file=$out_dir/summary.tsv
[ -e "$summary_file" ] || printf 'case\tprefix\tsetting\texit\tresult\n' > "$summary_file"
work_dir=$(mktemp -d) || exit 64
trap 'rm -rf "$work_dir"' EXIT

clean() {
    sed -e "s|$HOME|<home>|g" -e "s|$work_dir|<work>|g" \
        -e 's/LWP [0-9]*/LWP <n>/g' -e 's/process [0-9]*/process <n>/g' \
        -e 's/0x[0-9a-f]\{6,\}/0x<a>/g' "$1"
}
record() {
    output_file=$out_dir/$1.$2.$3.txt
    clean "$5" > "$output_file"
    result=$(grep -E "$6" "$output_file" | sed 's/[[:space:]]*$//' | paste -sd'|' | sed 's/|/ | /g')
    printf '%s\t%s\t%s\t%s\t%s\n' "$1" "$2" "$3" "$4" "$result" >> "$summary_file"
}
setting_environment() {
    case $1 in nospesh) echo MVM_SPESH_DISABLE=1 ;; *) echo MVM_SPESH_DISABLE= ;; esac
}
nqp_for() { case $1 in *-a4|*-az) echo "$asan_nqp" ;; *) echo "$plain_nqp" ;; esac; }
rakudo_for() { case $1 in *-a4|*-az) echo "$asan_rakudo" ;; *) echo "$plain_rakudo" ;; esac; }
asan_for() { case $1 in *-a4|*-az) echo ASAN_OPTIONS=detect_leaks=0 ;; *) echo ASAN_OPTIONS= ;; esac; }

# run_direct CASE PREFIX SETTING DIRECTORY RUNNER ARGS...: one process in
# DIRECTORY, with $extra_assignments.
run_direct() {
    case_name=$1; prefix_name=$2; setting_name=$3; run_dir=$4; runner=$5; shift 5
    # shellcheck disable=SC2086
    { ( cd "$run_dir" && ulimit -c 0 && env $scrub_options LD_LIBRARY_PATH="$prefix_root/$prefix_name/lib" \
        $(setting_environment "$setting_name") $(asan_for "$prefix_name") $extra_assignments \
        timeout -k 5 120 "$runner" "$@" ) > "$work_dir/output.txt" 2>&1; } 2>/dev/null
}

extra_assignments=
case $stage in
rows)
    for prefix_name in "$@"; do
        for setting_name in spesh nospesh; do
            run_direct ob25-nqp "$prefix_name" "$setting_name" "$work_dir" "$(nqp_for "$prefix_name")" "$kb6_dir/ob25/strtocodes-empty.nqp"
            record ob25-nqp "$prefix_name" "$setting_name" $? "$work_dir/output.txt" 'strtocodes of|panic|ERROR|Sanitizer'
        done
        run_direct ob25-raku "$prefix_name" spesh "$work_dir" "$(rakudo_for "$prefix_name")" "$kb6_dir/ob25/strtocodes-empty.raku"
        record ob25-raku "$prefix_name" spesh $? "$work_dir/output.txt" 'of ""|panic|ERROR|Sanitizer'
        rm -f "$work_dir/snapshot" "$work_dir/spesh.log"
        extra_assignments=MVM_SPESH_BLOCKING=1
        run_direct ob42-snapshot "$prefix_name" spesh "$work_dir" "$(nqp_for "$prefix_name")" "$kb6_dir/ob42/candidate-snapshot.nqp" "$work_dir/snapshot"
        snapshot_status=$?
        {
            cat "$work_dir/output.txt"
            if [ -s "$work_dir/snapshot" ]; then
                for type_name in SpeshCandidate StaticFrameSpesh; do
                    python3 "$snapshot_reader" "$work_dir/snapshot" "$type_name" > "$work_dir/refs.txt" 2>&1
                    head -1 "$work_dir/refs.txt"
                    grep '^verdict' "$work_dir/refs.txt"
                    printf '%s: lists of references that name a candidate or a guard: %s\n' "$type_name" \
                        "$(grep ' with the references: ' "$work_dir/refs.txt" | grep -c -i 'candidate\|guard')"
                    for text in 'Spesh type tuple type' 'Spesh type tuple deconted type' 'Spesh slot entry' 'Spesh inlined static frame' 'Spesh candidate'; do
                        printf '%s: lists that name "%s": %s\n' "$type_name" "$text" \
                            "$(grep ' with the references: ' "$work_dir/refs.txt" | grep -c "\"$text\"")"
                    done
                    printf '%s: lists with a reference by index: %s\n' "$type_name" \
                        "$(grep ' with the references: ' "$work_dir/refs.txt" | grep -c 'index [0-9]')"
                done
            fi
        } > "$work_dir/snapshot-report.txt" 2>&1
        record ob42-snapshot "$prefix_name" spesh $snapshot_status "$work_dir/snapshot-report.txt" 'wrote|objects of type|verdict|name a candidate|lists that name|by index|panic|ERROR|Sanitizer'
        extra_assignments="MVM_SPESH_BLOCKING=1 MVM_SPESH_LOG=$work_dir/spesh.log"
        run_direct ob42-spesh-log "$prefix_name" spesh "$work_dir" "$(nqp_for "$prefix_name")" "$kb6_dir/ob42/candidate-snapshot.nqp" "$work_dir/snapshot"
        log_status=$?
        {
            cat "$work_dir/output.txt"
            printf 'specialisations made ("Specialization of" lines): %s\n' "$(grep -c '^Specialization of' "$work_dir/spesh.log" 2>/dev/null)"
            grep "^Specialization of 'sum_of_points'" "$work_dir/spesh.log" | sed 's/(cuid: [0-9]*)/(cuid: <n>)/' | head -2
        } > "$work_dir/log-report.txt" 2>&1
        record ob42-spesh-log "$prefix_name" spesh $log_status "$work_dir/log-report.txt" 'wrote|specialisations made|sum_of_points|panic|ERROR'
        extra_assignments=
    done ;;
ob121)
    for prefix_name in "$@"; do
        unit_dir=$work_dir/ob121-$prefix_name
        mkdir -p "$unit_dir" && command cp -f "$script_dir"/ob121/*.nqp "$unit_dir"/
        runner=$(nqp_for "$prefix_name")
        : > "$work_dir/compile.txt"
        for unit_name in KB6RA KB6RB KB6RSB; do
            # shellcheck disable=SC2086
            ( cd "$unit_dir" && ulimit -c 0 && env $scrub_options LD_LIBRARY_PATH="$prefix_root/$prefix_name/lib" $(asan_for "$prefix_name") \
                timeout -k 5 120 "$runner" --target=mbc --output="$unit_name.moarvm" "$unit_name.nqp" ) >> "$work_dir/compile.txt" 2>&1 \
                || echo "compile of $unit_name.nqp failed" >> "$work_dir/compile.txt"
        done
        run_direct ob121-handle "$prefix_name" spesh "$unit_dir" "$runner" print-handle.nqp
        context_handle=$(head -1 "$work_dir/output.txt")
        cat "$work_dir/compile.txt" "$work_dir/output.txt" > "$work_dir/handle-report.txt"
        record ob121-handle "$prefix_name" spesh 0 "$work_dir/handle-report.txt" 'failed|-0$'
        for when in young old; do
            extra_assignments="KB6_WHEN=$when"
            run_direct ob121-object "$prefix_name" "$when" "$unit_dir" "$runner" use-young-object.nqp
            record ob121-object "$prefix_name" "$when" $? "$work_dir/output.txt" '.'
            extra_assignments="KB6_WHEN=$when KB6_SC_HANDLE=$context_handle"
            run_direct ob121-stable "$prefix_name" "$when" "$unit_dir" "$runner" use-young-stable.nqp
            record ob121-stable "$prefix_name" "$when" $? "$work_dir/output.txt" '.'
        done
        extra_assignments=
    done ;;
shim)
    cc -O2 -shared -fPIC -o "$work_dir/null-for-zero.so" "$script_dir/null-for-zero.c" || exit 64
    echo 'say("hello from nqp")' > "$work_dir/hello.nqp"
    for prefix_name in "$@"; do
        extra_assignments="LD_PRELOAD=$work_dir/null-for-zero.so NULL_FOR_ZERO_REPORT=1"
        run_direct ob25-shim-hello "$prefix_name" spesh "$work_dir" "$plain_nqp" "$work_dir/hello.nqp"
        record ob25-shim-hello "$prefix_name" spesh $? "$work_dir/output.txt" 'hello|panic|null-for-zero'
        run_direct ob25-shim-nqp "$prefix_name" spesh "$work_dir" "$plain_nqp" "$kb6_dir/ob25/strtocodes-empty.nqp"
        record ob25-shim-nqp "$prefix_name" spesh $? "$work_dir/output.txt" 'strtocodes of|panic|null-for-zero'
        run_direct ob25-shim-empty-inputs "$prefix_name" spesh "$work_dir" "$plain_nqp" "$kb6_dir/ob25/empty-inputs.nqp"
        empty_status=$?
        { cat "$work_dir/output.txt"; printf 'STEP lines: %s\n' "$(grep -c '^STEP' "$work_dir/output.txt")"; } > "$work_dir/empty-report.txt"
        record ob25-shim-empty-inputs "$prefix_name" spesh $empty_status "$work_dir/empty-report.txt" 'STEP lines|DIED|panic|null-for-zero'
        run_direct ob25-shim-raku "$prefix_name" spesh "$work_dir" "$plain_rakudo" "$kb6_dir/ob25/strtocodes-empty.raku"
        record ob25-shim-raku "$prefix_name" spesh $? "$work_dir/output.txt" 'of ""|panic|null-for-zero'
        extra_assignments=
    done ;;
*) echo "run-fix.sh: no stage $stage" >&2; exit 64 ;;
esac
exit 0
