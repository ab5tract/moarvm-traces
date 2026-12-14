# OB227 at JIT compile time (po-spesh.md section 10, P2): native-ref-on-a-box.nqp
# with its decont in a hot routine. Since the Zig hooks leave decont_* of a
# type with a container spec as it is (OB225, p6/shared.zig decontIsAFetch),
# a decont of a box of a native_ref type stays in the specialised graph,
# and the JIT (jit/graph.c consume_reprop, 1197-1253), given a known type
# that is concrete and has a container spec, asks
# MVM_container_devirtualize_fetch_for_jit (containers.c 766), which reads
# the type's REPR data as a NativeRef's: NULL for a P6str type.
#
# The routine reads the box from an outer lexical every call (the
# specialiser logs its type), but decont-s it only when $go is set: the
# 200,000 calls of the warm-up never run the decont, which on its own reads
# where it should not (native-ref-on-a-box.nqp). A process that ends before
# "warm-up done" ended while the routine was specialised or compiled.
#   PROBE_CASE=p6int-64            a P6int type of 64 bits
#   PROBE_CASE=p6int-1-unsigned    an unsigned P6int type of 1 bit
#   PROBE_CASE=p6str               a P6str type: it has no REPR data
class ContHOW { }
my $probe_case := nqp::atkey(nqp::getenvhash(), 'PROBE_CASE');
my $type;
my $box;
if $probe_case eq 'p6str' {
    $type := nqp::newtype(ContHOW, 'P6str');
    nqp::composetype($type, nqp::hash());
    $box := nqp::box_s('own', $type);
}
else {
    $type := nqp::newtype(ContHOW, 'P6int');
    nqp::composetype($type, $probe_case eq 'p6int-1-unsigned'
        ?? nqp::hash('integer', nqp::hash('bits', 1, 'unsigned', 1))
        !! nqp::hash());
    $box := nqp::box_i(1, $type);
}
my $died := 'did not die';
try { nqp::setcontspec($type, 'native_ref', nqp::hash()); CATCH { $died := 'DIED ' ~ nqp::getmessage($!) } }
say("setcontspec native_ref: $died");
my int $go := 0;
sub maybe_decont_s() { my $b := $box; $go ?? nqp::decont_s($b) !! 'skipped' }
sub maybe_decont_i() { my $b := $box; $go ?? nqp::decont_i($b) !! -1 }
my int $i := 0;
my $last;
if $probe_case eq 'p6str' {
    while $i < 200000 { $last := maybe_decont_s(); $i++ }
}
else {
    while $i < 200000 { $last := maybe_decont_i(); $i++ }
}
say("warm-up done, the decont not run: $last");
$go := 1;
$died := 'did not die';
my $read;
if $probe_case eq 'p6str' {
    try { $read := maybe_decont_s(); CATCH { $died := 'DIED ' ~ nqp::getmessage($!) } }
    say("decont_s of the box, hot: $died" ~ ($died eq 'did not die' ?? ", read $read" !! ''));
}
else {
    try { $read := maybe_decont_i(); CATCH { $died := 'DIED ' ~ nqp::getmessage($!) } }
    say("decont_i of the box, hot: $died" ~ ($died eq 'did not die' ?? ", read $read" !! ''));
}
