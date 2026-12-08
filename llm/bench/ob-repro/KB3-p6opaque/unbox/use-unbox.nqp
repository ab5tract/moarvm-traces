# KB3, rows 2 and 4, OB55, OB62: loads KBUnboxLoaded.moarvm at run time and
# catches what the load throws. The file is a copy of KBUnboxA.moarvm, or,
# with KB3_LOAD=repossessed, KBUnboxA.moarvm is loaded first and the file is
# a copy of KBUnboxB.moarvm, which repossesses the boxing class's STable;
# p6opaque-row.py may have damaged the copy. KB3_AFTER names what is done
# then:
#   box       box 41 in the class and add it to itself (the big integer's
#             body is found through the unbox list)
#   attribute bind and read the attribute '$!third' of the boxing class by
#             its name
#   delegate  ask the class with a positional delegate for its elements
#   nothing   nothing
my $loaded := 0;
if nqp::atkey(nqp::getenvhash(), 'KB3_LOAD') eq 'repossessed' {
    nqp::loadbytecode('KBUnboxA.moarvm');
    my $type := nqp::gethllsym('nqp', 'KBBoxedInt');
    say('before: 41 + 1 = ' ~ nqp::tostr_I(nqp::add_I(nqp::box_i(41, $type), nqp::box_i(1, $type), $type)));
}
try {
    nqp::loadbytecode('KBUnboxLoaded.moarvm');
    $loaded := 1;
    say('loaded without an exception');
    CATCH { say('caught: ' ~ nqp::substr(nqp::getmessage($!), 0, 110)); }
}
my $after := nqp::atkey(nqp::getenvhash(), 'KB3_AFTER');
if $loaded && $after eq 'box' {
    my $type := nqp::gethllsym('nqp', 'KBBoxedInt');
    my $boxed := nqp::box_i(41, $type);
    say('41 + 41 = ' ~ nqp::tostr_I(nqp::add_I($boxed, $boxed, $type)));
}
elsif $loaded && $after eq 'attribute' {
    my $type := nqp::gethllsym('nqp', 'KBBoxedInt');
    my $object := nqp::create($type);
    nqp::bindattr($object, $type, '$!third', 'third value');
    say('third: ' ~ nqp::getattr($object, $type, '$!third'));
}
elsif $loaded && $after eq 'delegate' {
    my $type := nqp::gethllsym('nqp', 'KBUnboxListed');
    my $object := nqp::create($type).fill;
    say('elems: ' ~ nqp::elems($object));
}
say('end');
