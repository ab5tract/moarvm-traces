# KB4, OB41 and D12: an integer type of 1, 2 or 4 bits as a member type of
# the three C struct REPRs, and nqp::nativecallsizeof of such a type.
# KB4_SUBBYTE names the REPR (CStruct, CPPStruct, CUnion) or is "sizeof".
# Each struct has two members: $!narrow of the width under test and $!next
# of 8 bits, so that a member without room would share its byte with $!next.
native kb_width_1  is repr('P6int') { }
native kb_width_2  is repr('P6int') { }
native kb_width_4  is repr('P6int') { }
native kb_width_8  is repr('P6int') { }
native kb_width_16 is repr('P6int') { }
native kb_num_32   is repr('P6num') { }
class KBHolder { has $!sample; }
nqp::composetype(kb_width_1,  nqp::hash('integer', nqp::hash('bits', 1,  'unsigned', 0)));
nqp::composetype(kb_width_2,  nqp::hash('integer', nqp::hash('bits', 2,  'unsigned', 0)));
nqp::composetype(kb_width_4,  nqp::hash('integer', nqp::hash('bits', 4,  'unsigned', 1)));
nqp::composetype(kb_width_8,  nqp::hash('integer', nqp::hash('bits', 8,  'unsigned', 0)));
nqp::composetype(kb_width_16, nqp::hash('integer', nqp::hash('bits', 16, 'unsigned', 0)));
nqp::composetype(kb_num_32,   nqp::hash('float',   nqp::hash('bits', 32)));
my $case := nqp::atkey(nqp::getenvhash(), 'KB4_SUBBYTE');
if $case eq 'sizeof' {
    for [kb_width_1, kb_width_2, kb_width_4, kb_width_8, kb_width_16] -> $type {
        say('nativecallsizeof of a P6int type of ' ~ nqp::objprimbits($type) ~ ' bits: ' ~ nqp::nativecallsizeof($type));
    }
    say('nativecallsizeof of a P6num type of 32 bits: ' ~ nqp::nativecallsizeof(kb_num_32));
}
else {
    for [kb_width_1, kb_width_2, kb_width_4, kb_width_8] -> $member_type {
        my $struct := KBHolder.HOW.new_type(:name('KB' ~ $case), :repr($case));
        my $what := $case ~ ' with a member of ' ~ nqp::objprimbits($member_type) ~ ' bits and one of 8';
        try {
            nqp::composetype($struct, nqp::hash('attribute', [[$struct, [
                nqp::hash('name', '$!narrow', 'type', $member_type),
                nqp::hash('name', '$!next',   'type', kb_width_8)], []]]));
            my $object := nqp::create($struct);
            nqp::bindattr_i($object, $struct, '$!next', 85);
            nqp::bindattr_i($object, $struct, '$!narrow', 1);
            say($what ~ ': composed, size ' ~ nqp::nativecallsizeof($struct) ~ '; next bound to 85, then narrow to 1: next reads ' ~ nqp::getattr_i($object, $struct, '$!next'));
            CATCH { say($what ~ ': refused: ' ~ ~$!) }
        }
    }
}
