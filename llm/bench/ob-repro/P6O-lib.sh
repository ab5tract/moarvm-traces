# P6O-lib.sh: sourced by the run.sh of every P6O-<item>/ probe (Task 1 of
# traces/llm/plans/2026-12-11-zig-p6opaque-repr.md). The form is that of
# ob-repro/KB3-p6opaque/run.sh.
#
# A probe's run.sh sets, before it sources this file:
#   probe_dir   its own directory
# and may set:
#   P6O_PREFIXES  the prefixes under <MoarVM>/.superpowers/pb/ to run on
#                 (default: po-r-base po-r-asan po-r-dbug)
#   P6O_SETTINGS  the specialiser settings (default: "spesh nospesh"; a
#                 probe where the specialiser does not matter uses
#                 "default"): spesh is MVM_SPESH_BLOCKING=1, nospesh is
#                 MVM_SPESH_DISABLE=1, default sets neither
#   P6O_OUT_DIR   where the outputs go (default probe_dir/out): a second
#                 run script of a probe directory keeps its own there
# Then it defines probe_cases (the cases of one prefix and setting, run in
# the work directory $work_dir with the helpers below) and calls
# p6o_run_all.
#
# Writes probe_dir/out/<prefix>.<setting>.txt (every case's output, kept
# as `shorten` keeps it, and its exit status) and appends to
# probe_dir/out/summary.tsv (prefix, setting, case, exit status, the output
# joined by " | "). The 1-minute load is written to out/load.log before
# each prefix. Core dumps are off; each case runs under timeout 120 s and
# systemd-run --user --scope -p MemoryMax=4G; the caller's MVM_*, NQP_*,
# RAKU*, PERL6*, MIMALLOC_*, MALLOC_* and P6O_* variables are removed.
#
# The runner: nqp-m of /tmp/claude-1000/tune-zig-prefix with LD_LIBRARY_PATH
# at the prefix's libmoar; for an AddressSanitizer prefix (a name ending in
# -asan) the nqp-m installed in .superpowers/pb/kba-zz, which is linked with
# the sanitizer's runtime (kb-asan.md), with ASAN_OPTIONS from
# P6O_ASAN_OPTIONS (default detect_leaks=0:allocator_may_return_null=1:exitcode=66).
ulimit -c 0
moarvm_dir=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
prefix_root=$moarvm_dir/.superpowers/pb
ordinary_nqp_bin=/tmp/claude-1000/tune-zig-prefix/bin/nqp-m
asan_nqp_bin=$prefix_root/kba-zz/bin/nqp-m
asan_options=${P6O_ASAN_OPTIONS:-detect_leaks=0:allocator_may_return_null=1:exitcode=66}
p6o_prefixes=${P6O_PREFIXES:-po-r-base po-r-asan po-r-dbug}
p6o_settings=${P6O_SETTINGS:-spesh nospesh}
out_dir=${P6O_OUT_DIR:-$probe_dir/out}
mkdir -p "$out_dir"
scrub_options="-u LD_PRELOAD"
for variable_name in $(env | sed -n 's/^\(MVM_[A-Za-z0-9_]*\|NQP_[A-Za-z0-9_]*\|RAKU[A-Za-z0-9_]*\|PERL6[A-Za-z0-9_]*\|MIMALLOC_[A-Za-z0-9_]*\|MALLOC_[A-Za-z0-9_]*\|P6O_[A-Za-z0-9_]*\)=.*/\1/p'); do
    scrub_options="$scrub_options -u $variable_name"
done
summary_file=$out_dir/summary.tsv
printf 'prefix\tsetting\tcase\texit\toutput\n' > "$summary_file"
: > "$out_dir/load.log"

