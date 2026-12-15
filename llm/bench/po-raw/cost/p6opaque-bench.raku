# P6opaque cost kinds through Rakudo (plan
# traces/llm/plans/2026-12-11-zig-p6opaque-repr.md, Task 7 Step 2, the cost
# row): `does` and `but`. One line per kind, "<kind> <seconds>", the wall
# time of the kind's loop only (now - start). Each kind checks the
# attribute it read back and dies if it is wrong.
#
#   does   a fresh object of a class of two attributes, a role with an
#          attribute mixed in with `does` (a replaced body), every attribute
#          read after it
#   but    `but` of a role with an attribute on one object (a clone mixed
#          into), every attribute read
#
# Usage: rakudo-m p6opaque-bench.raku KIND...

class Plain { has $.a = 1; has int $.b = 2 }
role Extra { has $.c = 3; has int $.d = 4 }

sub does-loop(int $count) {
    my int $sum = 0;
    my int $index = 0;
    while $index < $count {
        my $object = Plain.new;
        $object does Extra;
        $sum = $sum + $object.a + $object.b + $object.c + $object.d;
        $index = $index + 1;
    }
    $sum
}
sub but-loop(int $count) {
    my $object = Plain.new;
    my int $sum = 0;
    my int $index = 0;
    while $index < $count {
        my $mixed = $object but Extra;
        $sum = $sum + $mixed.a + $mixed.b + $mixed.c + $mixed.d;
        $index = $index + 1;
    }
    $sum
}

my %counts = does => 200_000, but => 200_000;
sub MAIN(*@kinds) {
    for @kinds -> $kind {
        my $count = %counts{$kind} // die "p6opaque-bench.raku: no kind $kind (kinds: does but)";
        my $start = now;
        my $sum = $kind eq 'does' ?? does-loop($count) !! but-loop($count);
        my $seconds = now - $start;
        die "$kind: sum $sum, not {10 * $count}" unless $sum == 10 * $count;
        say $kind ~ ' ' ~ sprintf('%.4f', $seconds);
    }
}
