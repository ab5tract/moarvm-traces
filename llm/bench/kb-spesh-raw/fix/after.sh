#!/bin/zsh
# after.sh: Task 5's runs at the last commit, one after another (one heavy
# job at a time): the unit tests (three selections), the rows (KB5 nqp and
# Raku, ordinary and AddressSanitizer; KB3's), the probes before and after,
# OB56 (Debug and AddressSanitizer, after; Debug before), nqp's and
# Rakudo's suites on kbj-zz.
fix_dir=${0:A:h}
bench_dir=${fix_dir:h:h}
moarvm_dir=${bench_dir:h:h:h}
step() { echo "$(date '+%F %T') $*" >> $fix_dir/after.log }
step unit; $bench_dir/pb-evidence-raw/task7/unit.sh $fix_dir/unit > /dev/null 2>&1
step rows; $fix_dir/rows.sh $fix_dir/after kbj-c4 kbj-zz kbj-a4 > /dev/null 2>&1
step probes; $fix_dir/probes.sh $fix_dir/probes-before.txt kbs-c4 kbs-zz; $fix_dir/probes.sh $fix_dir/probes-after.txt kbj-c4 kbj-zz
step ob56; $bench_dir/kb-spesh-raw/ob56/run-ob56.sh $fix_dir/ob56 10 kbj-d4
$bench_dir/kb-spesh-raw/ob56/run-ob56.sh $fix_dir/ob56 10 kbj-a4 $moarvm_dir/.superpowers/pb/kba-zz/bin/rakudo-m
$bench_dir/kb-spesh-raw/ob56/run-ob56.sh $fix_dir/ob56 10 kbs-d4
step suites; $bench_dir/pb-maketest-driver.sh $fix_dir/suites nqp:kbj-zz rakudo:kbj-zz > /dev/null 2>&1
step done
