# D9: the interpreter's box_u never takes an object from the int cache
# (MVM_repr_box_uint allocates), box_i does (MVM_repr_box_int asks
# MVM_intcache_get), and the specialiser's box rewrite of P6int turns a box_u
# into a cached type into sp_fastbox_u_ic, which hands out the cache's object
# for a value under 15. So two unsigned boxes of 7 into BOOTInt are two
# objects interpreted and one object once the routine is specialised.
#
# Prints, for box_i of 7 and box_u of 7 and of 20 into BOOTInt, how many of
# 200,000 calls made two boxes that are one object. The type is a parameter,
# so that the specialiser knows it from the guard of its argument (a box into
# nqp::bootint() written in the routine is not rewritten); the values are
# uint variables, so that they arrive with the uint flag.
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
my $boot_int := nqp::bootint();
my int $signed_seven := 7;
my uint $unsigned_seven := 7;
my uint $unsigned_twenty := 20;
my int $signed_seven_same := 0;
my int $unsigned_seven_same := 0;
my int $unsigned_twenty_same := 0;
my int $round := 0;
while $round < 200000 {
    $signed_seven_same := $signed_seven_same + box_signed($signed_seven, $boot_int);
    $unsigned_seven_same := $unsigned_seven_same + box_unsigned($unsigned_seven, $boot_int);
    $unsigned_twenty_same := $unsigned_twenty_same + box_unsigned($unsigned_twenty, $boot_int);
    $round++;
}
say("box_i of 7 twice: one object in $signed_seven_same of 200000 calls");
say("box_u of 7 twice: one object in $unsigned_seven_same of 200000 calls");
say("box_u of 20 twice: one object in $unsigned_twenty_same of 200000 calls");
