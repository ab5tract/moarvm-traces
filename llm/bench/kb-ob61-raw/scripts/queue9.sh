#!/bin/sh
# queue9.sh: one process at a time. After cgc-full ends and prot is built:
# a sanity run of prot, then prot (C collector, list pages below items
# read-only) on the full file, then the all-C build allc.
O=<home>/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM/.superpowers/ob61
until grep -q '^done' $O/runs/cgc-full/rate.tsv 2>/dev/null; do sleep 15; done
until grep -q '	prot	' $O/builds/builds.tsv 2>/dev/null; do sleep 15; done
cd <home>/code/raku/x.core/zmoarz/rakudo
ASAN_OPTIONS=detect_leaks=0:allocator_may_return_null=1 LD_LIBRARY_PATH=$O/prot/lib   <home>/code/raku/x.core/zmoarz/rakudo/nqp/MoarVM/.superpowers/pb/kba-zz/bin/rakudo-m   -e 'my @a; for ^300000 { @a.push: [$_, ~$_] }; my %h = @a.map({ ~.[0] => $_ }); say %h.elems' > $O/runs/prot-sanity.txt 2>&1
echo "exit $?" >> $O/runs/prot-sanity.txt
$O/scripts/rate.sh prot-full $O/prot/lib 25 t/12-rakuast/sub.rakutest
[ -e $O/queue.stop ] && exit 0
$O/scripts/rate.sh allc-full $O/allc/lib 25 t/12-rakuast/sub.rakutest
