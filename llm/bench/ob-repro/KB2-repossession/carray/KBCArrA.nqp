# KB2, OB50: a CArray type whose element type the compilation takes from
# its environment (KB2_ELEMENTS: int8, int64 or num64). The file's text is
# the same for every choice (see width/KBWidthA.nqp). The type is made in a
# BEGIN block (a CArray type cannot be composed without its element type)
# and kept in KBCArrHolder's stash.
native kb_element_int8  is repr('P6int') { }
native kb_element_int64 is repr('P6int') { }
native kb_element_num64 is repr('P6num') { }
class KBCArrHolder { }
BEGIN {
    nqp::composetype(kb_element_int8,  nqp::hash('integer', nqp::hash('bits', 8,  'unsigned', 0)));
    nqp::composetype(kb_element_int64, nqp::hash('integer', nqp::hash('bits', 64, 'unsigned', 0)));
    nqp::composetype(kb_element_num64, nqp::hash('float', nqp::hash('bits', 64)));
    my $kind := nqp::atkey(nqp::getenvhash(), 'KB2_ELEMENTS');
    my $type := KBCArrHolder.HOW.new_type(:name('KBCArr'), :repr('CArray'));
    nqp::composetype($type, nqp::hash('array', nqp::hash('type',
        $kind eq 'int8' ?? kb_element_int8 !! $kind eq 'num64' ?? kb_element_num64 !! kb_element_int64)));
    nqp::bindkey(KBCArrHolder.WHO, 'KBCArr', $type);
}
