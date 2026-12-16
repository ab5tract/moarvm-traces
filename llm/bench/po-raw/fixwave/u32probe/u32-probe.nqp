# Probe of the default x64 JIT's sp_p6oget_u32 (src/jit/x64/emit.dasc,
# "mov TMP3d, [TMP2d]"): a hot getattr_u of a uint32 attribute, and a hot
# getattr_i of an int32 one, on an object whose address is above 4 GiB,
# and on one whose body was replaced (the read then goes through
# body.replaced). The sums must be the same with MVM_JIT_DISABLE=1.
sub int_type(str $debug_name, int $bits, int $unsigned) {
    my $type := nqp::newtype(nqp::null(), 'P6int');
    nqp::setdebugtypename($type, $debug_name);
    my $integer_info := nqp::hash('bits', $bits);
    if $unsigned { $integer_info<unsigned> := 1 }
    nqp::composetype($type, nqp::hash('integer', $integer_info));
    $type
}
my $u32_type := int_type('u32', 32, 1);
my $i32_type := int_type('i32', 32, 0);
my $i64_type := int_type('i64', 64, 0);
my $holder_type := nqp::newtype(nqp::null(), 'P6opaque');
nqp::setdebugtypename($holder_type, 'Holder');
nqp::composetype($holder_type, nqp::hash('attribute', nqp::list(nqp::list($holder_type, nqp::list(
    nqp::hash('name', '$!pad', 'type', $i64_type),
    nqp::hash('name', '$!u32', 'type', $u32_type),
    nqp::hash('name', '$!i32', 'type', $i32_type)), nqp::list()))));
my $bigger_type := nqp::newmixintype(nqp::null(), 'P6opaque');
nqp::setdebugtypename($bigger_type, 'Bigger');
nqp::composetype($bigger_type, nqp::hash('attribute', nqp::list(
    nqp::list($bigger_type, nqp::list(nqp::hash('name', '$!extra', 'type', $i64_type), nqp::hash('name', '$!extra2', 'type', $i64_type)), nqp::list($holder_type)),
    nqp::list($holder_type, nqp::list(
        nqp::hash('name', '$!pad', 'type', $i64_type),
        nqp::hash('name', '$!u32', 'type', $u32_type),
        nqp::hash('name', '$!i32', 'type', $i32_type)), nqp::list()))));

# The read is in a sub of its own: there the object's type is the type of the
# argument, which the specialiser knows (in the loop itself the on-stack
# replacement's merge loses it, and the getattr is not rewritten).
sub read_u($object) { nqp::getattr_u($object, $holder_type, '$!u32') }
sub read_i($object) { nqp::getattr_i($object, $holder_type, '$!i32') }
sub hot_u($object) {
    my int $index := 0;
    my int $sum := 0;
    while $index < 300000 {
        $sum := $sum + read_u($object);
        $index++;
    }
    $sum
}
sub hot_i($object) {
    my int $index := 0;
    my int $sum := 0;
    while $index < 300000 {
        $sum := $sum + read_i($object);
        $index++;
    }
    $sum
}
sub address_line(str $label, $object) {
    my int $address := nqp::where($object);
    say("$label address above 4 GiB: " ~ (nqp::bitshiftr_i($address, 32) != 0 ?? 'yes' !! 'no'));
    note("$label address: $address");
}
my $holder := nqp::create($holder_type);
nqp::bindattr_u($holder, $holder_type, '$!u32', 4000000123);
nqp::bindattr_i($holder, $holder_type, '$!i32', -2000000123);
address_line('plain', $holder);
say("plain u32 sum 1: " ~ hot_u($holder));
say("plain u32 sum 2: " ~ hot_u($holder));
say("plain i32 sum 1: " ~ hot_i($holder));
say("plain i32 sum 2: " ~ hot_i($holder));
my $replaced := nqp::create($holder_type);
nqp::bindattr_u($replaced, $holder_type, '$!u32', 4294967295);
nqp::bindattr_i($replaced, $holder_type, '$!i32', -1);
nqp::rebless($replaced, $bigger_type);
address_line('replaced', $replaced);
say("replaced u32 sum: " ~ hot_u($replaced));
say("replaced i32 sum: " ~ hot_i($replaced));
