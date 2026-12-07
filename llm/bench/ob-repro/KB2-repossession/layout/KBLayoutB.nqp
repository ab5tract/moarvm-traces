# KB2: a later compilation unit that changes the STable of KBLayoutA's class
# (its type check cache), so that it repossesses it. Its serialized data
# holds the class's attributes as this compilation saw them.
use KBLayoutA;
BEGIN {
    my $type := nqp::atkey(KBLayoutHolder.WHO, 'KBLayout');
    nqp::settypecache($type, [$type, NQPMu]);
}
