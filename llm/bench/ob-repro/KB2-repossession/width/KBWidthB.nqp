# KB2, OB40: a later compilation unit that changes the STables of the two
# native types of KBWidthA (their type check caches), so that it repossesses
# them. Its serialized data holds each type's width as this compilation saw
# it.
use KBWidthA;
BEGIN {
    nqp::settypecache(kb_int, [kb_int]);
    nqp::settypecache(kb_num, [kb_num]);
}
