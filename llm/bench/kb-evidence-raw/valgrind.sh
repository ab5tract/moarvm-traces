#!/bin/bash
# valgrind.sh STEP...: valgrind in the container at the tip (kb-evidence.md,
# the valgrind section), with the recipe of kb-valgrind.md and the scripts of
# kb-valgrind-raw/, unchanged. KBV_ROOT is <MoarVM>/.superpowers/kbt-valgrind
# (not .superpowers/kbv, which is run-only for this job). Prefixes kbt-vzz
# (default) and kbt-vc4 (-Dzig-reprs=false), both of 518e404b5 (the last
# commit that changes src/), built in the container with -Dmimalloc=false
# -Dstrip=false. Steps (in this order when none is named):
#   build     kbv-build.sh of both; kbv-nqp.sh of both, Rakudo (HEAD of the
#             Rakudo checkout) into kbt-vzz
#   kb2       KB2-repossession/run.sh, both settings; and spesh-only with
#             MVM_SPESH_BLOCKING=1
#   part2     run-part2.sh, both settings; and spesh-only, blocking (the four
#             rows that reported OB72's null read before the E wave)
#   kb3       KB3-p6opaque/run.sh with a case limit of 1800 s (its big rows
#             end at 120 s under valgrind otherwise); and spesh-only, blocking
#   ob60      kbv-kb2.sh spesh-only, blocking, valgrind WITHOUT kbv.supp (the
#             merge_graph realloc of zero bytes, OB60, fixed by 4132b9f5a)
#   kb4       the native-call fix programs from Raku (fix-refresh.raku,
#             fix-inline-rules.raku, fix-inline-members.raku with each line
#             of its .cases file) on kbt-vzz, specialiser on
# Each step's log line goes to $KBV_ROOT/work/valgrind-steps.log.
moarvm_dir=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
export KBV_ROOT=$moarvm_dir/.superpowers/kbt-valgrind
script_dir=$moarvm_dir/traces/llm/bench/kb-valgrind-raw
kb4_fix=$moarvm_dir/traces/llm/bench/ob-repro/KB4-nativecall/fix
commit=518e404b5
no_suppression="valgrind --error-exitcode=99 --num-callers=40 --smc-check=all-non-file --partial-loads-ok=no"
mkdir -p "$KBV_ROOT/work"
cd "$script_dir" || exit 1
steps=${*:-build kb2 part2 kb3 ob60 kb4}
step() { echo "$(date '+%F %T') load $(cut -d' ' -f1 /proc/loadavg) $*" >> "$KBV_ROOT/work/valgrind-steps.log"; }
for name in $steps; do
  step "$name start"
  case $name in
    build)
      ./kbv-build.sh kbt-vzz $commit > "$KBV_ROOT/work/build-kbt-vzz.out" 2>&1; step "build kbt-vzz exit $?"
      ./kbv-build.sh kbt-vc4 $commit -Dzig-reprs=false > "$KBV_ROOT/work/build-kbt-vc4.out" 2>&1; step "build kbt-vc4 exit $?"
      ./kbv-nqp.sh kbt-vc4 > "$KBV_ROOT/work/nqp-kbt-vc4.out" 2>&1; step "nqp kbt-vc4 exit $?"
      KBV_RAKUDO=HEAD ./kbv-nqp.sh kbt-vzz > "$KBV_ROOT/work/nqp-kbt-vzz.out" 2>&1; step "nqp+rakudo kbt-vzz exit $?" ;;
    kb2)
      ./kbv-kb2.sh kbt kbt-vzz kbt-vc4; step "kb2 exit $?"
      KBV_KB2_EXTRA_ENV=MVM_SPESH_BLOCKING=1 KBV_KB2_SPESH_ONLY=1 ./kbv-kb2.sh kbt-blocking kbt-vzz kbt-vc4; step "kb2 blocking exit $?" ;;
    part2)
      ./kbv-rows.sh kbt-part2 KB2-repossession/run-part2.sh kbt-vzz kbt-vc4; step "part2 exit $?"
      KBV_ROWS_EXTRA_ENV=MVM_SPESH_BLOCKING=1 KBV_KB2_SPESH_ONLY=1 ./kbv-rows.sh kbt-part2-blocking KB2-repossession/run-part2.sh kbt-vzz kbt-vc4; step "part2 blocking exit $?" ;;
    kb3)
      KBV_CASE_TIMEOUT=1800 ./kbv-rows.sh kbt-kb3 KB3-p6opaque/run.sh kbt-vzz kbt-vc4; step "kb3 exit $?"
      KBV_CASE_TIMEOUT=1800 KBV_ROWS_EXTRA_ENV=MVM_SPESH_BLOCKING=1 KBV_KB2_SPESH_ONLY=1 ./kbv-rows.sh kbt-kb3-blocking KB3-p6opaque/run.sh kbt-vzz kbt-vc4; step "kb3 blocking exit $?" ;;
    ob60)
      KBV_VALGRIND="$no_suppression" KBV_KB2_EXTRA_ENV=MVM_SPESH_BLOCKING=1 KBV_KB2_SPESH_ONLY=1 ./kbv-kb2.sh kbt-ob60-nosupp kbt-vzz kbt-vc4; step "ob60 exit $?" ;;
    kb4)
      out=$KBV_ROOT/work/kb4-raku; mkdir -p "$out"
      for program in fix-refresh fix-inline-rules; do
        KBV_MOUNTS=$kb4_fix ./kbv-run.sh kbt-vzz raku "$kb4_fix/$program.raku" > "$out/$program.txt" 2>&1
        echo "$program exit $?" >> "$out/exits.txt"
      done
      case_number=0
      while read -r assignments; do
        case_number=$((case_number + 1))
        KBV_ENV="$assignments" KBV_MOUNTS=$kb4_fix ./kbv-run.sh kbt-vzz raku "$kb4_fix/fix-inline-members.raku" > "$out/fix-inline-members.$case_number.txt" 2>&1 < /dev/null
        echo "fix-inline-members $case_number ($assignments) exit $?" >> "$out/exits.txt"
      done < "$kb4_fix/fix-inline-members.cases"
      step "kb4 done" ;;
  esac
  step "$name end"
done
step done
