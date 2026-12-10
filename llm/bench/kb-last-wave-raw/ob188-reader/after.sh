#!/bin/zsh
# after.sh: the runs of "OB188, the reader" at its last commit (518e404b5),
# one after another (one heavy job at a time), core dumps off, on the
# prefixes kbz-c4 (-Dzig-reprs=false), kbz-zz (default) and kbz-a4
# (-Dzig-reprs=false -Dasan=true):
#   unit     kb-task7-raw/unit.sh into unit/ (three selections; the load
#            limit before each is KBW_MAX_LOAD, default 2.0)
#   ob188    ../ob188/run-ob188.sh on the three prefixes (the damaged file
#            of the last wave: before, it loaded and its bind was refused)
#   kb4      KB4's rows (KB4_ONLY=rows) into kb4/rows (kbz-c4) and
#            kb4/rows-asan (kbz-a4, kba-zz's nqp,
#            detect_leaks=0:allocator_may_return_null=1), as the last wave
#   raku     KB4's Raku rows (fix/run-fix.sh) into raku/ (kbz-c4, spesh and
#            nospesh) and raku-asan/ (kbz-a4, spesh, kba-zz's rakudo-m,
#            detect_leaks=0), as kb-nativecall-raw/fix-wave/kbm-run.sh
#   suites   Rakudo's t/04-nativecall (kb-nativecall-raw/fix-wave/suite.sh,
#            a copy in a work directory) on kbz-zz and on kbz-a4 (kba-zz's
#            rakudo-m, detect_leaks=0), and nqp's t/nativecall on both, as
#            kbm-run.sh's suites stage
# Steps go to after.log. With arguments only the steps named run.
ulimit -c 0
raw_dir=${0:A:h}
bench_dir=${raw_dir:h:h}
moarvm_dir=${bench_dir:h:h:h}
nqp_dir=${moarvm_dir:h}
pb=$moarvm_dir/.superpowers/pb
kb4=$bench_dir/ob-repro/KB4-nativecall
steps=(${@:-unit ob188 kb4 raku suites})
step() { echo "$(date '+%F %T') load $(cut -d' ' -f1 /proc/loadavg) $*" >> $raw_dir/after.log }
wait_load() { until awk -v max_load="${KBW_MAX_LOAD:-2.0}" '{ exit !($1 < max_load) }' /proc/loadavg; do timeout 30 tail -f /dev/null; done }
for name in $steps; do
    wait_load
    step $name
    case $name in
        unit) KB7_MAX_LOAD=${KBW_MAX_LOAD:-2.0} sh $bench_dir/kb-task7-raw/unit.sh ../kb-last-wave-raw/ob188-reader/unit > /dev/null 2>&1 ;;
        ob188)
            out=$raw_dir/ob188-after.txt
            zsh $bench_dir/kb-last-wave-raw/ob188/run-ob188.sh kbz-c4 kbz-zz kbz-a4 > $out 2>&1
            sed -i -e "s|$moarvm_dir|<MoarVM>|g" -e "s|$HOME|<home>|g" $out ;;
        kb4)
            KB4_ONLY=rows sh $kb4/run.sh $raw_dir/kb4/rows kbz-c4 > /dev/null 2>&1
            ASAN_OPTIONS=detect_leaks=0:allocator_may_return_null=1 KB4_ONLY=rows KB4_NQP_BIN=$pb/kba-zz/bin/nqp-m \
                sh $kb4/run.sh $raw_dir/kb4/rows-asan kbz-a4 > /dev/null 2>&1 ;;
        raku)
            sh $kb4/fix/run-fix.sh $raw_dir/raku kbz-c4 > $raw_dir/raku.log 2>&1
            wait_load
            ASAN_OPTIONS=detect_leaks=0 KB4_SETTINGS=spesh KB4_RAKUDO_BIN=$pb/kba-zz/bin/rakudo-m \
                sh $kb4/fix/run-fix.sh $raw_dir/raku-asan kbz-a4 > $raw_dir/raku-asan.log 2>&1 ;;
        suites)
            mkdir -p $raw_dir/suites
            sh $bench_dir/kb-nativecall-raw/fix-wave/suite.sh kbz-zz $raw_dir/suites/suite-zz.txt
            wait_load
            ASAN_OPTIONS=detect_leaks=0 KBN_RAKUDO_BIN=$pb/kba-zz/bin/rakudo-m \
                sh $bench_dir/kb-nativecall-raw/fix-wave/suite.sh kbz-a4 $raw_dir/suites/suite-a4-noleak.txt
            : > $raw_dir/suites/nqp-nativecall.txt
            for prefix in kbz-zz kbz-a4; do
                runner=/tmp/claude-1000/tune-zig-prefix/bin/nqp-m
                [[ $prefix == kbz-a4 ]] && runner=$pb/kba-zz/bin/nqp-m
                echo "== $prefix" >> $raw_dir/suites/nqp-nativecall.txt
                ( cd $nqp_dir && ulimit -c 0 && env ASAN_OPTIONS=detect_leaks=0 LD_LIBRARY_PATH=$pb/$prefix/lib timeout 600 prove -e "$runner" t/nativecall/01-basic.t ) >> $raw_dir/suites/nqp-nativecall.txt 2>&1
            done
            for file in $raw_dir/suites/*.txt; do sed -i -e "s|$moarvm_dir|<MoarVM>|g" -e "s|$HOME|<home>|g" $file; done ;;
    esac
done
step done
