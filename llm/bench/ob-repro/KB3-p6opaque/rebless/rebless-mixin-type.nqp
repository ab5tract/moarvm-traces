# KB3, OB69 and OB70: what nqp::rebless does with the mixin type itself.
# The types are made by hand, as in rebless-layouts.nqp: the object's type
# has the class KBShared with one object attribute '$!a', and the mixin
# type has that class laid out the same way and one more class, KBExtra.
# KB3_MIXIN: what the mixin type is
#   control        KBExtra has one object attribute
#   added-bigint   KBExtra has one attribute of a P6bigint type, '$!big'
#                  (OB69): the reblessed object's new attribute is zeroed
#                  bytes that nothing initialized, which a P6bigint reads
#                  as a big integer without digits. An object created of
#                  the mixin type reads 0.
#   not-composed   the mixin type is never composed (OB70): rebless reads
#                  the layout of a type that has none.
class KBShared { }
class KBExtra { }
class KBHandMade { }
class KBBigHow { }
my $which := nqp::atkey(nqp::getenvhash(), 'KB3_MIXIN');
my $big_type := nqp::newtype(KBBigHow, 'P6bigint');
my $object_type := nqp::newtype(KBHandMade, 'P6opaque');
nqp::setdebugtypename($object_type, 'KBObjectType');
nqp::composetype($object_type, nqp::hash('attribute', nqp::list(
    nqp::list(KBShared, nqp::list(nqp::hash('name', '$!a')), nqp::list()))));
my $mixin_type := nqp::newmixintype(KBHandMade, 'P6opaque');
nqp::setdebugtypename($mixin_type, 'KBMixinType');
if $which ne 'not-composed' {
    my $extra := $which eq 'added-bigint'
        ?? nqp::hash('name', '$!big', 'type', $big_type)
        !! nqp::hash('name', '$!extra');
    nqp::composetype($mixin_type, nqp::hash('attribute', nqp::list(
        nqp::list(KBExtra, nqp::list($extra), nqp::list(KBShared)),
        nqp::list(KBShared, nqp::list(nqp::hash('name', '$!a')), nqp::list()))));
}
say('the mixin type: ' ~ $which);
if $which eq 'added-bigint' {
    say('$!big of an object created of the mixin type: ' ~ nqp::getattr_i(nqp::create($mixin_type), KBExtra, '$!big'));
}
my $object := nqp::create($object_type);
nqp::bindattr($object, KBShared, '$!a', 'value of a');
my $reblessed := 0;
try {
    nqp::rebless($object, $mixin_type);
    $reblessed := 1;
    CATCH { say('rebless refused: ' ~ nqp::getmessage($!)); }
}
if $reblessed {
    say('reblessed; a=' ~ nqp::getattr($object, KBShared, '$!a'));
    if $which eq 'added-bigint' {
        say('reading $!big of the reblessed object');
        say('$!big of the reblessed object: ' ~ nqp::getattr_i($object, KBExtra, '$!big'));
        nqp::bindattr_i($object, KBExtra, '$!big', 1099511627776);
        say('after a bind of 2**40: ' ~ nqp::getattr_i($object, KBExtra, '$!big'));
    }
}
else {
    say('the object is as it was: a=' ~ nqp::getattr($object, KBShared, '$!a'));
}
say('end');
