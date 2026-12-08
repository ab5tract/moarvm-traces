# Review of Task 3's fix (kb-reviews.md, "Task 3, the fix, reviewed
# 2026-12-08"): the paths of the fix that no unit test and no row of run.sh
# executes, and two states of compose that the register does not name.
#
# Run, from the MoarVM checkout, per case (seconds each):
#   KB3R=<case> LD_LIBRARY_PATH=$PWD/.superpowers/pb/<prefix>/lib \
#     /tmp/claude-1000/tune-zig-prefix/bin/nqp-m \
#     traces/llm/bench/ob-repro/KB3-p6opaque/review-fix/rebless-replaced-body.nqp
# for <case> each of the five below, on a prefix of aa0787fd8 (to run) and,
# for comparison, on kb4-c4 (the code before the fix).
#
# KB3R:
#   twice-bigint     the object is reblessed to a mixin type that adds an
#                    object attribute (its body is replaced), then to one
#                    that also adds a P6bigint attribute: change_type's
#                    initialize on a replaced body. Expected on the fix:
#                    "$!big: 0", then the bound value.
#   bigint-twice     the first mixin adds a P6bigint attribute, bound to
#                    2**40; the second adds another: the first keeps its
#                    value (no second initialize of a copied slot), the
#                    second reads 0.
#   same-size-bigint the object's type has one int8 attribute and the
#                    mixin type adds one int8 attribute that fits the
#                    rounding of the size (no new body), then a mixin of
#                    that adds a P6bigint: initialize where the sizes were
#                    equal once.
#   null-name        compose with an attribute name that is a P6str box of
#                    a null string: compose has no refusal for it (the
#                    first pass's get_str returns NULL). Reading predicts:
#                    composed; a lookup of the class's attributes throws
#                    "... requires a concrete string" (OB80's state, from
#                    compose and not from a damaged file).
#   type-object-name compose with a name that is a type object of the
#                    MVMString REPR: not null, so compose takes it without
#                    a get_str. Reading predicts the same as null-name.
class KBShared { }
class KBExtra { }
class KBMore { }
class KBHandMade { }
class KBBigHow { }
class KBByteHow { }
class KBStrHow { }
class KBNameHow { }
my $which := nqp::atkey(nqp::getenvhash(), 'KB3R');
say('case: ' ~ $which);

my $big_type := nqp::newtype(KBBigHow, 'P6bigint');
my $byte_type := nqp::newtype(KBByteHow, 'P6int');
nqp::composetype($byte_type, nqp::hash('integer', nqp::hash('bits', 8)));

sub attribute($name, $type) {
    nqp::isnull($type) ?? nqp::hash('name', $name) !! nqp::hash('name', $name, 'type', $type)
}
sub new_type($debug_name, $mixin, @classes) {
    my $type := $mixin ?? nqp::newmixintype(KBHandMade, 'P6opaque') !! nqp::newtype(KBHandMade, 'P6opaque');
    nqp::setdebugtypename($type, $debug_name);
    nqp::composetype($type, nqp::hash('attribute', @classes));
    $type
}
sub class_entry($key, @attributes) { nqp::list($key, @attributes, nqp::list()) }
sub try_rebless($object, $type) {
    my $done := 0;
    try {
        nqp::rebless($object, $type);
        $done := 1;
        CATCH { say('rebless refused: ' ~ nqp::getmessage($!)); }
    }
    $done
}

if $which eq 'twice-bigint' || $which eq 'bigint-twice' {
    my $shared := class_entry(KBShared, [attribute('$!a', nqp::null())]);
    my $object_type := new_type('KBObjectType', 0, [$shared]);
    my $first_extra := $which eq 'twice-bigint'
        ?? class_entry(KBExtra, [attribute('$!extra', nqp::null())])
        !! class_entry(KBExtra, [attribute('$!big1', $big_type)]);
    my $first := new_type('KBFirstMixin', 1, [$first_extra, $shared]);
    my $second := new_type('KBSecondMixin', 1,
        [class_entry(KBMore, [attribute('$!big', $big_type)]), $first_extra, $shared]);
    my $object := nqp::create($object_type);
    nqp::bindattr($object, KBShared, '$!a', 'value of a');
    if try_rebless($object, $first) {
        if $which eq 'bigint-twice' {
            say('$!big1 after the first rebless: ' ~ nqp::getattr_i($object, KBExtra, '$!big1'));
            nqp::bindattr_i($object, KBExtra, '$!big1', 1099511627776);
        }
        if try_rebless($object, $second) {
            say('a=' ~ nqp::getattr($object, KBShared, '$!a'));
            if $which eq 'bigint-twice' {
                say('$!big1 after the second rebless: ' ~ nqp::getattr_i($object, KBExtra, '$!big1'));
            }
            say('$!big: ' ~ nqp::getattr_i($object, KBMore, '$!big'));
            nqp::bindattr_i($object, KBMore, '$!big', 1099511627777);
            say('$!big after a bind of 2**40+1: ' ~ nqp::getattr_i($object, KBMore, '$!big'));
        }
    }
}
elsif $which eq 'same-size-bigint' {
    my $shared := class_entry(KBShared, [attribute('$!b', $byte_type)]);
    my $object_type := new_type('KBObjectType', 0, [$shared]);
    my $extra := class_entry(KBExtra, [attribute('$!c', $byte_type)]);
    my $first := new_type('KBFirstMixin', 1, [$extra, $shared]);
    my $second := new_type('KBSecondMixin', 1,
        [class_entry(KBMore, [attribute('$!big', $big_type)]), $extra, $shared]);
    my $object := nqp::create($object_type);
    nqp::bindattr_i($object, KBShared, '$!b', 7);
    if try_rebless($object, $first) {
        nqp::bindattr_i($object, KBExtra, '$!c', 9);
        if try_rebless($object, $second) {
            say('b=' ~ nqp::getattr_i($object, KBShared, '$!b') ~ ' c=' ~ nqp::getattr_i($object, KBExtra, '$!c'));
            say('$!big: ' ~ nqp::getattr_i($object, KBMore, '$!big'));
        }
    }
}
elsif $which eq 'null-name' || $which eq 'type-object-name' {
    my $name;
    if $which eq 'null-name' {
        my $str_type := nqp::newtype(KBStrHow, 'P6str');
        nqp::composetype($str_type, nqp::hash());
        $name := nqp::box_s(nqp::null_s(), $str_type);
    }
    else {
        $name := nqp::newtype(KBNameHow, 'MVMString');
    }
    my $type := nqp::newtype(KBHandMade, 'P6opaque');
    nqp::setdebugtypename($type, 'KBOddName');
    my $composed := 0;
    try {
        nqp::composetype($type, nqp::hash('attribute', nqp::list(
            nqp::list(KBShared, nqp::list(nqp::hash('name', $name), nqp::hash('name', '$!after')), nqp::list()))));
        $composed := 1;
        CATCH { say('compose refused: ' ~ nqp::getmessage($!)); }
    }
    if $composed {
        say('composed');
        my $object := nqp::create($type);
        try {
            nqp::bindattr($object, KBShared, '$!after', 'value');
            say('$!after=' ~ nqp::getattr($object, KBShared, '$!after'));
            CATCH { say('lookup of $!after: ' ~ nqp::getmessage($!)); }
        }
    }
}
else {
    say('unknown case');
}
say('end');
