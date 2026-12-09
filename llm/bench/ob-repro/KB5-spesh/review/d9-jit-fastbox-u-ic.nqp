# Review probe (KB5 Step 0 review), D9: the proposal's box_unsigned and
# box_signed (d9-box-u-identity.nqp), but called from a routine that the JIT
# compiles (in d9-box-u-identity.nqp the calls are inlined into the mainline,
# whose JIT compilation fails, so the specialised code runs interpreted).
# The lego JIT's sp_fastbox_*_ic arm (emit.dasc 2436-2453) asks the cache
# only for _i_ic and _bi_ic, not for _u_ic.
sub box_signed(int $value, $type) {
    my $first := nqp::box_i($value, $type);
    my $second := nqp::box_i($value, $type);
    nqp::eqaddr($first, $second)
}
sub box_unsigned(uint $value, $type) {
    my $first := nqp::box_u($value, $type);
    my $second := nqp::box_u($value, $type);
    nqp::eqaddr($first, $second)
}
sub driver(uint $unsigned_value, int $signed_value, $type, int $rounds) {
    my int $unsigned_same := 0;
    my int $signed_same := 0;
    my int $round := 0;
    while $round < $rounds {
        $unsigned_same := $unsigned_same + box_unsigned($unsigned_value, $type);
        $signed_same := $signed_same + box_signed($signed_value, $type);
        $round++;
    }
    nqp::list_i($unsigned_same, $signed_same)
}
my $boot_int := nqp::bootint();
my uint $unsigned_seven := 7;
my int $signed_seven := 7;
my int $call := 0;
my $last;
while $call < 100 {
    $last := driver($unsigned_seven, $signed_seven, $boot_int, 10000);
    $call++;
}
say('last call of 10000 rounds: box_u of 7 twice one object in ' ~ nqp::atpos_i($last, 0)
    ~ '; box_i of 7 in ' ~ nqp::atpos_i($last, 1));
