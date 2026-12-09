# KB6 OB121, objects: a program puts a fresh box into the slot of KB6RA's
# context that KB6RB repossesses (nqp::scsetobj, and nqp::setobjsc so that
# the box belongs to that context, as the original does: else the load
# reports a repossession conflict at its end), then loads KB6RB.
# KB6_WHEN says when the fresh box is made:
#   young  after a collection, right before the load: no collection runs
#          between the two (the load allocates far less than a nursery), so
#          the box is young when the load reads the repossession table
#   old    before two forced collections: a nursery object is promoted to
#          the old generation when it survives its second collection
# Then it prints what the slot holds and the box's value: a refused load
# leaves the fresh box in the slot, untouched.
use KB6RA;
my $when := nqp::atkey(nqp::getenvhash(), 'KB6_WHEN');
my $original := nqp::atkey(KB6RRegistry.WHO, 'box');
my $context := nqp::getobjsc($original);
my $index := nqp::scgetobjidx($context, $original);
my $fresh;
if $when eq 'young' {
    nqp::force_gc();
    $fresh := KB6RBox.new;
    nqp::scsetobj($context, $index, $fresh);
    nqp::setobjsc($fresh, $context);
}
else {
    $fresh := KB6RBox.new;
    nqp::scsetobj($context, $index, $fresh);
    nqp::setobjsc($fresh, $context);
    nqp::force_gc();
    nqp::force_gc();
}
say('fresh box in the slot: ' ~ (nqp::eqaddr(nqp::scgetobj($context, $index), $fresh) ?? 'yes' !! 'no'));
my $outcome := 'loaded';
{
    nqp::loadbytecode('KB6RB.moarvm');
    CATCH { $outcome := 'refused: ' ~ ~$! }
}
say('load of KB6RB: ' ~ $outcome);
say('slot holds the fresh box: ' ~ (nqp::eqaddr(nqp::scgetobj($context, $index), $fresh) ?? 'yes' !! 'no'));
my $value := $fresh.value;
say('value of the fresh box: ' ~ (nqp::isnull($value) || !nqp::defined($value) ?? '(none)' !! $value));
