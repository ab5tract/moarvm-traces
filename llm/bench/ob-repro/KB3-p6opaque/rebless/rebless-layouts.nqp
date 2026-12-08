# KB3, the check ruled in for change_type: nqp::rebless compares the class
# keys of the two types' name maps and nothing of how each class is laid
# out. Two types that give one class two layouts pass, the object's body is
# copied as it is, and its bytes are then read by the other layout.
# The types are made by hand: nqp::newtype and nqp::newmixintype, and
# nqp::composetype with an attribute protocol written out here. The class
# key KBShared is in both types; the mixin type has one more class,
# KBExtra, with one object attribute.
# KB3_REBLESS: what KBShared's attributes are in the object's type and in
# the mixin type
#   control          one object attribute '$!a' in both
#   object-as-int    '$!a' an object attribute, in the mixin type an int:
#                    the pointer is read as an integer
#   int-as-object    '$!a' an int holding 0x4141414141, in the mixin type an
#                    object attribute: the integer is used as a pointer
#   fewer            '$!a', '$!b', '$!c', '$!d' objects, in the mixin type
#                    '$!a' only: the mixin type's body is smaller
#   exchanged        '$!a', '$!b' objects, in the mixin type '$!b', '$!a'
#   moved            an int '$!pad', then an object '$!a'; in the mixin type
#                    '$!a' comes first: other slots, and each offset holds
#                    the other kind
class KBShared { }
class KBExtra { }
class KBHandMade { }
my $which := nqp::atkey(nqp::getenvhash(), 'KB3_REBLESS');
sub attribute_list(@descriptions) {
    my @attributes;
    for @descriptions -> $description {
        my @parts := nqp::split(':', $description);
        nqp::push(@attributes, @parts[1] eq 'int'
            ?? nqp::hash('name', '$!' ~ @parts[0], 'type', int)
            !! nqp::hash('name', '$!' ~ @parts[0]));
    }
    @attributes
}
my %object_layouts := nqp::hash(
    'control', 'a:obj', 'object-as-int', 'a:obj', 'int-as-object', 'a:int',
    'fewer', 'a:obj,b:obj,c:obj,d:obj', 'exchanged', 'a:obj,b:obj', 'moved', 'pad:int,a:obj');
my %mixin_layouts := nqp::hash(
    'control', 'a:obj', 'object-as-int', 'a:int', 'int-as-object', 'a:obj',
    'fewer', 'a:obj', 'exchanged', 'b:obj,a:obj', 'moved', 'a:obj,pad:int');
my $object_type := nqp::newtype(KBHandMade, 'P6opaque');
nqp::setdebugtypename($object_type, 'KBObjectType');
nqp::composetype($object_type, nqp::hash('attribute', nqp::list(
    nqp::list(KBShared, attribute_list(nqp::split(',', %object_layouts{$which})), nqp::list()))));
my $mixin_type := nqp::newmixintype(KBHandMade, 'P6opaque');
nqp::setdebugtypename($mixin_type, 'KBMixinType');
nqp::composetype($mixin_type, nqp::hash('attribute', nqp::list(
    nqp::list(KBExtra, attribute_list(nqp::list('extra:obj')), nqp::list(KBShared)),
    nqp::list(KBShared, attribute_list(nqp::split(',', %mixin_layouts{$which})), nqp::list()))));
say('KBShared in the object\'s type: ' ~ %object_layouts{$which} ~ '; in the mixin type: ' ~ %mixin_layouts{$which});
sub show($object, $name) {
    my $shown;
    try {
        my $value := nqp::getattr($object, KBShared, '$!' ~ $name);
        $shown := nqp::isnull($value) ?? 'null' !! nqp::isstr($value) ?? $value !! 'something that is no string';
        CATCH { $shown := 'refused (' ~ nqp::substr(nqp::getmessage($!), 0, 34) ~ '...)'; }
    }
    $name ~ '=' ~ $shown
}
my $object := nqp::create($object_type);
if $which eq 'int-as-object' {
    nqp::bindattr_i($object, KBShared, '$!a', 280267669825);
    say('before: a=' ~ nqp::getattr_i($object, KBShared, '$!a'));
}
else {
    for nqp::split(',', %object_layouts{$which}) -> $description {
        my @parts := nqp::split(':', $description);
        if @parts[1] eq 'obj' { nqp::bindattr($object, KBShared, '$!' ~ @parts[0], 'value of ' ~ @parts[0]); }
        else                   { nqp::bindattr_i($object, KBShared, '$!' ~ @parts[0], 7); }
    }
    say('before: ' ~ show($object, 'a'));
}
my $reblessed := 0;
try {
    nqp::rebless($object, $mixin_type);
    $reblessed := 1;
    CATCH { say('rebless refused: ' ~ nqp::getmessage($!)); }
}
if $reblessed {
    say('reblessed');
    if $which eq 'object-as-int' {
        my $read := nqp::getattr_i($object, KBShared, '$!a');
        say('after: a read as an integer is ' ~ ($read == 0 ?? '0' !! 'not 0: the address of the string object'));
    }
    elsif $which eq 'int-as-object' {
        my $read := nqp::getattr($object, KBShared, '$!a');
        say('after: a read as an object; asking it whether it is concrete');
        say('concrete: ' ~ nqp::isconcrete($read));
    }
    else {
        say('after: ' ~ show($object, 'a') ~ ' ' ~ show($object, 'b'));
    }
}
else {
    say('the object is as it was: ' ~ ($which eq 'int-as-object' ?? 'a=' ~ nqp::getattr_i($object, KBShared, '$!a') !! show($object, 'a')));
}
say('end');
