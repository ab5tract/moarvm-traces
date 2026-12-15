# A box_s into a type that cannot box a string, in a routine that the
# specialiser's box/unbox elimination then treats as a pair (the review of
# OB225's two optimize.c commits, 2026-12-15; po-spesh.md section 12).
#
# box_keeps_value (optimize.c) says yes for a str box of any type without a
# container spec: "a string box keeps its string". It does not ask whether
# the type can box a string at all. Unspecialised, box_s into a P6int, a
# P6num, or a P6opaque without a str box target throws in the REPR's
# set_str. Specialised, an unbox_s or decont_s of that box (the type known
# from the log) becomes a set of the boxed string, and the box, then
# unused, is deleted: the routine returns the string and nothing throws.
#
# Each type is an outer lexical with one stable type, so the box
# instruction's type operand is known. Eight routines: unbox_s and decont_s
# of a box_s into a P6int, a P6num, a P6opaque with an int box target and a
# P6opaque without attributes; none has a container spec.
#
# Two more, for the deletion alone: a box whose result nobody reads, box_s
# into the P6int type and box_i into a P6str type. try_eliminate_box_unbox_pair
# deletes a box without users whatever box_keeps_value said.
#
# Four more are the control, added with the fix of the pairs (OB233 facet
# a, po-spesh.md section 13): unbox_s and decont_s of a box_s into a P6str
# type and into a P6opaque type with a str box target. These boxes can be
# made and keep their string, and the pair is still removed.
#
# Since that fix box_keeps_value says yes for a str box only into a known
# type that boxes a string, so the eight pairs stay and throw. The two
# boxes that nobody reads are still deleted (facet b, open): box_* is
# marked :pure and MVM_spesh_eliminate_dead_ins deletes every unused pure
# instruction, before and after the box/unbox elimination.
#
# Five more are for CStr (the author's "audit and allow", 2026-12-15;
# po-spesh.md section 13, the addendum). CStr's set_str keeps the string
# and also encodes it as UTF-8 for a native call, and that encoding
# throws for a string UTF-8 cannot encode (a lone surrogate, which
# nqp::chr makes) and for a null string. So box_keeps_value goes on
# saying no for CStr: the pair stays, and the box throws for those two
# strings when specialised as it does unspecialised. Two routines box
# 'own' and one a string with a NUL in it (the same result both ways: the
# box keeps the string it was given, whatever the C string ends at), two
# box chr(0xD800) and one a null string; the last four return what they
# can say of the string without printing it (its length, its first
# codepoint, whether it is null). One control
# beside them: a null string into a P6str type, which takes it, so its
# pair is a set and the result is the same both ways.
#
# One routine a process, named by PROBE_CASE: with all of them in one
# process the specialiser did not get to the later ones (their calls all
# throw until then).
class BoxHOW { }
class BoxAttrs { }
sub family_type($repr) {
    my $type := nqp::newtype(BoxHOW, $repr);
    nqp::composetype($type, nqp::hash());
    $type
}
sub opaque_type(@attributes) {
    my $type := nqp::newtype(BoxHOW, 'P6opaque');
    nqp::composetype($type, nqp::hash('attribute', nqp::list(nqp::list(BoxAttrs, @attributes, nqp::list()))));
    $type
}
my $int_type := family_type('P6int');
my $num_type := family_type('P6num');
my $str_type := family_type('P6str');
my $opaque_int_type := opaque_type(nqp::list(nqp::hash('name', '$!own', 'type', int, 'box_target', 1)));
my $opaque_plain_type := opaque_type(nqp::list());
my $opaque_str_type := opaque_type(nqp::list(nqp::hash('name', '$!own', 'type', str, 'box_target', 1)));
my $cstr_type := family_type('CStr');
my str $lone_surrogate := nqp::chr(0xD800);
my str $with_nul := 'a' ~ nqp::chr(0) ~ 'b';

