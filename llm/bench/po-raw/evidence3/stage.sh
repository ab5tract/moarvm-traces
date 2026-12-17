#!/bin/sh
# P6opaque campaign (po), Task 8 Step 4: the gate's rows at the final tree
# (po-evidence.md section 7), a copy of evidence/stage.sh (Task 7) with the
# changes listed below; one heavy job at a time. The held-back line is
# committed (555370bb3), so the tree is the checked-out commit.
# Changes from evidence/stage.sh:
#   builds    six prefixes: po-c-base, po-o-base, po-c-orcl, po-o-orcl,
#             po-c-asan and its head twin po-o-asan (head options,
#             -Dasan=true; a name of po-c-asan's length); po-p-perl is
#             built by the perl stage
#   spectest  PO_SPECTEST_ORDER may be given (default here: base head head
#             base, two runs a side)
#   perl      the exports compared with po-o-base's of fixwave/elems/exports/
#             (built at a24d8401c); the nqp verdicts with this record's
#             maketest/ (run the maketest stage first)
#   asan      PO_ASAN_PREFIX (default po-c-asan; po-o-asan for the head)
#             names the prefix; its records go to asan/<prefix>/, its work
#             tree to <scratch>/asan-work-<prefix>; the programs' stdout is
#             compared with PO_ASAN_REFERENCE/base-<program>-<setting>-1.out
#             (default: the diff.sh outputs of po-evidence.md 6.5, at
#             a24d8401c, kept outside traces)
#   stage.sh <stage> [<scratch directory>]
# Records under po-raw/evidence/<stage>/ (the drivers write their own
# directories there); master.log gets the start, the end, the exit status,
# the load and `git diff --stat` of every stage.
# Stages:
#   builds     the eight prefixes of the gate (plan, Task 7 Step 1) through
#              po-raw/build.sh; builds.tsv rows copied into builds/
#   exports    nm -D --defined-only of each prefix, compared with the
#              lists of po-raw/cstr-d82d6761b/
#   diff       diff.sh --programs=p6opaque, then --programs=all, both with
#              --settings="spesh nospesh spesh-async nojit", po-c-base
#              against po-o-base; census-check.sh against cstr-d82d6761b
#   unit       po-raw/unit.sh in the four selections; then the head
#              selection with -Doptimize=safe -Dstrip=false; then the head
#              selection with -Ddebug-helpers=true (the dump's unit test)
#   oracle     po-raw/oracle-driver.sh po-c-orcl po-o-orcl (group a, 8 cells)
#   maketest   po-raw/maketest-driver.sh: nqp and Rakudo on po-c-base and
#              po-o-base
#   spectest   po-raw/spectest-driver.sh, six runs, base head head base base
#              head (PO_SPECTEST_ORDER); roast as t/spec has it (the caller
#              fetches and detaches it at origin/master first)
#   cleanup    tools/bench/gc/cleanup.sh --runs=20, then --stress --runs=20,
#              on po-c-base and po-o-base
ulimit -c 0
M=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
B=$M/traces/llm/bench
# PO_EVIDENCE_NAME names the record directory under po-raw (default
# evidence, the first pass; evidence2 for the second pass of 2026-12-16).
evidence_name=${PO_EVIDENCE_NAME:-evidence3}
E=$B/po-raw/$evidence_name
P=$M/.superpowers/pb
stage=${1:?usage: stage.sh <stage> [<scratch directory>]}
scratch=${2:-/home/longwalker/.claude/jobs/141b3e12/tmp}
settings="spesh nospesh spesh-async nojit"
control="-Dzig-reprs=VMArray,P6int,P6num,P6str"
head="$control,P6opaque"
cref=$B/po-raw/cstr-d82d6761b
R=$E/$stage
asan_prefix=${PO_ASAN_PREFIX:-po-c-asan}
[ "$stage" = asan ] && R=$E/asan/$asan_prefix
mkdir -p "$R" || exit 1
cd "$M" || exit 1
log=$E/master.log
note() { echo "$(date '+%F %T') $*" >> "$log"; }
note "$stage start; load $(cut -d' ' -f1-3 /proc/loadavg); HEAD $(git rev-parse --short HEAD); diff: $(git diff --stat | tail -1)"
status=0
case $stage in
    builds)
        PB_BUILD_MAX_LOAD=${PB_BUILD_MAX_LOAD:-12} sh "$B/po-raw/build.sh" \
            "po-c-base $control" "po-o-base $head" \
            "po-c-orcl $control -Dgc-debug=1" "po-c-asan $control -Dasan=true" \
            "po-o-orcl $head -Dgc-debug=1" "po-o-asan $head -Dasan=true" > "$R/build.out" 2>&1 < /dev/null
        status=$?
        tail -6 "$B/po-raw/builds.tsv" > "$R/builds.tsv"
        for prefix in po-c-base po-c-orcl po-o-base po-o-orcl; do
            echo "$prefix: $(LD_LIBRARY_PATH=$P/$prefix/lib /tmp/claude-1000/tune-zig-prefix/bin/nqp-m -e 'say(42)' 2>&1 | tr '\n' ' ')"
        done > "$R/boot.txt"
        for prefix in po-c-asan po-o-asan; do
            echo "$prefix (the kba-zz nqp-m): $(env ASAN_OPTIONS=detect_leaks=0 LD_LIBRARY_PATH=$P/$prefix/lib $P/kba-zz/bin/nqp-m -e 'say(42)' 2>&1 | tr '\n' ' ')"
        done >> "$R/boot.txt"
        python3 -I $B/po-raw/evidence/marker.py $P/po-c-base/lib/libmoar.so $P/po-o-base/lib/libmoar.so $P/po-c-orcl/lib/libmoar.so $P/po-o-orcl/lib/libmoar.so 2>&1 | sed "s|$P/||g" > "$R/marker.txt"
        ;;
    exports)
        for prefix in po-c-base po-c-orcl po-c-asan po-o-base po-o-orcl po-o-safe po-o-dbgh po-f-base; do
            nm -D --defined-only "$P/$prefix/lib/libmoar.so" | awk '{print $3}' | sort > "$R/exports-$prefix.txt"
        done
        {
            # The gate's pairs: the head against the control at the same options;
            # po-o-safe and po-f-base against po-c-base; po-c-asan (no head of
            # its own) against po-c-base, shown as the difference.
            for pair in po-o-base:po-c-base po-o-orcl:po-c-orcl po-o-safe:po-c-base po-f-base:po-c-base; do
                left=${pair%%:*}; right=${pair#*:}
                if cmp -s "$R/exports-$left.txt" "$R/exports-$right.txt"; then echo "$left ($(wc -l < "$R/exports-$left.txt") names) equal to $right ($(wc -l < "$R/exports-$right.txt"))"; else echo "$left ($(wc -l < "$R/exports-$left.txt") names) DIFFERS from $right ($(wc -l < "$R/exports-$right.txt"))"; fi
            done
            echo "po-c-orcl minus po-c-base: $(comm -23 "$R/exports-po-c-orcl.txt" "$R/exports-po-c-base.txt" | tr '\n' ' ')"
            echo "po-c-asan: $(wc -l < "$R/exports-po-c-asan.txt") names; po-c-base minus po-c-asan: $(comm -13 "$R/exports-po-c-asan.txt" "$R/exports-po-c-base.txt" | wc -l), po-c-asan minus po-c-base: $(comm -23 "$R/exports-po-c-asan.txt" "$R/exports-po-c-base.txt" | wc -l)"
            echo "po-o-dbgh minus po-o-base: $(comm -23 "$R/exports-po-o-dbgh.txt" "$R/exports-po-o-base.txt" | tr '\n' ' ')"
            echo "po-o-base minus po-o-dbgh: $(comm -13 "$R/exports-po-o-dbgh.txt" "$R/exports-po-o-base.txt" | tr '\n' ' ')(end)"
            for prefix in po-c-base po-o-base po-o-dbgh po-f-base; do
                if cmp -s "$R/exports-$prefix.txt" "$cref/exports-$prefix.txt"; then echo "$prefix against cstr-d82d6761b: equal"; else echo "$prefix against cstr-d82d6761b: DIFFERS"; status=1; fi
            done
            echo "MVM_zig_repr_ops in po-c-base: $(grep -c '^MVM_zig_repr_ops$' "$R/exports-po-c-base.txt"), po-o-base: $(grep -c '^MVM_zig_repr_ops$' "$R/exports-po-o-base.txt")"
        } > "$R/exports.txt" 2>&1
        grep -q DIFFERS "$R/exports.txt" && status=1
        ;;
    diff)
        sh tools/bench/repr/diff.sh --base=$P/po-c-base --head=$P/po-o-base --out=$R/diff-p6opaque --programs=p6opaque --settings="$settings" > $R/diff-p6opaque.log 2>&1 < /dev/null
        diff_p6opaque=$?
        note "diff-p6opaque exit $diff_p6opaque"
        sh tools/bench/repr/diff.sh --base=$P/po-c-base --head=$P/po-o-base --out=$R/diff-all --programs=all --settings="$settings" > $R/diff-all.log 2>&1 < /dev/null
        diff_all=$?
        note "diff-all exit $diff_all"
        { sh $B/po-raw/dump-fix/census-check.sh $R diff-p6opaque $cref/diff-p6opaque; sh $B/po-raw/dump-fix/census-check.sh $R diff-all $cref/diff-all; } > $R/census.txt 2>&1
        [ $diff_p6opaque = 0 ] && [ $diff_all = 0 ] || status=1
        ;;
    unit)
        sh $B/po-raw/unit.sh $evidence_name/unit/four > $R/four.out 2>&1 < /dev/null
        unit_four=$?
        note "unit four selections exit $unit_four"
        PO_UNIT_SELECTIONS="VMArray,P6int,P6num,P6str,P6opaque" sh $B/po-raw/unit.sh $evidence_name/unit/safe -Doptimize=safe -Dstrip=false > $R/safe.out 2>&1 < /dev/null
        unit_safe=$?
        note "unit safe exit $unit_safe"
        PO_UNIT_SELECTIONS="VMArray,P6int,P6num,P6str,P6opaque" sh $B/po-raw/unit.sh $evidence_name/unit/dbgh -Ddebug-helpers=true > $R/dbgh.out 2>&1 < /dev/null
        unit_dbgh=$?
        note "unit dbgh exit $unit_dbgh"
        [ $unit_four = 0 ] && [ $unit_safe = 0 ] && [ $unit_dbgh = 0 ] || status=1
        ;;
    oracle)
        sh $B/po-raw/oracle-driver.sh $R/oracle po-c-orcl po-o-orcl > $R/oracle.out 2>&1 < /dev/null
        status=$?
        ;;
    maketest)
        sh $B/po-raw/maketest-driver.sh $R/maketest nqp:po-c-base nqp:po-o-base rakudo:po-c-base rakudo:po-o-base > $R/maketest.out 2>&1 < /dev/null
        status=$?
        ;;
    spectest)
        PO_SPECTEST_ORDER="${PO_SPECTEST_ORDER:-base head head base}" sh $B/po-raw/spectest-driver.sh $R/spectest po-c-base po-o-base > $R/spectest.out 2>&1 < /dev/null
        status=$?
        ;;
    cleanup)
        : > $R/runs.tsv
        for mode in plain stress; do
            for prefix in po-c-base po-o-base; do
                until awk '{ exit !($1 < 2.0) }' /proc/loadavg; do timeout 60 tail -f /dev/null; done
                load_before=$(cut -d' ' -f1 /proc/loadavg)
                start_time=$(date '+%T')
                if [ $mode = stress ]; then stress_flag=--stress; else stress_flag=; fi
                TMPDIR=$scratch sh tools/bench/gc/cleanup.sh --prefix=$P/$prefix --runs=20 $stress_flag > $R/$prefix-$mode.out 2> $R/$prefix-$mode.err < /dev/null
                cleanup_status=$?
                printf '%s\t%s\texit %s\tload %s\t%s-%s\t%s\n' $prefix $mode $cleanup_status $load_before $start_time "$(date '+%T')" "$(tail -1 $R/$prefix-$mode.out)" >> $R/runs.tsv
                [ $cleanup_status = 0 ] || status=1
            done
        done
        ;;
    perl)
        copy=$scratch/src-perl
        perl_prefix=$P/po-p-perl
        [ -e "$copy" ] && { echo "$copy exists" >&2; exit 64; }
        rm -rf "$perl_prefix"
        sh $B/po-raw/dump-fix/source-copy.sh "$copy" > $R/source-copy.txt 2>&1 || exit 1
        until awk '{ exit !($1 < 2.0) }' /proc/loadavg; do timeout 60 tail -f /dev/null; done
        note "perl build start; load $(cut -d' ' -f1 /proc/loadavg)"
        start_seconds=$(date +%s)
        (cd "$copy" && systemd-run --user --scope -q -p MemoryMax=10G sh -c "ulimit -c 0; perl Configure.pl --zig=/usr/bin/zig --prefix=$perl_prefix > $R/configure.log 2>&1 && make -j12 install > $R/make.log 2>&1")
        build_status=$?
        {
            echo "perl Configure.pl --zig=/usr/bin/zig --prefix=<MoarVM>/.superpowers/pb/po-p-perl && make -j12 install: exit $build_status, $(( $(date +%s) - start_seconds )) s"
            grep -n '^ZIG_BUILD_FLAGS\|^CC \|^LDFLAGS' "$copy/Makefile"
            echo "moar --version: $($perl_prefix/bin/moar --version 2>&1)"
            echo "nqp-m -e 'say(42)': $(LD_LIBRARY_PATH=$perl_prefix/lib /tmp/claude-1000/tune-zig-prefix/bin/nqp-m -e 'say(42)' 2>&1 | tr '\n' ' ')"
            python3 -I $B/po-raw/evidence/marker.py $perl_prefix/lib/libmoar.so $P/po-o-base/lib/libmoar.so $P/po-c-base/lib/libmoar.so 2>&1 | sed "s|$P/||g"
        } > $R/build.txt 2>&1
        note "perl build exit $build_status"
        nm -D --defined-only "$perl_prefix/lib/libmoar.so" | awk '{print $3}' | sort > $R/exports-po-p-perl.txt
        { echo "po-p-perl: $(wc -l < $R/exports-po-p-perl.txt) names; against po-o-base:"; diff $B/po-raw/fixwave/elems/exports/exports-po-o-base.txt $R/exports-po-p-perl.txt; echo "(end of diff, exit $?)"; } > $R/exports.txt 2>&1
        rm -rf "$copy"
        if [ $build_status = 0 ]; then
            sh $B/po-raw/maketest-driver.sh $R/maketest nqp:po-p-perl > $R/maketest.out 2>&1 < /dev/null
            maketest_status=$?
            { echo "nqp verdicts, po-p-perl against po-o-base (cmp):"; cmp $R/maketest/nqp-po-p-perl.list $E/maketest/maketest/nqp-po-o-base.list && echo "identical ($(wc -l < $R/maketest/nqp-po-p-perl.list) files)"; } >> $R/build.txt 2>&1
            [ $maketest_status = 0 ] || status=1
        else
            status=1
        fi
        sed -i "s|$scratch|<scratch>|g" $R/configure.log $R/make.log $R/source-copy.txt 2>/dev/null
        ;;
    asan)
        work=$scratch/asan-work-$asan_prefix
        # PO_ASAN_SKIP_SUITES=1 reuses a finished $work (nqp built, nqp-test
        # with leaks on run) and runs the programs only.
        if [ "${PO_ASAN_SKIP_SUITES:-0}" = 1 ]; then
            [ -e "$work/nqp/nqp.moarvm" ] || { echo "$work has no nqp.moarvm" >&2; exit 64; }
            note "asan suites skipped (PO_ASAN_SKIP_SUITES=1), $work reused"
        else
            [ -e "$work" ] && { echo "$work exists" >&2; exit 64; }
            KBA_BUILD_MEMORY=10G KBA_TEST_MEMORY=10G sh $B/kb-asan-raw/run-suites.sh $asan_prefix $work nqp-build > $R/nqp-build.out 2>&1 < /dev/null
            asan_build=$?
            note "asan nqp-build exit $asan_build"
            KBA_BUILD_MEMORY=10G KBA_TEST_MEMORY=10G KBA_RUN_LABEL=leaks KBA_ASAN_OPTIONS=detect_leaks=1:allocator_may_return_null=1:exitcode=66 \
                sh $B/kb-asan-raw/run-suites.sh $asan_prefix $work nqp-test > $R/nqp-test.out 2>&1 < /dev/null
            note "asan nqp-test (leaks) exit $?"
        fi
        rm -rf $R/programs
        mkdir -p $R/programs
        # The build tree's nqp-m runner passes a relative nqp.moarvm, so it
        # only works from that directory; call its moar line with the file
        # absolute instead, from the MoarVM root as diff.sh does.
        nqp_asan="$P/$asan_prefix/bin/moar --execname=$work/nqp/nqp-m --libpath=$work/nqp $work/nqp/nqp.moarvm"
        rakudo_asan=$P/kba-zz/bin/rakudo-m
        nqp_probe='for nqp::split("\n", slurp("/proc/self/maps")) { if nqp::index($_, "libmoar") >= 0 { say(nqp::substr($_, nqp::index($_, "/"))); last } }'
        raku_probe='say "/proc/self/maps".IO.lines.first(*.contains("libmoar")).words[*-1]'
        {
            echo "nqp ($work/nqp, through $asan_prefix moar) maps: $(env ASAN_OPTIONS=detect_leaks=0 LD_LIBRARY_PATH=$P/$asan_prefix/lib $nqp_asan -e "$nqp_probe" 2>&1)"
            echo "rakudo-m (kba-zz) maps: $(env ASAN_OPTIONS=detect_leaks=0 RAKUDO_NO_PRECOMPILATION=1 LD_LIBRARY_PATH=$P/$asan_prefix/lib $rakudo_asan -e "$raku_probe" 2>&1)"
        } | sed "s|$scratch|<scratch>|g" > $R/programs/probe.txt
        printf 'program\tsetting\texit\tseconds\treports\tstdout\n' > $R/programs/summary.tsv
        for program in p6opaque-attrs p6opaque-autoviv p6opaque-box p6opaque-mixin p6opaque-serial p6opaque-errors; do
            for setting in spesh nospesh; do
                if [ $setting = spesh ]; then setting_env="MVM_SPESH_BLOCKING=1"; else setting_env="MVM_SPESH_DISABLE=1"; fi
                case $program in
                    p6opaque-mixin) runner=$rakudo_asan; program_file=tools/bench/repr/$program.raku ;;
                    *) runner=$nqp_asan; program_file=tools/bench/repr/$program.nqp ;;
                esac
                report_dir=$R/programs/reports-$program-$setting
                mkdir -p $report_dir
                until awk '{ exit !($1 < 4.0) }' /proc/loadavg; do timeout 60 tail -f /dev/null; done
                start_seconds=$(date +%s)
                env -u RAKULIB $setting_env RAKUDO_NO_PRECOMPILATION=1 LD_LIBRARY_PATH=$P/$asan_prefix/lib \
                    ASAN_OPTIONS=detect_leaks=1:allocator_may_return_null=1:exitcode=66:log_path=$report_dir/report \
                    systemd-run --user --scope -q -p MemoryMax=10G timeout 1800 $runner $program_file \
                    > $R/programs/$program-$setting.out 2> $R/programs/$program-$setting.err < /dev/null
                run_status=$?
                if cmp -s $R/programs/$program-$setting.out ${PO_ASAN_REFERENCE:-/home/longwalker/.claude/jobs/141b3e12/tmp/elems-fix/diff/diff-p6opaque}/base-$program-$setting-1.out; then stdout_state=same; else stdout_state=DIFFERS; fi
                printf '%s\t%s\t%s\t%s\t%s\t%s\n' $program $setting $run_status $(( $(date +%s) - start_seconds )) "$(find $report_dir -type f | wc -l)" $stdout_state >> $R/programs/summary.tsv
                [ $run_status = 0 ] || status=1
            done
        done
        command cp -a $work/log $R/suite
        sed -i "s|$scratch|<scratch>|g" $R/suite/stages.log
        ;;
    *) echo "stage.sh: unknown stage $stage" >&2; exit 64 ;;
esac
note "$stage end exit $status; load $(cut -d' ' -f1-3 /proc/loadavg)"
exit $status
