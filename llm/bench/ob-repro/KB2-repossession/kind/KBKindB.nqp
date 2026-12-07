# KB2, OB45: a later compilation unit that changes the STable of KBKindA's
# array type (its type check cache), so that it repossesses it. Its
# serialized data names the element type this compilation saw.
use KBKindA;
BEGIN { nqp::settypecache(KBArr, [KBArr]); }
