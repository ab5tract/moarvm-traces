# PB-G-fast-emission (ported-bugs interlude, area G, decision 1's flag where
# the specialiser emits a fast allocation of an array; written 2026-12-07 in
# Task 4, after the fix): specialised code allocates an array without calling
# the REPR's `allocate`, at two places. The REPR's `spesh` function rewrites
# `create` to sp_fastcreate, and the argument specialiser (src/spesh/args.c)
# emits sp_fastcreate for the slurpy positional array of the routine's
# language. Both mark the type as used when they emit the instruction, so
# that a first compose of the type to another element kind is refused from
# then on, "even if no instance is alive" (spec, decision 1).
#
# Checks 1 and 2 show each mark alone: no array of the type is ever
# allocated.
#
# 1. The `create` is in a branch that is never taken: the routine runs hot
#    with $really_create = 0, and the specialiser, which knows the argument's
#    type, rewrites the create in the untaken branch all the same.
#
# 2. The slurpy array. A routine with a slurpy parameter makes its array
#    through the slot whenever the interpreter runs it, and it has to run in
#    the interpreter before it is hot, so the type its specialised code
#    allocates has normally been used already. To take that away, the
#    routine is compiled for a language of its own ("pbg-emitted"), whose
#    slurpy array type the program sets, and a thread of its own (so that
#    its spesh log starts empty) does this: it calls the routine 300 times
#    while the language's slurpy array type is a first type, sets the
#    language's slurpy array type to a second type, and then runs other
#    code until its log is full and is sent (with MVM_SPESH_BLOCKING=1 the
#    thread waits for the specialiser). The routine is specialised then,
#    from the 300 logged calls, and the instruction is emitted for the type
#    the language has at that moment: the second one, of which no array was
#    ever made, because the routine is not called between the two changes
#    of the type. The thread sets the first type again before anything else
#    runs.
#
#    This check depends on when the specialiser runs (note of 2026-12-07,
#    Task 5): it shows the mark of args.c only if the routine is specialised
#    after the language got the second type and before it gets the first
#    back. That needs the 300 calls not to fill the thread's spesh log (so
#    that nothing is specialised for the first type), the filler loop to
#    fill it and send it, and the thread to wait for the specialiser
#    (MVM_SPESH_BLOCKING=1). If the log's size, the specialiser's thresholds
#    or its scheduling change so that the routine is specialised earlier or
#    not in that window, the instruction is emitted for the first type or
#    not at all, the second type stays unused, and this check prints
#    "composed; a new array takes an integer": BUG, on a build that has the
#    mark. So "fixed" here shows the mark; a BUG on a build that has the
#    line means the window was missed before it means the mark is gone
#    (pb-vmarray.md 4.2 has the mutation that ties the check to the line).
#
# 3. The same language-of-its-own routine, simply run hot with a type that
#    was never composed: its arrays are made through the slot first and by
#    the specialised code afterwards. Refused with and without the
#    specialiser.
#
# Each check prints what the build does and, in brackets, what the fix
# defines for the setting the program runs under (the first argument: spesh
# or nospesh; PB-run.sh passes it). Last line: "verdict: BUG in N of M
# checks" or "verdict: fixed (M checks)". Under nospesh checks 1 and 2 are
# controls: accepted before and after the fix.
#
# Note 2026-12-07 (Task 7; the spec's "Amendment after the hand-back"): the
# refusal's text is "MVMArray: Type <name> is already in use and cannot be
# composed with another element kind" since then (it was "... already has
# instances and cannot be composed ..."), and the checks expect it. On a
# build before Task 7 the refused checks therefore say BUG for the text
# alone.
#
# Run: MVM_SPESH_BLOCKING=1 nqp-m PB-G-fast-emission.nqp spesh
#      MVM_SPESH_DISABLE=1 nqp-m PB-G-fast-emission.nqp nospesh
use QAST;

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
sub new_array_type(str $name) { my $type := nqp::newtype(nqp::null(), 'VMArray'); nqp::setdebugtypename($type, $name); $type }
sub int8_type() {
    my $type := nqp::newtype(nqp::null(), 'P6int');
    nqp::composetype($type, nqp::hash('integer', nqp::hash('bits', 8)));
    $type
}
# Composes $array_type with an 8-bit integer type; then what a new array of
# the type takes: an object (an object array) or an integer (an int8 array).
sub compose_to_int8($array_type) {
    my str $composed := outcome({ nqp::composetype($array_type, nqp::hash('array', nqp::hash('type', int8_type()))); 'composed' });
    my str $kind := outcome({ my $array := nqp::create($array_type); nqp::push($array, 'x'); 'a new array takes an object' });
    $kind := outcome({ my $array := nqp::create($array_type); nqp::push_i($array, 5); 'a new array takes an integer' }) if nqp::eqat($kind, 'DIED', 0);
    "$composed; $kind"
}
sub refused(str $name) { "DIED MVMArray: Type $name is already in use and cannot be composed with another element kind; a new array takes an object" }
my str $accepted := 'composed; a new array takes an integer';

