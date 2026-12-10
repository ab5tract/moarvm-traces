# OB78 (kb-final-fixes.md, "OB78 and OB92"): the final review's use-fr.nqp
# with full collections between the caught failed demand and a second use,
# so that the stubs the refusal took out of their slots are collected
# before the second demand.
use KBP2A;
nqp::loadbytecode('FRLazyLoaded.moarvm');
my $lazy := nqp::atkey(KBP2Registry.WHO, 'lazy');
try {
    say('box: ' ~ $lazy.box());
    CATCH { say('caught: ' ~ nqp::substr(~$!, 0, 60)); }
}
nqp::force_gc();
nqp::force_gc();
say('collected twice');
try {
    say('second box: ' ~ $lazy.box());
    CATCH { say('second: caught: ' ~ nqp::substr(~$!, 0, 120)); }
}
nqp::force_gc();
say('done');
