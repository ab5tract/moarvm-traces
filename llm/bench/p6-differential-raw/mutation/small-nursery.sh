#!/bin/sh
# small-nursery.sh: the unmutated small-nursery control p6-s-base, then per mutation the mutant p6-t-base
# (both -Dzig-reprs=VMArray -Dnursery-size=524288) and diff.sh --programs=p6 of the two.
m=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
cd $m
sh traces/llm/bench/p6-prefixes-raw/build.sh "p6-s-base -Dzig-reprs=VMArray -Dnursery-size=524288" || exit 1
for mutation in set-str copy-to deserialize gc-mark; do
    sh traces/llm/bench/p6-differential-raw/mutation/mutate.sh $mutation p6-t-base -Dnursery-size=524288 || exit 1
    if [ -n "$(git diff --stat -- src/6model/reprs/P6str.c)" ]; then echo "P6str.c modified; stopping"; exit 2; fi
    sh .superpowers/p6/mutant-run.sh small-$mutation p6-s-base p6-t-base
done
echo "small-nursery.sh done"
