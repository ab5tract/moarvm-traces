# KB2, OB50: an array of KBMultiA's type is made with the dimensions the
# type has in this process (KB2_DIMENSIONS: 4 elements, or 2 by 4) and 7 is
# bound to its last element. Then KBMultiB.moarvm is loaded, whose
# repossession stores the dimensions and the element type its compilation
# saw (or nothing: OB55). The load is tried, so that what the type is
# afterwards shows.
use KBMultiA;
my $type := nqp::atkey(KBMultiHolder.WHO, 'KBMulti');
my $dimensions := +nqp::atkey(nqp::getenvhash(), 'KB2_DIMENSIONS');
my $arr := nqp::create($type);
my $indices := $dimensions == 1 ?? nqp::list_i(3) !! nqp::list_i(1, 3);
nqp::setdimensions($arr, $dimensions == 1 ?? nqp::list_i(4) !! nqp::list_i(2, 4));
sub show($label) {
    my $out := $label ~ ': dimensions=' ~ nqp::numdimensions($arr);
    try { $out := $out ~ ' the element bound: ' ~ nqp::atposnd_i($arr, $indices); CATCH { $out := $out ~ ' the element bound: refused (' ~ ~$! ~ ')' } }
    say($out);
}
nqp::bindposnd_i($arr, $indices, 7);
show('before');
try {
    nqp::loadbytecode('KBMultiB.moarvm');
    say('loaded without an exception');
    CATCH { say('refused: ' ~ ~$!); }
}
show('after ');
try {
    my $new := nqp::create($type);
    nqp::setdimensions($new, $dimensions == 1 ?? nqp::list_i(4) !! nqp::list_i(2, 4));
    nqp::bindposnd_i($new, $indices, 9);
    say('a new array of the same dimensions: element=' ~ nqp::atposnd_i($new, $indices));
    CATCH { say('a new array of the same dimensions: refused (' ~ ~$! ~ ')') }
}
nqp::force_gc();
say('survived gc');
