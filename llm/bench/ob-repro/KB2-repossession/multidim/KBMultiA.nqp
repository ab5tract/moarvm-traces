# KB2, OB50: a MultiDimArray type whose number of dimensions and element
# type the compilation takes from its environment (KB2_DIMENSIONS: 1, 2, or
# "none" for a type that is not composed and so has no REPR data;
# KB2_ELEMENTS: int8 or int64). The file's text is the same for every
# choice (see width/KBWidthA.nqp). The type is made in a BEGIN block and
# kept in KBMultiHolder's stash.
native kb_cell_int8 is repr('P6int') { }
class KBMultiHolder { }
BEGIN {
    nqp::composetype(kb_cell_int8, nqp::hash('integer', nqp::hash('bits', 8, 'unsigned', 0)));
    my $dimensions := nqp::atkey(nqp::getenvhash(), 'KB2_DIMENSIONS');
    my $kind       := nqp::atkey(nqp::getenvhash(), 'KB2_ELEMENTS');
    my $type := KBMultiHolder.HOW.new_type(:name('KBMulti'), :repr('MultiDimArray'));
    if $dimensions ne 'none' {
        nqp::composetype($type, nqp::hash('array', nqp::hash('dimensions', +$dimensions,
            'type', $kind eq 'int8' ?? kb_cell_int8 !! int)));
    }
    nqp::bindkey(KBMultiHolder.WHO, 'KBMulti', $type);
}
