#!/bin/sh
# P6opaque campaign (po): the checks after the fixes that followed the gate's
# stop at the ASan row (po-evidence.md section 4.3: OB238's release store and
# acquire load, bigintops.c's one read of each operand, no expression template
# for sp_p6oget_bi), on the rebuilt po-c-base
# and po-o-base, one heavy job at a time. Records beside this script; the
# gate's own directories (evidence/exports, diff, unit, maketest, perl) are
# not written. The outputs of diff.sh go to <scratch>/fixes-acquire-diff.
#   checks.sh <step> [<scratch directory>]
# Steps:
#   exports   nm -D --defined-only of po-c-base, po-o-base, po-c-asan against
#             each other, cstr-d82d6761b's lists and the gate's row 3.1
#   diff      diff.sh --programs=p6opaque, then --programs=all, four settings,
#             po-c-base against po-o-base; census-check.sh against cstr-d82d6761b
#   unit      po-raw/unit.sh in the four selections, then the head selection
#             with -Doptimize=safe -Dstrip=false
#   maketest  nqp's make test on po-o-base and po-c-base
#   perl      perl Configure.pl --zig in a copy of the source (source-copy.sh),
#             installed to .superpowers/pb/po-p-perl; boot, marker, exports,
#             nqp's make test
#   exprjit   the expression JIT (MVM_JIT_EXPR_ENABLE=1) on po-o-base: nqp's make
#             test (the driver's copy exprjit-driver.sh, which sets the variable
#             after the scrub), p6opaque-box.nqp with and without it (it dies
#             with it: OB239, exprjit/crash.txt), and exprjit/unbox-big.raku on
#             both base prefixes with and without it
#   gcc       gcc/gcc-compile.sh: the changed C files compiled by gcc in a copy
#             of the source, under C11 atomics and under libatomic_ops
#   disassembly  disassembly/compare.sh: the stores and loads of a body in the
#             rebuilt po-c-base and in gcc's objects against round 3's
ulimit -c 0
M=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
B=$M/traces/llm/bench
E=$B/po-raw/evidence
P=$M/.superpowers/pb
F=$(cd "$(dirname "$0")" && pwd)
step=${1:?usage: checks.sh <step> [<scratch directory>]}
scratch=${2:-/home/longwalker/.claude/jobs/141b3e12/tmp}
cref=$B/po-raw/cstr-d82d6761b
settings="spesh nospesh spesh-async nojit"
head_selection="VMArray,P6int,P6num,P6str,P6opaque"
cd "$M" || exit 1
note() { echo "$(date '+%F %T') $*" >> "$F/checks.log"; }
note "$step start; load $(cut -d' ' -f1-3 /proc/loadavg); HEAD $(git rev-parse --short HEAD); diff: $(git diff --stat -- . ':!traces' | tail -1)"
status=0
case $step in
    exports)
        R=$F/exports; mkdir -p "$R"
        for prefix in po-c-base po-o-base po-c-asan; do
            nm -D --defined-only "$P/$prefix/lib/libmoar.so" | awk '{print $3}' | sort > "$R/exports-$prefix.txt"
        done
        {
            echo "HEAD $(git rev-parse --short HEAD) + the held-back line; $($P/po-c-base/bin/moar --version)"
            if cmp -s "$R/exports-po-o-base.txt" "$R/exports-po-c-base.txt"; then echo "po-o-base ($(wc -l < "$R/exports-po-o-base.txt") names) equal to po-c-base ($(wc -l < "$R/exports-po-c-base.txt"))"; else echo "po-o-base DIFFERS from po-c-base"; fi
            for prefix in po-c-base po-o-base; do
                if cmp -s "$R/exports-$prefix.txt" "$cref/exports-$prefix.txt"; then echo "$prefix against cstr-d82d6761b: equal"; else echo "$prefix against cstr-d82d6761b: DIFFERS"; fi
                if cmp -s "$R/exports-$prefix.txt" "$E/exports/exports-$prefix.txt"; then echo "$prefix against the gate's row 3.1: equal"; else echo "$prefix against the gate's row 3.1: DIFFERS"; fi
            done
            echo "po-c-asan: $(wc -l < "$R/exports-po-c-asan.txt") names; against the gate's row 3.1: $(cmp -s "$R/exports-po-c-asan.txt" "$E/exports/exports-po-c-asan.txt" && echo equal || echo DIFFERS)"
            python3 -I "$E/marker.py" "$P/po-c-base/lib/libmoar.so" "$P/po-o-base/lib/libmoar.so" 2>&1 | sed "s|$P/||g"
        } > "$R/exports.txt" 2>&1
        grep -q DIFFERS "$R/exports.txt" && status=1
        ;;
    diff)
        R=$F/diff; S=$scratch/fixes-acquire-diff; mkdir -p "$R" "$S"
        for programs in p6opaque all; do
            sh tools/bench/repr/diff.sh --base=$P/po-c-base --head=$P/po-o-base --out=$S/diff-$programs --programs=$programs --settings="$settings" > "$R/diff-$programs.log" 2>&1 < /dev/null
            diff_status=$?
            note "diff-$programs exit $diff_status"
            [ $diff_status = 0 ] || status=1
        done
        { sh $B/po-raw/dump-fix/census-check.sh $S diff-p6opaque $cref/diff-p6opaque; sh $B/po-raw/dump-fix/census-check.sh $S diff-all $cref/diff-all; } > "$R/census.txt" 2>&1
        for programs in p6opaque all; do
            mkdir -p "$R/diff-$programs"
            for kept in libmoar.log load.log sha256.txt; do [ -e "$S/diff-$programs/$kept" ] && command cp "$S/diff-$programs/$kept" "$R/diff-$programs/"; done
        done
        grep -q 'DIFFER\|NOT AS BEFORE' "$R/census.txt" && status=1
        ;;
    unit)
        sh $B/po-raw/unit.sh evidence/fixes-acquire/unit > /dev/null 2>&1 < /dev/null
        unit_four=$?
        note "unit four selections exit $unit_four"
        PO_UNIT_SELECTIONS="$head_selection" sh $B/po-raw/unit.sh evidence/fixes-acquire/unit-safe -Doptimize=safe -Dstrip=false > /dev/null 2>&1 < /dev/null
        unit_safe=$?
        note "unit safe exit $unit_safe"
        [ $unit_four = 0 ] && [ $unit_safe = 0 ] || status=1
        ;;
    maketest)
        sh $B/po-raw/maketest-driver.sh $F/maketest nqp:po-o-base nqp:po-c-base > "$F/maketest.out" 2>&1 < /dev/null
        status=$?
        {
            cmp "$F/maketest/nqp-po-o-base.list" "$F/maketest/nqp-po-c-base.list" && echo "po-o-base against po-c-base: identical ($(wc -l < "$F/maketest/nqp-po-o-base.list") files)"
            cmp "$F/maketest/nqp-po-o-base.list" "$E/maketest/maketest/nqp-po-o-base.list" && echo "po-o-base against the gate's row 3.5: identical"
        } > "$F/maketest/verdicts.txt" 2>&1
        ;;
    perl)
        R=$F/perl; mkdir -p "$R"
        copy=$scratch/src-perl
        perl_prefix=$P/po-p-perl
        [ -e "$copy" ] && { echo "$copy exists" >&2; exit 64; }
        rm -rf "$perl_prefix"
        sh $B/po-raw/dump-fix/source-copy.sh "$copy" > "$R/source-copy.txt" 2>&1 || exit 1
        until awk '{ exit !($1 < 2.0) }' /proc/loadavg; do timeout 60 tail -f /dev/null; done
        start_seconds=$(date +%s)
        (cd "$copy" && systemd-run --user --scope -q -p MemoryMax=10G sh -c "ulimit -c 0; perl Configure.pl --zig=/usr/bin/zig --prefix=$perl_prefix > $R/configure.log 2>&1 && make -j12 install > $R/make.log 2>&1")
        build_status=$?
        {
            echo "perl Configure.pl --zig=/usr/bin/zig --prefix=<MoarVM>/.superpowers/pb/po-p-perl && make -j12 install: exit $build_status, $(( $(date +%s) - start_seconds )) s"
            grep -n '^ZIG_BUILD_FLAGS\|^CC \|^LDFLAGS' "$copy/Makefile"
            grep -n 'MVM_USE_MIMALLOC' "$copy/src/gen/config.h"
            echo "moar --version: $($perl_prefix/bin/moar --version 2>&1)"
            echo "nqp-m -e 'say(42)': $(LD_LIBRARY_PATH=$perl_prefix/lib /tmp/claude-1000/tune-zig-prefix/bin/nqp-m -e 'say(42)' 2>&1 | tr '\n' ' ')"
            python3 -I $E/marker.py $perl_prefix/lib/libmoar.so $P/po-o-base/lib/libmoar.so $P/po-c-base/lib/libmoar.so 2>&1 | sed "s|$P/||g"
        } > "$R/build.txt" 2>&1
        note "perl build exit $build_status"
        nm -D --defined-only "$perl_prefix/lib/libmoar.so" | awk '{print $3}' | sort > "$R/exports-po-p-perl.txt"
        { echo "po-p-perl: $(wc -l < "$R/exports-po-p-perl.txt") names; against po-o-base:"; diff "$F/exports/exports-po-o-base.txt" "$R/exports-po-p-perl.txt"; echo "(end of diff, exit $?)"; } > "$R/exports.txt" 2>&1
        rm -rf "$copy"
        if [ $build_status = 0 ]; then
            sh $B/po-raw/maketest-driver.sh $R/maketest nqp:po-p-perl > "$R/maketest.out" 2>&1 < /dev/null
            maketest_status=$?
            { echo "nqp verdicts, po-p-perl against po-o-base (cmp):"; cmp "$R/maketest/nqp-po-p-perl.list" "$F/maketest/nqp-po-o-base.list" && echo "identical ($(wc -l < "$R/maketest/nqp-po-p-perl.list") files)"; } >> "$R/build.txt" 2>&1
            [ $maketest_status = 0 ] || status=1
        else
            status=1
        fi
        sed -i "s|$scratch|<scratch>|g" "$R/configure.log" "$R/make.log" "$R/source-copy.txt" 2>/dev/null
        ;;
    exprjit)
        R=$F/exprjit; mkdir -p "$R"
        sed 's|env \$scrub LD_LIBRARY_PATH=\$lib systemd-run|env $scrub MVM_JIT_EXPR_ENABLE=1 LD_LIBRARY_PATH=$lib systemd-run|' $B/po-raw/maketest-driver.sh > "$R/exprjit-driver.sh"
        grep -c 'MVM_JIT_EXPR_ENABLE=1 LD_LIBRARY_PATH' "$R/exprjit-driver.sh" | grep -qx 1 || { echo "exprjit-driver.sh: the make test line was not changed" >&2; exit 1; }
        sh "$R/exprjit-driver.sh" $R/maketest nqp:po-o-base > "$R/maketest.out" 2>&1 < /dev/null
        status=$?
        {
            cmp "$R/maketest/nqp-po-o-base.list" "$F/maketest/nqp-po-o-base.list" && echo "nqp make test with MVM_JIT_EXPR_ENABLE=1 on po-o-base against the run without it: verdicts identical ($(wc -l < "$R/maketest/nqp-po-o-base.list") files)"
        } > "$R/verdicts.txt" 2>&1
        nqp_binary=/tmp/claude-1000/tune-zig-prefix/bin/nqp-m
        scrub=$(env | sed -n 's/^\(\(MVM_\|RAKUDO_\|NQP_\|RAKU_\|PERL6\)[A-Za-z0-9_]*\|RAKULIB\)=.*/-u \1/p')
        spesh_log=$scratch/fixes-acquire-exprjit.spesh.log
        rm -f "$spesh_log"
        # shellcheck disable=SC2086
        {
            env $scrub LD_LIBRARY_PATH=$P/po-o-base/lib MVM_SPESH_BLOCKING=1 systemd-run --user --scope -q -p MemoryMax=8G timeout 900 $nqp_binary tools/bench/repr/p6opaque-box.nqp > "$R/box-plain.out" 2> "$R/box-plain.err"; echo "p6opaque-box.nqp, po-o-base, MVM_SPESH_BLOCKING=1: exit $?"
            env $scrub LD_LIBRARY_PATH=$P/po-o-base/lib MVM_SPESH_BLOCKING=1 MVM_JIT_EXPR_ENABLE=1 systemd-run --user --scope -q -p MemoryMax=8G timeout 900 $nqp_binary tools/bench/repr/p6opaque-box.nqp > "$R/box-exprjit.out" 2> "$R/box-exprjit.err"; echo "the same with MVM_JIT_EXPR_ENABLE=1: exit $?"
            cmp "$R/box-plain.out" "$R/box-exprjit.out" && echo "stdout identical ($(wc -l < "$R/box-plain.out") lines); stderr bytes: $(cat "$R/box-plain.err" "$R/box-exprjit.err" | wc -c)"
            env $scrub LD_LIBRARY_PATH=$P/po-o-base/lib MVM_SPESH_BLOCKING=1 MVM_JIT_EXPR_ENABLE=1 MVM_SPESH_LOG=$spesh_log systemd-run --user --scope -q -p MemoryMax=8G timeout 900 $nqp_binary tools/bench/repr/p6opaque-box.nqp > "$R/box-exprjit-logged.out" 2>&1; echo "the same with MVM_SPESH_LOG: exit $?; stdout $(cmp -s "$R/box-plain.out" "$R/box-exprjit-logged.out" && echo identical || echo DIFFERS)"
            echo "in that spesh log: 'start of exprjit tree' $(grep -c 'start of exprjit tree' "$spesh_log"); lines with sp_p6oget_bi $(grep -c 'sp_p6oget_bi' "$spesh_log"); with sp_p6oget_bu $(grep -c 'sp_p6oget_bu' "$spesh_log"); 'expr bail' for sp_p6oget_bi $(grep -c 'expr bail.*sp_p6oget_bi' "$spesh_log")"
        } > "$R/box.txt" 2>&1
        rm -f "$spesh_log"
        # The box program dies under the expression JIT in every library back to e866e80ad
        # (OB239, crash.txt): its result is recorded and does not decide the step. The
        # unbox loop reaches sp_p6oget_bi in a frame the expression JIT compiles.
        rakudo_binary=/home/longwalker/code/raku/x.core/zmoarz/rakudo/rakudo-m
        # shellcheck disable=SC2086
        {
            for prefix in po-o-base po-c-base; do
                for expr_setting in plain exprjit; do
                    case $expr_setting in plain) expr_env= ;; exprjit) expr_env="MVM_JIT_EXPR_ENABLE=1" ;; esac
                    (cd "$scratch" && env $scrub LD_LIBRARY_PATH=$P/$prefix/lib RAKUDO_NO_PRECOMPILATION=1 MVM_SPESH_BLOCKING=1 $expr_env MVM_SPESH_LOG=$spesh_log systemd-run --user --scope -q -p MemoryMax=8G timeout 900 $rakudo_binary "$R/unbox-big.raku" > "$R/unbox-$prefix-$expr_setting.out" 2> "$R/unbox-$prefix-$expr_setting.err")
                    echo "unbox-big.raku, $prefix, MVM_SPESH_BLOCKING=1 $expr_env: exit $?; stderr $(wc -c < "$R/unbox-$prefix-$expr_setting.err") bytes; spesh log: sp_p6oget_bi instructions $(grep -c '^ *sp_p6oget_bi' "$spesh_log"), 'expr bail: Cannot get template for: sp_p6oget_bi' $(grep -c 'expr bail: Cannot get template for: sp_p6oget_bi' "$spesh_log"), 'start of exprjit tree' $(grep -c 'start of exprjit tree' "$spesh_log")"
                    rm -f "$spesh_log"
                done
            done
            if cmp "$R/unbox-po-o-base-plain.out" "$R/unbox-po-o-base-exprjit.out" && cmp "$R/unbox-po-o-base-plain.out" "$R/unbox-po-c-base-plain.out" && cmp "$R/unbox-po-o-base-plain.out" "$R/unbox-po-c-base-exprjit.out"; then echo "the four outputs identical ($(wc -l < "$R/unbox-po-o-base-plain.out") lines)"; else echo "the outputs DIFFER"; fi
        } > "$R/unbox.txt" 2>&1
        grep -q 'identical' "$R/verdicts.txt" || status=1
        grep -q 'the four outputs identical' "$R/unbox.txt" || status=1
        grep -q 'exit [1-9]' "$R/unbox.txt" && status=1
        ;;
    gcc)
        copy=$scratch/src-gcc
        [ -e "$copy" ] && { echo "$copy exists" >&2; exit 64; }
        sh $B/po-raw/dump-fix/source-copy.sh "$copy" > "$F/gcc/source-copy.txt" 2>&1 || exit 1
        sh "$F/gcc/gcc-compile.sh" "$copy" "$F/gcc"
        status=$?
        sed -i "s|$scratch|<scratch>|g" "$F/gcc/source-copy.txt" "$F/gcc"/make-*.log 2>/dev/null
        rm -rf "$copy" "$scratch/src-gcc-prefix"
        ;;
    disassembly)
        sh "$F/disassembly/compare.sh" > "$F/disassembly/compare.txt" 2>&1
        status=$?
        ;;
    *) echo "checks.sh: unknown step $step" >&2; exit 64 ;;
esac
note "$step end exit $status; load $(cut -d' ' -f1-3 /proc/loadavg)"
exit $status
