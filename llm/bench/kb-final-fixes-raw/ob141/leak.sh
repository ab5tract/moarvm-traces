#!/bin/sh
# leak.sh PREFIX...: the review's I1 run (kb-reviews.md, "OB78 and OB92,
# reviewed 2026-12-10") with LeakSanitizer on, for "After the review of OB78"
# (kb-final-fixes.md); this copy, for "OB141, after the review of OB198", writes to leak/ next
# to it and works in kbl-work/leak. Per ASan prefix, with --full-cleanup and
#   ASAN_OPTIONS=detect_leaks=1:allocator_may_return_null=1:exitcode=66
# kba-zz's nqp-m and rakudo-m, run against PREFIX/lib, run:
#   hello     nqp-m -e 'say("hello")'
#   nqp-*     five nqp test files (three of t/serialization, two of t/nqp)
#   rakudo    rakudo-m -e 'say "hello"'
# from a work directory in <MoarVM>/.superpowers/pb/kbl-work/leak. One report
# per program and prefix, leak-PREFIX-PROGRAM.txt in leak/ next to this script (home
# replaced by <home>); summary.tsv: prefix, program, exit status, the
# LeakSanitizer SUMMARY line, and the number of leak stacks that pass through
# worklist_add_index from stub_object or stub_stable.
ulimit -c 0
moarvm_dir=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM
nqp_dir=/home/longwalker/code/raku/x.core/zmoarz/rakudo/nqp
runner_dir=$moarvm_dir/.superpowers/pb/kba-zz/bin
out_dir=$moarvm_dir/traces/llm/bench/kb-final-fixes-raw/ob141/leak
work=$moarvm_dir/.superpowers/pb/kbl-work/leak
mkdir -p "$work" "$out_dir" || exit 1
cd "$work" || exit 1
run_one() {
  prefix=$1 program=$2; shift 2
  report=$out_dir/leak-$prefix-$program.txt
  env -u LD_PRELOAD -u RAKULIB -u NQP_LIB LD_LIBRARY_PATH="$moarvm_dir/.superpowers/pb/$prefix/lib" \
    ASAN_OPTIONS=detect_leaks=1:allocator_may_return_null=1:exitcode=66 \
    timeout -k 5 300 systemd-run --user --scope -q -p MemoryMax=4G "$@" > "$work/out.txt" 2>&1
  run_status=$?
  { echo "$prefix: $program: $* (cwd .superpowers/pb/kbl-work/leak): exit $run_status"; cat "$work/out.txt"; } | sed -e "s|$HOME|<home>|g" > "$report"
  summary=$(grep -m1 'SUMMARY: AddressSanitizer' "$report"); [ -n "$summary" ] || summary="no LeakSanitizer report"
  stub_stacks=$(awk '/^(Direct|Indirect) leak/ { if (in_stack && hit) n++; in_stack=1; hit=0; prev=""; next }
                     /in worklist_add_index/ { prev="wl"; next }
                     prev=="wl" && /in stub_(object|stable)/ { hit=1 }
                     { prev="" }
                     END { if (in_stack && hit) n++; print n+0 }' "$report")
  printf '%s\t%s\texit %s\t%s\tstub stacks %s\n' "$prefix" "$program" $run_status "$summary" "$stub_stacks" >> "$out_dir/summary.tsv"
}
for prefix in "$@"; do
  run_one "$prefix" hello "$runner_dir/nqp-m" --full-cleanup -e 'say("hello")'
  for test_file in serialization/01-basic.t serialization/03-closures.t serialization/04-repossession.t nqp/001-literals.t nqp/002-if.t; do
    run_one "$prefix" "nqp-$(echo "$test_file" | tr / -)" "$runner_dir/nqp-m" --full-cleanup "$nqp_dir/t/$test_file"
  done
  run_one "$prefix" rakudo "$runner_dir/rakudo-m" --full-cleanup -e 'say "hello"'
done
