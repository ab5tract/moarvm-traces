# PB-D (ported-bugs interlude, area D; p6-differences.md D5, D3): a P6int or
# P6num type can be composed again to another width or signedness, and the
# boxes and attribute slots that exist are then read through the new width.
# After the fix a compose whose result would be another width or signedness
# than a composed type has throws
#     MVMP6int: Type <name> is already composed with another width or signedness
#     MVMP6num: Type <name> is already composed with another width
# and so does a first compose of a type that has been used (decision 1's
# flag, a byte of the STable since the spec's amendments of 2026-12-06: an
# object of the type was allocated, a class laid an attribute slot out from
# it, or it was read from a serialized blob); a compose that changes nothing
# is accepted.
#
# Note 2026-12-07 (Task 7; the spec's "Amendment after the hand-back"): a
# type that was never composed and is in use is refused with a text of its
# own,
#     MVMP6int: Type <name> is already in use and cannot be composed with another width or signedness
#     MVMP6num: Type <name> is already in use and cannot be composed with another width
# Checks 5a to 5c and 6a to 6c (a type nothing composed, with an object or
# with a slot laid out from it) expect that text since then; checks 1, 3, 4
# and 7 (a composed type, and a type read from a blob, which counts as
# composed whatever the writer did) keep the first. On a build before Task
# 7 the six checks therefore say BUG for the text alone.
#
# Each check prints what the build does and, in brackets, what the fix
# defines. Last line: "verdict: BUG in N of M checks" or "verdict: fixed (M
# checks)". Checks 6 and 7 were added on 2026-12-06 (Task 2 Step 0), before
# any fix: 6 was the line "open" of the first version, which the amendments
# settled (P6opaque marks the type it lays a slot out from); 7 is the
# amendments' second point (a type read from a file counts as composed and
# as used). The fast allocations specialised code makes are in
# PB-D-fast-emission.nqp (they need the specialiser).
#
# Run: nqp-m PB-D-recompose.nqp   (any spesh setting)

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
sub int_read($box) { my int $signed_read := nqp::unbox_i(hide($box)); "unbox_i=$signed_read" }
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
sub num_read($box) { 'unbox_n=' ~ hex_of_num(nqp::unbox_n(hide($box))) }
sub new_int_type(str $name) { my $type := nqp::newtype(nqp::null(), 'P6int'); nqp::setdebugtypename($type, $name); $type }
sub new_num_type(str $name) { my $type := nqp::newtype(nqp::null(), 'P6num'); nqp::setdebugtypename($type, $name); $type }
sub compose_integer($type, $integer_info) { nqp::composetype($type, nqp::hash('integer', $integer_info)); 'composed' }
sub compose_float($type, $float_info) { nqp::composetype($type, nqp::hash('float', $float_info)); 'composed' }
sub int_refusal(str $name) { "DIED MVMP6int: Type $name is already composed with another width or signedness" }
sub num_refusal(str $name) { "DIED MVMP6num: Type $name is already composed with another width" }
sub int_in_use_refusal(str $name) { "DIED MVMP6int: Type $name is already in use and cannot be composed with another width or signedness" }
sub num_in_use_refusal(str $name) { "DIED MVMP6num: Type $name is already in use and cannot be composed with another width" }

# ---- 1. A second compose to another width or signedness.
my $second_width := new_int_type('second_width');
compose_integer($second_width, nqp::hash('bits', 8));
check('1a. P6int 8 bits, then compose bits=32',
    outcome({ compose_integer($second_width, nqp::hash('bits', 32)) }) ~ '; ' ~ spec_of($second_width),
    int_refusal('second_width') ~ '; prim=1 bits=8 unsigned=0');
my $second_sign := new_int_type('second_sign');
compose_integer($second_sign, nqp::hash('bits', 16));
check('1b. P6int 16 bits signed, then compose bits=16 unsigned=1',
    outcome({ compose_integer($second_sign, nqp::hash('bits', 16, 'unsigned', 1)) }) ~ '; ' ~ spec_of($second_sign),
    int_refusal('second_sign') ~ '; prim=1 bits=16 unsigned=0');
my $sticky := new_int_type('sticky');
compose_integer($sticky, nqp::hash('bits', 16, 'unsigned', 1));
check('1c. P6int 16 bits unsigned, then compose bits=32 without `unsigned` (D3)',
    outcome({ compose_integer($sticky, nqp::hash('bits', 32)) }) ~ '; ' ~ spec_of($sticky),
    int_refusal('sticky') ~ '; prim=10 bits=16 unsigned=1');
my $no_bits := new_int_type('no_bits');
compose_integer($no_bits, nqp::hash('bits', 8));
check('1d. P6int 8 bits, then compose `integer` without `bits` (64 bits by C2)',
    outcome({ compose_integer($no_bits, nqp::hash()) }) ~ '; ' ~ spec_of($no_bits),
    int_refusal('no_bits') ~ '; prim=1 bits=8 unsigned=0');
