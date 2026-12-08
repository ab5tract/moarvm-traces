# KB2, OB50: a later compilation unit that changes the STable of KBMultiA's
# array type (its type check cache), so that it repossesses it. Its
# serialized data holds the number of dimensions and the element type this
# compilation saw, or a count of 0 for a type without REPR data.
use KBMultiA;
BEGIN {
    my $type := nqp::atkey(KBMultiHolder.WHO, 'KBMulti');
    nqp::settypecache($type, [$type]);
}
