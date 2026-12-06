# PB-A (ported-bugs interlude, area A; p6-differences.md C1, D4, D13, D7,
# D14, D15/OB30, C3, C6, C8, D11): compose and deserialize_repr_data of P6int
# and P6num narrow a width to the 16-bit field, store it, and only then check
# it; `unsigned` is stored after that; the storage spec is remade last, after
# the throw.
#
# Each check prints what the build does and, in brackets, what the fix
# defines (spec, "Area A"). The last line counts the checks that show the
# bug: "verdict: BUG in N of M checks" on a build with the bug, "verdict:
# fixed (M checks)" on a build without it.
#
# Run: nqp-m PB-A-compose-width.nqp   (any spesh setting)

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
my @hiding_place := nqp::list(nqp::null());
sub hide($box) { nqp::bindpos(@hiding_place, 0, $box); nqp::atpos(@hiding_place, 0) }
my int $pattern := 0x0123456789ABCDEF;
# What a box of $type holds after box_i of the pattern (OB29: read through
# hide(), so that the specialiser cannot replace the read by the value).
sub int_stores($type) {
    my $box := hide(nqp::box_i($pattern, $type));
    my int $signed_read := nqp::unbox_i($box);
    "unbox_i=$signed_read"
}
my $byte_type := nqp::newtype(nqp::null(), 'P6int');
nqp::composetype($byte_type, nqp::hash('integer', nqp::hash('bits', 8, 'unsigned', 1)));
my $bytes_type := nqp::newtype(nqp::null(), 'VMArray');
nqp::composetype($bytes_type, nqp::hash('array', nqp::hash('type', $byte_type)));
my $scratch_bytes := nqp::create($bytes_type);
nqp::setelems($scratch_bytes, 8);
my str $hex_digits := '0123456789abcdef';
sub hex_of_num(num $value) {
    nqp::writenum($scratch_bytes, 0, $value, 13);
    my @parts := nqp::list_s();
    my int $index := 7;
    while $index >= 0 {
        my int $byte := nqp::atpos_i($scratch_bytes, $index);
        nqp::push_s(@parts, nqp::substr($hex_digits, nqp::bitshiftr_i($byte, 4), 1) ~ nqp::substr($hex_digits, nqp::bitand_i($byte, 15), 1));
        $index--;
    }
    nqp::join('', @parts)
}
sub num_stores($type) { 'unbox_n=' ~ hex_of_num(nqp::unbox_n(hide(nqp::box_n(0.1e0, $type)))) }
sub new_int_type(str $name) { my $type := nqp::newtype(nqp::null(), 'P6int'); nqp::setdebugtypename($type, $name); $type }
sub new_num_type(str $name) { my $type := nqp::newtype(nqp::null(), 'P6num'); nqp::setdebugtypename($type, $name); $type }
sub compose_integer($type, $integer_info) { nqp::composetype($type, nqp::hash('integer', $integer_info)); 'composed' }
sub compose_float($type, $float_info) { nqp::composetype($type, nqp::hash('float', $float_info)); 'composed' }

# ---- 0. What a box of a healthy type stores (the values the later checks expect).
my $healthy_int := new_int_type('healthy_int');
compose_integer($healthy_int, nqp::hash('bits', 16, 'unsigned', 1));
check('0a. control: a box of a 16-bit unsigned P6int type', spec_of($healthy_int) ~ '; a box stores ' ~ int_stores($healthy_int),
    'prim=10 bits=16 unsigned=1; a box stores unbox_i=-12817');
my $healthy_num := new_num_type('healthy_num');
compose_float($healthy_num, nqp::hash('bits', 32));
check('0b. control: a box of a 32-bit P6num type', spec_of($healthy_num) ~ '; a box stores ' ~ num_stores($healthy_num),
    'prim=2 bits=32 unsigned=0; a box stores unbox_n=3fb99999a0000000');

# ---- 1. A width outside 16 bits is narrowed and then accepted (C1).
my $narrowed_int := new_int_type('narrowed_int');
check('1a. P6int compose bits=65544',
    outcome({ compose_integer($narrowed_int, nqp::hash('bits', 65544)) }) ~ '; ' ~ spec_of($narrowed_int),
    'DIED MVMP6int: Unsupported int size (65544bit); prim=1 bits=64 unsigned=0');
