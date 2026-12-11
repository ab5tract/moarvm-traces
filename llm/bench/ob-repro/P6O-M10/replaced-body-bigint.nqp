# P6O-M10: the specialiser's bigint lowerings (optimize.c 1885-1960,
# get_bigint_offset; sp_bool_I and sp_add_I at interp.c 6683, 6590) read
# the P6bigint at obj + offset, never through MVM_p6opaque_real_data. An
# object whose body was replaced (change_type, P6opaque.c 1040-1089) keeps a
# stale inline copy there. A non-mixin target is refused by change_type;
# this probe builds the mixin route: a hand-made P6opaque base with a
# P6bigint box target, a mixin type of it with one attribute more, a box of
# 5 reblessed to the mixin (its body is replaced), then a bind of 0 through
# the attribute (into the new body). truth_once is called 100,000 times so
# that the specialiser compiles it with the mixin as the argument's type.
# P6O_CASE=nonmixin first asks nqp::rebless of the box to a P6opaque type
# that is no mixin (the question the plan asks of M10: can a non-mixin
# object with a replaced body be made at all).
class P6OBigStore is repr('P6bigint') { }
class P6OShared { }
class P6OExtra { }
class P6OHandMade { }
my $base := nqp::newtype(P6OHandMade, 'P6opaque');
nqp::composetype($base, nqp::hash('attribute', nqp::list(
    nqp::list(P6OShared, nqp::list(nqp::hash('name', '$!v', 'type', P6OBigStore, 'box_target', 1)), nqp::list()))));
my $mixin := nqp::newmixintype(P6OHandMade, 'P6opaque');
nqp::composetype($mixin, nqp::hash('attribute', nqp::list(
    nqp::list(P6OExtra, nqp::list(nqp::hash('name', '$!extra')), nqp::list(P6OShared)),
    nqp::list(P6OShared, nqp::list(nqp::hash('name', '$!v', 'type', P6OBigStore, 'box_target', 1)), nqp::list()))));
sub truth_once($obj) { nqp::bool_I($obj) }
sub truth_loop($obj) { my int $t := 0; my int $i := 0; while $i < 100000 { $t := truth_once($obj); $i++ }; $t }
sub add_once($obj, $type) { nqp::add_I($obj, $obj, $type) }
sub add_loop($obj) { my $r; my int $i := 0; while $i < 100000 { $r := add_once($obj, nqp::what($obj)); $i++ }; nqp::tostr_I($r) }
if nqp::atkey(nqp::getenvhash(), 'P6O_CASE') eq 'nonmixin' {
    my $other := nqp::newtype(P6OHandMade, 'P6opaque');
    nqp::composetype($other, nqp::hash('attribute', nqp::list(
        nqp::list(P6OExtra, nqp::list(nqp::hash('name', '$!extra')), nqp::list(P6OShared)),
        nqp::list(P6OShared, nqp::list(nqp::hash('name', '$!v', 'type', P6OBigStore, 'box_target', 1)), nqp::list()))));
    my $box := nqp::box_i(5, $base);
    try { nqp::rebless($box, $other); say('rebless to a non-mixin type: done'); CATCH { say('rebless to a non-mixin type: refused: ' ~ nqp::getmessage($!)) } }
}
else {
    my $o := nqp::box_i(5, $base);
    nqp::rebless($o, $mixin);
    nqp::bindattr_i($o, P6OShared, '$!v', 0);
    say('after rebless and a bind of 0: getattr_i ' ~ nqp::getattr_i($o, P6OShared, '$!v') ~ ', tostr_I ' ~ nqp::tostr_I($o));
    say('bool_I in a loop: ' ~ truth_loop($o));
    say('add_I in a loop: ' ~ add_loop($o));
}
say('end');