my $second_num := new_num_type('second_num');
compose_float($second_num, nqp::hash('bits', 64));
check('1e. P6num 64 bits, then compose bits=32',
    outcome({ compose_float($second_num, nqp::hash('bits', 32)) }) ~ '; ' ~ spec_of($second_num),
    num_refusal('second_num') ~ '; prim=2 bits=64 unsigned=0');

# ---- 2. A second compose that changes nothing is accepted, before and after.
my $same_again := new_int_type('same_again');
compose_integer($same_again, nqp::hash('bits', 16, 'unsigned', 1));
check('2a. P6int 16 bits unsigned, then the same compose again',
    outcome({ compose_integer($same_again, nqp::hash('bits', 16, 'unsigned', 1)) }) ~ '; ' ~ spec_of($same_again),
    'composed; prim=10 bits=16 unsigned=1');
check('2b. the same type, then a compose without the `integer` key',
    outcome({ nqp::composetype($same_again, nqp::hash()); 'composed' }) ~ '; ' ~ spec_of($same_again),
    'composed; prim=10 bits=16 unsigned=1');
my $same_num := new_num_type('same_num');
compose_float($same_num, nqp::hash('bits', 32));
check('2c. P6num 32 bits, then the same compose again',
    outcome({ compose_float($same_num, nqp::hash('bits', 32)) }) ~ '; ' ~ spec_of($same_num),
    'composed; prim=2 bits=32 unsigned=0');

# ---- 3. A box that exists is read through the new width (D5).
my $live_int := new_int_type('live_int');
compose_integer($live_int, nqp::hash('bits', 64));
my $live_int_box := nqp::box_i($pattern, $live_int);
check('3a. a box of a 64-bit P6int type, the type then composed to 8 bits',
    outcome({ compose_integer($live_int, nqp::hash('bits', 8)) }) ~ '; the box reads ' ~ int_read($live_int_box),
    int_refusal('live_int') ~ '; the box reads unbox_i=81985529216486895');
my $live_num := new_num_type('live_num');
compose_float($live_num, nqp::hash('bits', 64));
my $live_num_box := nqp::box_n(0.1e0, $live_num);
check('3b. a box of a 64-bit P6num type, the type then composed to 32 bits',
    outcome({ compose_float($live_num, nqp::hash('bits', 32)) }) ~ '; the box reads ' ~ num_read($live_num_box),
    num_refusal('live_num') ~ '; the box reads unbox_n=3fb999999999999a');

# ---- 4. An attribute slot that exists is read through the new width (D5).
sub class_of(@attributes) {
    my $class := nqp::newtype(nqp::null(), 'P6opaque');
    nqp::composetype($class, nqp::hash('attribute', nqp::list(nqp::list($class, @attributes, nqp::list()))));
    $class
}
my $slot_type := new_int_type('slot_type');
compose_integer($slot_type, nqp::hash('bits', 32));
my $slot_class := class_of(nqp::list(nqp::hash('name', '$!value', 'type', $slot_type)));
my $slot_object := nqp::create($slot_class);
nqp::bindattr_i($slot_object, $slot_class, '$!value', 0x12345678);
check('4. a 32-bit attribute holding 0x12345678, its type then composed to 8 bits',
    outcome({ compose_integer($slot_type, nqp::hash('bits', 8)) }) ~ '; the attribute reads ' ~ nqp::getattr_i($slot_object, $slot_class, '$!value'),
    int_refusal('slot_type') ~ '; the attribute reads 305419896');

# ---- 5. A first compose of a type that already has instances.
my $boxed_first := new_int_type('boxed_first');
my $boxed_first_box := nqp::box_i($pattern, $boxed_first);
check('5a. a box of a P6int type that was never composed, the type then composed to 8 bits',
    outcome({ compose_integer($boxed_first, nqp::hash('bits', 8)) }) ~ '; the box reads ' ~ int_read($boxed_first_box),
    int_in_use_refusal('boxed_first') ~ '; the box reads unbox_i=81985529216486895');
my $created_first := new_int_type('created_first');
my $created_first_object := nqp::create($created_first);
check('5b. an object of a never-composed P6int type made with nqp::create, the type then composed unsigned',
    outcome({ compose_integer($created_first, nqp::hash('bits', 64, 'unsigned', 1)) }) ~ '; ' ~ spec_of($created_first),
    int_in_use_refusal('created_first') ~ '; prim=1 bits=64 unsigned=0');
my $cloned_first := new_num_type('cloned_first');
my $cloned_first_box := nqp::clone(nqp::box_n(0.1e0, $cloned_first));
check('5c. a clone of a box of a never-composed P6num type, the type then composed to 32 bits',
    outcome({ compose_float($cloned_first, nqp::hash('bits', 32)) }) ~ '; the clone reads ' ~ num_read($cloned_first_box),
    num_in_use_refusal('cloned_first') ~ '; the clone reads unbox_n=3fb999999999999a');
