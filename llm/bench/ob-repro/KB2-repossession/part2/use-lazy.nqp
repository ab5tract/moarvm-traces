# KB2 part 2, OB53: a throw inside a demand. KBP2LazyLoaded.moarvm is loaded
# (KBP2LazyB.moarvm, or a copy whose integer type's REPR data is damaged by
# damage-own.py); the load itself reads nothing of the damaged row. The
# first call of box needs the type: the reader stubs the type's STable
# inside MVM_serialization_demand_stable, itself inside a demand of the type
# object, and P6int throws "Unsupported int size". The exception is caught.
# Then: the thread's state (kbp2-state.nqp); another class of the same
# context is read (thing); a second thread reads a third (other), and the
# program waits five seconds for it; another unit is loaded and used.
use KBP2A;
#include kbp2-state.nqp
kbp2_state('before');
nqp::loadbytecode('KBP2LazyLoaded.moarvm');
my $lazy := nqp::atkey(KBP2Registry.WHO, 'lazy');
try {
    say('box: ' ~ $lazy.box);
    CATCH { say('caught: ' ~ nqp::substr(~$!, 0, 60)); }
}
kbp2_state('after ');
try {
    say('thing: ' ~ $lazy.thing);
    CATCH { say('thing: caught: ' ~ nqp::substr(~$!, 0, 60)); }
}
my $finished := nqp::list_i(0);
my $second := nqp::newthread(sub () {
    my $answer := $lazy.other;
    say('the second thread: other: ' ~ $answer);
    nqp::bindpos_i($finished, 0, 1);
}, 0);
nqp::threadrun($second);
my int $waited := 0;
while $waited < 100 && !nqp::atpos_i($finished, 0) { nqp::sleep(0.05); $waited := $waited + 1; }
if nqp::atpos_i($finished, 0) { nqp::threadjoin($second); }
else { say('the second thread did not finish in five seconds'); }
nqp::loadbytecode('KBP2GoodB.moarvm');
say('another unit: ' ~ nqp::atkey(KBP2Registry.WHO, 'good').thing);
kbp2_state('end   ');
nqp::exit(nqp::atpos_i($finished, 0) ?? 0 !! 3);
