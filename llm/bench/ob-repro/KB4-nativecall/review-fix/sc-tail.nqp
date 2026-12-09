# Review of Task 4's fix, OB151, by nqp::serialize: an SC whose last STable
# is a CStruct with one inlined CArray member, written by one prefix and read
# by another. KBR_MODE=write KBR_PAD=n writes sc-tail.blob and
# sc-tail.heap; KBR_MODE=read reads them into a fresh SC.
my $mode := nqp::atkey(nqp::getenvhash(), 'KBR_MODE');
if $mode eq 'write' {
    my $int8 := nqp::knowhow().new_type(:name('kbr_int8'), :repr('P6int'));
    nqp::composetype($int8, nqp::hash('integer', nqp::hash('bits', 8, 'unsigned', 0)));
    my $array_type := nqp::knowhow().new_type(:name('KBRInt8Array'), :repr('CArray'));
    nqp::composetype($array_type, nqp::hash('array', nqp::hash('type', $int8)));
    my @members := [nqp::hash('name', '@!a', 'type', $array_type, 'inlined', 1, 'dimensions', nqp::list_i(3))];
    my $pad := +nqp::ifnull(nqp::atkey(nqp::getenvhash(), 'KBR_PAD'), 0);
    my $i := 0;
    while $i < $pad { nqp::push(@members, nqp::hash('name', '$!p' ~ $i, 'type', $int8)); $i++ }
    my $struct := nqp::knowhow().new_type(:name('KBRTailLast'), :repr('CStruct'));
    nqp::composetype($struct, nqp::hash('attribute', [[$struct, @members, []]]));
    my $sc := nqp::createsc('KBR-SC-TAIL');
    my $index := 0;
    for [$int8, $array_type, $struct] {
        nqp::scsetobj($sc, $index++, $_);
        nqp::setobjsc($_, $sc);
    }
    my $heap := nqp::list_s();
    my $blob := nqp::serialize($sc, $heap);
    spurt('sc-tail.blob', $blob);
    my @lines;
    for $heap { nqp::push(@lines, nqp::isnull_s($_) ?? "\x[1]" !! $_) }
    spurt('sc-tail.heap', nqp::join("\n", @lines));
    say('written; size ' ~ nqp::nativecallsizeof($struct));
}
else {
    my $blob := slurp('sc-tail.blob');
    my $heap := nqp::list_s();
    for nqp::split("\n", slurp('sc-tail.heap')) {
        nqp::push_s($heap, $_ eq "\x[1]" ?? nqp::null_s() !! $_);
    }
    my $sc := nqp::createsc('KBR-SC-TAIL');
    try {
        nqp::deserialize($blob, $sc, $heap, nqp::list(), nqp::null());
        my $struct := nqp::scgetobj($sc, 2);
        say('read; size ' ~ nqp::nativecallsizeof($struct));
        my $view := nqp::getattr(nqp::create($struct), $struct, '@!a');
        say('elems ' ~ nqp::elems($view));
        CATCH { say('refused: ' ~ ~$!) }
    }
}
