#!/bin/sh
# PB-run.sh OUT_DIR PREFIX...: the reproduction programs of the ported-bugs
# interlude (spec traces/llm/specs/2026-12-06-ported-bugs-interlude-design.md,
# areas A to H; plan Task 1 Step 6) on each prefix
# <MoarVM>/.superpowers/pb/PREFIX.
#
# Per prefix it runs, one process at a time:
#   PB-A-compose-width.nqp, PB-B-p6num-deserialize-widths.nqp,
#   PB-D-recompose.nqp, PB-E-subbyte-layout.nqp, PB-G-vmarray-compose.nqp,
#   PB-H-vmarray-copy.nqp      with the specialiser on (the default) and
#                              off (MVM_SPESH_DISABLE=1);
#   PB-D-fast-emission.nqp     both settings, the first with
#                              MVM_SPESH_BLOCKING=1 (the program waits for
#                              the specialiser; it is told its setting and
#                              expects another outcome under each; added
#                              2026-12-06, Task 2 Step 0);
#   PB-G-fast-emission.nqp     the same way, both settings (added
#                              2026-12-07, Task 4: the marks of the two
#                              places that emit a fast allocation of an
#                              array);
#   PB-C-run.py                once (it runs PB-C-deserialize-leak.nqp four
#                              times, specialiser off);
#   PB-F-p6str-describe-refs.nqp, then PB-F-heap-snapshot-refs.py on the
#                              snapshot it wrote (which is then deleted),
#                              both settings;
#   PB-E-object-sizes.nqp, then PB-E-heap-snapshot-sizes.py on the
#                              snapshot it wrote (which is then deleted),
#                              both settings (added 2026-12-07, Task 3: the
#                              object sizes of Review Focus 5);
#   OB28-subbyte-attribute.nqp and
#   OB30-attribute-width-spec-against-repr-data.nqp (the first probes of
#                              areas E and A), both settings.
# and writes OUT_DIR/<program>.<setting>.<PREFIX>.txt: the libmoar the runner
# mapped, the command, the output (stdout and stderr together) and the exit
# status; and OUT_DIR/verdicts.tsv: prefix, program, setting, exit status and
# the program's last "verdict:" line (or "-"). The 1-minute load is written
# to OUT_DIR/load.log before each prefix.
#
# The runner is nqp-m of /tmp/claude-1000/tune-zig-prefix (read only), with
# LD_LIBRARY_PATH pointing it at the prefix's libmoar. Every run: core dumps
# off, timeout 600 s, systemd-run --user --scope -p MemoryMax=4G; every
# MVM_*, NQP_*, RAKU*, PERL6* and MIMALLOC_* variable of the caller's
# environment is removed.
# Exit 0 when every program ran (whatever its verdict); 64 on misuse.
script_dir=$(cd "$(dirname "$0")" && pwd)
moarvm_dir=$(cd "$script_dir/../../../.." && pwd)
prefix_root=$moarvm_dir/.superpowers/pb
nqp_bin=/tmp/claude-1000/tune-zig-prefix/bin/nqp-m
[ $# -ge 2 ] || { echo "usage: PB-run.sh OUT_DIR PREFIX..." >&2; exit 64; }
out_dir=$1; shift
mkdir -p "$out_dir" || exit 64
out_dir=$(cd "$out_dir" && pwd)
for prefix_name in "$@"; do
    [ -f "$prefix_root/$prefix_name/lib/libmoar.so" ] || { echo "PB-run.sh: no $prefix_root/$prefix_name/lib/libmoar.so" >&2; exit 64; }
done
scrub_options="-u LD_PRELOAD"
for variable_name in $(env | sed -n 's/^\(MVM_[A-Za-z0-9_]*\|NQP_[A-Za-z0-9_]*\|RAKU[A-Za-z0-9_]*\|PERL6[A-Za-z0-9_]*\|MIMALLOC_[A-Za-z0-9_]*\)=.*/\1/p'); do
    scrub_options="$scrub_options -u $variable_name"
done
probe_program='for nqp::split("\n", slurp("/proc/self/maps")) { if nqp::index($_, "libmoar") >= 0 { say(nqp::substr($_, nqp::index($_, "/"))); last } }'
verdicts_file=$out_dir/verdicts.tsv
printf 'prefix\tprogram\tsetting\texit\tverdict\n' > "$verdicts_file"

# run_one PREFIX PROGRAM_NAME SETTING COMMAND...: runs COMMAND under the
# limits with the prefix's libmoar and the setting's environment.
run_one() {
    prefix_name=$1; program_name=$2; setting=$3; shift 3
    library_dir=$prefix_root/$prefix_name/lib
    setting_environment=
    [ "$setting" = nospesh ] && setting_environment="MVM_SPESH_DISABLE=1"
    if [ "$setting" = spesh ]; then
        case $program_name in PB-D-fast-emission|PB-G-fast-emission) setting_environment="MVM_SPESH_BLOCKING=1" ;; esac
    fi
    output_file=$out_dir/$program_name.$setting.$prefix_name.txt
    # shellcheck disable=SC2086
    {
        echo "probe: $(env $scrub_options LD_LIBRARY_PATH="$library_dir" "$nqp_bin" -e "$probe_program" 2>&1)"
        echo "run:   LD_LIBRARY_PATH=$library_dir $setting_environment $* (timeout 600 s, MemoryMax=4G, ulimit -c 0)"
        echo "----"
        ( ulimit -c 0; env $scrub_options LD_LIBRARY_PATH="$library_dir" $setting_environment \
            timeout -k 5 600 systemd-run --user --scope -q -p MemoryMax=4G "$@" ) 2>&1
        exit_status=$?
        echo "----"
        echo "exit: $exit_status"
    } > "$output_file"
    exit_status=$(sed -n 's/^exit: //p' "$output_file" | tail -1)
    verdict_line=$(grep '^verdict:' "$output_file" | tail -1)
    printf '%s\t%s\t%s\t%s\t%s\n' "$prefix_name" "$program_name" "$setting" "$exit_status" "${verdict_line:--}" >> "$verdicts_file"
}

