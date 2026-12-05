# OB29: the specialiser's box/unbox pair elimination ignores the width of the
# box type (src/spesh/optimize.c, try_eliminate_one_box_unbox).
#
# unbox_i(box_i(128, <an 8-bit P6int type>)) is -128: the box stores one byte.
# unbox_n(box_n(0.1, <a 32-bit P6num type>)) is 0.10000000149011612: the box
# stores a float. Once the routine is specialised the pair is replaced by the
# value that went in, and the results are 128 and 0.1.
#
# Run: MVM_SPESH_BLOCKING=1 nqp-m OB29-box-unbox-pair-width.nqp   (wrong on the last call)
#      MVM_SPESH_DISABLE=1  nqp-m OB29-box-unbox-pair-width.nqp   (right throughout)
my $int8_type := nqp::newtype(nqp::null(), 'P6int');
nqp::composetype($int8_type, nqp::hash('integer', nqp::hash('bits', 8)));
my $uint16_type := nqp::newtype(nqp::null(), 'P6int');
nqp::composetype($uint16_type, nqp::hash('integer', nqp::hash('bits', 16, 'unsigned', 1)));
my $num32_type := nqp::newtype(nqp::null(), 'P6num');
nqp::composetype($num32_type, nqp::hash('float', nqp::hash('bits', 32)));

sub int_round_trip(int $value, $type) { nqp::unbox_i(nqp::box_i($value, $type)) }
sub uint_round_trip(int $value, $type) { my uint $unsigned_value := $value; nqp::unbox_u(nqp::box_u($unsigned_value, $type)) }
sub num_round_trip(num $value, $type) { nqp::unbox_n(nqp::box_n($value, $type)) }

my int $int_first := int_round_trip(128, $int8_type);
my int $uint_first := uint_round_trip(65537, $uint16_type);
my num $num_first := num_round_trip(0.1e0, $num32_type);
my int $iteration := 0;
while $iteration < 200000 {
    int_round_trip(128, $int8_type);
    uint_round_trip(65537, $uint16_type);
    num_round_trip(0.1e0, $num32_type);
    $iteration++;
}
my int $int_last := int_round_trip(128, $int8_type);
my int $uint_last := uint_round_trip(65537, $uint16_type);
my num $num_last := num_round_trip(0.1e0, $num32_type);
say("int8   unbox_i(box_i(128)):   first call $int_first, after 200000 calls $int_last");
say("uint16 unbox_u(box_u(65537)): first call $uint_first, after 200000 calls $uint_last");
say("num32  unbox_n(box_n(0.1)):   first call $num_first, after 200000 calls $num_last");
say($int_first == $int_last && $uint_first == $uint_last && nqp::iseq_n($num_first, $num_last) ?? 'same' !! 'DIFFERENT');
