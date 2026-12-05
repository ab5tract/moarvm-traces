#!/bin/sh
m=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
raw=$m/traces/llm/bench/p6-differential-raw/mutation
control=$m/.superpowers/p6/fix-diff-p6-2
cd $m
RUN_TIMEOUT=30 sh $raw/runs-by-hand.sh gc-mark-collected p6-m-base p6str-diff.nqp > $raw/by-hand-gc-mark-collected.txt 2>&1
for mutation in set-str deserialize gc-mark; do
    sh $raw/mutate.sh $mutation p6-m-base || exit 1
    if [ -n "$(git diff --stat -- src/6model/reprs/P6str.c)" ]; then echo "P6str.c modified; stopping"; exit 2; fi
    RUN_TIMEOUT=60 sh $raw/runs-by-hand.sh $mutation p6-m-base p6str-diff.nqp > $raw/by-hand-$mutation.txt 2>&1
    if [ $mutation = deserialize ]; then
        OUTPUT_TO_EQUAL=$control/base-p6-serial-read-spesh.out RUN_TIMEOUT=60 sh $raw/runs-by-hand.sh $mutation p6-m-base p6-serial.nqp --read=$control/base-p6-serial-spesh-1.out >> $raw/by-hand-$mutation.txt 2>&1
    fi
done
echo "by-hand-all.sh done"
