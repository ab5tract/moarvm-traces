#!/bin/sh
# census-try.sh LIBMOAR_DIR OUT_DIR: a check that census-instrumentation.py
# logs what it says, on a handful of programs that run for seconds. It is
# not the census (run-census.sh is): it shows each kind of line once and
# gives the figures of one start of nqp and of Rakudo.
#   LIBMOAR_DIR  the lib directory of the scratch prefix built from the
#                instrumented tree (<MoarVM>/.superpowers/pb/kbt-census/lib)
# One log per program in OUT_DIR, then OUT_DIR/summary.txt
# (summarise-census.py over them):
#   nqp-start        nqp-m -e 'say(1)'
#   rakudo-start     rakudo-m -e ''
#   rakudo-mixin     1,000 times `42 but R`, R a role with an attribute
#   repro-units      the units of ob-repro/KB3-p6opaque/unbox compiled, then
#                    loaded with the repossession (use-unbox.nqp)
#   repro-rebless    rebless-layouts.nqp, control and exchanged
#   repro-inited     attribute-initialized.nqp, values
#   repro-container  container-offsets.nqp, missing-value
library_dir=$1; out_dir=$2
[ -f "$library_dir/libmoar.so" ] && [ -n "$out_dir" ] || { echo "usage: census-try.sh LIBMOAR_DIR OUT_DIR" >&2; exit 64; }
script_dir=$(cd "$(dirname "$0")" && pwd)
repro_dir=$script_dir/../ob-repro/KB3-p6opaque
nqp_bin=/tmp/claude-1000/tune-zig-prefix/bin/nqp-m
rakudo_bin=$(cd "$script_dir/../../../../../.." && pwd)/rakudo-m
mkdir -p "$out_dir"; out_dir=$(cd "$out_dir" && pwd)
work_dir=$(mktemp -d /tmp/claude-1000/kb3-census-try.XXXXXX)
command cp -f "$repro_dir"/unbox/*.nqp "$repro_dir"/rebless/*.nqp "$repro_dir"/inited/*.nqp "$repro_dir"/container/*.nqp "$work_dir/"
# logged NAME ASSIGNMENTS COMMAND...: COMMAND with the census log NAME.tsv
logged() {
    log_name=$1; assignments=$2; shift 2
    # shellcheck disable=SC2086
    ( cd "$work_dir" && ulimit -c 0 && env LD_LIBRARY_PATH="$library_dir" MVM_KB3_CENSUS="$out_dir/$log_name.tsv" $assignments \
        timeout -k 5 120 "$@" ) > "$work_dir/output.txt" 2>&1
    echo "$log_name: exit $?: $(grep -v '^ *\(at\|from\) ' "$work_dir/output.txt" | head -3 | tr '\n' '|' | cut -c1-200)" >> "$out_dir/runs.txt"
}
rm -f "$out_dir"/*.tsv "$out_dir/runs.txt"
logged nqp-start "" "$nqp_bin" -e 'say(1)'
logged rakudo-start "" "$rakudo_bin" -e ''
logged rakudo-mixin "" "$rakudo_bin" -e 'my role R { has $.x }; my $count = 0; for ^1000 { my $mixed = 42 but R; $count++ }; say $count'
logged repro-units "" "$nqp_bin" --target=mbc --output=KBUnboxA.moarvm KBUnboxA.nqp
logged repro-units "" "$nqp_bin" --target=mbc --output=KBUnboxB.moarvm KBUnboxB.nqp
command cp -f "$work_dir/KBUnboxB.moarvm" "$work_dir/KBUnboxLoaded.moarvm"
logged repro-units "KB3_AFTER=box KB3_LOAD=repossessed" "$nqp_bin" use-unbox.nqp
logged repro-rebless "KB3_REBLESS=control" "$nqp_bin" rebless-layouts.nqp
logged repro-rebless "KB3_REBLESS=exchanged" "$nqp_bin" rebless-layouts.nqp
logged repro-inited "KB3_INITED=values" "$nqp_bin" attribute-initialized.nqp
logged repro-container "KB3_CONTAINER=missing-value" "$nqp_bin" container-offsets.nqp
python3 "$script_dir/summarise-census.py" "$out_dir"/*.tsv > "$out_dir/summary.txt"
rm -rf "$work_dir"
