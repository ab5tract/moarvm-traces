# KB2, P9 of Task 3 (kb-p6opaque.md): a repossession that gives a
# MultiDimArray type its first layout. KBMultiA's type is not composed in
# this process (KB2_DIMENSIONS=none at its compilation): it has no REPR
# data, and no array of it can be made. Then KBMultiB.moarvm is loaded,
# whose repossession stores two dimensions of int8. An object of this REPR
# has one size whatever the type's REPR data says, so the type must keep
# the size it has: arrays are made, bound, read and collected.
use KBMultiA;
my $type := nqp::atkey(KBMultiHolder.WHO, 'KBMulti');
sub show($label) {
    try {
        my $array := nqp::create($type);
        nqp::setdimensions($array, nqp::list_i(2, 4));
        nqp::bindposnd_i($array, nqp::list_i(1, 3), 9);
        say($label ~ ': an array of 2 by 4: dimensions=' ~ nqp::numdimensions($array) ~ ' element=' ~ nqp::atposnd_i($array, nqp::list_i(1, 3)));
        CATCH { say($label ~ ': an array of 2 by 4: refused (' ~ ~$! ~ ')') }
    }
}
show('before');
try {
    nqp::loadbytecode('KBMultiB.moarvm');
    say('loaded without an exception');
    CATCH { say('refused: ' ~ ~$!); }
}
show('after ');
my @kept;
my int $made := 0;
try {
    while $made < 100000 {
        my $array := nqp::create($type);
        nqp::setdimensions($array, nqp::list_i(2, 4));
        nqp::bindposnd_i($array, nqp::list_i(1, 3), 5);
        if $made % 1000 == 0 { nqp::push(@kept, $array); }
        $made := $made + 1;
    }
    CATCH { }
}
nqp::force_gc();
my int $right := 0;
for @kept { if nqp::atposnd_i($_, nqp::list_i(1, 3)) == 5 { $right := $right + 1; } }
say('arrays made: ' ~ $made ~ '; of ' ~ nqp::elems(@kept) ~ ' kept, ' ~ $right ~ ' read back');
say('survived gc');
