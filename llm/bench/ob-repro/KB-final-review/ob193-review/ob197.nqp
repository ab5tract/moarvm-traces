# OB197 probe (review of OB193/OB194, 2026-12-10): kb-final-fixes-raw
# ob193-ob194/probe/clos-sc.nqp cut down to context A, with full
# collections (ob78-review/full-gc.nqp's rob_full_gc, spliced in below).
#   ROB_STEP=write   A: code refs 0 (rob_make_closure) and 1 (its inner sub),
#                    object 0 a P6opaque type, object 1 a hash whose 'do' is
#                    a closure of code ref 1 over a context ($x = 7), with a
#                    code object (an instance of the type); writes a.ser,
#                    a.heap
#   ROB_STEP=read    reads A with this run's code refs and, per ROB_WHAT:
#     demand   asks for object 1 (reads the closure and its context), then
#              full collections (the OB197 panic)
#     call     the same, and calls the closure before the collections
#     none     no demand, full collections
#   ROB_NOCODEOBJ=1 at write: the closure gets no code object
#   ROB_NOCLOSURE=1 at write: object 1 holds the static inner code itself
#   ROB_PROMOTE=1 at read: two nursery collections between reading the
#                    string heap and nqp::deserialize
#   ROB_HOLD=str|list|type|arr at write: object 1 is a hash holding a string,
#                    a list of a string, the type object, or (arr) a list
#                    holding the closure, in place of a hash holding it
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
#FULLGC
my %env  := nqp::getenvhash();
my $step := nqp::atkey(%env, 'ROB_STEP');
if $step eq 'write' {
    my $sc_a := nqp::createsc('ROB197_A');
    nqp::scsetcode($sc_a, 0, $raw_sub);
    nqp::markcodestatic($raw_sub);
    nqp::scsetcode($sc_a, 1, $raw_inner);
    nqp::markcodestatic($raw_inner);
    my $type := nqp::knowhow().new_type(:name('ROB197CodeObject'), :repr('P6opaque'));
    $type.HOW.compose($type);
    nqp::scsetobj($sc_a, 0, $type);
    nqp::setobjsc($type, $sc_a);
    my $closure := nqp::existskey(%env, 'ROB_NOCLOSURE') ?? $raw_inner !! $raw_sub(7);
    nqp::setcodeobj($closure, nqp::create($type)) unless nqp::existskey(%env, 'ROB_NOCODEOBJ');
    my $hold := nqp::existskey(%env, 'ROB_HOLD') ?? nqp::atkey(%env, 'ROB_HOLD') !! 'code';
    my $holder_a := $hold eq 'str' ?? nqp::hash('do', 'seven')
        !! $hold eq 'list' ?? nqp::hash('do', nqp::list('seven'))
        !! $hold eq 'type' ?? nqp::hash('do', $type)
        !! $hold eq 'arr' ?? nqp::list($closure)
        !! nqp::hash('do', $closure);
    nqp::scsetobj($sc_a, 1, $holder_a);
    nqp::setobjsc($holder_a, $sc_a);
    my $heap_a := nqp::list_s();
    spurt('a.ser', nqp::serialize($sc_a, $heap_a));
    write_heap('a.heap', $heap_a);
    say('written: A has ' ~ nqp::scobjcount($sc_a) ~ ' objects');
}
else {
    my $what := nqp::atkey(%env, 'ROB_WHAT');
    my $sc_a := nqp::createsc('ROB197_A');
    nqp::scsetdesc($sc_a, 'ROB197_A');
    my $heap := read_heap('a.heap');
    if nqp::existskey(%env, 'ROB_PROMOTE') {
        # Two nursery collections: the heap's strings move to the second
        # generation before the reader stores them.
        nqp::force_gc();
        nqp::force_gc();
    }
    nqp::deserialize(slurp('a.ser'), $sc_a, $heap, nqp::list($raw_sub, $raw_inner), nqp::null());
    say('A read');
    if $what ne 'none' {
        my $do := nqp::scgetobj($sc_a, 1);
        say('A object 1 demanded');
        say('call: ' ~ nqp::atkey($do, 'do')()) if $what eq 'call';
    }
    rob_full_gc();
    say('full collections done');
    say('after: object 1 is ' ~ nqp::reprname(nqp::scgetobj($sc_a, 1))) if $what ne 'none';
    say('done');
}
