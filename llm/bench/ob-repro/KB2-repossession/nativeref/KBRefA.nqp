# KB2, OB50: a NativeRef type whose primitive kind and reference kind the
# compilation takes from its environment (KB2_REF_PRIMITIVE: int, uint (an
# unsigned 64-bit type of this file), num or str; KB2_REF_KIND: lexical,
# attribute or positional). The file's text is
# the same for every choice (see width/KBWidthA.nqp). The type is made in a
# BEGIN block and kept in KBRefHolder's stash.
native kb_ref_uint64 is repr('P6int') { }
class KBRefHolder { }
BEGIN {
    nqp::composetype(kb_ref_uint64, nqp::hash('integer', nqp::hash('bits', 64, 'unsigned', 1)));
    my $primitive := nqp::atkey(nqp::getenvhash(), 'KB2_REF_PRIMITIVE');
    my $kind      := nqp::atkey(nqp::getenvhash(), 'KB2_REF_KIND');
    my $type := KBRefHolder.HOW.new_type(:name('KBRef'), :repr('NativeRef'));
    nqp::composetype($type, nqp::hash('nativeref', nqp::hash(
        'type', $primitive eq 'num' ?? num !! $primitive eq 'str' ?? str !! $primitive eq 'uint' ?? kb_ref_uint64 !! int,
        'refkind', $kind)));
    nqp::bindkey(KBRefHolder.WHO, 'KBRef', $type);
}
