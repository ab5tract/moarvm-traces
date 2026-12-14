#!/bin/sh
# P6opaque campaign (po), Task 6's fix wave: the checks at the checked-out
# commit, one after the other (from the siblings' verify of Task 5).
#   verify.sh <scratch directory>
# Records under po-raw/dump-fix-<commit>/; verify.log has the steps.
ulimit -c 0
M=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
scratch=${1:?usage: verify.sh <scratch directory>}
commit=$(git -C $M rev-parse --short HEAD)
name=dump-fix-$commit
R=$M/traces/llm/bench/po-raw/$name
P=$M/.superpowers/pb
here=$M/traces/llm/bench/po-raw/dump-fix
old=$M/traces/llm/bench/po-raw/siblings-73015a25d
settings="spesh nospesh spesh-async nojit"
reprs="-Dzig-reprs=VMArray,P6int,P6num,P6str"
mkdir -p $R
log=$R/verify.log
cd $M || exit 1
stamp() { echo "$(date +%T) $*" >> $log; }
stamp "start build"
sh traces/llm/bench/po-raw/build.sh "po-c-base $reprs" "po-o-base $reprs,P6opaque" "po-o-dbgh $reprs,P6opaque -Ddebug-helpers=true" > $R/build.out 2>&1 < /dev/null
echo "build exit $?" >> $log
tail -3 traces/llm/bench/po-raw/builds.tsv > $R/build.tsv
for prefix in po-c-base po-o-base po-o-dbgh; do nm -D --defined-only $P/$prefix/lib/libmoar.so | awk '{print $3}' | sort > $R/exports-$prefix.txt; done
stamp "start diff p6opaque (po-c-base, po-o-base)"
sh tools/bench/repr/diff.sh --base=$P/po-c-base --head=$P/po-o-base --out=$R/diff-p6opaque --programs=p6opaque --settings="$settings" > $R/diff-p6opaque.log 2>&1 < /dev/null
echo "diff-p6opaque exit $?" >> $log
stamp "start diff all (po-c-base, po-o-base)"
sh tools/bench/repr/diff.sh --base=$P/po-c-base --head=$P/po-o-base --out=$R/diff-all --programs=all --settings="$settings" > $R/diff-all.log 2>&1 < /dev/null
echo "diff-all exit $?" >> $log
{ sh $here/census-check.sh $R diff-p6opaque $old/diff-p6opaque; sh $here/census-check.sh $R diff-all $old/diff-all; } > $R/census.txt 2>&1
stamp "start unit"
sh traces/llm/bench/po-raw/unit.sh $name/unit > $R/unit.out 2>&1 < /dev/null
echo "unit exit $?" >> $log
stamp "start unit with the option"
sh traces/llm/bench/po-raw/unit.sh $name/unit-dbgh -Ddebug-helpers=true > $R/unit-dbgh.out 2>&1 < /dev/null
echo "unit-dbgh exit $?" >> $log
stamp "start safe with the option"
sh traces/llm/bench/po-raw/unit.sh $name/unit-dbgh-safe -Ddebug-helpers=true -Doptimize=safe -Dstrip=false > $R/unit-dbgh-safe.out 2>&1 < /dev/null
echo "unit-dbgh-safe exit $?" >> $log
stamp "start maketest"
sh traces/llm/bench/po-raw/maketest-driver.sh $R/maketest nqp:po-o-base > $R/maketest.out 2>&1 < /dev/null
echo "maketest exit $?" >> $log
stamp "start the Perl --debug --zig build"
sh $here/perl-debug-zig.sh $scratch $R/perl-debug-zig < /dev/null
echo "perl-debug-zig exit $?" >> $log
stamp "start the zig build's own Debug link"
sh traces/llm/bench/po-raw/build.sh "$scratch/po-dbgz-final -Doptimize=debug" > $R/zig-debug.out 2>&1 < /dev/null
echo "zig debug build exit $?" >> $log
{
    tail -1 traces/llm/bench/po-raw/builds.tsv
    echo "nm -D libmoar.so | grep 'assert_single\|zig_probe_stack':"
    nm -D $scratch/po-dbgz-final/lib/libmoar.so | grep 'assert_single\|zig_probe_stack'
    echo "(end)"
    echo "exported symbols: $(nm -D --defined-only $scratch/po-dbgz-final/lib/libmoar.so | wc -l)"
    echo "nqp-m -e 'say(42)': $(LD_LIBRARY_PATH=$scratch/po-dbgz-final/lib /tmp/claude-1000/tune-zig-prefix/bin/nqp-m -e 'say(42)' 2>&1 | tail -2)"
} 2>&1 | sed "s|$scratch|<scratch>|g" > $R/zig-debug.txt
rm -rf $scratch/po-dbgz-final
stamp "start the two first commits of the task, each in a copy (git archive)"
for red_commit in 781b57a8d 11c4e1901; do
    sh $here/source-copy.sh $scratch/src-$red_commit $red_commit > /dev/null 2>&1
    ( cd $scratch/src-$red_commit && systemd-run --user --scope -q -p MemoryMax=10G zig build unit-test --summary all $reprs > $R/commit-$red_commit-unit.log 2>&1 < /dev/null; echo "exit $?" >> $R/commit-$red_commit-unit.log )
    sed -i "s|$scratch|<scratch>|g" $R/commit-$red_commit-unit.log
    echo "commit $red_commit unit-test: $(tail -1 $R/commit-$red_commit-unit.log)" >> $log
    rm -rf $scratch/src-$red_commit
done
stamp "verify done"
