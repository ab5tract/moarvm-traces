# KB2, OB50: an array of KBCArrA's type is filled with three elements (its
# block has room for four of the size the type has in this process), then
# KBCArrB.moarvm is loaded, whose repossession stores the element size,
# kind and type its compilation saw. The load is tried, so that what the
# type is afterwards shows. The elements are then read and a fourth is
# bound.
use KBCArrA;
my $type := nqp::atkey(KBCArrHolder.WHO, 'KBCArr');
my $kind := nqp::atkey(nqp::getenvhash(), 'KB2_ELEMENTS');
my $arr := nqp::create($type);
sub show($label) {
    my $out := $label ~ ': elems=' ~ nqp::elems($arr);
    try {
        if $kind eq 'num64' {
            $out := $out ~ ' ' ~ (nqp::atpos_n($arr, 0) == 1.5e0 && nqp::atpos_n($arr, 1) == 2.5e0 && nqp::atpos_n($arr, 2) == 3.5e0 ?? '1.5,2.5,3.5' !! 'other values');
        }
        else {
            $out := $out ~ ' ' ~ (nqp::atpos_i($arr, 0) == 1 && nqp::atpos_i($arr, 1) == 2 && nqp::atpos_i($arr, 2) == 3 ?? '1,2,3' !! 'other values');
        }
        CATCH { $out := $out ~ ' the read is refused: ' ~ ~$! }
    }
    say($out);
}
if $kind eq 'num64' { nqp::bindpos_n($arr, 0, 1.5e0); nqp::bindpos_n($arr, 1, 2.5e0); nqp::bindpos_n($arr, 2, 3.5e0); }
else { nqp::bindpos_i($arr, 0, 1); nqp::bindpos_i($arr, 1, 2); nqp::bindpos_i($arr, 2, 3); }
show('before');
try {
    nqp::loadbytecode('KBCArrB.moarvm');
    say('loaded without an exception');
    CATCH { say('refused: ' ~ ~$!); }
}
show('after ');
try {
    if $kind eq 'num64' { nqp::bindpos_n($arr, 3, 4.5e0) } else { nqp::bindpos_i($arr, 3, 4) }
    say('bound the fourth element');
    CATCH { say('the bind of the fourth element is refused: ' ~ ~$!) }
}
show('after the bind');
nqp::force_gc();
say('survived gc');
