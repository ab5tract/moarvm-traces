# PB-B (ported-bugs interlude, area B; p6-differences.md C4): P6num's
# deserialize_repr_data accepts the integer widths 1, 2, 4, 8 and 16 and says
# "int size" when it refuses one. After the fix it accepts 32 and 64 and says
# "MVMP6num: Unsupported num size".
#
# The blob of a 64-bit P6num type is serialized and the one byte of its REPR
# data is replaced by each width in turn (with_repr_data). On the builds of the branch's start a type
# with such a width could also be made by a compose that throws (C1); area A
# takes that route away, so the blob is crafted.
#
# Each check prints what the build does and, in brackets, what the fix
# defines. Last line: "verdict: BUG in N of M checks" or "verdict: fixed (M
# checks)".
#
# Run: nqp-m PB-B-p6num-deserialize-widths.nqp   (any spesh setting)

my int $checks := 0;
my int $bugs := 0;
sub check(str $name, str $got, str $fixed) {
    $checks++;
    my str $mark := 'as fixed';
    if $got ne $fixed { $bugs++; $mark := 'BUG' }
    say("$name: $got [fixed: $fixed] $mark");
}
sub outcome(&code) {
    my $result;
    try { $result := code(); CATCH { $result := 'DIED ' ~ nqp::getmessage($!) } }
    $result
}
sub spec_of($type) {
    'prim=' ~ nqp::objprimspec($type) ~ ' bits=' ~ nqp::objprimbits($type) ~ ' unsigned=' ~ nqp::objprimunsigned($type)
}
my $byte_type := nqp::newtype(nqp::null(), 'P6int');
nqp::composetype($byte_type, nqp::hash('integer', nqp::hash('bits', 8, 'unsigned', 1)));
my $bytes_type := nqp::newtype(nqp::null(), 'VMArray');
nqp::composetype($bytes_type, nqp::hash('array', nqp::hash('type', $byte_type)));

