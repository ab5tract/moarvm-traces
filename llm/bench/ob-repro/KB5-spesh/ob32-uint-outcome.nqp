# OB32: a dispatch program whose outcome is a value has no case for an
# unsigned integer: the two switches over the result kind in
# src/disp/program.c (process_recording and the run of a recorded outcome)
# know obj, int64, num64 and str, and their default is
# MVM_oops("Unknown result kind in dispatch value outcome"), which ends the
# process.
#
# A uint argument reaches a dispatcher's capture when it tracks an attribute
# of an unsigned P6int type (dispatcher-track-attr gives such an attribute
# the kind uint: MVM_p6opaque_attr_offset_and_arg_type). Delegating to
# boot-value with it is enough.
#
# Run: nqp-m OB32-uint-value-outcome.nqp   (any spesh setting; the last line
#      printed is "before the dispatch", then the oops and exit status 1)
my $uint64_type := nqp::newtype(nqp::null(), 'P6int');
nqp::composetype($uint64_type, nqp::hash('integer', nqp::hash('bits', 64, 'unsigned', 1)));
my $class := nqp::newtype(nqp::null(), 'P6opaque');
nqp::composetype($class, nqp::hash('attribute', nqp::list(nqp::list($class,
    nqp::list(nqp::hash('name', '$!count', 'type', $uint64_type)), nqp::list()))));
my $object := nqp::create($class);
nqp::bindattr_i($object, $class, '$!count', 5);

nqp::register('ob32-count', -> $capture {
    my $tracked_attribute := nqp::track('attr', nqp::track('arg', $capture, 0), $class, '$!count');
    my $attribute_capture := nqp::syscall('dispatcher-insert-arg',
        nqp::syscall('dispatcher-drop-arg', $capture, 0), 0, $tracked_attribute);
    say('the tracked attribute in the capture: primspec=' ~ nqp::captureposprimspec($attribute_capture, 0) ~ ' (10 is uint)');
    nqp::delegate('boot-value', $attribute_capture);
});
sub count_of($object) { nqp::dispatch('ob32-count', $object) }
say('before the dispatch');
my $count := count_of($object);
say("the dispatch returned $count");
