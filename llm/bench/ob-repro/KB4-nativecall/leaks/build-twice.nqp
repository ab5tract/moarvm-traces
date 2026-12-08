# KB4, OB57 (nativecall item): MVM_nativecall_build (nativecall.c) stores the
# argument-type array (622), the argument-info array (621), the symbol name
# (571) and the library name into the body without freeing what a previous
# build left there: building a native call on a body that was built before
# leaks the earlier allocations. Under LeakSanitizer the blocks are reported
# even with --full-cleanup. Reachable from Raku (a native sub whose body is
# rebuilt) and from nqp (nqp::buildnativecall twice on one body).
class Call is repr('NativeCall') { }
BEGIN { nqp::initnativecall(); }
my $c := nqp::create(Call);
my $args := nqp::list(nqp::hash('type', 'utf8str', 'free_str', 1));
my $ret := nqp::hash('type', 'void');
try { nqp::buildnativecall($c, '', 'printf', '', $args, $ret); CATCH { } }
try { nqp::buildnativecall($c, '', 'printf', '', $args, $ret); CATCH { } }
try { nqp::buildnativecall($c, '', 'printf', '', $args, $ret); CATCH { } }
say('built three times on one body');