my $narrowed_num := new_num_type('narrowed_num');
check('1b. P6num compose bits=65568',
    outcome({ compose_float($narrowed_num, nqp::hash('bits', 65568)) }) ~ '; ' ~ spec_of($narrowed_num),
    'DIED MVMP6num: Unsupported num size (65568bit); prim=2 bits=64 unsigned=0');

# ---- 2. The message prints the narrowed value (D11).
check('2a. P6int compose bits=32768',
    outcome({ compose_integer(new_int_type('message_int'), nqp::hash('bits', 32768)) }),
    'DIED MVMP6int: Unsupported int size (32768bit)');
check('2b. P6int compose bits=131072',
    outcome({ compose_integer(new_int_type('message_int_2'), nqp::hash('bits', 131072)) }),
    'DIED MVMP6int: Unsupported int size (131072bit)');
check('2c. P6num compose bits=32768',
    outcome({ compose_float(new_num_type('message_num'), nqp::hash('bits', 32768)) }),
    'DIED MVMP6num: Unsupported num size (32768bit)');

# ---- 3. A compose that throws leaves the rejected width in the type (C1, D4).
my $rejected_int := new_int_type('rejected_int');
compose_integer($rejected_int, nqp::hash('bits', 16, 'unsigned', 1));
check('3a. P6int 16 bits unsigned, then compose bits=3',
    outcome({ compose_integer($rejected_int, nqp::hash('bits', 3)) }) ~ '; ' ~ spec_of($rejected_int) ~ '; a box stores ' ~ int_stores($rejected_int),
    'DIED MVMP6int: Unsupported int size (3bit); prim=10 bits=16 unsigned=1; a box stores unbox_i=-12817');
# ---- 4. A compose that names no width then publishes the rejected one (D13).
check('3b. the same type, then compose with an empty hash',
    outcome({ nqp::composetype($rejected_int, nqp::hash()); 'composed' }) ~ '; ' ~ spec_of($rejected_int),
    'composed; prim=10 bits=16 unsigned=1');
my $rejected_num := new_num_type('rejected_num');
compose_float($rejected_num, nqp::hash('bits', 32));
check('3c. P6num 32 bits, then compose bits=16',
    outcome({ compose_float($rejected_num, nqp::hash('bits', 16)) }) ~ '; ' ~ spec_of($rejected_num) ~ '; a box stores ' ~ num_stores($rejected_num),
    'DIED MVMP6num: Unsupported num size (16bit); prim=2 bits=32 unsigned=0; a box stores unbox_n=3fb99999a0000000');
check('3d. the same type, then compose with an empty hash',
    outcome({ nqp::composetype($rejected_num, nqp::hash()); 'composed' }) ~ '; ' ~ spec_of($rejected_num),
    'composed; prim=2 bits=32 unsigned=0');
# A width of 0 after a failed compose: the spec falls back to a static
# default (C6) and P6num's unbox rewrite fires for it (C8).
my $zero_int := new_int_type('zero_int');
compose_integer($zero_int, nqp::hash('bits', 16, 'unsigned', 1));
check('3e. P6int 16 bits unsigned, then compose bits=131072 (0 after narrowing)',
    outcome({ compose_integer($zero_int, nqp::hash('bits', 131072)) }) ~ '; ' ~ spec_of($zero_int) ~ '; a box stores ' ~ int_stores($zero_int),
    'DIED MVMP6int: Unsupported int size (131072bit); prim=10 bits=16 unsigned=1; a box stores unbox_i=-12817');

# ---- 5. A throw while `unsigned` is read comes after the width is stored (D4).
my $bad_unsigned := new_int_type('bad_unsigned');
compose_integer($bad_unsigned, nqp::hash('bits', 16, 'unsigned', 1));
check('4. P6int 16 bits unsigned, then compose bits=8 with a string as `unsigned`',
    outcome({ compose_integer($bad_unsigned, nqp::hash('bits', 8, 'unsigned', 'x')) }) ~ '; ' ~ spec_of($bad_unsigned) ~ '; a box stores ' ~ int_stores($bad_unsigned),
    'DIED This representation (P6str) cannot unbox to a native int (for type BOOTStr); prim=10 bits=16 unsigned=1; a box stores unbox_i=-12817');

