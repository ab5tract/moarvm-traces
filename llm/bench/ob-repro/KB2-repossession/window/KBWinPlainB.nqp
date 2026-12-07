# KB2, OB47: a unit that changes the STable of KBWinA's class (its type
# check cache), so that it repossesses it, and nothing else.
use KBWinA;
BEGIN { nqp::settypecache(KBWinBase, [KBWinBase, NQPMu]); }