for prefix_name in "$@"; do
    echo "$(date '+%F %T') $prefix_name; load $(cut -d' ' -f1-3 /proc/loadavg)" >> "$out_dir/load.log"
    for setting in spesh nospesh; do
        for program_name in PB-A-compose-width PB-B-p6num-deserialize-widths PB-D-recompose PB-E-subbyte-layout \
                PB-G-vmarray-compose PB-H-vmarray-copy OB28-subbyte-attribute OB30-attribute-width-spec-against-repr-data; do
            run_one "$prefix_name" "$program_name" "$setting" "$nqp_bin" "$script_dir/$program_name.nqp"
        done
        run_one "$prefix_name" PB-D-fast-emission "$setting" "$nqp_bin" "$script_dir/PB-D-fast-emission.nqp" "$setting"
        run_one "$prefix_name" PB-G-fast-emission "$setting" "$nqp_bin" "$script_dir/PB-G-fast-emission.nqp" "$setting"
        snapshot_file=$out_dir/PB-F.$setting.$prefix_name.snapshot
        rm -f "$snapshot_file"
        run_one "$prefix_name" PB-F-p6str-describe-refs "$setting" sh -c \
            "\"$nqp_bin\" \"$script_dir/PB-F-p6str-describe-refs.nqp\" \"$snapshot_file\" && python3 \"$script_dir/PB-F-heap-snapshot-refs.py\" \"$snapshot_file\" pb_f_str_box"
        rm -f "$snapshot_file"
        snapshot_file=$out_dir/PB-E-sizes.$setting.$prefix_name.snapshot
        rm -f "$snapshot_file"
        run_one "$prefix_name" PB-E-object-sizes "$setting" sh -c \
            "\"$nqp_bin\" \"$script_dir/PB-E-object-sizes.nqp\" \"$snapshot_file\" && python3 \"$script_dir/PB-E-heap-snapshot-sizes.py\" \"$snapshot_file\""
        rm -f "$snapshot_file"
    done
    run_one "$prefix_name" PB-C-deserialize-leak nospesh python3 "$script_dir/PB-C-run.py" "$nqp_bin" "$prefix_root/$prefix_name/lib"
done
echo "$(date '+%F %T') done; load $(cut -d' ' -f1-3 /proc/loadavg)" >> "$out_dir/load.log"
column -t -s "$(printf '\t')" "$verdicts_file"
