# KB2 part 2, OB54: a later unit that changes the STable of KBP2A's
# value_desc_cont container type (its type check cache), so that it
# repossesses it. Its row holds the container spec.
use KBP2A;
BEGIN { nqp::settypecache(KBP2Cont, [KBP2Cont, NQPMu]); }
