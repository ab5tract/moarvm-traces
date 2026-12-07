# KB2, OB45: an array type whose element type the compilation takes from its
# environment (KB2_ELEMENTS: int8, int64, num, str or obj). The file's text
# is the same for every kind (see width/KBWidthA.nqp).
class KBArr is repr('VMArray') { }
BEGIN {
    my $kind := nqp::atkey(nqp::getenvhash(), 'KB2_ELEMENTS');
    my $element_type := $kind eq 'int8' ?? int8 !! $kind eq 'int64' ?? int !! $kind eq 'str' ?? str !! $kind eq 'num' ?? num !! NQPMu;
    nqp::composetype(KBArr, nqp::hash('array', nqp::hash('type', $element_type)));
}
