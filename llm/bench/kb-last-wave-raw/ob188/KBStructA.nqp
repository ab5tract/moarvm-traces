# KB4, OB48: a compilation unit that defines a CStruct class and keeps it in
# a stash, so that its REPR data is serialized into KBStructA.moarvm. The
# struct has three int32 members and one Str member (a child object), so the
# serialized REPR data has a non-trivial name map and a child-object count.
native kb_member_int32 is repr('P6int') { }
class KBStructHolder { has $!sample; }
BEGIN {
    nqp::composetype(kb_member_int32, nqp::hash('integer', nqp::hash('bits', 32, 'unsigned', 0)));
    my $attribute_type := nqp::atpos(KBStructHolder.HOW.attributes(KBStructHolder, :local), 0).WHAT;
    my $type := KBStructHolder.HOW.new_type(:name('KBStruct'), :repr('CStruct'));
    $type.HOW.add_attribute($type, $attribute_type.new(:name('$!a'), :type(kb_member_int32)));
    $type.HOW.add_attribute($type, $attribute_type.new(:name('$!b'), :type(kb_member_int32)));
    $type.HOW.add_attribute($type, $attribute_type.new(:name('$!c'), :type(str)));
    $type.HOW.add_parent($type, NQPMu);
    $type.HOW.compose($type);
    nqp::bindkey(KBStructHolder.WHO, 'KBStruct', $type);
}
