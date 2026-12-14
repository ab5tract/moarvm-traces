# OB227: the native_ref container spec is accepted on a type of any
# representation (containers.c native_ref_set_container_spec sets it,
# native_ref_configure_container_spec does nothing), and its fetches read
# the type's REPR data as a NativeRef's (MVMNativeRefREPRData:
# primitive_type, ref_kind, is_unsigned) whatever the representation is.
#   PROBE_CASE=p6int-64            a P6int type of 64 bits: its REPR data
#                                  starts with bits = 64, no primitive type
#   PROBE_CASE=p6int-1-unsigned    an unsigned P6int type of 1 bit: bits = 1
#                                  reads as the int primitive type,
#                                  is_unsigned = 1 as a lexical reference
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
say('the box is a container afterwards: ' ~ nqp::iscont($box));
$died := 'did not die';
my $read;
if $probe_case eq 'p6str' {
    try { $read := nqp::decont_s($box); CATCH { $died := 'DIED ' ~ nqp::getmessage($!) } }
    say("decont_s of the box: $died" ~ ($died eq 'did not die' ?? ", read $read" !! ''));
}
else {
    try { $read := nqp::decont_i($box); CATCH { $died := 'DIED ' ~ nqp::getmessage($!) } }
    say("decont_i of the box: $died" ~ ($died eq 'did not die' ?? ", read $read" !! ''));
}
