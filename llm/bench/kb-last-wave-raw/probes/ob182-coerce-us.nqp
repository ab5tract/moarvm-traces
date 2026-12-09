# OB182: nqp::coerce_us of 2**64-1, 2**63, 0 and 5, in a hot loop (200,000
# rounds, so the loop is specialised and, unless the JIT is off, compiled).
# Each round compares the four strings with the unsigned decimal forms;
# the first and the last round's strings are printed, and the number of
# rounds with a wrong string.
sub coerce_round(int $round, @strings) {
    my uint $all_ones := nqp::sub_i(0, 1);
    my uint $high_bit := nqp::bitshiftl_i(1, 63);
    my uint $zero     := nqp::sub_i($round, $round);
    my uint $five     := nqp::add_i($zero, 5);
    nqp::bindpos_s(@strings, 0, nqp::coerce_us($all_ones));
    nqp::bindpos_s(@strings, 1, nqp::coerce_us($high_bit));
    nqp::bindpos_s(@strings, 2, nqp::coerce_us($zero));
    nqp::bindpos_s(@strings, 3, nqp::coerce_us($five));
}
my @want := nqp::list_s('18446744073709551615', '9223372036854775808', '0', '5');
my @strings := nqp::list_s('', '', '', '');
my int $round := 0;
my int $wrong := 0;
my str $first := '';
while $round < 200000 {
    coerce_round($round, @strings);
    my int $index := 0;
    my int $round_wrong := 0;
    while $index < 4 {
        $round_wrong := 1 if nqp::atpos_s(@strings, $index) ne nqp::atpos_s(@want, $index);
        $index++;
    }
    $wrong := $wrong + $round_wrong;
    $first := nqp::join(' ', @strings) if $round == 0;
    $round++;
}
say("coerce_us: first [$first], last [" ~ nqp::join(' ', @strings) ~ "], wrong rounds $wrong of 200000");
