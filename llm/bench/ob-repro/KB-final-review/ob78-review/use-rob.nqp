# OB78 review: loads ROBLoaded.moarvm (a damaged copy of a ROB* unit),
# uses its registry entry 'rob' (a sub), then two full collections, then a
# second use, then one more collection.
use KBP2A;
# full-gc.nqp is pasted in by run-rob.sh
#FULLGC
if nqp::existskey(nqp::getenvhash(), 'ROB_FULL') && nqp::atkey(nqp::getenvhash(), 'ROB_FULL') eq 'heap' { nqp::mvmstartprofile(nqp::hash('kind', 'heap')) }
my $f;
try {
    nqp::loadbytecode('ROBLoaded.moarvm');
    $f := nqp::atkey(KBP2Registry.WHO, 'rob');
    say('loaded');
    CATCH { say('load: caught: ' ~ nqp::substr(~$!, 0, 100)); }
}
try {
    say('first: ' ~ $f());
    CATCH { say('first: caught: ' ~ nqp::substr(~$!, 0, 120)); }
}
rob_full_gc();
rob_full_gc();
say('collected twice');
try {
    say('second: ' ~ $f());
    CATCH { say('second: caught: ' ~ nqp::substr(~$!, 0, 120)); }
}
rob_full_gc();
say('done');
