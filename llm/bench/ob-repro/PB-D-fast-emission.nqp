# PB-D-fast-emission (ported-bugs interlude, area D, decision 1's flag where
# the specialiser emits a fast allocation): specialised code allocates a
# P6int or P6num box without calling the REPR's `allocate` (sp_fastbox_i,
# sp_fastbox_u, sp_fastcreate, which the REPR's `spesh` function chooses).
# The REPR therefore marks the type as used when it emits such an
# instruction, so that a first compose of the type to another width or
# signedness is refused from then on, "even if no instance is alive" (spec,
# decision 1).
#
# To show that mark alone, the box here is in a branch that is never taken:
# the routine runs hot with $really_box = 0, so the interpreter never
# allocates an object of the type, and the specialiser, which knows the
# argument's type, rewrites the box in the untaken branch all the same. With
# the specialiser the first compose is then refused; without it nothing has
# used the type and the compose is accepted. Run with MVM_SPESH_BLOCKING=1 so
# that the specialised code exists when the compose runs.
#
# Each check prints what the build does and, in brackets, what the fix
# defines for the setting the program runs under (the first argument: spesh
# or nospesh; PB-run.sh passes it). Last line: "verdict: BUG in N of M
# checks" or "verdict: fixed (M checks)". Under nospesh the three checks are
# controls: accepted before and after the fix.
#
# Note 2026-12-07 (Task 7; the spec's "Amendment after the hand-back"): the
# three types here were never composed, so their refusal has the text for a
# type in use ("is already in use and cannot be composed with ..."), which
# the checks expect since then. On a build before Task 7 the three checks
# with the specialiser therefore say BUG for the text alone.
#
# Run: MVM_SPESH_BLOCKING=1 nqp-m PB-D-fast-emission.nqp spesh
#      MVM_SPESH_DISABLE=1 nqp-m PB-D-fast-emission.nqp nospesh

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
sub maybe_box_signed($type, int $value, int $really_box) {
    if $really_box { nqp::box_i($value, $type) } else { nqp::null() }
}
sub maybe_box_unsigned($type, int $value, int $really_box) {
    if $really_box { my uint $unsigned_value := $value; nqp::box_u($unsigned_value, $type) } else { nqp::null() }
}
sub maybe_box_num($type, num $value, int $really_box) {
    if $really_box { nqp::box_n($value, $type) } else { nqp::null() }
}
# Calls $maybe_box with $really_box 0 often enough for the routine to be
# specialised (and waited for, with MVM_SPESH_BLOCKING=1).
sub run_hot_signed($type) { my int $index := 0; while $index < 300000 { maybe_box_signed($type, $index, 0); $index++ } }
sub run_hot_unsigned($type) { my int $index := 0; while $index < 300000 { maybe_box_unsigned($type, $index, 0); $index++ } }
sub run_hot_num($type) { my int $index := 0; while $index < 300000 { maybe_box_num($type, 0.5e0, 0); $index++ } }

sub MAIN(*@ARGS) {
    my str $setting := nqp::elems(@ARGS) > 1 ?? @ARGS[1] !! 'spesh';
    my int $specialised := $setting eq 'spesh';

    my $signed_type := nqp::newtype(nqp::null(), 'P6int');
    nqp::setdebugtypename($signed_type, 'fast_signed');
    run_hot_signed($signed_type);
    check("1. $setting: box_i into a never-composed P6int type in a branch never taken, the type then composed to 8 bits",
        outcome({ nqp::composetype($signed_type, nqp::hash('integer', nqp::hash('bits', 8))); 'composed' }) ~ '; ' ~ spec_of($signed_type),
        $specialised
            ?? 'DIED MVMP6int: Type fast_signed is already in use and cannot be composed with another width or signedness; prim=1 bits=64 unsigned=0'
            !! 'composed; prim=1 bits=8 unsigned=0');

    my $unsigned_type := nqp::newtype(nqp::null(), 'P6int');
    nqp::setdebugtypename($unsigned_type, 'fast_unsigned');
    run_hot_unsigned($unsigned_type);
    check("2. $setting: box_u into a never-composed P6int type in a branch never taken, the type then composed unsigned",
        outcome({ nqp::composetype($unsigned_type, nqp::hash('integer', nqp::hash('bits', 64, 'unsigned', 1))); 'composed' }) ~ '; ' ~ spec_of($unsigned_type),
        $specialised
            ?? 'DIED MVMP6int: Type fast_unsigned is already in use and cannot be composed with another width or signedness; prim=1 bits=64 unsigned=0'
            !! 'composed; prim=10 bits=64 unsigned=1');

    my $num_type := nqp::newtype(nqp::null(), 'P6num');
    nqp::setdebugtypename($num_type, 'fast_num');
    run_hot_num($num_type);
    check("3. $setting: box_n into a never-composed P6num type in a branch never taken, the type then composed to 32 bits",
        outcome({ nqp::composetype($num_type, nqp::hash('float', nqp::hash('bits', 32))); 'composed' }) ~ '; ' ~ spec_of($num_type),
        $specialised
            ?? 'DIED MVMP6num: Type fast_num is already in use and cannot be composed with another width; prim=2 bits=64 unsigned=0'
            !! 'composed; prim=2 bits=32 unsigned=0');

    say($bugs ?? "verdict: BUG in $bugs of $checks checks" !! "verdict: fixed ($checks checks)");
}
