# P6O-X5, P6O-OB116, P6O-X4: loads P6OBigBoxLoaded.moarvm at run time (a
# copy of P6OBigBox.moarvm that run.sh may have edited with P6O-row.py),
# catches what the load throws, and then does what P6O_DO names, each value
# 100,000 times (so that the specialiser, when on, compiles the subs of the
# unit) and prints the last result:
#   box-u    p6o_box_u_big on 0, 2**31 - 1, 2**31, 2**63 - 1, 2**63 and
#            2**64 - 1; the box is printed with nqp::tostr_I (OB116)
#   unbox-u  p6o_unbox_u_big on boxes made by nqp::fromstr_I of 5, 2**63,
#            2**64 - 1, -5 and -2**70; the uint is printed with
#            nqp::coerce_us (X4)
#   box-i    p6o_box_i_uint on -1 and 5, then nqp::unbox_i and
#            nqp::unbox_u of the box (X5's uint-box-to-int)
#   none     nothing
my $loaded := 0;
try {
    nqp::loadbytecode('P6OBigBoxLoaded.moarvm');
    $loaded := 1;
    say('loaded without an exception');
    CATCH { say('load: caught: ' ~ nqp::substr(nqp::getmessage($!), 0, 140)); }
}
my $do := nqp::atkey(nqp::getenvhash(), 'P6O_DO');
sub run_repeatedly($name, $code) {
    my $result := 'nothing';
    my $count := 0;
    try {
        while $count < 100000 { $result := $code(); $count++ }
        say($name ~ ': ' ~ $result);
        CATCH { say($name ~ ': caught after ' ~ $count ~ ' runs: ' ~ nqp::substr(nqp::getmessage($!), 0, 120)); }
    }
}
if $loaded && $do eq 'box-u' {
    my $box_u := nqp::gethllsym('nqp', 'p6o_box_u_big');
    # The uint values as the int of the same bits (nqp has no coerce_su).
    for nqp::list(0, 2147483647, 2147483648, 9223372036854775807, -9223372036854775808, -1) -> $bits {
        my uint $value := nqp::coerce_iu($bits);
        run_repeatedly('box_u ' ~ nqp::coerce_us($value), sub () { nqp::tostr_I($box_u($value)) });
    }
}
elsif $loaded && $do eq 'unbox-u' {
    my $unbox_u := nqp::gethllsym('nqp', 'p6o_unbox_u_big');
    my $type := nqp::gethllsym('nqp', 'P6OBigBox');
    for nqp::list('5', '9223372036854775808', '18446744073709551615', '-5', '-1180591620717411303424') -> $text {
        my $boxed := nqp::fromstr_I($text, $type);
        run_repeatedly('unbox_u ' ~ $text, sub () { my uint $value := $unbox_u($boxed); nqp::coerce_us($value) });
    }
}
elsif $loaded && $do eq 'box-i' {
    my $box_i := nqp::gethllsym('nqp', 'p6o_box_i_uint');
    my $unbox_i := nqp::gethllsym('nqp', 'p6o_unbox_i_uint');
    for nqp::list(-1, 5) -> $value {
        run_repeatedly('box_i ' ~ $value ~ ', unbox_i', sub () { $unbox_i($box_i($value)) });
        run_repeatedly('box_i ' ~ $value ~ ', unbox_u', sub () { my uint $u := nqp::unbox_u($box_i($value)); nqp::coerce_us($u) });
    }
}
say('end');