sub read_u32($bytes, int $at) {
    nqp::atpos_i($bytes, $at) + nqp::atpos_i($bytes, $at + 1) * 256 + nqp::atpos_i($bytes, $at + 2) * 65536 + nqp::atpos_i($bytes, $at + 3) * 16777216
}
sub write_u32($bytes, int $at, int $value) {
    nqp::bindpos_i($bytes, $at, nqp::bitand_i($value, 255));
    nqp::bindpos_i($bytes, $at + 1, nqp::bitand_i(nqp::bitshiftr_i($value, 8), 255));
    nqp::bindpos_i($bytes, $at + 2, nqp::bitand_i(nqp::bitshiftr_i($value, 16), 255));
    nqp::bindpos_i($bytes, $at + 3, nqp::bitand_i(nqp::bitshiftr_i($value, 24), 255));
}
# The bytes MVM_serialization_write_int writes for a value from -1 to 2**19 - 1.
sub varint_bytes(int $value) {
    if $value >= -1 && $value <= 126 { return nqp::list_i(128 + $value + 1) }
    if $value <= 0x7FF { return nqp::list_i(16 + nqp::bitshiftr_i($value, 8), nqp::bitand_i($value, 255)) }
    nqp::list_i(32 + nqp::bitshiftr_i($value, 16), nqp::bitand_i($value, 255), nqp::bitand_i(nqp::bitshiftr_i($value, 8), 255))
}
# A copy of $blob in which the $old_length bytes of the REPR data of the
# context's first STable (the type's: it is the first the writer meets) are
# replaced by @repr_data_bytes. What follows moves: the offsets of the other
# STables' rows that lie behind it and the seven header fields that locate
# the sections after the STable data.
sub with_repr_data($blob, int $old_length, @repr_data_bytes) {
    my int $stables_table := read_u32($blob, 12);
    my int $stable_count := read_u32($blob, 16);
    my int $repr_data_offset := read_u32($blob, $stables_table + 8);
    my int $repr_data_at := read_u32($blob, 20) + $repr_data_offset;
    my $crafted := nqp::create($bytes_type);
    my int $index := 0;
    while $index < $repr_data_at { nqp::push_i($crafted, nqp::atpos_i($blob, $index)); $index++ }
    for @repr_data_bytes -> $byte { nqp::push_i($crafted, $byte) }
    $index := $repr_data_at + $old_length;
    my int $blob_size := nqp::elems($blob);
    while $index < $blob_size { nqp::push_i($crafted, nqp::atpos_i($blob, $index)); $index++ }
    my int $moved_by := nqp::elems(@repr_data_bytes) - $old_length;
    my int $row := 0;
    while $row < $stable_count {
        for (4, 8) -> $row_field {
            my int $field_at := $stables_table + 12 * $row + $row_field;
            my int $offset := read_u32($crafted, $field_at);
            write_u32($crafted, $field_at, $offset + $moved_by) if $offset > $repr_data_offset;
        }
        $row++;
    }
    for (24, 32, 36, 44, 52, 56, 64) -> $header_field {
        write_u32($crafted, $header_field, read_u32($crafted, $header_field) + $moved_by);
    }
    $crafted
}
my str $base64_digits := 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/';
sub bytes_to_base64($bytes) {
    my @parts := nqp::list_s();
    my int $byte_count := nqp::elems($bytes);
    my int $index := 0;
    while $index < $byte_count {
        my int $bytes_left := $byte_count - $index;
        my int $triple := nqp::atpos_i($bytes, $index) * 65536;
        $triple := $triple + nqp::atpos_i($bytes, $index + 1) * 256 if $bytes_left > 1;
        $triple := $triple + nqp::atpos_i($bytes, $index + 2) if $bytes_left > 2;
        nqp::push_s(@parts, nqp::substr($base64_digits, nqp::bitand_i(nqp::bitshiftr_i($triple, 18), 63), 1));
        nqp::push_s(@parts, nqp::substr($base64_digits, nqp::bitand_i(nqp::bitshiftr_i($triple, 12), 63), 1));
        nqp::push_s(@parts, $bytes_left > 1 ?? nqp::substr($base64_digits, nqp::bitand_i(nqp::bitshiftr_i($triple, 6), 63), 1) !! '=');
        nqp::push_s(@parts, $bytes_left > 2 ?? nqp::substr($base64_digits, nqp::bitand_i($triple, 63), 1) !! '=');
        $index := $index + 3;
    }
    nqp::join('', @parts)
}

my $num_type := nqp::newtype(nqp::null(), 'P6num');
nqp::setdebugtypename($num_type, 'serial_num');
nqp::composetype($num_type, nqp::hash('float', nqp::hash('bits', 64)));
my @string_heap := nqp::list_s();
my $write_context := nqp::createsc('PB_B_IN');
nqp::scsetobj($write_context, 0, $num_type);
nqp::setobjsc($num_type, $write_context);
my $blob := nqp::serializetobuf($write_context, @string_heap, $bytes_type);

sub read_with_width(int $bits) {
    outcome({
        my $read_context := nqp::createsc('PB_B_OUT_' ~ $bits);
        nqp::deserialize(bytes_to_base64(with_repr_data($blob, 1, varint_bytes($bits))), $read_context, @string_heap, nqp::list(), nqp::null());
        'read; ' ~ spec_of(nqp::scgetobj($read_context, 0))
    })
}
for (64, 32) -> $bits {
    check("P6num REPR data with a width of $bits (accepted before and after)", read_with_width($bits), "read; prim=2 bits=$bits unsigned=0");
}
for (16, 8, 4, 2, 1) -> $bits {
    check("P6num REPR data with a width of $bits", read_with_width($bits), "DIED MVMP6num: Unsupported num size ({$bits}bit)");
}
for (3, 0, 128) -> $bits {
    check("P6num REPR data with a width of $bits (refused before and after; the text)", read_with_width($bits), "DIED MVMP6num: Unsupported num size ({$bits}bit)");
}
say($bugs ?? "verdict: BUG in $bugs of $checks checks" !! "verdict: fixed ($checks checks)");
