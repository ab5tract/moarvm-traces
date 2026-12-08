# KB2, OB51: a type whose REPR the compilation takes from its environment
# (KB2_REPR: P6int, an 8-bit integer type; P6num, a 32-bit num type; or
# P6opaque, a class with two attributes). The file's text is the same for
# every choice (see width/KBWidthA.nqp). The type is made in a BEGIN block
# and kept in KBReprHolder's stash.
class KBReprHolder { has $!sample; }
BEGIN {
    my $repr := nqp::atkey(nqp::getenvhash(), 'KB2_REPR');
    my $type := KBReprHolder.HOW.new_type(:name('KBRepr'), :repr($repr));
    if $repr eq 'P6int' {
        nqp::composetype($type, nqp::hash('integer', nqp::hash('bits', 8, 'unsigned', 0)));
    }
    elsif $repr eq 'P6num' {
        nqp::composetype($type, nqp::hash('float', nqp::hash('bits', 32)));
    }
    else {
        my $attribute_type := nqp::atpos(KBReprHolder.HOW.attributes(KBReprHolder, :local), 0).WHAT;
        $type.HOW.add_attribute($type, $attribute_type.new(:name('$!first')));
        $type.HOW.add_attribute($type, $attribute_type.new(:name('$!second')));
        $type.HOW.add_parent($type, NQPMu);
        $type.HOW.compose($type);
    }
    nqp::bindkey(KBReprHolder.WHO, 'KBRepr', $type);
}
