#!/bin/sh
# run.sh OUT_DIR: the runs of Step 0 of Task 6 of "the other known bugs"
# (OB25, OB42; OB35 and OB24 are read only; record: kb-small-proposal.md),
# on the prefixes <MoarVM>/.superpowers/pb/kb5-* built from the tip
# 240095695. The form is that of ob-repro/KB3-p6opaque/run.sh, smaller.
#
# Cases (each program in a process of its own; "spesh" and "nospesh" are the
# specialiser on, and off with MVM_SPESH_DISABLE=1):
#   ob25-nqp       ob25/strtocodes-empty.nqp: nqp::strtocodes of "" in the
#                  four forms, on kb5-c4, kb5-zz, kb5-a4, kb5-az, both
#                  settings
#   ob25-raku      ob25/strtocodes-empty.raku: "".NFC/NFD/NFKC/NFKD/ords,
#                  the same prefixes, specialiser on
#   ob25-forced    ob25/force-null.gdb under gdb on kb5-zz and kb5-c4: the
#                  zero-byte request of MVM_unicode_string_to_codepoints
#                  answered with NULL, as a C library whose malloc(0) is
#                  NULL answers it; nqp (all four forms), Raku .NFC, Raku
#                  .ords, and Raku .chars as the control (it does not reach
#                  the function)
#   ob25-census    ob25/zero-size-census.py under gdb on the Debug prefix
#                  kb5-d4: every zero-byte request with its asking frame,
#                  for ob25/empty-inputs.nqp and ob25/empty-inputs.raku,
#                  summarised by ob25/summarise-census.awk (run only with
#                  KB6_CENSUS set: the Raku one takes a few minutes;
#                  KB6_CENSUS=only runs the census and nothing else)
#   ob42-snapshot  ob42/candidate-snapshot.nqp with MVM_SPESH_BLOCKING=1: a
#                  heap snapshot, read by ../PB-F-heap-snapshot-refs.py for
#                  the types SpeshCandidate and StaticFrameSpesh; and the
#                  same program with MVM_SPESH_LOG, counting the
#                  specialisations made ("Specialization of" lines)
#
# Runners: nqp-m of /tmp/claude-1000/tune-zig-prefix and the Rakudo
# checkout's rakudo-m with LD_LIBRARY_PATH at the prefix's libmoar; for the
# AddressSanitizer prefixes the nqp-m and rakudo-m of kba-zz (linked with
# the runtime), with ASAN_OPTIONS=detect_leaks=0 (leaks are not the question
# here). Core dumps off; timeout 120 s per process (300 s for a census);
# the caller's MVM_*, NQP_*, RAKU*, PERL6*, MIMALLOC_*, MALLOC_*, ASAN_*
# and KB6_* variables are removed (KB6_CENSUS is read first).
#
# Writes OUT_DIR/<case>.<prefix>.<setting>.txt (the output, with the home
# directory replaced by <home>, process numbers and addresses of gdb
# replaced) and appends to OUT_DIR/summary.tsv: case, prefix, setting, exit
# status, and the lines that carry the result joined by " | ".
# Exit 0 when every program ran (whatever it did); 64 on misuse.
script_dir=$(cd "$(dirname "$0")" && pwd)
moarvm_dir=$(cd "$script_dir/../../../../.." && pwd)
rakudo_dir=$(cd "$moarvm_dir/../.." && pwd)
prefix_root=$moarvm_dir/.superpowers/pb
plain_nqp=/tmp/claude-1000/tune-zig-prefix/bin/nqp-m
plain_rakudo=$rakudo_dir/rakudo-m
asan_nqp=$prefix_root/kba-zz/bin/nqp-m
asan_rakudo=$prefix_root/kba-zz/bin/rakudo-m
snapshot_reader=$script_dir/../PB-F-heap-snapshot-refs.py
[ $# -eq 1 ] || { echo "usage: run.sh OUT_DIR" >&2; exit 64; }
for runner in "$plain_nqp" "$plain_rakudo" "$asan_nqp" "$asan_rakudo"; do
    [ -x "$runner" ] || { echo "run.sh: no runner $runner" >&2; exit 64; }
done
for prefix_name in kb5-c4 kb5-zz kb5-a4 kb5-az kb5-d4; do
    [ -f "$prefix_root/$prefix_name/lib/libmoar.so" ] || { echo "run.sh: no $prefix_root/$prefix_name/lib/libmoar.so" >&2; exit 64; }
done
run_census=$KB6_CENSUS
out_dir=$1
mkdir -p "$out_dir" || exit 64
out_dir=$(cd "$out_dir" && pwd)
scrub_options="-u LD_PRELOAD"
for variable_name in $(env | sed -n 's/^\(MVM_[A-Za-z0-9_]*\|NQP_[A-Za-z0-9_]*\|RAKU[A-Za-z0-9_]*\|PERL6[A-Za-z0-9_]*\|MIMALLOC_[A-Za-z0-9_]*\|MALLOC_[A-Za-z0-9_]*\|ASAN_[A-Za-z0-9_]*\|KB6_[A-Za-z0-9_]*\)=.*/\1/p'); do
    scrub_options="$scrub_options -u $variable_name"
done
summary_file=$out_dir/summary.tsv
[ -e "$summary_file" ] || printf 'case\tprefix\tsetting\texit\tresult\n' > "$summary_file"
work_dir=$(mktemp -d) || exit 64
trap 'rm -rf "$work_dir"' EXIT

# clean FILE: the home directory, process numbers and addresses replaced.
clean() {
    sed -e "s|$HOME|<home>|g" \
        -e 's/LWP [0-9]*/LWP <n>/g' -e 's/process [0-9]*/process <n>/g' \
        -e 's/0x[0-9a-f]\{6,\}/0x<a>/g' "$1"
}

# record CASE PREFIX SETTING STATUS FILE PATTERN: keeps the output and adds
# a row whose result is the lines matching PATTERN (grep -E).
record() {
    output_file=$out_dir/$1.$2.$3.txt
    clean "$5" > "$output_file"
    result=$(grep -E "$6" "$output_file" | sed 's/[[:space:]]*$//' | paste -sd'|' | sed 's/|/ | /g')
    printf '%s\t%s\t%s\t%s\t%s\n' "$1" "$2" "$3" "$4" "$result" >> "$summary_file"
}

setting_environment() {
    case $1 in nospesh) echo MVM_SPESH_DISABLE=1 ;; *) echo MVM_SPESH_DISABLE= ;; esac
}

