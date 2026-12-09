#!/bin/sh
# kbm-run.sh OUT [STAGE...]: the fix wave's runs after the review of Task 4's
# fix, one stage at a time (stages: nqp nqp-asan nqp-leak raku raku-asan
# sc q1g kb2 suites suites-a4; all but suites-a4 and raku-leak-kbn when none is named;
# raku-leak-kbn is the Raku leak-on run on kbn-a4, to compare). The
# suites stage runs kbm-a4's suite with LeakSanitizer on (the ASan default);
# suites-a4 runs it with detect_leaks=0, as Task 4's record did, and the
# leak-on run on kbn-a4 too, to compare. The prefixes kbm-c4, kbm-zz,
# kbm-a4 are the fix wave's; kbe-* (before Task 4) and kbn-* (Task 4) are
# run only where a row shows what changed.
out=$1; shift
here=$(cd "$(dirname "$0")" && pwd)
m=$(cd "$here/../../../../.." && pwd)
bench=$m/traces/llm/bench
kb4=$bench/ob-repro/KB4-nativecall
pb=$m/.superpowers/pb
rakudo_dir=$(cd "$m/../.." && pwd)
nqp_dir=$(cd "$m/.." && pwd)
stages=${*:-nqp nqp-asan nqp-leak raku raku-asan sc q1g kb2 suites}
mkdir -p "$out"; out=$(cd "$out" && pwd)
for stage in $stages; do
  echo "$(date '+%F %T') $stage load $(cut -d' ' -f1 /proc/loadavg)" >> "$out/stages.log"
  case $stage in
    nqp) sh $kb4/run.sh "$out/nqp" kbm-c4 kbm-zz > "$out/nqp.log" 2>&1 ;;
    nqp-asan) ASAN_OPTIONS=detect_leaks=0:allocator_may_return_null=1 KB4_NQP_BIN=$pb/kba-zz/bin/nqp-m \
        sh $kb4/run.sh "$out/nqp-asan" kbm-a4 > "$out/nqp-asan.log" 2>&1 ;;
    nqp-leak)
      # the rows with LeakSanitizer on, on the fix wave's and on Task 4's
      # prefix (m1); and the leaks rows as Task 4 ran them
      ASAN_OPTIONS=detect_leaks=1:allocator_may_return_null=1 KB4_ONLY=rows KB4_NQP_BIN=$pb/kba-zz/bin/nqp-m \
        sh $kb4/run.sh "$out/nqp-rows-leak" kbm-a4 kbn-a4 > "$out/nqp-rows-leak.log" 2>&1
      ASAN_OPTIONS=detect_leaks=0 KB4_ONLY=leaks KB4_LEAK_ASAN_OPTIONS=detect_leaks=1 KB4_NQP_BIN=$pb/kba-zz/bin/nqp-m \
        sh $kb4/run.sh "$out/nqp-leaks" kbm-a4 > "$out/nqp-leaks.log" 2>&1 ;;
    raku) sh $kb4/fix/run-fix.sh "$out/raku" kbm-c4 kbm-zz > "$out/raku.log" 2>&1 ;;
    raku-asan) ASAN_OPTIONS=detect_leaks=0 KB4_SETTINGS=spesh KB4_RAKUDO_BIN=$pb/kba-zz/bin/rakudo-m \
        sh $kb4/fix/run-fix.sh "$out/raku-asan" kbm-a4 > "$out/raku-asan.log" 2>&1
      ASAN_OPTIONS=detect_leaks=1 KB4_SETTINGS=spesh KB4_RAKUDO_BIN=$pb/kba-zz/bin/rakudo-m \
        sh $kb4/fix/run-fix.sh "$out/raku-asan-leak" kbm-a4 > "$out/raku-asan-leak.log" 2>&1 ;;
    sc) sh $kb4/fix-wave/ob151-sc-rows.sh "kbe-zz kbm-zz" "kbe-zz kbn-zz kbm-zz" > "$out/ob151-sc-rows.txt" 2>&1 ;;
    q1g)
      : > "$out/q1g-tail-pairs.txt"
      precomp_before=$(ls -la --time-style=full-iso "$rakudo_dir/lib/.precomp" 2>&1)
      for pair in "kbm-zz kbm-zz" "kbm-zz kbe-zz" "kbe-zz kbm-zz" "kbe-zz kbe-zz"; do
        # shellcheck disable=SC2086
        sh $kb4/fix/q1g/q1g.sh $pair >> "$out/q1g-tail-pairs.txt" 2>&1
      done
      precomp_after=$(ls -la --time-style=full-iso "$rakudo_dir/lib/.precomp" 2>&1)
      if [ "$precomp_before" = "$precomp_after" ]; then echo "Rakudo lib/.precomp unchanged" >> "$out/q1g-tail-pairs.txt"
      else echo "Rakudo lib/.precomp CHANGED" >> "$out/q1g-tail-pairs.txt"; fi ;;
    kb2) KB2_ONLY=fresh sh $bench/ob-repro/KB2-repossession/run-part2.sh "$out/kb2-fresh" kbm-c4 kbm-zz > "$out/kb2-fresh.log" 2>&1 ;;
    suites)
      mkdir -p "$out/suites"
      sh $here/suite.sh kbm-zz "$out/suites/suite-zz.txt"
      KBN_RAKUDO_BIN=$pb/kba-zz/bin/rakudo-m sh $here/suite.sh kbm-a4 "$out/suites/suite-a4.txt"
      : > "$out/suites/nqp-nativecall.txt"
      for prefix in kbm-zz kbm-a4; do
        runner=/tmp/claude-1000/tune-zig-prefix/bin/nqp-m
        [ "$prefix" = kbm-a4 ] && runner=$pb/kba-zz/bin/nqp-m
        echo "== $prefix" >> "$out/suites/nqp-nativecall.txt"
        ( cd "$nqp_dir" && ulimit -c 0 && LD_LIBRARY_PATH=$pb/$prefix/lib timeout 600 prove -e "$runner" t/nativecall/01-basic.t ) >> "$out/suites/nqp-nativecall.txt" 2>&1
      done ;;
    raku-leak-kbn) ASAN_OPTIONS=detect_leaks=1 KB4_SETTINGS=spesh KB4_RAKUDO_BIN=$pb/kba-zz/bin/rakudo-m \
        sh $kb4/fix/run-fix.sh "$out/raku-asan-leak-kbn" kbn-a4 > "$out/raku-asan-leak-kbn.log" 2>&1 ;;
    suites-a4)
      mkdir -p "$out/suites"
      ASAN_OPTIONS=detect_leaks=0 KBN_RAKUDO_BIN=$pb/kba-zz/bin/rakudo-m sh $here/suite.sh kbm-a4 "$out/suites/suite-a4-noleak.txt"
      KBN_RAKUDO_BIN=$pb/kba-zz/bin/rakudo-m sh $here/suite.sh kbn-a4 "$out/suites/suite-kbn-a4-leak.txt" ;;
  esac
done
echo done > "$out/done"
