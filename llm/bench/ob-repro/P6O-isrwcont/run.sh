#!/bin/sh
# P6O-isrwcont/run.sh: OB218 and OB219 (the author's ruling R24). The
# interpreter's isrwcont (interp.c, OP(isrwcont)) and the expression JIT's
# template of it (core_templates.expr) call the container spec's can_store
# on any object with a container spec, a type object too; the lego JIT's
# form calls MVM_6model_container_iscont_rw, which asks for a concrete
# object first. value_desc_cont_can_store then reads the descriptor of a
# Scalar type object past its 24 bytes, through OB67's real_data hop,
# which follows the neighbouring word as the body's replaced pointer.
# Found by Task 2 Step 6: t/spec/S02-names/name.t crashed 20 of 20 runs on
# po-r-base (po-interlude.md section 4; po-raw/cref/name-t/).
#
# The program is the reduced one of po-raw/cref/name-t/varname.raku (the
# last block of name.t): use Test; my $a = 1; is-deeply $a.VAR.+name,
# ("$a",), "x";
#
#   run.sh OUTDIR [PREFIX...]   (default prefixes: po-b-base po-r-base)
# Each prefix (under <MoarVM>/.superpowers/pb/) runs the program with the
# rakudo checkout's ./rakudo-m, LD_LIBRARY_PATH at the prefix's lib,
# RAKULIB=./lib (Test is in lib/), in three settings: default,
# MVM_SPESH_DISABLE=1, MVM_JIT_DISABLE=1; the caller's MVM_*, RAKUDO_*,
# NQP_*, RAKU_*, PERL6* and RAKULIB removed, under MemoryMax=4G and
# timeout 120, core dumps off. A probe first checks the libmoar.so each
# prefix maps. Writes OUTDIR/<prefix>.<setting>.out and OUTDIR/summary.tsv
# (prefix, setting, exit status, the output joined by " | ").
ulimit -c 0
probe_dir=$(cd "$(dirname "$0")" && pwd)
out_dir=$1; shift
[ -n "$out_dir" ] || { echo "usage: run.sh OUTDIR [PREFIX...]" >&2; exit 64; }
prefixes=${*:-po-b-base po-r-base}
prefix_root=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM/.superpowers/pb
mkdir -p "$out_dir" || exit 64
out_dir=$(cd "$out_dir" && pwd)
cd /home/longwalker/code/raku/x.core/zmoarz/rakudo || exit 1
scrub=$(env | sed -n 's/^\(\(MVM_\|RAKUDO_\|NQP_\|RAKU_\|PERL6\)[A-Za-z0-9_]*\|RAKULIB\)=.*/-u \1/p')
printf 'prefix\tsetting\texit\toutput\n' > "$out_dir/summary.tsv"
for prefix in $prefixes; do
    lib_dir=$prefix_root/$prefix/lib
    # shellcheck disable=SC2086
    mapped=$(env $scrub LD_LIBRARY_PATH=$lib_dir ./rakudo-m -e 'say "/proc/self/maps".IO.lines.first(*.contains("libmoar")).words[*-1]' 2>&1)
    echo "$prefix maps $mapped" >> "$out_dir/probe.txt"
    [ "$mapped" = "$lib_dir/libmoar.so" ] || { echo "$prefix maps $mapped, not $lib_dir/libmoar.so" >&2; exit 4; }
    for setting in default nospesh nojit; do
        case $setting in
            default) setting_env="" ;;
            nospesh) setting_env="MVM_SPESH_DISABLE=1" ;;
            nojit)   setting_env="MVM_JIT_DISABLE=1" ;;
        esac
        out_file=$out_dir/$prefix.$setting.out
        # shellcheck disable=SC2086
        env $scrub RAKULIB=./lib LD_LIBRARY_PATH=$lib_dir $setting_env systemd-run --user --scope -q -p MemoryMax=4G timeout 120 ./rakudo-m "$probe_dir/varname.raku" > "$out_file" 2>&1
        exit_status=$?
        printf '%s\t%s\t%s\t%s\n' "$prefix" "$setting" $exit_status "$(grep -v '^ *in ' "$out_file" | tr '\n' '|' | sed 's/|/ | /g; s/ | $//')" >> "$out_dir/summary.tsv"
    done
done
cut -f1-4 "$out_dir/summary.tsv"