nqp_for() { case $1 in kb5-a4|kb5-az) echo "$asan_nqp" ;; *) echo "$plain_nqp" ;; esac; }
rakudo_for() { case $1 in kb5-a4|kb5-az) echo "$asan_rakudo" ;; *) echo "$plain_rakudo" ;; esac; }
asan_for() { case $1 in kb5-a4|kb5-az) echo ASAN_OPTIONS=detect_leaks=0 ;; *) echo ASAN_OPTIONS= ;; esac; }

# A process run directly (no gdb): env, then the runner and its arguments.
run_direct() {
    case_name=$1; prefix_name=$2; setting_name=$3; runner=$4; shift 4
    # shellcheck disable=SC2086
    { ( cd "$work_dir" && ulimit -c 0 && env $scrub_options LD_LIBRARY_PATH="$prefix_root/$prefix_name/lib" \
        $(setting_environment "$setting_name") $(asan_for "$prefix_name") $extra_assignments \
        timeout -k 5 120 "$runner" "$@" ) > "$work_dir/output.txt" 2>&1; } 2>/dev/null
}

# A process under gdb -batch: SCRIPT is the gdb file, then the runner and
# its arguments.
run_under_gdb() {
    case_name=$1; prefix_name=$2; time_limit=$3; script_file=$4; runner=$5; shift 5
    # shellcheck disable=SC2086
    { ( cd "$work_dir" && ulimit -c 0 && env $scrub_options LD_LIBRARY_PATH="$prefix_root/$prefix_name/lib" MVM_SPESH_DISABLE= \
        timeout -k 5 "$time_limit" gdb -q -batch -nx -x "$script_file" --args "$runner" "$@" ) > "$work_dir/output.txt" 2>&1; } 2>/dev/null
}

extra_assignments=
[ "$run_census" = only ] || for prefix_name in kb5-c4 kb5-zz kb5-a4 kb5-az; do
    for setting_name in spesh nospesh; do
        run_direct ob25-nqp "$prefix_name" "$setting_name" "$(nqp_for "$prefix_name")" "$script_dir/ob25/strtocodes-empty.nqp"
        record ob25-nqp "$prefix_name" "$setting_name" $? "$work_dir/output.txt" 'strtocodes of|panic|ERROR|Sanitizer'
    done
    run_direct ob25-raku "$prefix_name" spesh "$(rakudo_for "$prefix_name")" "$script_dir/ob25/strtocodes-empty.raku"
    record ob25-raku "$prefix_name" spesh $? "$work_dir/output.txt" 'of ""|panic|ERROR|Sanitizer'
