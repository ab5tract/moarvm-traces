# PB-G (ported-bugs interlude, area G; cfix-open-bugs.md OB11,
# va-kind-differences.md row 31b): VMArray's compose.
#
# OB11: a VMArray type that was never composed makes object arrays. A first
# compose with a native element type then changes the kind of the arrays that
# exist: their slots hold object pointers and are read as integers, numbers
# or strings. After the fix such a compose is refused (decision 1's flag: the
# type knows it has been instantiated); a first compose to an object array is
# accepted, and so is a first compose of a type with no instance.
#
# Row 31b: an element type with no box primitive means an object array, so a
# recompose of a native array type with an object type is a change of kind.
# The spec has this as open ("today it leaves the array native and changes
# only the element type"); checks 3a and 3b print what the builds do.
#
# Each check prints what the build does and, in brackets, what the fix
# defines; a refused compose is printed as "refused" and its message on a
# line of its own, since the spec does not fix the text for OB11. Last line:
# "verdict: BUG in N of M checks" or "verdict: fixed (M checks)".
#
# Note 2026-12-07 (Task 4): the text of OB11's refusal was settled on
# 2026-12-06 (spec, "Amendments after task 1": "MVMArray: Type <name>
# already has instances and cannot be composed with another element kind");
# the differential programs and the unit tests hold the builds to it. This
# program is unchanged, for the before and the after; its checks 3a and 3b
# stay as the check that row 31b stays fixed (it was fixed before this
# branch, with #2081's rule). The marks of the two places that emit a fast
# allocation of an array are in PB-G-fast-emission.nqp.
#
# Note 2026-12-07 (Task 7; the spec's "Amendment after the hand-back"): that
# text is now "MVMArray: Type <name> is already in use and cannot be
# composed with another element kind". This program does not go by the
# text and is unchanged again.
#
# Run: nqp-m PB-G-vmarray-compose.nqp   (any spesh setting)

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
my str $last_refusal := '';
# 'composed' or 'refused'; the message of a refusal is printed by the caller.
sub compose_array($array_type, $element_type) {
    my str $result := 'composed';
    $last_refusal := '';
    try {
        nqp::composetype($array_type, nqp::hash('array', nqp::hash('type', $element_type)));
        CATCH { $result := 'refused'; $last_refusal := nqp::getmessage($!) }
    }
    $result
}
sub say_refusal(str $check_name) { say("$check_name message: $last_refusal") if $last_refusal ne '' }
sub int_type(int $bits, int $unsigned) {
    my $type := nqp::newtype(nqp::null(), 'P6int');
    nqp::composetype($type, nqp::hash('integer', nqp::hash('bits', $bits, 'unsigned', $unsigned)));
    $type
}
sub num_type(int $bits) {
    my $type := nqp::newtype(nqp::null(), 'P6num');
    nqp::composetype($type, nqp::hash('float', nqp::hash('bits', $bits)));
    $type
}
sub new_array_type(str $name) { my $type := nqp::newtype(nqp::null(), 'VMArray'); nqp::setdebugtypename($type, $name); $type }
class Element { }
# The first element of $array read as an object: a string's text, or the throw.
sub first_as_object($array) { outcome({ my $element := nqp::atpos($array, 0); nqp::isstr($element) ?? $element !! 'an object' }) }

# ---- 1. OB11: a first compose after an instance exists.
my $created_type := new_array_type('created_first');
my $created_array := nqp::create($created_type);
nqp::push($created_array, 'a'); nqp::push($created_array, 'b'); nqp::push($created_array, 'c');
check('1a. an array of a never-composed type made with nqp::create, the type then composed with an 8-bit integer type',
    compose_array($created_type, int_type(8, 0)) ~ '; the array: elems=' ~ nqp::elems($created_array) ~ ' first element read as an object: ' ~ first_as_object($created_array),
    'refused; the array: elems=3 first element read as an object: a');
say_refusal('1a.');
my $cloned_type := new_array_type('cloned_first');
my $cloned_source := nqp::create($cloned_type);
nqp::push($cloned_source, 'a');
my $cloned_array := nqp::clone($cloned_source);
check('1b. a clone of such an array, the type then composed with a 64-bit num type',
    compose_array($cloned_type, num_type(64)) ~ '; the clone: elems=' ~ nqp::elems($cloned_array) ~ ' first element read as an object: ' ~ first_as_object($cloned_array),
    'refused; the clone: elems=1 first element read as an object: a');
