# PB-H (ported-bugs interlude; va-kind-differences.md row 22c): VMArray's
# copy of elements between arrays (splice). Kept as a check that the row
# stays fixed.
#
# Changed 2026-12-07 (Task 4): the expectations of checks 1a, 1b and 2a were
# those of the draft's area H (a source that is not a VMArray asked for its
# elements; every pair of classes refused), which the owner dropped after
# Task 1 (spec, "Amendments after task 1", 3): the row was fixed before this
# branch, by #2079, and what the builds did at the branch's start is the
# ruled behaviour. With the draft's expectations the program said "BUG in 3
# of 11 checks" on every build (pb-out/, pb-out-task2/, pb-out-task3/); the
# three now expect what the ruling says, and nothing else changed:
#   - a source that is not a VMArray and has elements is refused before
#     anything is copied ("MVMArray: Can only splice from a VMArray, got a
#     <REPR name>"); the row had it as a read through a null pointer;
#   - two arrays of different classes (integer, num, string, object): the
#     splice throws and the target is as it was (the row had it as bits
#     reinterpreted), except a string array into an object array, which
#     stays allowed: a string is an object, nothing is reinterpreted;
#   - two arrays of different kinds of one class (the integer kinds of any
#     width and signedness; the two num kinds) copy through the 64-bit
#     register, narrowing as a bind does.
#
# Each check prints what the build does and, in brackets, the ruled
# behaviour. Last line: "verdict: BUG in N of M checks" or "verdict: fixed
# (M checks)".
#
# Run: nqp-m PB-H-vmarray-copy.nqp   (any spesh setting)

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
sub array_type($element_type) {
    my $type := nqp::newtype(nqp::null(), 'VMArray');
    nqp::composetype($type, nqp::hash('array', nqp::hash('type', $element_type)));
    $type
}
sub ints_of($array) {
    my @parts := nqp::list_s();
    my int $index := 0;
    while $index < nqp::elems($array) { nqp::push_s(@parts, ~nqp::atpos_i($array, $index)); $index++ }
    'elems=' ~ nqp::elems($array) ~ ' [' ~ nqp::join(' ', @parts) ~ ']'
}
sub nums_of($array) {
    my @parts := nqp::list_s();
    my int $index := 0;
    while $index < nqp::elems($array) { nqp::push_s(@parts, ~nqp::atpos_n($array, $index)); $index++ }
    'elems=' ~ nqp::elems($array) ~ ' [' ~ nqp::join(' ', @parts) ~ ']'
}
sub strs_of($array) {
    my @parts := nqp::list_s();
    my int $index := 0;
    while $index < nqp::elems($array) { nqp::push_s(@parts, nqp::atpos_s($array, $index)); $index++ }
    'elems=' ~ nqp::elems($array) ~ ' [' ~ nqp::join(' ', @parts) ~ ']'
}
sub spliced(&code) { outcome({ code(); 'spliced' }) }

# ---- 1. A source that is not a VMArray: refused, the target as it was.
my $hash_source := nqp::hash('a', 1);
my str $hash_read := outcome({ ~nqp::atpos_i($hash_source, 0) });
my $hash_target := nqp::list_i(1, 2, 3);
check('1a. a hash with one key spliced into an integer array (a read of the hash by index says: ' ~ $hash_read ~ ')',
    spliced({ nqp::splice($hash_target, $hash_source, 1, 1) }) ~ '; the target: ' ~ ints_of($hash_target),
    'DIED MVMArray: Can only splice from a VMArray, got a VMHash; the target: elems=3 [1 2 3]');
my $grid_type := nqp::newtype(nqp::null(), 'MultiDimArray');
nqp::composetype($grid_type, nqp::hash('array', nqp::hash('dimensions', 1, 'type', int_type(64, 0))));
my $row_source := nqp::create($grid_type);
nqp::setdimensions($row_source, nqp::list_i(2));
nqp::bindpos_i($row_source, 0, 10);
nqp::bindpos_i($row_source, 1, 20);
my $row_target := nqp::list_i(1, 2, 3);
check('1b. a one-dimensional MultiDimArray of two 64-bit integers (10, 20) spliced into an integer array at 1, replacing 1',
    spliced({ nqp::splice($row_target, $row_source, 1, 1) }) ~ '; the target: ' ~ ints_of($row_target),
    'DIED MVMArray: Can only splice from a VMArray, got a MultiDimArray; the target: elems=3 [1 2 3]');