done

[ "$run_census" = only ] || for prefix_name in kb5-zz kb5-c4; do
    run_under_gdb ob25-forced-nqp "$prefix_name" 120 "$script_dir/ob25/force-null.gdb" "$plain_nqp" "$script_dir/ob25/strtocodes-empty.nqp"
    record ob25-forced-nqp "$prefix_name" spesh $? "$work_dir/output.txt" 'ENTERED|FORCED|panic|strtocodes of|exited'
    for method_name in NFC ords chars; do
        run_under_gdb "ob25-forced-raku-$method_name" "$prefix_name" 120 "$script_dir/ob25/force-null.gdb" "$plain_rakudo" "$script_dir/ob25/strtocodes-empty.raku" "$method_name"
        record "ob25-forced-raku-$method_name" "$prefix_name" spesh $? "$work_dir/output.txt" 'ENTERED|FORCED|panic|of ""|exited'
    done
done

if [ -n "$run_census" ]; then
    run_under_gdb ob25-census-nqp kb5-d4 300 "$script_dir/ob25/zero-size-census.py" "$plain_nqp" "$script_dir/ob25/empty-inputs.nqp"
    census_status=$?
    awk -f "$script_dir/ob25/summarise-census.awk" "$work_dir/output.txt" | sort -k1,1nr > "$work_dir/census.txt"
    clean "$work_dir/census.txt" > "$out_dir/ob25-census-nqp.kb5-d4.sites.tsv"
    record ob25-census-nqp kb5-d4 spesh $census_status "$work_dir/output.txt" '^STEP .*DIED|exited|CENSUS-SKIPPED'
    run_under_gdb ob25-census-raku kb5-d4 300 "$script_dir/ob25/zero-size-census.py" "$plain_rakudo" "$script_dir/ob25/empty-inputs.raku"
    census_status=$?
    awk -f "$script_dir/ob25/summarise-census.awk" "$work_dir/output.txt" | sort -k1,1nr > "$work_dir/census.txt"
    clean "$work_dir/census.txt" > "$out_dir/ob25-census-raku.kb5-d4.sites.tsv"
    record ob25-census-raku kb5-d4 spesh $census_status "$work_dir/output.txt" '^STEP .*DIED|exited|CENSUS-SKIPPED'
fi

[ "$run_census" = only ] || for prefix_name in kb5-c4 kb5-zz kb5-a4 kb5-az; do
    rm -f "$work_dir/snapshot" "$work_dir/spesh.log"
    extra_assignments=MVM_SPESH_BLOCKING=1
    run_direct ob42-snapshot "$prefix_name" spesh "$(nqp_for "$prefix_name")" "$script_dir/ob42/candidate-snapshot.nqp" "$work_dir/snapshot"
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
            done
        fi
    } > "$work_dir/snapshot-report.txt" 2>&1
    record ob42-snapshot "$prefix_name" spesh $snapshot_status "$work_dir/snapshot-report.txt" 'wrote|objects of type|verdict|name a candidate|panic|ERROR|Sanitizer'
    extra_assignments="MVM_SPESH_BLOCKING=1 MVM_SPESH_LOG=$work_dir/spesh.log"
    run_direct ob42-spesh-log "$prefix_name" spesh "$(nqp_for "$prefix_name")" "$script_dir/ob42/candidate-snapshot.nqp" "$work_dir/snapshot"
    log_status=$?
    {
        cat "$work_dir/output.txt"
        printf 'specialisations made ("Specialization of" lines): %s\n' "$(grep -c '^Specialization of' "$work_dir/spesh.log" 2>/dev/null)"
        grep "^Specialization of 'sum_of_points'" "$work_dir/spesh.log" | sed 's/(cuid: [0-9]*)/(cuid: <n>)/' | head -2
    } > "$work_dir/log-report.txt" 2>&1
    record ob42-spesh-log "$prefix_name" spesh $log_status "$work_dir/log-report.txt" 'wrote|specialisations made|sum_of_points|panic|ERROR'
    extra_assignments=
done
exit 0