say_refusal('1b.');
my $string_type := new_array_type('string_first');
my $string_array := nqp::create($string_type);
nqp::push($string_array, Element.new);
check('1c. an array holding an object, the type then composed with str',
    compose_array($string_type, str) ~ '; the array: elems=' ~ nqp::elems($string_array) ~ ' first element read as an object: ' ~ first_as_object($string_array),
    'refused; the array: elems=1 first element read as an object: an object');
say_refusal('1c.');
my $empty_type := new_array_type('empty_first');
my $empty_array := nqp::create($empty_type);
check('1d. an empty array, the type then composed with an 8-bit integer type; then push of an object',
    compose_array($empty_type, int_type(8, 0)) ~ '; ' ~ outcome({ nqp::push($empty_array, Element.new); 'pushed, elems=' ~ nqp::elems($empty_array) }),
    'refused; pushed, elems=1');
say_refusal('1d.');
# An instance made only by code the specialiser has rewritten is still made
# by the type's `allocate` first (the interpreter runs the loop before it is
# hot), so this is the same path as 1a; it is here for the tip's builds.
my $hot_type := new_array_type('hot_first');
sub make_one() { nqp::create($hot_type) }
my $hot_array;
my int $hot_index := 0;
while $hot_index < 3000 { $hot_array := make_one(); $hot_index++ }
nqp::push($hot_array, 'a');
check('1e. arrays made in a hot loop, the type then composed with a 32-bit unsigned integer type',
    compose_array($hot_type, int_type(32, 1)) ~ '; the last array: elems=' ~ nqp::elems($hot_array) ~ ' first element read as an object: ' ~ first_as_object($hot_array),
    'refused; the last array: elems=1 first element read as an object: a');
say_refusal('1e.');

# ---- 2. What stays accepted, before and after.
my $object_type := new_array_type('object_first');
my $object_array := nqp::create($object_type);
nqp::push($object_array, 'a');
check('2a. an array of a never-composed type, the type then composed with an object type',
    compose_array($object_type, Element) ~ '; the array: elems=' ~ nqp::elems($object_array) ~ ' first element read as an object: ' ~ first_as_object($object_array),
    'composed; the array: elems=1 first element read as an object: a');
say_refusal('2a.');
my $fresh_type := new_array_type('fresh');
check('2b. a type with no instance composed with an 8-bit integer type, then used',
    compose_array($fresh_type, int_type(8, 0)) ~ '; ' ~ outcome({ my $array := nqp::create($fresh_type); nqp::push_i($array, 300); 'elems=' ~ nqp::elems($array) ~ ' first=' ~ nqp::atpos_i($array, 0) }),
    'composed; elems=1 first=44');
say_refusal('2b.');

# ---- 3. Row 31b: a native array type recomposed with an object type.
my $native_type := new_array_type('native_then_object');
compose_array($native_type, int_type(8, 0));
my $native_array := nqp::create($native_type);
nqp::push_i($native_array, -2);
check('3a. an 8-bit integer array type with an array, the type then composed with an object type',
    compose_array($native_type, Element) ~ '; the array: elems=' ~ nqp::elems($native_array) ~ ' first=' ~ outcome({ ~nqp::atpos_i($native_array, 0) })
        ~ '; a new array of the type: ' ~ outcome({ my $array := nqp::create($native_type); nqp::push_i($array, 5); 'push_i accepted, first=' ~ nqp::atpos_i($array, 0) }),
    'refused; the array: elems=1 first=-2; a new array of the type: push_i accepted, first=5');
say_refusal('3a.');
my $native_empty_type := new_array_type('native_then_object_no_instance');
compose_array($native_empty_type, num_type(32));
check('3b. a 32-bit num array type with no instance, the type then composed with an object type',
    compose_array($native_empty_type, Element), 'refused');
say_refusal('3b.');

say($bugs ?? "verdict: BUG in $bugs of $checks checks" !! "verdict: fixed ($checks checks)");
