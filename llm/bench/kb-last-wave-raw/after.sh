#!/bin/zsh
# after.sh: the last wave's runs at its last commit (619ec4a51), one after
# another (one heavy job at a time), core dumps off:
#   probes   the wave's probes (probes/, ob188/) on the before prefixes
#            (kbo-c4, kb7-zz, kbo-a4: the code of c27b02cdc) and on the
#            after prefixes (kbw2-c4, kbw2-zz, kbw2-a4)
#   unit     kb-task7-raw/unit.sh into unit/ (three selections; the load
#            limit before each is KBW_MAX_LOAD, default 2.0)
#   rows     kb-spesh-raw/fix/rows.sh into rows/ (KB5 nqp and Raku,
#            ordinary and AddressSanitizer; KB3's), as Task 5's after.sh
#   kb4      KB4's rows (KB4_ONLY=rows) into kb4/rows (kbw2-c4) and
#            kb4/rows-asan (kbw2-a4, kba-zz's nqp,
#            detect_leaks=0:allocator_may_return_null=1), as kb-small's
#            follow-up
#   suites   nqp's and Rakudo's suites on kbw2-zz (maketest-driver.sh, a copy
#            of pb-maketest-driver.sh with the load limit KBW_MAX_LOAD)
# Steps go to after.log. With arguments only the steps named run.
ulimit -c 0
raw_dir=${0:A:h}
bench_dir=${raw_dir:h}
moarvm_dir=${bench_dir:h:h:h}
pb=$moarvm_dir/.superpowers/pb
steps=(${@:-probes unit rows kb4 suites})
step() { echo "$(date '+%F %T') load $(cut -d' ' -f1 /proc/loadavg) $*" >> $raw_dir/after.log }
for name in $steps; do
    step $name
    case $name in
        probes)
            for which in before after; do
                case $which in before) set -- kbo-c4 kb7-zz kbo-a4 ;; after) set -- kbw2-c4 kbw2-zz kbw2-a4 ;; esac
                out=$raw_dir/probes-$which.txt; : > $out
                { echo "## ob182-coerce-us.nqp"; $raw_dir/probes/run-probe.sh $raw_dir/probes/ob182-coerce-us.nqp "$@"
                  echo "## ob32-contexts.nqp (the review's, OB32's uint outcome into five register kinds)"; $raw_dir/probes/run-probe.sh $raw_dir/probes/ob32-contexts.nqp "$@"
                  echo "## elems-typeobj-hot.nqp (the review's)"; $raw_dir/probes/run-probe.sh $raw_dir/probes/elems-typeobj-hot.nqp "$@"
                  echo "## elems-concrete-hot.nqp"; $raw_dir/probes/run-probe.sh $raw_dir/probes/elems-concrete-hot.nqp "$@"
                  for op in unbox_i decont_i unbox_u decont_u unbox_n decont_n unbox_s decont_s; do
                      echo "## unbox-typeobj-hot.nqp KBW_OP=$op"; $raw_dir/probes/run-probe.sh $raw_dir/probes/unbox-typeobj-hot.nqp "$@" -- KBW_OP=$op
                      $raw_dir/probes/run-probe.sh $raw_dir/probes/unbox-typeobj-hot.nqp "$@" -- KBW_OP=$op KBW_CONCRETE=1
                  done
                  echo "## spesh log: elems_of on a concrete array"; $raw_dir/probes/spesh-check.sh $raw_dir/probes/elems-concrete-hot.nqp elems_of "$@"
                  echo "## spesh log: elems_of on a type object"; $raw_dir/probes/spesh-check.sh $raw_dir/probes/elems-typeobj-hot.nqp elems_of "$@"
                  for op in unbox_i decont_i unbox_u decont_u unbox_n decont_n unbox_s decont_s; do
                      echo "## spesh log: $op on a boxed value"; $raw_dir/probes/spesh-check.sh $raw_dir/probes/unbox-typeobj-hot.nqp $op "$@" -- KBW_OP=$op KBW_CONCRETE=1
                      echo "## spesh log: $op on a type object"; $raw_dir/probes/spesh-check.sh $raw_dir/probes/unbox-typeobj-hot.nqp $op "$@" -- KBW_OP=$op
                  done
                  echo "## ob188 (run-ob188.sh)"; $raw_dir/ob188/run-ob188.sh "$@"
                } >> $out 2>&1
                sed -i -e "s|$moarvm_dir|<MoarVM>|g" -e "s|$HOME|<home>|g" $out
            done ;;
        unit) KB7_MAX_LOAD=${KBW_MAX_LOAD:-2.0} sh $bench_dir/kb-task7-raw/unit.sh ../kb-last-wave-raw/unit > /dev/null 2>&1 ;;
        rows) $bench_dir/kb-spesh-raw/fix/rows.sh $raw_dir/rows kbw2-c4 kbw2-zz kbw2-a4 > /dev/null 2>&1 ;;
        kb4)
            KB4_ONLY=rows sh $bench_dir/ob-repro/KB4-nativecall/run.sh $raw_dir/kb4/rows kbw2-c4 > /dev/null 2>&1
            ASAN_OPTIONS=detect_leaks=0:allocator_may_return_null=1 KB4_ONLY=rows KB4_NQP_BIN=$pb/kba-zz/bin/nqp-m \
                sh $bench_dir/ob-repro/KB4-nativecall/run.sh $raw_dir/kb4/rows-asan kbw2-a4 > /dev/null 2>&1 ;;
        suites) KBW_MAX_LOAD=${KBW_MAX_LOAD:-2.0} sh $raw_dir/maketest-driver.sh $raw_dir/suites nqp:kbw2-zz rakudo:kbw2-zz > /dev/null 2>&1 ;;
    esac
done
step done
