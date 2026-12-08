# KB2, OB50: a later compilation unit that changes the STable of
# KBStructA's class (its type check cache), so that it repossesses it. Its
# serialized data holds the struct's layout as this compilation saw it.
use KBStructA;
BEGIN {
    my $type := nqp::atkey(KBStructHolder.WHO, 'KBStruct');
    nqp::settypecache($type, [$type, NQPMu]);
}
