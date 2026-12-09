# OB31: a dispatcher that tracks a native attribute (the syscall
# dispatcher-track-attr) reads 64 bits at the attribute's offset whatever the
# attribute's width: MVM_disp_program_record_track_attr (src/disp/program.c)
# calls MVM_p6opaque_read_int64 for every integer attribute and
# MVM_p6opaque_read_num64 for every num attribute, and the recorded program
# does the same when it runs.
#
# A class with eight 8-bit attributes holding 0x11, 0x22, ... 0x88, then a
# 64-bit one holding -1. Tracking the second attribute gives
# 0xFF88776655443322 on a little-endian machine (its own byte, the six
# 8-bit attributes after it and the first byte of the 64-bit one), which is
# -33645715804376286, not 0x22. The attribute tracked here has eight bytes
# of the same object after it, so the read stays inside the object; for the
# last attribute of an object it would not.
#
# Run: nqp-m OB31-track-attr-reads-64-bits.nqp   (any spesh setting)
sub int_type(int $bits) {
    my $type := nqp::newtype(nqp::null(), 'P6int');
    nqp::composetype($type, nqp::hash('integer', nqp::hash('bits', $bits)));
    $type
}
my $int8_type := int_type(8);
my @attributes := nqp::list();
my @names := nqp::list_s('$!a', '$!b', '$!c', '$!d', '$!e', '$!f', '$!g', '$!h');
for @names -> $name { nqp::push(@attributes, nqp::hash('name', $name, 'type', $int8_type)) }
nqp::push(@attributes, nqp::hash('name', '$!wide', 'type', int_type(64)));
my $class := nqp::newtype(nqp::null(), 'P6opaque');
nqp::composetype($class, nqp::hash('attribute', nqp::list(nqp::list($class, @attributes, nqp::list()))));
my $object := nqp::create($class);
my int $index := 0;
for @names -> $name { $index++; nqp::bindattr_i($object, $class, $name, $index * 0x11) }
nqp::bindattr_i($object, $class, '$!wide', -1);

my str $recorded := '';
nqp::register('ob31-track-b', -> $capture {
    my $tracked_attribute := nqp::track('attr', nqp::track('arg', $capture, 0), $class, '$!b');
    my $result_capture := nqp::syscall('dispatcher-insert-arg',
        nqp::syscall('dispatcher-drop-arg', $capture, 0), 0, $tracked_attribute);
    $recorded := 'primspec=' ~ nqp::captureposprimspec($result_capture, 0) ~ ' value=' ~ nqp::captureposarg_i($result_capture, 0);
    nqp::delegate('boot-value', $result_capture);
});
sub tracked_b($object) { nqp::dispatch('ob31-track-b', $object) }
my $first := tracked_b($object);
my $second := tracked_b($object);
say('getattr_i of $!b: ' ~ nqp::getattr_i($object, $class, '$!b') ~ ' (0x22 is 34)');
say("the dispatcher while recording: $recorded");
say("the dispatch, first call (recording) $first, second call (the recorded program) $second");
say('0xFF88776655443322 as a signed integer is -33645715804376286');
say($first == 34 && $second == 34 ?? 'as wide as the attribute' !! 'WIDER THAN THE ATTRIBUTE');