sub maybe_create($type, int $really_create) {
    if $really_create { nqp::create($type) } else { nqp::null() }
}
# A routine of the language $hll that takes its arguments in a slurpy array
# and returns the array.
sub slurpy_routine(str $hll) {
    my $block := QAST::Block.new(
        QAST::Var.new( :name('array'), :slurpy, :scope('local'), :decl('param') ),
        QAST::Var.new( :name('array'), :scope('local') ),
    );
    my $*QAST_BLOCK_NO_CLOSE := 1;
    nqp::getcomp('nqp').compile(
        QAST::CompUnit.new( :hll($hll), QAST::Block.new($block, QAST::BVal.new( :value($block) )) ),
        :from('ast'), :optimize('off'))()
}
sub filler_a(int $number) { $number + 1 }
sub filler_b(int $number) { $number + 2 }
sub filler_c(int $number) { $number + 3 }

sub MAIN(*@ARGS) {
    my str $setting := nqp::elems(@ARGS) > 1 ?? @ARGS[1] !! 'spesh';
    my int $specialised := $setting eq 'spesh';

    my $created_type := new_array_type('fast_created');
    my int $index := 0;
    while $index < 300000 { maybe_create($created_type, 0); $index++ }
    check("1. $setting: create of a never-composed array type in a branch never taken, the type then composed with an 8-bit integer type",
        compose_to_int8($created_type), $specialised ?? refused('fast_created') !! $accepted);

    my $before_type := new_array_type('slurpy_before');
    my $emitted_type := new_array_type('slurpy_emitted');
    nqp::sethllconfig('pbg-emitted', nqp::hash('slurpy_array', $before_type));
    my $emitted_routine := slurpy_routine('pbg-emitted');
    my @thread_result;
    my $thread := nqp::newthread({
        my int $call := 0;
        my $array;
        while $call < 300 { $array := $emitted_routine(1, 2); $call++ }
        nqp::push(@thread_result, nqp::eqaddr(nqp::what($array), $before_type) ?? 'the arrays made are of the first type' !! 'the arrays made are NOT of the first type');
        nqp::sethllconfig('pbg-emitted', nqp::hash('slurpy_array', $emitted_type));
        my int $sum := 0;
        my int $fill := 0;
        while $fill < 2000000 { $sum := $sum + filler_a($fill) + filler_b($fill) + filler_c($fill); $fill++ }
        nqp::sethllconfig('pbg-emitted', nqp::hash('slurpy_array', $before_type));
        nqp::push(@thread_result, compose_to_int8($emitted_type));
    }, 0);
    nqp::threadrun($thread);
    nqp::threadjoin($thread);
    check("2. $setting: a slurpy routine specialised while its language's slurpy array type is a type no array was made of, that type then composed with an 8-bit integer type",
        @thread_result[0] ~ '; ' ~ @thread_result[1],
        'the arrays made are of the first type; ' ~ ($specialised ?? refused('slurpy_emitted') !! $accepted));

    my $slurpy_type := new_array_type('slurpy_hot');
    nqp::sethllconfig('pbg-hot', nqp::hash('slurpy_array', $slurpy_type));
    my $hot_routine := slurpy_routine('pbg-hot');
    my $hot_array;
    $index := 0;
    while $index < 300000 { $hot_array := $hot_routine(1, 2); $index++ }
    check("3. $setting: arrays made by a slurpy routine that runs hot, of a never-composed type, the type then composed with an 8-bit integer type",
        (nqp::eqaddr(nqp::what($hot_array), $slurpy_type) ?? 'the arrays are of the type' !! 'the arrays are NOT of the type') ~ '; '
            ~ compose_to_int8($slurpy_type) ~ '; the last array: elems=' ~ nqp::elems($hot_array),
        'the arrays are of the type; ' ~ refused('slurpy_hot') ~ '; the last array: elems=2');

    say($bugs ?? "verdict: BUG in $bugs of $checks checks" !! "verdict: fixed ($checks checks)");
}