sub unbox_p6int() { nqp::unbox_s(nqp::box_s('own', $int_type)) }
sub decont_p6int() { nqp::decont_s(nqp::box_s('own', $int_type)) }
sub unbox_p6num() { nqp::unbox_s(nqp::box_s('own', $num_type)) }
sub decont_p6num() { nqp::decont_s(nqp::box_s('own', $num_type)) }
sub unbox_opaque_int() { nqp::unbox_s(nqp::box_s('own', $opaque_int_type)) }
sub decont_opaque_int() { nqp::decont_s(nqp::box_s('own', $opaque_int_type)) }
sub unbox_opaque_plain() { nqp::unbox_s(nqp::box_s('own', $opaque_plain_type)) }
sub decont_opaque_plain() { nqp::decont_s(nqp::box_s('own', $opaque_plain_type)) }
sub unbox_p6str() { nqp::unbox_s(nqp::box_s('own', $str_type)) }
sub decont_p6str() { nqp::decont_s(nqp::box_s('own', $str_type)) }
sub unbox_opaque_str() { nqp::unbox_s(nqp::box_s('own', $opaque_str_type)) }
sub decont_opaque_str() { nqp::decont_s(nqp::box_s('own', $opaque_str_type)) }
sub unbox_cstr() { nqp::unbox_s(nqp::box_s('own', $cstr_type)) }
sub decont_cstr() { nqp::decont_s(nqp::box_s('own', $cstr_type)) }
sub unbox_cstr_nul() { 'a string of ' ~ nqp::chars(nqp::unbox_s(nqp::box_s($with_nul, $cstr_type))) ~ ' chars' }
sub unbox_cstr_surrogate() { 'a string that starts with codepoint ' ~ nqp::ord(nqp::unbox_s(nqp::box_s($lone_surrogate, $cstr_type))) }
sub decont_cstr_surrogate() { 'a string that starts with codepoint ' ~ nqp::ord(nqp::decont_s(nqp::box_s($lone_surrogate, $cstr_type))) }
sub unbox_cstr_null() { nqp::isnull_s(nqp::unbox_s(nqp::box_s(nqp::null_s(), $cstr_type))) ?? 'a null string' !! 'a string that is not null' }
sub unbox_p6str_null() { nqp::isnull_s(nqp::unbox_s(nqp::box_s(nqp::null_s(), $str_type))) ?? 'a null string' !! 'a string that is not null' }
sub unused_box_s_p6int() { nqp::box_s('own', $int_type); 'no throw' }
sub unused_box_i_p6str() { nqp::box_i(7, $str_type); 'no throw' }

sub outcome(&routine) {
    my $outcome;
    try {
        $outcome := 'returns ' ~ &routine();
        CATCH { $outcome := 'throws "' ~ $_ ~ '"' }
    }
    $outcome
}
sub report($round, $name, &routine) {
    my $first := outcome(&routine);
    my int $i := 0;
    my $last;
    while $i < 200000 { $last := outcome(&routine); $i++ }
    say("round $round, $name: first call $first; after 200000 calls $last");
}
my %cases := nqp::hash(
    'unbox_p6int', ['unbox_s of a box_s into a P6int type', &unbox_p6int],
    'decont_p6int', ['decont_s of a box_s into a P6int type', &decont_p6int],
    'unbox_p6num', ['unbox_s of a box_s into a P6num type', &unbox_p6num],
    'decont_p6num', ['decont_s of a box_s into a P6num type', &decont_p6num],
    'unbox_opaque_int', ['unbox_s of a box_s into a P6opaque type with an int box target', &unbox_opaque_int],
    'decont_opaque_int', ['decont_s of a box_s into a P6opaque type with an int box target', &decont_opaque_int],
    'unbox_opaque_plain', ['unbox_s of a box_s into a P6opaque type without attributes', &unbox_opaque_plain],
    'decont_opaque_plain', ['decont_s of a box_s into a P6opaque type without attributes', &decont_opaque_plain],
    'unbox_p6str', ['control, unbox_s of a box_s into a P6str type', &unbox_p6str],
    'decont_p6str', ['control, decont_s of a box_s into a P6str type', &decont_p6str],
    'unbox_opaque_str', ['control, unbox_s of a box_s into a P6opaque type with a str box target', &unbox_opaque_str],
    'decont_opaque_str', ['control, decont_s of a box_s into a P6opaque type with a str box target', &decont_opaque_str],
    'unbox_cstr', ['CStr, unbox_s of a box_s into a CStr type', &unbox_cstr],
    'decont_cstr', ['CStr, decont_s of a box_s into a CStr type', &decont_cstr],
    'unbox_cstr_nul', ['CStr, unbox_s of a box_s of a string with a NUL in it into a CStr type', &unbox_cstr_nul],
    'unbox_cstr_surrogate', ['CStr, unbox_s of a box_s of chr(0xD800) into a CStr type', &unbox_cstr_surrogate],
    'decont_cstr_surrogate', ['CStr, decont_s of a box_s of chr(0xD800) into a CStr type', &decont_cstr_surrogate],
    'unbox_cstr_null', ['CStr, unbox_s of a box_s of a null string into a CStr type', &unbox_cstr_null],
    'unbox_p6str_null', ['control, unbox_s of a box_s of a null string into a P6str type', &unbox_p6str_null],
    'unused_box_s_p6int', ['a box_s into a P6int type that nobody reads', &unused_box_s_p6int],
    'unused_box_i_p6str', ['a box_i into a P6str type that nobody reads', &unused_box_i_p6str],
);
my $probe_case := nqp::getenvhash()<PROBE_CASE>;
nqp::die("PROBE_CASE must name one of the routines") unless nqp::existskey(%cases, $probe_case);
for 1, 2 -> $round {
    report($round, %cases{$probe_case}[0], %cases{$probe_case}[1]);
}
