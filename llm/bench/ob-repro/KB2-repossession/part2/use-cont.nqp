# KB2 part 2, OB54: a container of KBP2A's value_desc_cont type is made and
# read, then KBP2ContLoaded.moarvm is loaded (KBP2ContB.moarvm, or a copy
# whose repossessed row is damaged behind the container spec, so that its
# read throws). The exception is caught and the container is read again.
# (Nothing is stored through the container: nqp code that the VM calls with
# a container takes what the container holds for its invocant.)
use KBP2A;
my $cont := nqp::create(KBP2Cont);
nqp::bindattr($cont, KBP2Cont, '$!descriptor', 'a descriptor');
nqp::bindattr($cont, KBP2Cont, '$!value', 'kept');
say('before: iscont ' ~ nqp::iscont($cont) ~ ', decont ' ~ nqp::decont($cont));
try {
    nqp::loadbytecode('KBP2ContLoaded.moarvm');
    say('loaded without an exception');
    CATCH { say('caught: ' ~ nqp::substr(~$!, 0, 60)); }
}
say('after:  iscont ' ~ nqp::iscont($cont) ~ ', the attribute ' ~ nqp::getattr($cont, KBP2Cont, '$!value'));
my $read := nqp::decont($cont);
say('after:  decont ' ~ (nqp::isnull($read) ?? 'is null' !! nqp::isstr($read) || nqp::isconcrete($read) ?? ~$read !! 'is a type object'));
nqp::force_gc();
say('survived gc');
