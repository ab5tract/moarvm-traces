#!/bin/sh
# master.sh WORK_DIR STAGE...: the evidence of "the other known bugs" at the
# tip (spec traces/llm/specs/2026-12-07-known-bugs-design.md, Task 8; record
# kb-evidence.md), one stage at a time, made from
# kb-repossession-raw/evidence-tip.sh and pb-evidence-raw/master.sh. Prefixes
# under <MoarVM>/.superpowers/pb/:
#   start (run only): pb2-c4 pb2-c3 pb2-zz (e866e80ad); kb5-* (the tip of
#     2026-12-09, kb-p6opaque.md 11); kbs-* (just before Task 5); kbs-nb
#     (-Dmimalloc=false before OB25's fix)
#   tip (built by the stage build, from the working tree at HEAD, whose src/
#     is 518e404b5's):
#     kbt-c4 -Dzig-reprs=false      kbt-c3 -Dzig-reprs=VMArray   kbt-zz (default)
#     kbt-a4 -Dzig-reprs=false -Dasan=true                     kbt-az -Dasan=true
#     kbt-d4 -Doptimize=debug -Dzig-reprs=false
#     kbt-sf -Doptimize=safe -Dstrip=false
#     kbt-cs -Dzig-reprs=false -Dgc-debug=1 -Dnursery-size=524288
#     kbt-zs -Dgc-debug=1 -Dnursery-size=524288
#     kbt-gs -Dzig-gc=false -Dzig-reprs=false -Dgc-debug=1 -Dnursery-size=524288
#     kbt-nm -Dmimalloc=false
# Outputs go to <MoarVM>/.superpowers/pb/kbt/ (copied into
# traces/llm/bench/kb-evidence-raw/ with the home directory replaced).
# WORK_DIR: an absolute directory outside every git repository.
# A failed build stops the run; a failed stage is logged and the run goes on.
# Core dumps are off for every program started here.
ulimit -c 0
work_dir=$1
case $work_dir in /*) ;; *) echo "usage: master.sh ABSOLUTE-WORK-DIR STAGE..." >&2; exit 64 ;; esac
shift
moarvm_dir=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
nqp_dir=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp
rakudo_dir=/home/longwalker/code/raku/x.core/zmoarz/rakudo
bench_dir=$moarvm_dir/traces/llm/bench
repro_dir=$bench_dir/ob-repro
prefix_root=$moarvm_dir/.superpowers/pb
root=$prefix_root/kbt
asan_nqp=$prefix_root/kba-zz/bin/nqp-m
asan_rakudo=$prefix_root/kba-zz/bin/rakudo-m
asan_options=detect_leaks=0:allocator_may_return_null=1:exitcode=66
leak_options=detect_leaks=1:allocator_may_return_null=1:exitcode=66
mkdir -p "$root" "$work_dir"
all_stages="$*"
cd "$moarvm_dir" || exit 1
log() { echo "$(date '+%F %T') $*" | tee -a "$root/master.log"; }
wait_for_load() { until awk -v max_load="${KBT_MAX_LOAD:-2.0}" '{ exit !($1 < max_load) }' /proc/loadavg; do timeout 60 tail -f /dev/null; done; }
for stage in "$@"; do
  wait_for_load
  log "$stage start; load $(cut -d' ' -f1-3 /proc/loadavg); MemAvailable $(awk '/^MemAvailable:/ {print int($2 / 1024)}' /proc/meminfo) MB; HEAD $(git rev-parse --short HEAD); raku $(pgrep -x raku | wc -l) moar $(pgrep -x moar | wc -l)"
  exit_status=0
  case $stage in
    build)
      PB_BUILD_MAX_LOAD=${PB_BUILD_MAX_LOAD:-12} sh "$bench_dir/pb-base-raw/build.sh" \
          "kbt-c4 -Dzig-reprs=false" "kbt-c3 -Dzig-reprs=VMArray" "kbt-zz" \
          "kbt-a4 -Dzig-reprs=false -Dasan=true" "kbt-az -Dasan=true" "kbt-d4 -Doptimize=debug -Dzig-reprs=false" \
          "kbt-sf -Doptimize=safe -Dstrip=false" "kbt-cs -Dzig-reprs=false -Dgc-debug=1 -Dnursery-size=524288" \
          "kbt-zs -Dgc-debug=1 -Dnursery-size=524288" "kbt-gs -Dzig-gc=false -Dzig-reprs=false -Dgc-debug=1 -Dnursery-size=524288" \
          "kbt-nm -Dmimalloc=false" > "$root/build.log" 2>&1 || { log "$stage: a build failed"; exit 1; } ;;
    exports)
      out=$root/exports; mkdir -p "$out"; : > "$out/prefixes.tsv"; : > "$out/exports-cmp.txt"; : > "$out/boot.txt"
      for name in pb2-c4 pb2-c3 pb2-zz kbt-c4 kbt-c3 kbt-zz kbt-a4 kbt-az kbt-d4 kbt-sf kbt-cs kbt-zs kbt-gs kbt-nm; do
        library=$prefix_root/$name/lib/libmoar.so
        nm -D --defined-only "$library" | awk '{print $3}' | sort > "$out/exports-$name.txt"
        printf '%s\t%s\t%s\t%s\t.text %s\t%s symbols\n' "$name" "$("$prefix_root/$name/bin/moar" --version 2>&1 | head -1)" "$(sha256sum "$library" | cut -d' ' -f1)" \
          "$(stat -c %s "$library")" "$(size -A "$library" | awk '$1 == ".text" { print $2 }')" "$(wc -l < "$out/exports-$name.txt")" >> "$out/prefixes.tsv"
      done
      for name in kbt-c4 kbt-c3 kbt-zz kbt-d4 kbt-sf kbt-cs kbt-zs kbt-gs kbt-nm; do
        printf '%s\t' "$name" >> "$out/boot.txt"
        LD_LIBRARY_PATH="$prefix_root/$name/lib" /tmp/claude-1000/tune-zig-prefix/bin/nqp-m -e 'say(42 ~ " " ~ nqp::backendconfig()<prefix>)' >> "$out/boot.txt" 2>&1 || exit_status=1
      done
      for name in kbt-a4 kbt-az; do
        printf '%s\t' "$name" >> "$out/boot.txt"
        ASAN_OPTIONS=$asan_options LD_LIBRARY_PATH="$prefix_root/$name/lib" "$asan_nqp" -e 'say(42 ~ " " ~ nqp::backendconfig()<prefix>)' >> "$out/boot.txt" 2>&1 || exit_status=1
      done
      for pair in kbt-zz:kbt-c4 kbt-zz:kbt-c3 kbt-zz:kbt-sf kbt-zz:kbt-d4 kbt-zz:kbt-nm kbt-c4:kbt-a4 kbt-zz:kbt-az kbt-zs:kbt-cs kbt-zs:kbt-gs kbt-zz:pb2-zz kbt-c4:pb2-c4 kbt-c3:pb2-c3; do
        first=${pair%%:*}; second=${pair#*:}
        cmp "$out/exports-$first.txt" "$out/exports-$second.txt" > /dev/null 2>&1; pair_status=$?
        echo "exports-$first against exports-$second: cmp exit $pair_status; only in $first: $(comm -23 "$out/exports-$first.txt" "$out/exports-$second.txt" | wc -l); only in $second: $(comm -13 "$out/exports-$first.txt" "$out/exports-$second.txt" | wc -l)" >> "$out/exports-cmp.txt"
      done
      { echo "in kbt-zz and not in pb2-zz:"; comm -23 "$out/exports-kbt-zz.txt" "$out/exports-pb2-zz.txt"
        echo "in pb2-zz and not in kbt-zz:"; comm -13 "$out/exports-kbt-zz.txt" "$out/exports-pb2-zz.txt"
        echo "in kbt-zs and not in kbt-zz:"; comm -13 "$out/exports-kbt-zz.txt" "$out/exports-kbt-zs.txt"
        echo "in kbt-zz and not in kbt-zs:"; comm -23 "$out/exports-kbt-zz.txt" "$out/exports-kbt-zs.txt"; } > "$out/exports-differences.txt" ;;
    unit)
      KB7_MAX_LOAD=${KBT_MAX_LOAD:-2.0} sh "$bench_dir/kb-task7-raw/unit.sh" ../kb-evidence-raw/unit > "$root/unit.log" 2>&1 || exit_status=1
      wait_for_load
      KB7_MAX_LOAD=${KBT_MAX_LOAD:-2.0} sh "$bench_dir/kb-task7-raw/unit.sh" ../kb-evidence-raw/unit-safe -Doptimize=safe -Dstrip=false >> "$root/unit.log" 2>&1 || exit_status=1
      wait_for_load
      KB7_MAX_LOAD=${KBT_MAX_LOAD:-2.0} sh "$bench_dir/kb-task7-raw/unit.sh" ../kb-evidence-raw/unit-nomimalloc -Dmimalloc=false >> "$root/unit.log" 2>&1 || exit_status=1
      rm -f src/gen/config.h src/gen/config.c src/gen/config.o
      zig fmt --check src/zig build.zig build/zig tools/zig > "$bench_dir/kb-evidence-raw/unit/fmt.txt" 2>&1
      fmt_status=$?; echo "zig fmt --check src/zig build.zig build/zig tools/zig: exit $fmt_status" >> "$bench_dir/kb-evidence-raw/unit/fmt.txt"
      [ $fmt_status = 0 ] || exit_status=1 ;;
    rows-tip|rows-start)
      # The reproductions of every task. rows-tip: the tip builds; rows-start:
      # the start builds pb2-*, the ordinary sets only (no AddressSanitizer
      # or Debug build exists at the start).
      case $stage in
        rows-tip)   c4=kbt-c4; c3=kbt-c3; zz=kbt-zz; out=$root/rows ;;
        rows-start) c4=pb2-c4; c3=pb2-c3; zz=pb2-zz; out=$root/rows-start ;;
      esac
      rm -rf "$out"; mkdir -p "$out"
      step() { echo "$(date '+%F %T') load $(cut -d' ' -f1 /proc/loadavg) $*" >> "$out/steps.log"; }
      step pb; sh "$repro_dir/PB-run.sh" "$out/pb" $c4 $c3 $zz > "$out/pb.log" 2>&1 || exit_status=1
      step ob44; mkdir -p "$out/ob44"
      sh "$repro_dir/OB44-mixin-stub-layout/run.sh" "$out/ob44/out" $c4 $c3 $zz > "$out/ob44/run.txt" 2>&1 || exit_status=1
      sh "$repro_dir/OB44-mixin-stub-layout/run-rakudo.sh" "$out/ob44/out" $c4 $c3 $zz > "$out/ob44/run-rakudo.txt" 2>&1 || exit_status=1
      sh "$repro_dir/OB44-mixin-stub-layout/run-repossess.sh" "$out/ob44/out-repossess" $c4 $c3 $zz > "$out/ob44/run-repossess.txt" 2>&1 || exit_status=1
      wait_for_load
      step kb2; sh "$repro_dir/KB2-repossession/run.sh" "$out/kb2-rows" $c4 $c3 $zz > "$out/kb2-rows.log" 2>&1 || exit_status=1
      sh "$repro_dir/KB2-repossession/run-part2.sh" "$out/kb2-part2" $c4 $c3 $zz > "$out/kb2-part2.log" 2>&1 || exit_status=1
      wait_for_load
      step kb3; sh "$repro_dir/KB3-p6opaque/run.sh" "$out/kb3" $c4 $zz > "$out/kb3.log" 2>&1 || exit_status=1
      sh "$repro_dir/KB3-p6opaque/run-raku.sh" "$out/kb3" $c4 $zz > "$out/kb3-raku.log" 2>&1 || exit_status=1
      wait_for_load
      step kb5; mkdir -p "$out/kb5"
      zsh "$repro_dir/KB5-spesh/run.sh" "$out/kb5" $c4 $zz > "$out/kb5.log" 2>&1 || exit_status=1
      zsh "$bench_dir/kb-spesh-raw/fix/run-raku.sh" "$out/kb5" $c4 $zz > "$out/kb5-raku.log" 2>&1 || exit_status=1
      zsh "$bench_dir/kb-spesh-raw/fix/probes.sh" "$out/kb5-probes.txt" $c4 $zz > "$out/kb5-probes.log" 2>&1 || exit_status=1
      wait_for_load
      step kb4; kb4=$repro_dir/KB4-nativecall
      sh "$kb4/run.sh" "$out/kb4-nqp" $c4 $zz > "$out/kb4-nqp.log" 2>&1 || exit_status=1
      sh "$kb4/fix/run-fix.sh" "$out/kb4-raku" $c4 $zz > "$out/kb4-raku.log" 2>&1 || exit_status=1
      KB2_ONLY=fresh sh "$repro_dir/KB2-repossession/run-part2.sh" "$out/kb2-fresh" $c4 $zz > "$out/kb2-fresh.log" 2>&1 || exit_status=1
      wait_for_load
      step kb6; sh "$repro_dir/KB6-small/fix/run-fix.sh" "$out/kb6-rows" rows $c4 $zz > "$out/kb6-rows.log" 2>&1 || exit_status=1
      sh "$repro_dir/KB6-small/fix/run-fix.sh" "$out/kb6-ob121" ob121 $c4 $zz > "$out/kb6-ob121.log" 2>&1 || exit_status=1
      step last-wave
      lw=$bench_dir/kb-last-wave-raw
      lw_out=$out/last-wave-probes.txt; : > "$lw_out"
      { echo "## ob182-coerce-us.nqp"; zsh $lw/probes/run-probe.sh $lw/probes/ob182-coerce-us.nqp $c4 $zz
        echo "## ob32-contexts.nqp (the review's, OB32's uint outcome into five register kinds)"; zsh $lw/probes/run-probe.sh $lw/probes/ob32-contexts.nqp $c4 $zz
        echo "## elems-typeobj-hot.nqp (the review's)"; zsh $lw/probes/run-probe.sh $lw/probes/elems-typeobj-hot.nqp $c4 $zz
        echo "## elems-concrete-hot.nqp"; zsh $lw/probes/run-probe.sh $lw/probes/elems-concrete-hot.nqp $c4 $zz
        for op in unbox_i decont_i unbox_u decont_u unbox_n decont_n unbox_s decont_s; do
          echo "## unbox-typeobj-hot.nqp KBW_OP=$op"; zsh $lw/probes/run-probe.sh $lw/probes/unbox-typeobj-hot.nqp $c4 $zz -- KBW_OP=$op
          zsh $lw/probes/run-probe.sh $lw/probes/unbox-typeobj-hot.nqp $c4 $zz -- KBW_OP=$op KBW_CONCRETE=1
        done
        echo "## spesh log: elems_of on a concrete array"; zsh $lw/probes/spesh-check.sh $lw/probes/elems-concrete-hot.nqp elems_of $c4 $zz
        echo "## spesh log: elems_of on a type object"; zsh $lw/probes/spesh-check.sh $lw/probes/elems-typeobj-hot.nqp elems_of $c4 $zz
        for op in unbox_i decont_i unbox_u decont_u unbox_n decont_n unbox_s decont_s; do
          echo "## spesh log: $op on a boxed value"; zsh $lw/probes/spesh-check.sh $lw/probes/unbox-typeobj-hot.nqp $op $c4 $zz -- KBW_OP=$op KBW_CONCRETE=1
          echo "## spesh log: $op on a type object"; zsh $lw/probes/spesh-check.sh $lw/probes/unbox-typeobj-hot.nqp $op $c4 $zz -- KBW_OP=$op
        done
        echo "## ob188 (run-ob188.sh)"; zsh $lw/ob188/run-ob188.sh $c4 $zz
      } >> "$lw_out" 2>&1
      sed -i -e "s|$moarvm_dir|<MoarVM>|g" -e "s|$HOME|<home>|g" "$lw_out"
      if [ $stage = rows-tip ]; then
        # The AddressSanitizer and Debug sets, tip only.
        wait_for_load
        step kb2-asan
        ASAN_OPTIONS=$asan_options KB2_NQP_BIN=$asan_nqp sh "$repro_dir/KB2-repossession/run.sh" "$out/kb2-rows-asan" kbt-a4 kbt-az > "$out/kb2-rows-asan.log" 2>&1 || exit_status=1
        ASAN_OPTIONS=$asan_options KB2_LEAK_ASAN_OPTIONS=$leak_options KB2_NQP_BIN=$asan_nqp sh "$repro_dir/KB2-repossession/run-part2.sh" "$out/kb2-part2-asan" kbt-a4 kbt-az > "$out/kb2-part2-asan.log" 2>&1 || exit_status=1
        step kb2-debug
        sh "$repro_dir/KB2-repossession/run.sh" "$out/kb2-debug-rows" kbt-d4 > "$out/kb2-debug-rows.log" 2>&1 || exit_status=1
        sh "$repro_dir/KB2-repossession/run-part2.sh" "$out/kb2-debug-part2" kbt-d4 > "$out/kb2-debug-part2.log" 2>&1 || exit_status=1
        wait_for_load
        step kb3-asan-debug
        ASAN_OPTIONS=$asan_options KB3_LEAK_ASAN_OPTIONS=$leak_options KB3_NQP_BIN=$asan_nqp sh "$repro_dir/KB3-p6opaque/run.sh" "$out/kb3-asan" kbt-a4 kbt-az > "$out/kb3-asan.log" 2>&1 || exit_status=1
        sh "$repro_dir/KB3-p6opaque/run.sh" "$out/kb3-debug" kbt-d4 > "$out/kb3-debug.log" 2>&1 || exit_status=1
        wait_for_load
        step kb5-asan; mkdir -p "$out/kb5-asan"
        KB5_NQP_BIN=$asan_nqp zsh "$repro_dir/KB5-spesh/run.sh" "$out/kb5-asan" kbt-a4 kbt-az > "$out/kb5-asan.log" 2>&1 || exit_status=1
        KB5_RAKUDO_BIN=$asan_rakudo zsh "$bench_dir/kb-spesh-raw/fix/run-raku.sh" "$out/kb5-asan" kbt-a4 kbt-az > "$out/kb5-asan-raku.log" 2>&1 || exit_status=1
        wait_for_load
        step kb4-asan
        ASAN_OPTIONS=detect_leaks=0:allocator_may_return_null=1 KB4_NQP_BIN=$asan_nqp sh "$kb4/run.sh" "$out/kb4-nqp-asan" kbt-a4 > "$out/kb4-nqp-asan.log" 2>&1 || exit_status=1
        ASAN_OPTIONS=detect_leaks=1:allocator_may_return_null=1 KB4_ONLY=rows KB4_NQP_BIN=$asan_nqp sh "$kb4/run.sh" "$out/kb4-nqp-rows-leak" kbt-a4 > "$out/kb4-nqp-rows-leak.log" 2>&1 || exit_status=1
        ASAN_OPTIONS=detect_leaks=0 KB4_ONLY=leaks KB4_LEAK_ASAN_OPTIONS=detect_leaks=1 KB4_NQP_BIN=$asan_nqp sh "$kb4/run.sh" "$out/kb4-nqp-leaks" kbt-a4 > "$out/kb4-nqp-leaks.log" 2>&1 || exit_status=1
        ASAN_OPTIONS=detect_leaks=0 KB4_SETTINGS=spesh KB4_RAKUDO_BIN=$asan_rakudo sh "$kb4/fix/run-fix.sh" "$out/kb4-raku-asan" kbt-a4 > "$out/kb4-raku-asan.log" 2>&1 || exit_status=1
        ASAN_OPTIONS=detect_leaks=1 KB4_SETTINGS=spesh KB4_RAKUDO_BIN=$asan_rakudo sh "$kb4/fix/run-fix.sh" "$out/kb4-raku-asan-leak" kbt-a4 > "$out/kb4-raku-asan-leak.log" 2>&1 || exit_status=1
        wait_for_load
        step kb4-suites; mkdir -p "$out/kb4-suites"
        sh "$bench_dir/kb-nativecall-raw/fix-wave/suite.sh" kbt-zz "$out/kb4-suites/suite-zz.txt" || exit_status=1
        ASAN_OPTIONS=detect_leaks=0 KBN_RAKUDO_BIN=$asan_rakudo sh "$bench_dir/kb-nativecall-raw/fix-wave/suite.sh" kbt-a4 "$out/kb4-suites/suite-a4-noleak.txt" || exit_status=1
        : > "$out/kb4-suites/nqp-nativecall.txt"
        for prefix in kbt-zz kbt-a4; do
          runner=/tmp/claude-1000/tune-zig-prefix/bin/nqp-m
          [ "$prefix" = kbt-a4 ] && runner=$asan_nqp
          echo "== $prefix" >> "$out/kb4-suites/nqp-nativecall.txt"
          ( cd "$nqp_dir" && ulimit -c 0 && env ASAN_OPTIONS=detect_leaks=0 LD_LIBRARY_PATH=$prefix_root/$prefix/lib timeout 600 prove -e "$runner" t/nativecall/01-basic.t ) >> "$out/kb4-suites/nqp-nativecall.txt" 2>&1
        done
        for file in "$out"/kb4-suites/*.txt; do sed -i -e "s|$moarvm_dir|<MoarVM>|g" -e "s|$HOME|<home>|g" "$file"; done
        wait_for_load
        step kb6-asan-debug-shim
        sh "$repro_dir/KB6-small/fix/run-fix.sh" "$out/kb6-rows" rows kbt-a4 kbt-az > "$out/kb6-rows-asan.log" 2>&1 || exit_status=1
        sh "$repro_dir/KB6-small/fix/run-fix.sh" "$out/kb6-ob121" ob121 kbt-a4 kbt-d4 > "$out/kb6-ob121-asan-debug.log" 2>&1 || exit_status=1
        sh "$repro_dir/KB6-small/fix/run-fix.sh" "$out/kb6-shim" shim kbs-nb kbt-nm > "$out/kb6-shim.log" 2>&1 || exit_status=1
        step last-wave-asan
        lw_out=$out/last-wave-probes-asan.txt; : > "$lw_out"
        { echo "## ob182-coerce-us.nqp"; zsh $lw/probes/run-probe.sh $lw/probes/ob182-coerce-us.nqp kbt-a4 kbt-az
          echo "## elems-typeobj-hot.nqp (the review's)"; zsh $lw/probes/run-probe.sh $lw/probes/elems-typeobj-hot.nqp kbt-a4 kbt-az
          for op in unbox_i decont_i unbox_u decont_u unbox_n decont_n unbox_s decont_s; do
            echo "## unbox-typeobj-hot.nqp KBW_OP=$op"; zsh $lw/probes/run-probe.sh $lw/probes/unbox-typeobj-hot.nqp kbt-a4 kbt-az -- KBW_OP=$op
          done
          echo "## ob188 (run-ob188.sh)"; zsh $lw/ob188/run-ob188.sh kbt-a4 kbt-az
        } >> "$lw_out" 2>&1
        sed -i -e "s|$moarvm_dir|<MoarVM>|g" -e "s|$HOME|<home>|g" "$lw_out"
      fi
      step done ;;
    ob56)
      out=$root/ob56; rm -rf "$out"
      zsh "$bench_dir/kb-spesh-raw/ob56/run-ob56.sh" "$out" 10 kbt-d4 > "$root/ob56.log" 2>&1 || exit_status=1
      zsh "$bench_dir/kb-spesh-raw/ob56/run-ob56.sh" "$out" 10 kbt-a4 "$asan_rakudo" >> "$root/ob56.log" 2>&1 || exit_status=1
      zsh "$bench_dir/kb-spesh-raw/ob56/run-ob56.sh" "$out" 10 kbt-az "$asan_rakudo" >> "$root/ob56.log" 2>&1 || exit_status=1
      zsh "$bench_dir/kb-spesh-raw/ob56/run-ob56.sh" "$out" 10 kbt-zz >> "$root/ob56.log" 2>&1 || exit_status=1 ;;
    diff-c4-zz|diff-c3-zz|diff-kb5-c4|diff-kb5-zz|diff-start-zz)
      case $stage in
        diff-c4-zz)    base_name=kbt-c4; head_name=kbt-zz ;;
        diff-c3-zz)    base_name=kbt-c3; head_name=kbt-zz ;;
        diff-kb5-c4)   base_name=kb5-c4; head_name=kbt-c4 ;;
        diff-kb5-zz)   base_name=kb5-zz; head_name=kbt-zz ;;
        diff-start-zz) base_name=pb2-zz; head_name=kbt-zz ;;
      esac
      start_seconds=$(date +%s)
      sh tools/bench/repr/diff.sh --programs=all --base="$prefix_root/$base_name" --head="$prefix_root/$head_name" --out="$root/$stage" > "$root/$stage.log" 2>&1; exit_status=$?
      echo "exit=$exit_status after $(( $(date +%s) - start_seconds )) s" >> "$root/$stage.log" ;;
    suites)
      sh "$bench_dir/pb-maketest-driver.sh" "$root/suites" nqp:kbt-c4 nqp:kbt-zz nqp:kbt-d4 nqp:kbt-sf rakudo:kbt-c4 rakudo:kbt-zz rakudo:kbt-d4 > "$root/suites.log" 2>&1; exit_status=$?
      {
        for name in kbt-c4 kbt-zz kbt-d4 kbt-sf; do
          cmp "$root/suites/nqp-$name.list" "$bench_dir/pb-base-raw/suites/nqp-pb0-zz.list" > /dev/null 2>&1; list_status=$?
          echo "nqp verdict list of $name against the base's (pb0-zz): cmp exit $list_status"
        done
        for name in kbt-c4 kbt-zz kbt-d4; do
          cmp "$root/suites/rakudo-$name.list" "$bench_dir/pb-base-raw/suites/rakudo-pb0-zz.list" > /dev/null 2>&1; list_status=$?
          echo "rakudo verdict list of $name against the base's (pb0-zz): cmp exit $list_status"
          diff "$bench_dir/pb-base-raw/suites/rakudo-pb0-zz.list" "$root/suites/rakudo-$name.list" | sed 's/^/  /'
        done
        for text in "P6opaque's layout needs an object of" "missing attribute name" "changed while the type was composed" "Incompatible attribute layouts" \
            "is already composed" "must compose" "Serialization error" "already built" "Internal error: an inlined member" "panic" "oops" "AddressSanitizer"; do
          echo "lines with '$text' in the suites' outputs: $(cat "$root/suites/"*.out | grep -c -- "$text")"
        done
      } > "$root/suites/lists-cmp.txt" 2>&1 ;;
    builds-under)
      sh "$bench_dir/pb-survey-raw/run-survey.sh" "$prefix_root/kbt-zz/lib" "$work_dir/kbt-zz" nqp-build rakudo-build > "$root/builds-under-kbt-zz.log" 2>&1; exit_status=$?
      mkdir -p "$root/builds-under-kbt-zz"
      for log_name in stages.log nqp-build.configure.out nqp-build.out rakudo-build.configure.out rakudo-build.out; do
        command cp -f "$work_dir/kbt-zz/log/$log_name" "$root/builds-under-kbt-zz/$log_name" || exit_status=1
      done
      rm -rf "${work_dir:?}/kbt-zz/nqp" "${work_dir:?}/kbt-zz/rakudo" ;;
    asan-suites)
      test_memory=${KBA_TEST_MEMORY:?set KBA_TEST_MEMORY to what is free, with headroom}
      limit_bytes=$(numfmt --from=iec "$test_memory")
      rm -f "$work_dir/asan-guard-stop"
      sh "$bench_dir/kb-asan-raw/memory-guard.sh" "$work_dir/asan" "$limit_bytes" "$root/asan-memory-guard.log" "$work_dir/asan-guard-stop" &
      guard_pid=$!
      KBA_BUILD_MEMORY=$test_memory KBA_TEST_MEMORY=$test_memory TEST_JOBS=4 sh "$bench_dir/kb-asan-raw/run-suites.sh" kbt-az "$work_dir/asan" \
          nqp-build nqp-test nqp-install rakudo-build rakudo-test > "$root/asan-suites.log" 2>&1; exit_status=$?
      touch "$work_dir/asan-guard-stop"; wait "$guard_pid"
      mkdir -p "$root/asan-suites"
      command cp -f "$work_dir/asan/log/"*.out "$work_dir/asan/log/"*.list "$work_dir/asan/log/stages.log" "$root/asan-suites/" 2>> "$root/asan-suites.log"
      command cp -rf "$work_dir/asan/log/asan" "$root/asan-suites/reports" 2>> "$root/asan-suites.log"
      rm -rf "${work_dir:?}/asan/nqp" "${work_dir:?}/asan/rakudo" ;;
    cleanup)
      out=$root/cleanup; mkdir -p "$out" "$out/tmp"
      stage_start_stamp=$(date '+%F %T')
      for spec in "kbt-c4 20" "kbt-zz 20" "kbt-cs 100 --stress" "kbt-zs 100 --stress" "kbt-gs 100 --stress"; do
        # shellcheck disable=SC2086
        set -- $spec
        wait_for_load; load_before=$(cut -d' ' -f1 /proc/loadavg)
        start_stamp=$(date '+%F %T')
        TMPDIR="$out/tmp" sh tools/bench/gc/cleanup.sh --prefix="$prefix_root/$1" --runs="$2" $3 > "$out/$1.out" 2> "$out/$1.err"
        run_status=$?
        [ $run_status = 0 ] || exit_status=1
        printf '%s\t%s\texit %s\tload %s\tstart %s\tend %s\t%s\n' "$1" "--runs=$2 $3" $run_status "$load_before" "$start_stamp" "$(date '+%F %T')" "$(grep '^passed ' "$out/$1.out")" >> "$out/runs.tsv"
      done
      coredumpctl list --no-pager --since "$stage_start_stamp" > "$out/coredumpctl-list.txt" 2>&1 ;;
    instructions)
      rm -rf "$root/instructions"
      sh "$bench_dir/pb-bench-instructions.sh" "$root/instructions" 3 pb2-zz kbt-zz > "$root/instructions.log" 2>&1; exit_status=$? ;;
    cost)
      mkdir -p "$root/cost"
      sh "$bench_dir/kb-spesh-raw/evidence-cost.sh" pb2-c4 kbt-c4 "$root/cost/cost-c4.txt" || exit_status=1
      wait_for_load
      sh "$bench_dir/kb-spesh-raw/evidence-cost.sh" pb2-zz kbt-zz "$root/cost/cost-zz.txt" || exit_status=1
      wait_for_load
      # kb-repossession-raw/evidence-tip.sh's cost rows that evidence-cost.sh
      # has not: 200,000 mixins in Raku.
      {
        echo "load before: $(cut -d' ' -f1-3 /proc/loadavg)"
        for name in pb2-c4 kbt-c4 pb2-zz kbt-zz; do
          echo "== 200,000 mixins in Raku, $name"
          ( cd "$rakudo_dir" && env LD_LIBRARY_PATH="$prefix_root/$name/lib" perf stat -x, -e instructions:u -r 5 ./rakudo-m -e 'my role R { }; my $s = 0; for ^200_000 { my $x = 42 but R; $s++ }; say $s' 2>&1 )
        done
        echo "load after: $(cut -d' ' -f1-3 /proc/loadavg)"
      } > "$root/cost/cost-mixins.txt" 2>&1
      wait_for_load
      python3 "$bench_dir/kb-repossession-raw/start-cost.py" "$rakudo_dir" 60 pb2-zz="$prefix_root/pb2-zz/lib" kb5-zz="$prefix_root/kb5-zz/lib" kbt-zz="$prefix_root/kbt-zz/lib" > "$root/cost/start-cost.txt" 2>&1 || exit_status=1
      echo "load after: $(cut -d' ' -f1-3 /proc/loadavg)" >> "$root/cost/start-cost.txt" ;;
    *) log "unknown stage $stage"; exit 64 ;;
  esac
  log "$stage end exit $exit_status"
done
# (Corrected after the run: the cleanup stage's `set --` replaced "$*", so the
# line of 2026-12-10 13:26:53 reads "done: kbt-gs 100 --stress"; the stage loop
# had been expanded before, and every stage ran.)
log "master.sh done: $all_stages"