# ---- 6. `unsigned` is stored as given, 16 bits in the REPR data and 8 in the spec (C3).
for (2, 256, 65536, -1) -> $unsigned_value {
    my $unsigned_type := new_int_type('unsigned_type');
    check("5. P6int compose bits=16 unsigned=$unsigned_value",
        outcome({ compose_integer($unsigned_type, nqp::hash('bits', 16, 'unsigned', $unsigned_value)) }) ~ '; ' ~ spec_of($unsigned_type),
        'composed; prim=10 bits=16 unsigned=1');
}

# ---- 7. The deserializers narrow before they check (D14). The blob of a
# type is serialized, and the bytes of its REPR data (P6int: the width and
# `unsigned`, one byte each; P6num: the width, one byte) are replaced, here
# by a width that needs more than 16 bits.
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
# Serializes a context holding one new type (a type that has been in a
# context keeps its STable there, so every read gets a type of its own) and
# reads it back with the REPR data replaced; the result is the spec of the
# type read, or the throw.
sub read_with_repr_data(str $handle, &make_type, int $old_length, @repr_data_bytes) {
    my @string_heap := nqp::list_s();
    my $context := nqp::createsc($handle ~ '_IN');
    my $type := make_type();
    nqp::scsetobj($context, 0, $type);
    nqp::setobjsc($type, $context);
    my $blob := nqp::serializetobuf($context, @string_heap, $bytes_type);
    outcome({
        my $read_context := nqp::createsc($handle ~ '_OUT');
        nqp::deserialize(bytes_to_base64(with_repr_data($blob, $old_length, @repr_data_bytes)), $read_context, @string_heap, nqp::list(), nqp::null());
        'read; ' ~ spec_of(nqp::scgetobj($read_context, 0))
    })
}
sub joined(@first, @second) { my @all := nqp::list_i(); for @first { nqp::push_i(@all, $_) }; for @second { nqp::push_i(@all, $_) }; @all }
sub serial_int() { my $type := new_int_type('serial_int'); compose_integer($type, nqp::hash('bits', 32)); $type }
sub serial_num() { my $type := new_num_type('serial_num'); compose_float($type, nqp::hash('bits', 64)); $type }
check('6a. control of the crafting: P6int REPR data replaced by the same bytes (32 bits, signed)',
    read_with_repr_data('PB_A_INT_CONTROL', &serial_int, 2, joined(varint_bytes(32), varint_bytes(0))),
    'read; prim=1 bits=32 unsigned=0');
check('6b. control of the crafting: P6int REPR data with a width of 16 and `unsigned` 1',
    read_with_repr_data('PB_A_INT_CONTROL_16', &serial_int, 2, joined(varint_bytes(16), varint_bytes(1))),
    'read; prim=10 bits=16 unsigned=1');
check('6c. P6int REPR data with a width of 65544',
    read_with_repr_data('PB_A_INT_65544', &serial_int, 2, joined(varint_bytes(65544), varint_bytes(0))),
    'DIED MVMP6int: Unsupported int size (65544bit)');
check('6d. P6num REPR data with a width of 65568',
    read_with_repr_data('PB_A_NUM_65568', &serial_num, 1, varint_bytes(65568)),
    'DIED MVMP6num: Unsupported num size (65568bit)');
check('6e. P6int REPR data with a width of 32768 (the message)',
    read_with_repr_data('PB_A_INT_32768', &serial_int, 2, joined(varint_bytes(32768), varint_bytes(0))),
    'DIED MVMP6int: Unsupported int size (32768bit)');
check('6f. P6int REPR data with `unsigned` 2',
    read_with_repr_data('PB_A_INT_UNSIGNED_2', &serial_int, 2, joined(varint_bytes(32), varint_bytes(2))),
    'read; prim=10 bits=32 unsigned=1');
check('6g. P6int REPR data with `unsigned` 256',
    read_with_repr_data('PB_A_INT_UNSIGNED_256', &serial_int, 2, joined(varint_bytes(32), varint_bytes(256))),
    'read; prim=10 bits=32 unsigned=1');

say($bugs ?? "verdict: BUG in $bugs of $checks checks" !! "verdict: fixed ($checks checks)");
