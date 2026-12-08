# KB3, OB71: P6opaque's compose takes a delegate attribute when it is "a
# reference type", and tested that as "its type boxes no primitive". A type
# that is flattened into the object without being a box passes: here a type
# of the NativeCall REPR. The delegated operations then read the
# attribute's own bytes as the pointer to the delegate.
# KB3_DELEGATE: p for a positional delegate, a for an associative one.
# KB3_TYPE: nativecall, int (a flattened box, which compose always
# refused), or object (a reference, the control).
class KBDelegateKey { }
class KBHandMade { }
class KBNativeHow { }
my $kind := nqp::atkey(nqp::getenvhash(), 'KB3_DELEGATE');
my $type_name := nqp::atkey(nqp::getenvhash(), 'KB3_TYPE');
my $attribute := nqp::hash('name', '$!delegate');
if $type_name eq 'nativecall' { nqp::bindkey($attribute, 'type', nqp::newtype(KBNativeHow, 'NativeCall')); }
if $type_name eq 'int'        { nqp::bindkey($attribute, 'type', int); }
nqp::bindkey($attribute, $kind eq 'p' ?? 'positional_delegate' !! 'associative_delegate', 1);
my $type := nqp::newtype(KBHandMade, 'P6opaque');
nqp::setdebugtypename($type, 'KBDelegating');
say(($kind eq 'p' ?? 'a positional' !! 'an associative') ~ ' delegate attribute of type ' ~ $type_name);
my $composed := 0;
try {
    nqp::composetype($type, nqp::hash('attribute', nqp::list(nqp::list(KBDelegateKey, nqp::list($attribute), nqp::list()))));
    $composed := 1;
    CATCH { say('compose refused: ' ~ nqp::getmessage($!)); }
}
if $composed {
    say('composed');
    my $object := nqp::create($type);
    if $type_name eq 'object' {
        nqp::bindattr($object, KBDelegateKey, '$!delegate', $kind eq 'p' ?? nqp::list('a', 'b') !! nqp::hash('a', 1, 'b', 2));
    }
    say('asking the object for its elems');
    say('elems through the delegate: ' ~ nqp::elems($object));
}
say('end');
