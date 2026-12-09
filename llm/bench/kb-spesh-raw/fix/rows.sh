#!/bin/zsh
# rows.sh OUT_DIR ORDINARY_C4 ORDINARY_ZZ ASAN_A4: the KB5 rows (nqp and Raku) and
# KB3's run.sh/run-raku.sh big rows on the given prefixes, one after another.
# The AddressSanitizer prefix runs with the runners of kba-zz.
bench_dir=${0:A:h:h:h}
moarvm_dir=${bench_dir:h:h:h}
out_dir=${1:A}; c4=$2; zz=$3; a4=$4
kb5=$bench_dir/ob-repro/KB5-spesh
mkdir -p $out_dir/kb5 $out_dir/kb5-asan $out_dir/kb3
$kb5/run.sh $out_dir/kb5 $c4 $zz
${0:A:h}/run-raku.sh $out_dir/kb5 $c4 $zz
KB5_NQP_BIN=$moarvm_dir/.superpowers/pb/kba-zz/bin/nqp-m $kb5/run.sh $out_dir/kb5-asan $a4
KB5_RAKUDO_BIN=$moarvm_dir/.superpowers/pb/kba-zz/bin/rakudo-m ${0:A:h}/run-raku.sh $out_dir/kb5-asan $a4
$bench_dir/ob-repro/KB3-p6opaque/run.sh $out_dir/kb3 $c4 $zz
$bench_dir/ob-repro/KB3-p6opaque/run-raku.sh $out_dir/kb3 $c4 $zz
echo done
