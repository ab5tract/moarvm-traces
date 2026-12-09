# Review probe, finding (3): OB32's uint value outcome of 2**64-1 (all ones)
# taken into an object, an int, a uint, a num and a str register, first call
# and after 20,000 calls (specialised with MVM_SPESH_BLOCKING=1).
my $uint64_type := nqp::newtype(nqp::null(), 'P6int');
nqp::composetype($uint64_type, nqp::hash('integer', nqp::hash('bits', 64, 'unsigned', 1)));
my $class := nqp::newtype(nqp::null(), 'P6opaque');
nqp::composetype($class, nqp::hash('attribute', nqp::list(nqp::list($class,
    nqp::list(nqp::hash('name', '$!count', 'type', $uint64_type)), nqp::list()))));
my $object := nqp::create($class);
nqp::bindattr_i($object, $class, '$!count', -1);

nqp::register('ob32-ctx', -> $capture {
    my $tracked_attribute := nqp::track('attr', nqp::track('arg', $capture, 0), $class, '$!count');
    nqp::delegate('boot-value', nqp::syscall('dispatcher-insert-arg',
        nqp::syscall('dispatcher-drop-arg', $capture, 0), 0, $tracked_attribute));
});
sub as_obj($o) { nqp::dispatch('ob32-ctx', $o) }
sub as_int($o) { my int $r := nqp::dispatch('ob32-ctx', $o); $r }
sub as_uint($o) { my uint $r := nqp::dispatch('ob32-ctx', $o); $r }
sub as_num($o) { my num $r := nqp::dispatch('ob32-ctx', $o); $r }
sub as_str($o) { my str $r := nqp::dispatch('ob32-ctx', $o); $r }
for <obj int uint num str> -> $what {
    my $f := $what eq 'obj' ?? &as_obj !! $what eq 'int' ?? &as_int !! $what eq 'uint' ?? &as_uint
        !! $what eq 'num' ?? &as_num !! &as_str;
    my $first; my $last;
    try { $first := $f($object); CATCH { $first := 'died: ' ~ nqp::getmessage($_) } }
    my $i := 0;
    while $i < 20000 { try { $last := $f($object); CATCH { $last := 'died: ' ~ nqp::getmessage($_) } }; $i++ }
    say("$what: first $first; after 20000 calls $last");
}