# ---- 2. Two arrays of different classes: refused, except strings into
# objects (2a).
sub refusal(str $source_elements, str $target_elements) { "DIED MVMArray: Cannot splice from an array of $source_elements into an array of $target_elements" }
my $strings_into_objects := nqp::list('x', 'y', 'z');
check('2a. a string array spliced into an object array',
    spliced({ nqp::splice($strings_into_objects, nqp::list_s('a', 'b'), 1, 1) }) ~ '; the target: elems=' ~ nqp::elems($strings_into_objects),
    'spliced; the target: elems=4');
my $integers_into_numbers := nqp::list_n(1.5e0, 2.5e0, 3.5e0);
check('2b. an integer array spliced into a num array',
    spliced({ nqp::splice($integers_into_numbers, nqp::list_i(7, 8), 1, 1) }) ~ '; the target: ' ~ nums_of($integers_into_numbers),
    refusal('integers', 'numbers') ~ '; the target: elems=3 [1.5 2.5 3.5]');
my $numbers_into_integers := nqp::list_i(1, 2, 3);
check('2c. a num array spliced into an integer array',
    spliced({ nqp::splice($numbers_into_integers, nqp::list_n(7.5e0, 8.5e0), 1, 1) }) ~ '; the target: ' ~ ints_of($numbers_into_integers),
    refusal('numbers', 'integers') ~ '; the target: elems=3 [1 2 3]');
my $objects_into_strings := nqp::list_s('x', 'y', 'z');
check('2d. an object array spliced into a string array',
    spliced({ nqp::splice($objects_into_strings, nqp::list('a', 'b'), 1, 1) }) ~ '; the target: ' ~ strs_of($objects_into_strings),
    refusal('objects', 'strings') ~ '; the target: elems=3 [x y z]');
my $objects_into_integers := nqp::list_i(1, 2, 3);
check('2e. an object array spliced into an integer array',
    spliced({ nqp::splice($objects_into_integers, nqp::list('a', 'b'), 1, 1) }) ~ '; the target: ' ~ ints_of($objects_into_integers),
    refusal('objects', 'integers') ~ '; the target: elems=3 [1 2 3]');
my $integers_into_objects := nqp::list('x', 'y', 'z');
check('2f. an integer array spliced into an object array',
    spliced({ nqp::splice($integers_into_objects, nqp::list_i(7, 8), 1, 1) }) ~ '; the target: elems=' ~ nqp::elems($integers_into_objects),
    refusal('integers', 'objects') ~ '; the target: elems=3');

# ---- 3. Two arrays of different kinds of one class: copied through the
# 64-bit register, before and after.
my $bytes_target := nqp::create(array_type(int_type(8, 0)));
nqp::push_i($bytes_target, 1); nqp::push_i($bytes_target, 2);
check('3a. a 64-bit integer array (300, -1) spliced into an 8-bit integer array',
    spliced({ nqp::splice($bytes_target, nqp::list_i(300, -1), 1, 0) }) ~ '; the target: ' ~ ints_of($bytes_target),
    'spliced; the target: elems=4 [1 44 -1 2]');
my $unsigned_target := nqp::create(array_type(int_type(16, 1)));
nqp::push_i($unsigned_target, 1);
check('3b. a 64-bit integer array (-1, 70000) spliced into a 16-bit unsigned integer array',
    spliced({ nqp::splice($unsigned_target, nqp::list_i(-1, 70000), 1, 0) }) ~ '; the target: ' ~ ints_of($unsigned_target),
    'spliced; the target: elems=3 [1 65535 4464]');
my $single_target := nqp::create(array_type(num_type(32)));
nqp::push_n($single_target, 0.25e0);
check('3c. a 64-bit num array (0.1, 1.5) spliced into a 32-bit num array',
    spliced({ nqp::splice($single_target, nqp::list_n(0.1e0, 1.5e0), 1, 0) }) ~ '; the target: ' ~ nums_of($single_target),
    'spliced; the target: elems=3 [0.25 0.10000000149011612 1.5]');

say($bugs ?? "verdict: BUG in $bugs of $checks checks" !! "verdict: fixed ($checks checks)");
