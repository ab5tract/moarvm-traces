# KB2, OB50: a later compilation unit that changes the STable of KBRefA's
# reference type (its type check cache), so that it repossesses it. Its
# serialized data holds the primitive kind and the reference kind this
# compilation saw.
use KBRefA;
BEGIN {
    my $type := nqp::atkey(KBRefHolder.WHO, 'KBRef');
    nqp::settypecache($type, [$type]);
}
