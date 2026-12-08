# KB2, OB50: a class of one of the three C struct REPRs, taken with its
# members from the compilation's environment: KB2_STRUCT_REPR is CStruct,
# CPPStruct or CUnion; KB2_STRUCT_MEMBERS lists the members as name:type,
# comma separated, a type being int32, int64 or num64 ("a:int32,b:int32").
# The file's text is the same for every choice (see width/KBWidthA.nqp).
# The class is made through its meta-object in a BEGIN block and kept in
# KBStructHolder's stash.
native kb_member_int32 is repr('P6int') { }
native kb_member_int64 is repr('P6int') { }
native kb_member_num64 is repr('P6num') { }
class KBStructHolder { has $!sample; }
BEGIN {
    nqp::composetype(kb_member_int32, nqp::hash('integer', nqp::hash('bits', 32, 'unsigned', 0)));
    nqp::composetype(kb_member_int64, nqp::hash('integer', nqp::hash('bits', 64, 'unsigned', 0)));
    nqp::composetype(kb_member_num64, nqp::hash('float', nqp::hash('bits', 64)));
    my $repr    := nqp::atkey(nqp::getenvhash(), 'KB2_STRUCT_REPR');
    my $members := nqp::atkey(nqp::getenvhash(), 'KB2_STRUCT_MEMBERS');
    my $attribute_type := nqp::atpos(KBStructHolder.HOW.attributes(KBStructHolder, :local), 0).WHAT;
    my $type := KBStructHolder.HOW.new_type(:name('KBStruct'), :repr($repr));
    for nqp::split(',', $members) -> $member {
        my @name_and_type := nqp::split(':', $member);
        my $member_type := @name_and_type[1] eq 'int64' ?? kb_member_int64
                        !! @name_and_type[1] eq 'num64' ?? kb_member_num64
                        !!                                 kb_member_int32;
        $type.HOW.add_attribute($type, $attribute_type.new(:name('$!' ~ @name_and_type[0]), :type($member_type)));
    }
    $type.HOW.add_parent($type, NQPMu);
    $type.HOW.compose($type);
    nqp::bindkey(KBStructHolder.WHO, 'KBStruct', $type);
}
