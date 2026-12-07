# KB2, OB47: a unit that changes the STable of KBWinA's class (its type
# check cache), so that it repossesses it, and puts KBWinD's lexical class
# into that cache. When this unit is read, the row of the repossessed STable
# is the first thing that refers to that class: it is read, with its stash
# and the object kept there, between the free of the STable's REPR data and
# the store of the new one.
use KBWinA;
use KBWinD;
BEGIN { nqp::settypecache(KBWinBase, [KBWinBase, NQPMu, KBWinD.holder]); }
