# KB4, OB39: a P6int type that was never composed (64 bits by default) is
# used as a member type (CStruct, CPPStruct, CUnion) or as an element type
# (CArray), which lays storage out from its storage spec; only then is the
# type composed for the first time, to 8 bits. KB4_LATE names the REPR.
# The object or array made before the late compose is then read and written
# through the type's present width at offsets laid out for the old one.
# A view of the same bytes as a 64-bit integer (a CArray of a type composed
# to 64 bits, by nqp::nativecallcast) shows what a C function would see.
native kb_wide is repr('P6int') { }
class KBHolder { has $!sample; }
nqp::composetype(kb_wide, nqp::hash('integer', nqp::hash('bits', 64, 'unsigned', 0)));
my $wide_array := KBHolder.HOW.new_type(:name('KBWideView'), :repr('CArray'));
nqp::composetype($wide_array, nqp::hash('array', nqp::hash('type', kb_wide)));
my $case := nqp::atkey(nqp::getenvhash(), 'KB4_LATE');
my $late_type := nqp::newtype(KBHolder.HOW.new, 'P6int');
nqp::setdebugtypename($late_type, 'kb_late');
sub compose_late() {
    try {
        nqp::composetype($late_type, nqp::hash('integer', nqp::hash('bits', 8, 'unsigned', 0)));
        say('the type the layout was taken from is composed to 8 bits: accepted');
        CATCH { say('the type the layout was taken from is composed to 8 bits: refused: ' ~ ~$!) }
    }
}
if $case eq 'CArray' {
    my $array_type := KBHolder.HOW.new_type(:name('KBLateArray'), :repr('CArray'));
    nqp::composetype($array_type, nqp::hash('array', nqp::hash('type', $late_type)));
    my $array := nqp::create($array_type);
    nqp::bindpos_i($array, 0, 0x0102030405060708); nqp::bindpos_i($array, 1, 2); nqp::bindpos_i($array, 2, 3);
    say('before: elements ' ~ nqp::atpos_i($array, 0) ~ ',' ~ nqp::atpos_i($array, 1) ~ ',' ~ nqp::atpos_i($array, 2));
    compose_late();
    say('after:  elements ' ~ nqp::atpos_i($array, 0) ~ ',' ~ nqp::atpos_i($array, 1) ~ ',' ~ nqp::atpos_i($array, 2));
    nqp::bindpos_i($array, 1, -1);
    my $view := nqp::nativecallcast($wide_array, $wide_array, $array);
    say('after a bind of -1 to element 1, the 8 bytes of element 1 as a 64-bit integer: ' ~ nqp::atpos_i($view, 1));
}
else {
    my $struct := KBHolder.HOW.new_type(:name('KBLate' ~ $case), :repr($case));
    nqp::composetype($struct, nqp::hash('attribute', [[$struct, [nqp::hash('name', '$!a', 'type', $late_type)], []]]));
    my $object := nqp::create($struct);
    nqp::bindattr_i($object, $struct, '$!a', 0x0102030405060708);
    say('before: size ' ~ nqp::nativecallsizeof($struct) ~ ', a=' ~ nqp::getattr_i($object, $struct, '$!a'));
    compose_late();
    say('after:  size ' ~ nqp::nativecallsizeof($struct) ~ ', a=' ~ nqp::getattr_i($object, $struct, '$!a'));
    nqp::bindattr_i($object, $struct, '$!a', -1);
    my $view := nqp::nativecallcast($wide_array, $wide_array, $object);
    say('after a bind of -1 to a, the 8 bytes of a as a 64-bit integer: ' ~ nqp::atpos_i($view, 0));
}
