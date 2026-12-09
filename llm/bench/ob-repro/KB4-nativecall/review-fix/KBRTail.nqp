# Review of Task 4's fix (2026-12-09), OB151: a compilation unit whose last
# STable row is a CStruct with one inlined CArray member. Compiled by an
# unfixed prefix it has no tail; the fixed reader then reads the padding of
# the STables data. KBR_PAD (read at compile time) adds that many int8
# members after the array, which moves the row's end through the alignment.
native kbr_int8 is repr('P6int') { }
class KBRHolder { has $!sample; }
BEGIN {
    nqp::composetype(kbr_int8, nqp::hash('integer', nqp::hash('bits', 8, 'unsigned', 0)));
    my $array_type := KBRHolder.HOW.new_type(:name('KBRInt8Array'), :repr('CArray'));
    nqp::composetype($array_type, nqp::hash('array', nqp::hash('type', kbr_int8)));
    my @members := [nqp::hash('name', '@!a', 'type', $array_type, 'inlined', 1, 'dimensions', nqp::list_i(3))];
    my $pad := +nqp::ifnull(nqp::atkey(nqp::getenvhash(), 'KBR_PAD'), 0);
    my $i := 0;
    while $i < $pad { nqp::push(@members, nqp::hash('name', '$!p' ~ $i, 'type', kbr_int8)); $i++ }
    my $struct := KBRHolder.HOW.new_type(:name('KBRTailLast'), :repr('CStruct'));
    nqp::composetype($struct, nqp::hash('attribute', [[$struct, @members, []]]));
    nqp::bindkey(KBRHolder.WHO, 'KBRTailLast', $struct);
}
