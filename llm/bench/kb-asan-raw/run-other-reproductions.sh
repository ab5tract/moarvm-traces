#!/bin/sh
# run-other-reproductions.sh OUT_DIR: two open entries of the register that
# are not part of KB2-repossession, on the ordinary builds and on the
# AddressSanitizer builds of the same code (record: kb-asan.md, section 6):
#   OB23  ob-fixes-raw/adhoc-t6-ob3/probes/typeobj-bindpos-jit.nqp write
#         (the JIT's bindpos_i on a type object)
#   OB22  ob-fixes-raw/gate-t7/probes/oslice-delegate.nqp
#         (P6opaque's slice hands its own dest to the delegate's slice)
# Ordinary builds kb1-c4 and kb1-zz: the runner is nqp-m of
# /tmp/claude-1000/tune-zig-prefix with LD_LIBRARY_PATH at the prefix's
# libmoar. AddressSanitizer builds kba-c4 and kba-zz: the runner is the
# nqp-m installed in kba-zz (linked with the runtime), LD_LIBRARY_PATH the
# same way, ASAN_OPTIONS=detect_leaks=0:allocator_may_return_null=1:exitcode=66.
# Each program runs with the specialiser on and with MVM_SPESH_DISABLE=1,
# core dumps off, timeout 120 s, MemoryMax=4G. Writes
# OUT_DIR/<entry>.<prefix>.<setting>.txt (the probe of the mapped library,
# the output, the exit status) and a line per run to OUT_DIR/summary.tsv.
script_dir=$(cd "$(dirname "$0")" && pwd)
bench_dir=$(cd "$script_dir/.." && pwd)
moarvm_dir=$(cd "$bench_dir/../../.." && pwd)
prefix_root=$moarvm_dir/.superpowers/pb
out_dir=$1
[ -n "$out_dir" ] || { echo "usage: run-other-reproductions.sh OUT_DIR" >&2; exit 64; }
mkdir -p "$out_dir" || exit 64
out_dir=$(cd "$out_dir" && pwd)
scrub_options="-u LD_PRELOAD"
for variable_name in $(env | sed -n 's/^\(MVM_[A-Za-z0-9_]*\|NQP_[A-Za-z0-9_]*\|RAKU[A-Za-z0-9_]*\|PERL6[A-Za-z0-9_]*\|MIMALLOC_[A-Za-z0-9_]*\|MALLOC_[A-Za-z0-9_]*\|ASAN_[A-Za-z0-9_]*\)=.*/\1/p'); do
    scrub_options="$scrub_options -u $variable_name"
done
nqp_probe='for nqp::split("\n", slurp("/proc/self/maps")) { if nqp::index($_, "libmoar") >= 0 { say(nqp::substr($_, nqp::index($_, "/"))); last } }'
printf 'entry\tprefix\tsetting\texit\tfirst lines\n' > "$out_dir/summary.tsv"
for prefix_name in kb1-c4 kb1-zz kba-c4 kba-zz; do
    library_dir=$prefix_root/$prefix_name/lib
    case $prefix_name in
        kba-*) nqp_bin=$prefix_root/kba-zz/bin/nqp-m; sanitizer_options="ASAN_OPTIONS=detect_leaks=0:allocator_may_return_null=1:exitcode=66" ;;
        *) nqp_bin=/tmp/claude-1000/tune-zig-prefix/bin/nqp-m; sanitizer_options= ;;
    esac
    for setting in spesh nospesh; do
        setting_environment=
        [ "$setting" = nospesh ] && setting_environment="MVM_SPESH_DISABLE=1"
        for entry in "OB23 $bench_dir/ob-fixes-raw/adhoc-t6-ob3/probes/typeobj-bindpos-jit.nqp write" "OB22 $bench_dir/ob-fixes-raw/gate-t7/probes/oslice-delegate.nqp"; do
            # shellcheck disable=SC2086
            set -- $entry
            entry_name=$1; program=$2; argument=$3
            report_file=$out_dir/$entry_name.$prefix_name.$setting.txt
            # shellcheck disable=SC2086
            {
                echo "probe: $(env $scrub_options $sanitizer_options LD_LIBRARY_PATH="$library_dir" "$nqp_bin" -e "$nqp_probe" 2>&1)"
                echo "run:   $sanitizer_options $setting_environment LD_LIBRARY_PATH=$library_dir $nqp_bin $(basename "$program") $argument"
                echo "----"
                { ( ulimit -c 0 && env $scrub_options $sanitizer_options $setting_environment LD_LIBRARY_PATH="$library_dir" \
                    timeout -k 5 120 systemd-run --user --scope -q -p MemoryMax=4G "$nqp_bin" "$program" $argument ) 2>&1; } 2>/dev/null
                exit_status=$?
                echo "----"
                echo "exit: $exit_status"
            } > "$report_file" 2>&1
            printf '%s\t%s\t%s\t%s\t%s\n' "$entry_name" "$prefix_name" "$setting" "$(sed -n 's/^exit: //p' "$report_file" | tail -1)" \
                "$(sed -n '/^----$/,/^----$/p' "$report_file" | grep -v '^----$' | grep -v '^=*$' | head -3 | cut -c1-160 | tr '\n' '|' | sed 's/|$//; s/|/ | /g')" >> "$out_dir/summary.tsv"
        done
    done
done