my $instantiated_same := new_int_type('instantiated_same');
my $instantiated_same_box := nqp::box_i($pattern, $instantiated_same);
check('5d. a box of a never-composed P6int type, the type then composed to what it is (64 bits, signed)',
    outcome({ compose_integer($instantiated_same, nqp::hash('bits', 64)) }) ~ '; the box reads ' ~ int_read($instantiated_same_box),
    'composed; the box reads unbox_i=81985529216486895');

# ---- 6. An attribute slot of a type that was never composed and has no
# instance. No object of the P6int type is ever allocated for it; P6opaque
# marks the type as used when it lays the slot out.
my $flat_first := new_int_type('flat_first');
my $flat_class := class_of(nqp::list(nqp::hash('name', '$!value', 'type', $flat_first)));
my $flat_object := nqp::create($flat_class);
nqp::bindattr_i($flat_object, $flat_class, '$!value', $pattern);
check('6a. an attribute of a never-composed P6int type holding the pattern, the type then composed to 8 bits',
    outcome({ compose_integer($flat_first, nqp::hash('bits', 8)) }) ~ '; the attribute reads ' ~ nqp::getattr_i($flat_object, $flat_class, '$!value'),
    int_in_use_refusal('flat_first') ~ '; the attribute reads 81985529216486895');
my $flat_unused := new_int_type('flat_unused');
my $flat_unused_class := class_of(nqp::list(nqp::hash('name', '$!value', 'type', $flat_unused)));
check('6b. a class with an attribute of a never-composed P6int type and no object of the class, the type then composed to 16 bits',
    outcome({ compose_integer($flat_unused, nqp::hash('bits', 16)) }) ~ '; ' ~ spec_of($flat_unused),
    int_in_use_refusal('flat_unused') ~ '; prim=1 bits=64 unsigned=0');
my $flat_num := new_num_type('flat_num');
my $flat_num_class := class_of(nqp::list(nqp::hash('name', '$!value', 'type', $flat_num)));
check('6c. a class with an attribute of a never-composed P6num type, the type then composed to 32 bits',
    outcome({ compose_float($flat_num, nqp::hash('bits', 32)) }) ~ '; ' ~ spec_of($flat_num),
    num_in_use_refusal('flat_num') ~ '; prim=2 bits=64 unsigned=0');
my $flat_same := new_int_type('flat_same');
my $flat_same_class := class_of(nqp::list(nqp::hash('name', '$!value', 'type', $flat_same)));
check('6d. a class with an attribute of a never-composed P6int type, the type then composed to what it is',
    outcome({ compose_integer($flat_same, nqp::hash('bits', 64, 'unsigned', 0)) }) ~ '; ' ~ spec_of($flat_same),
    'composed; prim=1 bits=64 unsigned=0');

# ---- 7. A type read from a serialized blob counts as composed and as used:
# the blob may hold objects of it that this process has not asked for, and
# the writer's compose is not in the blob. The writer's type here was never
# composed and has no instance.
sub read_back(str $handle, $type) {
    my @string_heap := nqp::list_s();
    my $context := nqp::createsc($handle ~ '_IN');
    nqp::scsetobj($context, 0, $type);
    nqp::setobjsc($type, $context);
    my str $blob := nqp::serialize($context, @string_heap);
    my $read_context := nqp::createsc($handle ~ '_OUT');
    nqp::deserialize($blob, $read_context, @string_heap, nqp::list(), nqp::null());
    nqp::scgetobj($read_context, 0)
}
my $read_int := read_back('PB_D_READ_INT', new_int_type('read_int'));
check('7a. a never-composed P6int type read from a blob, then composed to 8 bits',
    outcome({ compose_integer($read_int, nqp::hash('bits', 8)) }) ~ '; ' ~ spec_of($read_int),
    int_refusal('read_int') ~ '; prim=1 bits=64 unsigned=0');
my $read_num := read_back('PB_D_READ_NUM', new_num_type('read_num'));
check('7b. a never-composed P6num type read from a blob, then composed to 32 bits',
    outcome({ compose_float($read_num, nqp::hash('bits', 32)) }) ~ '; ' ~ spec_of($read_num),
    num_refusal('read_num') ~ '; prim=2 bits=64 unsigned=0');
my $read_same := read_back('PB_D_READ_SAME', new_int_type('read_same'));
check('7c. a never-composed P6int type read from a blob, then composed to what it is',
    outcome({ compose_integer($read_same, nqp::hash('bits', 64)) }) ~ '; ' ~ spec_of($read_same),
    'composed; prim=1 bits=64 unsigned=0');

say($bugs ?? "verdict: BUG in $bugs of $checks checks" !! "verdict: fixed ($checks checks)");
