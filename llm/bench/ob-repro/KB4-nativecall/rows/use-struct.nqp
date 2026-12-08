# KB4, OB48: uses the CStruct type of KBStructA, whose compiled file
# (KBStructA.moarvm) struct-row.py may have damaged in place. The `use`
# demands the unit's serialization context, which reads the CStruct type's
# REPR data (its deserialize_repr_data). Using the type is tried; what
# happens shows.
use KBStructA;
try {
    my $type := nqp::atkey(KBStructHolder.WHO, 'KBStruct');
    my $object := nqp::create($type);
    nqp::bindattr_i($object, $type, '$!a', 7);
    say('used: a=' ~ nqp::getattr_i($object, $type, '$!a'));
    CATCH { say('refused: ' ~ ~$!) }
}
