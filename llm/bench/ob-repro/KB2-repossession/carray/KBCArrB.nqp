# KB2, OB50: a later compilation unit that changes the STable of KBCArrA's
# array type (its type check cache), so that it repossesses it. Its
# serialized data holds the element size, kind and type this compilation
# saw.
use KBCArrA;
BEGIN {
    my $type := nqp::atkey(KBCArrHolder.WHO, 'KBCArr');
    nqp::settypecache($type, [$type]);
}
