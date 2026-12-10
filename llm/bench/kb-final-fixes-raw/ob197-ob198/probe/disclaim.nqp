# OB198 probe: nqp::scdisclaim of a context with empty slots.
# kb-final-fixes-raw/ob193-ob194/probe/clos-sc.nqp's context A (its write step,
# context A only), read back and disclaimed.
#   ROB_STEP=write  context A: static code refs 0 (rob_make_closure) and 1
#                   (the sub it returns), object 0 a type, object 1 a hash
#                   whose 'do' is a closure of code ref 1 with an outer
#                   context ($x = 7) and a code object (an instance of the
#                   type); writes a.ser, a.heap
#   ROB_STEP=read, per ROB_WHAT:
#     refused  (a.ser damaged by damage-closure.py context-sc or context-code)
#              reads A, asks for object 0 (the type), then object 1, whose
#              closure's context row is refused (the reader is removed, the
#              closure's code slot emptied, OB194); then disclaims A
#     lazy     (undamaged) reads A, asks for object 0 only, and disclaims A
#              with its reader still there and object 1 not read
#     never    no file: a new context with object slot 2 and code slot 1
#              filled, slots 0 and 1 and code slot 0 never filled; disclaims it
# After the disclaim: whether the objects it held still name a context, two
# nursery collections, done.
sub rob_make_closure($x) {
    my $closure := sub () { $x };
    $closure
}
my $raw_sub   := nqp::getstaticcode(&rob_make_closure);
my $raw_inner := nqp::getstaticcode($raw_sub(0));
sub write_heap($path, $heap) {
    my @lines;
    for $heap { nqp::push(@lines, nqp::isnull_s($_) ?? '<<NULL>>' !! $_) }
    spurt($path, nqp::join("\n", @lines));
}
sub read_heap($path) {
    my $heap := nqp::list_s();
    for nqp::split("\n", slurp($path)) { nqp::push_s($heap, $_ eq '<<NULL>>' ?? nqp::null_s() !! $_) }
    $heap
}
sub context_of($what, $obj) {
    say($what ~ ': ' ~ (nqp::isnull(nqp::getobjsc($obj)) ?? 'no context' !! 'context ' ~ nqp::scgethandle(nqp::getobjsc($obj))));
}
sub disclaim($sc) {
    try {
        nqp::scdisclaim($sc);
        say('disclaim: done');
        CATCH { say('disclaim: caught: ' ~ nqp::substr(~$!, 0, 160)); }
    }
}
my %env  := nqp::getenvhash();
my $step := nqp::atkey(%env, 'ROB_STEP');
if $step eq 'write' {
    my $sc_a := nqp::createsc('ROB198_A');
    nqp::scsetcode($sc_a, 0, $raw_sub);
    nqp::markcodestatic($raw_sub);
    nqp::scsetcode($sc_a, 1, $raw_inner);
    nqp::markcodestatic($raw_inner);
    my $type := nqp::knowhow().new_type(:name('ROB198CodeObject'), :repr('P6opaque'));
    $type.HOW.compose($type);
    nqp::scsetobj($sc_a, 0, $type);
    nqp::setobjsc($type, $sc_a);
    my $closure := $raw_sub(7);
    nqp::setcodeobj($closure, nqp::create($type));
    my $holder_a := nqp::hash('do', $closure);
    nqp::scsetobj($sc_a, 1, $holder_a);
    nqp::setobjsc($holder_a, $sc_a);
    my $heap_a := nqp::list_s();
    spurt('a.ser', nqp::serialize($sc_a, $heap_a));
    write_heap('a.heap', $heap_a);
    say('written: A has ' ~ nqp::scobjcount($sc_a) ~ ' objects');
}
else {
    my $what := nqp::atkey(%env, 'ROB_WHAT');
    if $what eq 'never' {
        my $sc_n := nqp::createsc('ROB198_N');
        my $held := nqp::hash('k', 'v');
        nqp::scsetobj($sc_n, 2, $held);
        nqp::setobjsc($held, $sc_n);
        my $closure := $raw_sub(3);
        nqp::scsetcode($sc_n, 1, $closure);
        say('N: ' ~ nqp::scobjcount($sc_n) ~ ' object slots, 0 and 1 never filled; code slot 0 never filled');
        context_of('object 2 before', $held);
        context_of('code 1 before', $closure);
        disclaim($sc_n);
        context_of('object 2 after', $held);
        context_of('code 1 after', $closure);
    }
    else {
        my $sc_a := nqp::createsc('ROB198_A');
        nqp::scsetdesc($sc_a, 'ROB198_A');
        nqp::deserialize(slurp('a.ser'), $sc_a, read_heap('a.heap'), nqp::list($raw_sub, $raw_inner), nqp::null());
        say('A read: ' ~ nqp::scobjcount($sc_a) ~ ' objects');
        my $type := nqp::scgetobj($sc_a, 0);
        context_of('object 0 before', $type);
        if $what eq 'refused' {
            try {
                say('A object 1: ' ~ nqp::atkey(nqp::scgetobj($sc_a, 1), 'do')());
                CATCH { say('A object 1: caught: ' ~ nqp::substr(~$!, 0, 130)); }
            }
        }
        disclaim($sc_a);
        context_of('object 0 after', $type);
    }
    nqp::force_gc();
    nqp::force_gc();
    say('done');
}