# shorten FILE: the lines of a case's output that are kept: no backtrace
# lines of nqp, of a report of AddressSanitizer the error, the summary and
# the first four frames (function and file:line), addresses replaced.
shorten() {
    grep -v '^ *\(at\|from\) ' "$1" \
        | sed -n -e '/^    #[0-3] /p' -e '/^    #[0-9]/d' -e '/^Shadow\|^  0x\|^  =>\|^  [A-Z][A-Za-z ]*:\|^==[0-9]*==ABORTING\|^=*$\|^allocated by\|^freed by\|^previously allocated\|^Address 0x\|Register values:\|^ *r[a-z0-9]* = /d' -e 'p' \
        | sed -e 's/^    \(#[0-3]\) 0x[0-9a-f]* in \([A-Za-z_0-9.]*\) .*\/src\/\([^ ]*\)$/    \1 \2 src\/\3/' \
              -e 's/^==[0-9]*==/==PID==/' -e 's/0x[0-9a-f]\{6,\}/ADDRESS/g' -e 's/ thread T[0-9]*$//' -e "s|$HOME|<home>|g"
}
# record CASE EXIT FILE: one case's lines in the report and the summary.
record() {
    shorten "$3" > "$work_dir/case-output-short.txt"
    { echo "--- $1"; cat "$work_dir/case-output-short.txt"; echo "exit: $2"; } >> "$report_file"
    printf '%s\t%s\t%s\t%s\t%s\n' "$prefix_name" "$setting" "$1" "$2" \
        "$(tr '\n' '|' < "$work_dir/case-output-short.txt" | sed 's/|$//; s/|/ | /g')" >> "$summary_file"
}
# p6o_compile UNIT [ASSIGNMENT...]: UNIT.nqp to UNIT.moarvm in the work
# directory, by the prefix's runner, with the assignments in the
# compilation's environment.
p6o_compile() {
    unit_name=$1; shift
    # shellcheck disable=SC2086
    ( cd "$work_dir" && env $scrub_options LD_LIBRARY_PATH="$library_dir" $sanitizer_environment "$@" \
        timeout -k 5 300 "$nqp_bin" --target=mbc --output="$unit_name.moarvm" "$unit_name.nqp" ) > "$work_dir/compile-output.txt" 2>&1 \
        || { echo "compile of $unit_name.nqp failed:"; head -5 "$work_dir/compile-output.txt"; } >> "$report_file"
}
# p6o_run CASE PROGRAM [ASSIGNMENT...]: PROGRAM (an .nqp file of the work
# directory) in a process of its own, with the setting's environment and
# the assignments.
p6o_run() {
    case_name=$1; program_name=$2; shift 2
    # shellcheck disable=SC2086
    { ( cd "$work_dir" && ulimit -c 0 && env $scrub_options LD_LIBRARY_PATH="$library_dir" $sanitizer_environment $setting_environment "$@" \
        timeout -k 5 120 systemd-run --user --scope -q -p MemoryMax=4G "$nqp_bin" "$program_name" ) > "$work_dir/case-output.txt" 2>&1; } 2>/dev/null
    record "$case_name: $* $program_name" $? "$work_dir/case-output.txt"
}
# p6o_note TEXT: a line of the report that is no case (what a damage did).
p6o_note() {
    echo "$*" | sed -e "s|$work_dir/||g" -e "s|$HOME|<home>|g" >> "$report_file"
}
# p6o_run_all: probe_cases on every prefix and setting.
p6o_run_all() {
    for prefix_name in $p6o_prefixes; do
        library_dir=$prefix_root/$prefix_name/lib
        [ -f "$library_dir/libmoar.so" ] || { echo "no $library_dir/libmoar.so" >&2; exit 64; }
        case $prefix_name in
            *-asan) nqp_bin=$asan_nqp_bin; sanitizer_environment="ASAN_OPTIONS=$asan_options" ;;
            *)      nqp_bin=$ordinary_nqp_bin; sanitizer_environment= ;;
        esac
        echo "$(date '+%F %T %Z') $prefix_name load $(cut -d' ' -f1 /proc/loadavg)" >> "$out_dir/load.log"
        for setting in $p6o_settings; do
            case $setting in
                spesh)   setting_environment=MVM_SPESH_BLOCKING=1 ;;
                nospesh) setting_environment=MVM_SPESH_DISABLE=1 ;;
                *)       setting_environment= ;;
            esac
            report_file=$out_dir/$prefix_name.$setting.txt
            work_dir=$out_dir/work-$prefix_name-$setting
            rm -rf "$work_dir"; mkdir -p "$work_dir"
            command cp -f "$probe_dir"/*.nqp "$work_dir/" 2>/dev/null
            : > "$report_file"
            probe_cases
            rm -rf "$work_dir"
        done
    done
}
