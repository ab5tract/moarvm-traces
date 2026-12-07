# KB2, OB45: an array of the type is filled, then KBKindB.moarvm is loaded,
# whose repossession stores the element kind its compilation saw. The
# elements are then read as each register kind; a kind the array type does
# not have is refused by the VM. An integer read is printed only as "the
# values pushed" or not, since what it reads may be the bytes of a pointer.
use KBKindA;
my $kind := nqp::atkey(nqp::getenvhash(), 'KB2_ELEMENTS');
my $arr := nqp::create(KBArr);
if $kind eq 'obj' { nqp::push($arr, 'one'); nqp::push($arr, 'two'); nqp::push($arr, 'three'); }
elsif $kind eq 'str' { nqp::push_s($arr, 'one'); nqp::push_s($arr, 'two'); nqp::push_s($arr, 'three'); }
elsif $kind eq 'num' { nqp::push_n($arr, 1.5e0); nqp::push_n($arr, 2.5e0); nqp::push_n($arr, 3.5e0); }
else { nqp::push_i($arr, 1); nqp::push_i($arr, 2); nqp::push_i($arr, 3); }
sub show($label) {
    my $out := $label ~ ': elems=' ~ nqp::elems($arr);
    try {
        my $pushed := nqp::atpos_i($arr, 0) == 1 && nqp::atpos_i($arr, 1) == 2 && nqp::atpos_i($arr, 2) == 3;
        $out := $out ~ ' as int: ' ~ ($pushed ?? '1,2,3' !! 'other values');
        CATCH { $out := $out ~ ' as int: refused' }
    }
    try { $out := $out ~ ' as num: ' ~ nqp::atpos_n($arr, 0) ~ ',' ~ nqp::atpos_n($arr, 2); CATCH { $out := $out ~ ' as num: refused' } }
    try { $out := $out ~ ' as str: ' ~ nqp::atpos_s($arr, 0) ~ ',' ~ nqp::atpos_s($arr, 2); CATCH { $out := $out ~ ' as str: refused' } }
    say($out);
}
show('before');
nqp::loadbytecode('KBKindB.moarvm');
show('after ');
try { say('as obj: ' ~ nqp::atpos($arr, 0) ~ ',' ~ nqp::atpos($arr, 2)); CATCH { say('as obj: refused') } }
nqp::force_gc();
say('survived gc');
