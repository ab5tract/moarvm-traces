# OB33: nqp::captureposarg_u refuses an unsigned argument and accepts a
# signed one. MVM_capture_arg_pos_u (src/6model/reprs/MVMCapture.c) tests
# `arg_flags[idx] & MVM_CALLSITE_ARG_INT`; a uint argument has the flag
# MVM_CALLSITE_ARG_UINT (128), not MVM_CALLSITE_ARG_INT (2), so the test
# fails for the one kind the op is for. MVM_capture_arg_pos_i, beside it,
# accepts both (`& (MVM_CALLSITE_ARG_INT | MVM_CALLSITE_ARG_UINT)`).
#
# The uint argument here is a tracked attribute of an unsigned P6int type
# (as in OB32).
#
# Run: nqp-m OB33-captureposarg-u-refuses-uint.nqp   (any spesh setting)
sub int_type(int $unsigned) {
    my $type := nqp::newtype(nqp::null(), 'P6int');
    nqp::composetype($type, nqp::hash('integer', nqp::hash('bits', 64, 'unsigned', $unsigned)));
    $type
}
my $class := nqp::newtype(nqp::null(), 'P6opaque');
nqp::composetype($class, nqp::hash('attribute', nqp::list(nqp::list($class, nqp::list(
    nqp::hash('name', '$!unsigned', 'type', int_type(1)),
    nqp::hash('name', '$!signed', 'type', int_type(0)),
), nqp::list()))));
my $object := nqp::create($class);
nqp::bindattr_i($object, $class, '$!unsigned', 5);
nqp::bindattr_i($object, $class, '$!signed', 6);

my str $seen;
sub look($capture, str $attribute_name) {
    my $tracked_attribute := nqp::track('attr', nqp::track('arg', $capture, 0), $class, $attribute_name);
    my $attribute_capture := nqp::syscall('dispatcher-insert-arg',
        nqp::syscall('dispatcher-drop-arg', $capture, 0), 0, $tracked_attribute);
    $seen := 'primspec=' ~ nqp::captureposprimspec($attribute_capture, 0);
    try {
        my uint $read := nqp::captureposarg_u($attribute_capture, 0);
        $seen := $seen ~ ', captureposarg_u gives ' ~ $read;
        CATCH { $seen := $seen ~ ', captureposarg_u throws "' ~ nqp::getmessage($!) ~ '"' }
    }
    try {
        my int $read := nqp::captureposarg_i($attribute_capture, 0);
        $seen := $seen ~ ', captureposarg_i gives ' ~ $read;
        CATCH { $seen := $seen ~ ', captureposarg_i throws "' ~ nqp::getmessage($!) ~ '"' }
    }
    nqp::delegate('boot-constant', nqp::syscall('dispatcher-insert-arg-literal-str', $capture, 0, 'done'));
}
nqp::register('ob33-unsigned', -> $capture { look($capture, '$!unsigned') });
nqp::register('ob33-signed', -> $capture { look($capture, '$!signed') });
nqp::dispatch('ob33-unsigned', $object);
say("an unsigned attribute (uint argument): $seen");
nqp::dispatch('ob33-signed', $object);
say("a signed attribute (int argument):     $seen");
