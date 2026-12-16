# Repro: elems of a continuation. MVMContinuation.c's REPR table has NULL
# in its elems slot, so every `REPR(object)->elems(...)` on a continuation
# is a call through a NULL pointer.
#
# One case per process, named by the environment variable ELEMS_CASE (a
# case that faults ends the process); ELEMS_CASE=all runs every case in
# turn, which only a build that throws can finish.
#   direct                  nqp::elems on the continuation (MVM_repr_elems)
#   delegate.positional     nqp::elems on a P6opaque whose positional
#                           delegate is the continuation (P6opaque.c elems)
#   delegate.associative    the same through the associative delegate
#   compose.protocol        P6opaque compose with the continuation as the
#                           'attribute' protocol (the list of classes)
#   compose.parents         ... as the parent list of a class
#   compose.attributes      ... as the attribute list of a class
#   splice.source           nqp::splice of the continuation into a list
#                           (VMArray's splice asks its source for elems)
# Every output line is "<case>: <result>"; a caught exception prints
# "<case>: DIED <message>".
#
# Run: ELEMS_CASE=<case> <prefix>/bin/nqp-m continuation-elems.nqp

my $continuation;
nqp::continuationreset(nqp::null(), {
    nqp::continuationcontrol(0, nqp::null(), -> $taken_continuation {
        $continuation := $taken_continuation;
        0
    });
    0
});

sub new_opaque(str $debug_name) {
    my $type := nqp::newtype(nqp::null(), 'P6opaque');
    nqp::setdebugtypename($type, $debug_name);
    $type
}

sub delegating_object(str $debug_name, str $delegate_kind) {
    my $type := new_opaque($debug_name);
    nqp::composetype($type, nqp::hash('attribute', nqp::list(
        nqp::list($type, nqp::list(nqp::hash('name', '$!delegate', $delegate_kind, 1)), nqp::list()))));
    my $made := nqp::create($type);
    nqp::bindattr($made, $type, '$!delegate', $continuation);
    $made
}

my %cases;
%cases<direct> := { nqp::elems($continuation) };
%cases<delegate.positional> := { nqp::elems(delegating_object('PositionalContinuation', 'positional_delegate')) };
%cases<delegate.associative> := { nqp::elems(delegating_object('AssociativeContinuation', 'associative_delegate')) };
%cases<compose.protocol> := {
    nqp::composetype(new_opaque('ProtocolContinuation'), nqp::hash('attribute', $continuation));
    'composed'
};
%cases<compose.parents> := {
    my $type := new_opaque('ParentsContinuation');
    nqp::composetype($type, nqp::hash('attribute', nqp::list(nqp::list($type, nqp::list(), $continuation))));
    'composed'
};
%cases<compose.attributes> := {
    my $type := new_opaque('AttributesContinuation');
    nqp::composetype($type, nqp::hash('attribute', nqp::list(nqp::list($type, $continuation, nqp::list()))));
    'composed'
};
%cases<splice.source> := { nqp::splice(nqp::list(1, 2), $continuation, 0, 0); 'spliced' };

sub run_case(str $case_name) {
    my $result;
    try { $result := %cases{$case_name}(); CATCH { $result := 'DIED ' ~ nqp::getmessage($!) } }
    say("$case_name: $result");
}

say('continuation: ' ~ (nqp::isconcrete($continuation) ?? 'concrete ' !! 'type object ') ~ nqp::reprname($continuation));
my str $chosen_case := nqp::atkey(nqp::getenvhash(), 'ELEMS_CASE');
my @case_names := nqp::list('direct', 'delegate.positional', 'delegate.associative',
    'compose.protocol', 'compose.parents', 'compose.attributes', 'splice.source');
if $chosen_case eq 'all' {
    for @case_names -> $case_name { run_case($case_name) }
}
elsif nqp::existskey(%cases, $chosen_case) {
    run_case($chosen_case);
}
else {
    say("unknown ELEMS_CASE '$chosen_case'");
    nqp::exit(2);
}
