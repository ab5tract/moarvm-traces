# OB30: for a native int attribute P6opaque's spesh hook takes the width from
# the type's storage spec (src/6model/reprs/P6opaque.c, the getattr_i,
# getattr_u, bindattr_i and bindattr_u cases of `spesh`), while the
# interpreter's bind and get go to P6int's functions, which take it from the
# REPR data. A compose that throws leaves the two apart: the rejected width
# is in the REPR data and the storage spec is the one from before
# (src/6model/reprs/P6int.c, compose).
#
# The attribute type is composed to 32 bits and then to 3, which throws. Its
# storage spec still says 32 bits, so the class gives the attribute four
# bytes, and the specialised code writes and reads four bytes
# (sp_p6obind_i32, sp_p6oget_i32). Its REPR data says 3, which is no case of
# P6int's width switch, so the interpreter writes and reads one byte.
# 0x12345678 bound and read back is 120 (0x78) interpreted and 305419896
# once the routine is specialised. The same with a type left at 64 bits in
# the spec (a new type composed to 3).
#
# Run: MVM_SPESH_BLOCKING=1 nqp-m OB30-attribute-width-spec-against-repr-data.nqp   (the last call differs)
#      MVM_SPESH_DISABLE=1  nqp-m OB30-attribute-width-spec-against-repr-data.nqp   (the same throughout)
sub failed_type(int $legal_bits) {
    my $type := nqp::newtype(nqp::null(), 'P6int');
    nqp::composetype($type, nqp::hash('integer', nqp::hash('bits', $legal_bits)));
    try { nqp::composetype($type, nqp::hash('integer', nqp::hash('bits', 3))); CATCH { } }
    $type
}
sub guard_type() {
    my $type := nqp::newtype(nqp::null(), 'P6int');
    nqp::composetype($type, nqp::hash('integer', nqp::hash('bits', 64)));
    $type
}
my $spec_32_type := failed_type(32);
my $spec_64_type := failed_type(64);
my $class := nqp::newtype(nqp::null(), 'P6opaque');
nqp::composetype($class, nqp::hash('attribute', nqp::list(nqp::list($class, nqp::list(
    nqp::hash('name', '$!before', 'type', guard_type()),
    nqp::hash('name', '$!spec32', 'type', $spec_32_type),
    nqp::hash('name', '$!between', 'type', guard_type()),
    nqp::hash('name', '$!spec64', 'type', $spec_64_type),
    nqp::hash('name', '$!after', 'type', guard_type()),
), nqp::list()))));
my $object := nqp::create($class);

sub round_trip_32($object, $class, int $value) { nqp::bindattr_i($object, $class, '$!spec32', $value); nqp::getattr_i($object, $class, '$!spec32') }
sub round_trip_64($object, $class, int $value) { nqp::bindattr_i($object, $class, '$!spec64', $value); nqp::getattr_i($object, $class, '$!spec64') }

say('spec of the 32-bit type after the failed compose: bits=' ~ nqp::objprimbits($spec_32_type) ~ '; of the 64-bit type: bits=' ~ nqp::objprimbits($spec_64_type));
my int $first_32 := round_trip_32($object, $class, 0x12345678);
my int $first_64 := round_trip_64($object, $class, 0x0123456789ABCDEF);
my int $iteration := 0;
while $iteration < 200000 {
    round_trip_32($object, $class, 0x12345678);
    round_trip_64($object, $class, 0x0123456789ABCDEF);
    $iteration++;
}
my int $last_32 := round_trip_32($object, $class, 0x12345678);
my int $last_64 := round_trip_64($object, $class, 0x0123456789ABCDEF);
say("spec 32, REPR data 3: bind and read 0x12345678:         first call $first_32, after 200000 calls $last_32");
say("spec 64, REPR data 3: bind and read 0x0123456789ABCDEF: first call $first_64, after 200000 calls $last_64");
say('the attributes around them: before=' ~ nqp::getattr_i($object, $class, '$!before')
    ~ ' between=' ~ nqp::getattr_i($object, $class, '$!between') ~ ' after=' ~ nqp::getattr_i($object, $class, '$!after'));
say($first_32 == $last_32 && $first_64 == $last_64 ?? 'same' !! 'DIFFERENT');
