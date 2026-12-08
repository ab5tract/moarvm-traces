# KB2, OB51: a later compilation unit that changes the STable of KBReprA's
# type (its type check cache), so that it repossesses it. The row of its
# STables table for the type names the REPR this compilation saw and holds
# that REPR's data.
use KBReprA;
BEGIN {
    my $type := nqp::atkey(KBReprHolder.WHO, 'KBRepr');
    nqp::settypecache($type, [$type]);
}
