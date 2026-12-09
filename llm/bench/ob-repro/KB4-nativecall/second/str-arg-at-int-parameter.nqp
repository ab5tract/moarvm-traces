# Second revision of the KB4 proposal (the re-review's m2): a native call's
# string argument at a parameter that is no string type. The integer and
# number branches of MVM_nativecall_dispatch throw for a parameter type
# they do not know ("Internal error: unhandled dyncall argument type ...");
# the string branch calls MVM_oops (nativecall_dyncall.c 1135, libffi 1145),
# which ends the process. No damaged file is needed: it is the callsite's
# flag against the parameter's type. labs(long) called with a str register.
class Call is repr('NativeCall') { }
BEGIN { nqp::initnativecall(); }
my $call := nqp::create(Call);
nqp::buildnativecall($call, '', 'labs', '', nqp::list(nqp::hash('type', 'long')), nqp::hash('type', 'long'));
say('labs(-5) through the dispatcher: ' ~ nqp::dispatch('boot-foreign-code', $call, int, -5));
my str $text := 'hello';
my $died := 0;
try {
    nqp::dispatch('boot-foreign-code', $call, int, $text);
    CATCH { $died := 1; say('threw: ' ~ nqp::getmessage($_)); }
}
say($died ?? 'survived, by a throw' !! 'survived, no throw');
