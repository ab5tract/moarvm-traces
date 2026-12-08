# KB2 part 2, OB54: a container of KBP2A's code_pair type is made, then
# KBP2PairB.moarvm is loaded, whose repossession sets the container spec
# again. Under LeakSanitizer the container data the type had is reported
# when it was not freed. (The container is not read: see use-cont.nqp.)
use KBP2A;
my $cont := nqp::create(KBP2Pair);
nqp::bindattr($cont, KBP2Pair, '$!held', 'kept');
say('before: iscont ' ~ nqp::iscont($cont) ~ ', the attribute ' ~ nqp::getattr($cont, KBP2Pair, '$!held'));
nqp::loadbytecode('KBP2PairB.moarvm');
say('after:  iscont ' ~ nqp::iscont($cont) ~ ', the attribute ' ~ nqp::getattr($cont, KBP2Pair, '$!held'));
nqp::force_gc();
say('survived gc');
